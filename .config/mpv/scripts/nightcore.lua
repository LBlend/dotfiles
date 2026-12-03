-- Key bindings:
--   n  — toggle nightcore mode on/off
--   N  — cycle through preset speeds
--
-- To auto-enable on startup, pass:  --script-opts=nightcore-enabled=yes

local opts = {
	enabled = false, -- auto-enable on startup
	speed = 1.25, -- default nightcore speed multiplier
	osd_duration = 2500, -- OSD message duration in milliseconds
}

mp.set_property("audio-pitch-correction", "no")

require("mp.options").read_options(opts, "nightcore")

local nightcore_active = false
local original_speed = 1.0

local presets = { 1.25, 1.50 }
local preset_index = 1

for i, v in ipairs(presets) do
	if math.abs(v - opts.speed) < math.abs(presets[preset_index] - opts.speed) then
		preset_index = i
	end
end

local BASS_FILTER = "@nightcore-bass:equalizer=f=80:width_type=o:width=1.5:g=5"

local function apply_nightcore(speed)
	mp.set_property_number("speed", speed)
	mp.commandv("af", "add", BASS_FILTER)
	mp.osd_message(string.format("Nightcore ON  (%.2fx)", speed), opts.osd_duration / 1000)
end

local function disable_nightcore()
	mp.set_property_number("speed", 1.0)
	mp.commandv("af", "remove", "@nightcore-bass")
	mp.osd_message("Nightcore OFF  (1.00x)", opts.osd_duration / 1000)
end

local function toggle_nightcore()
	if nightcore_active then
		nightcore_active = false
		disable_nightcore()
	else
		original_speed = mp.get_property_number("speed", 1.0)
		nightcore_active = true
		apply_nightcore(presets[preset_index])
	end
end

local function cycle_speed()
	if not nightcore_active then
		original_speed = mp.get_property_number("speed", 1.0)
		nightcore_active = true
	end
	preset_index = (preset_index % #presets) + 1
	apply_nightcore(presets[preset_index])
end

-- Auto-enable when the first audio/video track is loaded
mp.register_event("file-loaded", function()
	nightcore_active = false -- reset state for each new file
	original_speed = mp.get_property_number("speed", 1.0)
	if opts.enabled then
		nightcore_active = true
		apply_nightcore(presets[preset_index])
	end
end)

mp.add_key_binding("n", "nightcore-toggle", toggle_nightcore)
mp.add_key_binding("N", "nightcore-cycle-speed", cycle_speed)
