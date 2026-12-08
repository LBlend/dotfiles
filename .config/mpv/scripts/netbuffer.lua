-- netbuffer.lua — smart pre-buffering for video on network filesystems.
--
-- mpv treats files on SMB/NFS/sshfs mounts as local files, so it buffers
-- almost nothing ahead. When such a file is opened this script:
--   * turns on a large disk-backed demuxer cache for that file only;
--   * measures how fast the share delivers data and compares it to the
--     bitrate of the video;
--   * keeps mpv in its "buffering" state until enough is cached to play to
--     the end without stalling (if the link is slower than the video), or
--     just a few seconds (if the link is fast enough).
-- It recomputes this continuously, so it also adapts after seeks and stalls.
-- It never touches your own pause state.
--
-- Settings: ~/.config/mpv/script-opts/netbuffer.conf

local msg = require("mp.msg")
local options = require("mp.options")

local o = {
	-- filesystem types (as in /proc/mounts) treated as network
	fs_types = "cifs,smb3,nfs,nfs4,fuse.sshfs,fuse.rclone,9p,ceph,afs",
	cache_size = "12GiB", -- forward cache (on disk, deleted when mpv closes)
	back_cache_size = "1GiB", -- already-played data kept for seeking back
	safety = 1.15, -- extra margin on the computed buffer time
	min_wait = 3, -- seconds buffered before starting on a fast link
	osd = true, -- show progress while buffering
}
options.read_options(o, "netbuffer")

local network_fs = {}
for t in o.fs_types:gmatch("[^,%s]+") do
	network_fs[t] = true
end

local active = false
local rate = nil -- smoothed download rate, bytes/s
local timer = nil

-- Filesystem type of the mount holding `path`, from /proc/self/mounts
-- (instant; statfs on an idle SMB share can take seconds).
local function fs_type(path)
	local f = io.open("/proc/self/mounts", "r")
	if not f then
		return nil
	end
	local best, best_len = nil, -1
	for line in f:lines() do
		local mnt, typ = line:match("^%S+%s+(%S+)%s+(%S+)")
		if mnt then
			mnt = mnt:gsub("\\(%d%d%d)", function(o)
				return string.char(tonumber(o, 8))
			end)
			local prefix = (mnt == "/") and "/" or (mnt .. "/")
			-- ">=" so a later mount over the same point (cifs over autofs) wins
			if (path == mnt or path:sub(1, #prefix) == prefix) and #mnt >= best_len then
				best, best_len = typ, #mnt
			end
		end
	end
	f:close()
	return best
end

local function parse_size(s)
	local n, unit = s:match("^([%d%.]+)%s*(%a*)$")
	n = tonumber(n) or 0
	local mul = { [""] = 1, B = 1, KiB = 2 ^ 10, MiB = 2 ^ 20, GiB = 2 ^ 30, KB = 1e3, MB = 1e6, GB = 1e9 }
	return n * (mul[unit] or 1)
end

local function fmt_time(s)
	s = math.max(0, math.floor(s + 0.5))
	if s >= 60 then
		return string.format("%dm%02ds", math.floor(s / 60), s % 60)
	end
	return string.format("%ds", s)
end

local function update()
	local cs = mp.get_property_native("demuxer-cache-state")
	local size = mp.get_property_number("file-size")
	local dur = mp.get_property_number("duration")
	local pos = mp.get_property_number("time-pos") or 0
	if not cs or not size or not dur or dur <= 0 then
		return
	end

	-- Smooth the measured input rate; ignore samples while the reader idles
	-- (cache full or EOF), which read as 0.
	local raw = cs["raw-input-rate"] or 0
	if raw > 0 and not cs.idle and not cs.eof then
		rate = rate and (0.6 * rate + 0.4 * raw) or raw
	end

	local need = size / dur -- bytes per second of playback
	local remaining = math.max(0, dur - pos)
	local cap_secs = 0.9 * parse_size(o.cache_size) / need

	local wait
	if not rate then
		wait = math.min(remaining, cap_secs) -- no measurement yet: be patient
	elseif rate >= need then
		wait = o.min_wait
	else
		-- With a constant bitrate, playback never catches up with the download
		-- if (seconds buffered) >= remaining * (1 - rate/need).
		wait = remaining * (1 - rate / need) * o.safety + o.min_wait
	end
	wait = math.max(1, math.min(wait, cap_secs, remaining + 1))
	mp.set_property_number("cache-pause-wait", wait)

	if o.osd and mp.get_property_bool("paused-for-cache") then
		local have = cs["cache-duration"] or 0
		local eta = rate and ((wait - have) * need / rate) or nil
		mp.osd_message(
			string.format(
				"Buffering %d%%  %s / %s%s\nlink %.1f MB/s, video needs %.1f MB/s",
				math.min(100, math.floor(100 * have / wait)),
				fmt_time(have),
				fmt_time(wait),
				eta and ("  (~" .. fmt_time(eta) .. " left)") or "",
				(rate or 0) / 1e6,
				need / 1e6
			),
			1
		)
	end
end

mp.add_hook("on_load", 50, function()
	active = false
	rate = nil
	local path = mp.get_property("path", "")
	if path == "" or path:find("://") then
		return -- real URLs use mpv's normal network cache
	end
	local abs = mp.command_native({ "expand-path", path })
	if abs:sub(1, 1) ~= "/" then
		abs = mp.get_property("working-directory", "") .. "/" .. abs
	end
	local t = fs_type(abs)
	if not t or not network_fs[t] then
		return
	end
	active = true
	msg.info("network filesystem (" .. t .. "): enabling disk cache + smart buffering")
	local set = function(k, v)
		mp.set_property("file-local-options/" .. k, v)
	end
	set("cache", "yes")
	set("cache-on-disk", "yes")
	set("demuxer-max-bytes", o.cache_size)
	set("demuxer-max-back-bytes", o.back_cache_size)
	set("cache-pause", "yes")
	set("cache-pause-initial", "yes")
	set("cache-pause-wait", "3600") -- held until the first measurement
end)

mp.register_event("file-loaded", function()
	if timer then
		timer:kill()
		timer = nil
	end
	if active then
		timer = mp.add_periodic_timer(0.5, update)
	end
end)

mp.register_event("end-file", function()
	if timer then
		timer:kill()
		timer = nil
	end
end)
