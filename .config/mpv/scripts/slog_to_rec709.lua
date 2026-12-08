-- slog_to_rec709.lua — view Sony S-Log2/S-Log3 footage with correct colours.
--
-- The shader decodes S-Log to scene-linear light (Sony's published formulas),
-- converts S-Gamut3.Cine to S-Gamut3 if needed, applies the BT.709/BT.1886
-- display rendering, and hands mpv the result as PQ HDR in S-Gamut primaries.
-- mpv/libplacebo then does the tone mapping (smooth highlight roll-off
-- instead of clipping) and gamut mapping to your display, or sends real HDR
-- to an HDR display.
--
-- Auto-detection: reads the camera's sidecar (CLIP/<name>M01.XML) for
-- CaptureGammaEquation / CaptureColorPrimaries; falls back to "slog" in the
-- filename. Re-detected for every file, so proxies (which the camera already
-- records in Rec.709) and normal video are left alone.
--
-- Keybindings:
--   Ctrl+S  — toggle conversion on/off
--   Ctrl+2  — S-Log2 + S-Gamut
--   Ctrl+3  — S-Log3 + S-Gamut3
--   Ctrl+4  — S-Log3 + S-Gamut3.Cine
--   Ctrl+E  — cycle exposure: 0 → +½ → +1 → −½ EV

local msg = require("mp.msg")

local EXPOSURE_STEPS = { 0.0, 0.5, 1.0, -0.5 }
local VF_LABEL = "@slog"

local state = {
	enabled = false,
	curve = 3, -- 2 = S-Log2, 3 = S-Log3
	gamut = "cine", -- "sg3" (also S-Gamut) or "cine"
	gain_idx = 1,
	source = "", -- how the mode was chosen, for the OSD
}

-- ── GLSL ──────────────────────────────────────────────────────────────────

-- Both curves take 10-bit code values (0..1023 scale). mpv hands the hook
-- normalized RGB; `cv()` undoes mpv's range expansion so full- and
-- limited-range files both decode correctly.

local SLOG3 = [[
vec3 delog(vec3 cv) {
    vec3 hi = pow(vec3(10.0), (cv - 420.0) / 261.5) * 0.19 - 0.01;
    vec3 lo = (cv - 95.0) * 0.01125 / (171.2102946929 - 95.0);
    return mix(lo, hi, step(vec3(171.2102946929), cv));
}
]]

local SLOG2 = [[
vec3 delog(vec3 cv) {
    vec3 y = (cv - 64.0) / 876.0;
    vec3 hi = pow(vec3(10.0), (y - 0.646596) / 0.432699) - 0.037584;
    vec3 lo = (y - 0.030001222851889303) / 5.0;
    return mix(lo, hi, step(vec3(0.030001222851889303), y)) * (0.9 * 219.0 / 155.0);
}
]]

-- S-Gamut3.Cine → S-Gamut3 (linear, D65), column-major.
local CINE_TO_SG3 = "mat3(0.8556915, -0.0229409, -0.0216418, "
	.. "0.1624074, 1.0671513, -0.0283288, -0.0180989, -0.0442104, 1.0499706)"

local MAIN = [[
vec4 hook() {
    vec4 color = HOOKED_tex(HOOKED_pos);
    vec3 cv = color.rgb * %.1f + %.1f;
    vec3 c = delog(cv) * %.6f;               // scene linear, 0.18 = grey
    c = max(%s * c, 0.0);                    // → S-Gamut3 primaries
    // Rec.709 rendering: BT.709 OETF, then displayed with gamma 2.2 (what an
    // sRGB monitor does with ordinary Rec.709 video in mpv). Values above
    // diffuse white are kept for the tone mapper instead of clipped.
    vec3 e = mix(4.5 * c, 1.099 * pow(c, vec3(0.45)) - 0.099, step(vec3(0.018), c));
    vec3 y = pow(e, vec3(2.2)) * (203.0 / 10000.0);   // diffuse white = 203 nits
    vec3 p = pow(y, vec3(0.1593017578125));          // PQ encode
    vec3 pq = pow((0.8359375 + 18.8515625 * p) / (1.0 + 18.6875 * p), vec3(78.84375));
    return vec4(pq, color.a);
}
]]

local function build_shader(full_range)
	local scale, off = 1023.0, 0.0
	if not full_range then
		scale, off = 876.0, 64.0
	end
	local gain = 2.0 ^ EXPOSURE_STEPS[state.gain_idx]
	local gamut = (state.gamut == "cine") and CINE_TO_SG3 or "mat3(1.0)"
	return "//!HOOK MAINPRESUB\n//!BIND HOOKED\n//!DESC S-Log to PQ\n\n"
		.. ((state.curve == 2) and SLOG2 or SLOG3)
		.. string.format(MAIN, scale, off, gain, gamut)
end

-- ── apply / clear ─────────────────────────────────────────────────────────

local current_tmp = nil
local saved_tone_mapping = nil

local function clear()
	if saved_tone_mapping then
		mp.set_property("tone-mapping", saved_tone_mapping)
		saved_tone_mapping = nil
	end
	if current_tmp then
		mp.commandv("change-list", "glsl-shaders", "remove", current_tmp)
		os.remove(current_tmp)
		current_tmp = nil
	end
	for _, f in ipairs(mp.get_property_native("vf") or {}) do
		if f.label == VF_LABEL:sub(2) then
			mp.commandv("vf", "remove", VF_LABEL)
			break
		end
	end
end

-- video-params is first reported empty, before mpv has decided matrix/range.
local function ready(vp)
	return vp and vp.colorlevels and vp.colorlevels ~= "auto" and vp.colormatrix
end

local function apply()
	local vp = mp.get_property_native("video-params")
	if not ready(vp) then
		return false -- no video yet; retried when video-params appears
	end
	clear()
	local base = os.tmpname()
	os.remove(base) -- os.tmpname creates the file; we only want the name
	local tmp = base .. "_slog.glsl"
	local f = io.open(tmp, "w")
	if not f then
		msg.error("cannot write " .. tmp)
		return false
	end
	f:write(build_shader(vp.colorlevels == "full"))
	f:close()
	current_tmp = tmp
	-- Retag the output so mpv knows the shader now produces PQ / S-Gamut.
	mp.commandv(
		"vf",
		"add",
		string.format(
			"%s:format=gamma=pq:primaries=s-gamut:colormatrix=%s:colorlevels=%s",
			VF_LABEL,
			vp.colormatrix or "auto",
			vp.colorlevels or "auto"
		)
	)
	mp.commandv("change-list", "glsl-shaders", "append", tmp)
	-- BT.2390 keeps midtones where Rec.709 puts them; the default curve
	-- darkens the whole image by ~1/3 stop on this footage.
	saved_tone_mapping = mp.get_property("tone-mapping")
	mp.set_property("tone-mapping", "bt.2390")
	return true
end

local function describe()
	local g = ({ sg3 = (state.curve == 2) and "S-Gamut" or "S-Gamut3", cine = "S-Gamut3.Cine" })[state.gamut]
	return string.format("S-Log%d / %s  %+.1f EV", state.curve, g, EXPOSURE_STEPS[state.gain_idx])
end

local function update(show)
	if state.enabled then
		if apply() and show then
			mp.osd_message(describe() .. "  [ON" .. state.source .. "]", 2)
		end
	else
		clear()
		if show then
			mp.osd_message("S-Log conversion [OFF]", 2)
		end
	end
end

-- ── keybindings ───────────────────────────────────────────────────────────

local function set_mode(curve, gamut)
	state.curve, state.gamut, state.enabled, state.source = curve, gamut, true, ""
	update(true)
end

mp.add_key_binding("ctrl+s", "toggle-slog", function()
	state.enabled = not state.enabled
	state.source = ""
	update(true)
end)
mp.add_key_binding("ctrl+2", "slog2-sgamut", function()
	set_mode(2, "sg3")
end)
mp.add_key_binding("ctrl+3", "slog3-sgamut3", function()
	set_mode(3, "sg3")
end)
mp.add_key_binding("ctrl+4", "slog3-sgamut3cine", function()
	set_mode(3, "cine")
end)
mp.add_key_binding("ctrl+e", "cycle-exposure", function()
	state.gain_idx = (state.gain_idx % #EXPOSURE_STEPS) + 1
	if state.enabled then
		update(false)
	end
	mp.osd_message(string.format("Exposure: %+.1f EV", EXPOSURE_STEPS[state.gain_idx]), 2)
end)

-- ── auto-detection ────────────────────────────────────────────────────────

-- Sony sidecar: /dir/NAME.MP4 → /dir/NAMEM01.XML
local function read_sidecar(path)
	local stem = path:match("^(.*)%.[^./]+$")
	if not stem then
		return nil
	end
	for _, suffix in ipairs({ "M01.XML", "M01.xml" }) do
		local f = io.open(stem .. suffix, "r")
		if f then
			local xml = f:read(16384) or ""
			f:close()
			return xml:match('CaptureGammaEquation"%s+value="([^"]*)"'),
				xml:match('CaptureColorPrimaries"%s+value="([^"]*)"')
		end
	end
	return nil
end

local function detect()
	local path = mp.get_property("path", "")
	state.enabled, state.source = false, ""
	if path:find("://") then
		return
	end
	local gamma, prim = read_sidecar(path)
	if gamma then
		gamma, prim = gamma:lower(), (prim or ""):lower()
		local curve = gamma:match("s%-log3") and 3 or gamma:match("s%-log2") and 2 or nil
		if curve then
			state.curve = curve
			state.gamut = prim:match("cine") and "cine" or "sg3"
			state.enabled, state.source = true, ", camera metadata"
			msg.info(string.format("sidecar: %s / %s", gamma, prim))
		end
		return
	end
	local name = path:lower()
	if name:match("slog") or name:match("s%-log") or name:match("sgamut") then
		state.curve, state.gamut = 3, "cine"
		state.enabled, state.source = true, ", from filename"
	end
end

local applied_for = nil

mp.register_event("start-file", function()
	applied_for = nil
	clear()
	detect()
end)

-- video-params becomes available once the first frame is decoded.
mp.observe_property("video-params", "native", function(_, vp)
	local path = mp.get_property("path")
	if ready(vp) and state.enabled and applied_for ~= path then
		applied_for = path
		update(true)
	elseif not vp then
		applied_for = nil
	end
end)

mp.register_event("shutdown", clear)
