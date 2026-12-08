-- proxy_toggle.lua — Alt+P switches between a Sony original and its proxy
-- at the same timestamp.
--
-- Camera card layout:   .../CLIP/<name>.MP4   ↔   .../SUB/<name>S03.MP4
-- (S01–S09 are tried; S03 first, as written by the a7 bodies.)
-- The proxy replaces the current playlist entry, so playlist order is kept.

local msg = require("mp.msg")
local utils = require("mp.utils")

local function exists(p)
	local info = utils.file_info(p)
	return info and info.is_file
end

local function counterpart(path)
	local dir, name = utils.split_path(path)
	dir = dir:gsub("/+$", "")
	local parent, leaf = dir:match("^(.*)/([^/]+)$")
	if not parent then
		return nil
	end

	if leaf:upper() == "CLIP" then
		local stem, ext = name:match("^(.*)(%.[^.]+)$")
		if not stem then
			return nil
		end
		for _, n in ipairs({ 3, 1, 2, 4, 5, 6, 7, 8, 9 }) do
			local p = string.format("%s/SUB/%sS0%d%s", parent, stem, n, ext)
			if exists(p) then
				return p, "proxy"
			end
		end
	elseif leaf:upper() == "SUB" then
		local stem, ext = name:match("^(.*)S0%d(%.[^.]+)$")
		if stem then
			local p = string.format("%s/CLIP/%s%s", parent, stem, ext)
			if exists(p) then
				return p, "original"
			end
		end
	end
	return nil
end

mp.add_key_binding("alt+p", "toggle-proxy", function()
	local path = mp.get_property("path")
	if not path or path:find("://") then
		return
	end
	local target, kind = counterpart(mp.command_native({ "expand-path", path }))
	if not target then
		mp.osd_message("No proxy/original found for this file", 2)
		return
	end
	local idx = mp.get_property_number("playlist-pos", 0)
	local old_id = mp.get_property_number("playlist/" .. idx .. "/id")
	local t = mp.get_property_number("time-pos", 0)
	msg.info("switching to " .. kind .. ": " .. target)
	mp.osd_message("Switching to " .. kind .. "…", 2)
	-- Drop the old entry only once the new one is playing; removing the
	-- current entry first would make mpv skip ahead.
	local function drop_old()
		mp.unregister_event(drop_old)
		for i, e in ipairs(mp.get_property_native("playlist") or {}) do
			if e.id == old_id then
				mp.commandv("playlist-remove", tostring(i - 1))
				break
			end
		end
	end
	mp.register_event("file-loaded", drop_old)
	mp.commandv("loadfile", target, "insert-next", "-1", string.format("start=%.3f", t))
	mp.commandv("playlist-next", "force")
end)
