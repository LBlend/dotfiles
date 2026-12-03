local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local mainMod = "SUPER"
local function bind(key, command, options)
    hl.bind(key, hl.dsp.exec_cmd(command), options)
end
local function dispatch(key, action, options)
    hl.bind(key, action, options)
end
local function cmd(key, command, options) bind(mainMod .. " + " .. key, command, options) end
cmd("CTRL + ALT + Delete", "hyprctl dispatch exit 0")
dispatch(mainMod .. " + Q", hl.dsp.window.close())
dispatch(mainMod .. " + F", hl.dsp.window.fullscreen())
cmd("SHIFT + Q", scripts .. "/KillActiveProcess.sh")
dispatch(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
cmd("ALT + F", "hyprctl dispatch workspaceopt allfloat")
cmd("L", scripts .. "/LockScreen.sh")
cmd("CTRL + ALT + P", scripts .. "/Wlogout.sh")
local commands = {
    {"H", "KeyHints.sh"}, {"ALT + R", "Refresh.sh"}, {"ALT + E", "RofiEmoji.sh"}, {"S", "RofiSearch.sh"},
    {"SHIFT + B", "ChangeBlur.sh"}, {"SHIFT + G", "GameMode.sh"}, {"ALT + L", "ChangeLayout.sh"}, {"ALT + V", "ClipManager.sh"}, {"SHIFT + N", "swaync-client -t -sw"},
}
for _, item in ipairs(commands) do cmd(item[1], item[2]:find("%.sh$") and scripts .. "/" .. item[2] or item[2]) end
for _, item in ipairs({
    {"SHIFT + P", "QuickEdit.sh"}, {"SHIFT + M", "RofiBeats.sh"}, {"W", "WallpaperSelect.sh"}, {"SHIFT + W", "WallpaperEffects.sh"}, {"CTRL + ALT + W", "WallpaperRandom.sh"},
}) do cmd(item[1], home .. "/.config/hypr/UserScripts/" .. item[2]) end
cmd("ALT + O", "hyprctl setprop active opaque toggle")
cmd("SHIFT + K", scripts .. "/KeyBinds.sh")
cmd("B", "pkill -SIGUSR1 waybar"); cmd("CTRL + B", scripts .. "/WaybarStyles.sh"); cmd("ALT + B", scripts .. "/WaybarLayout.sh")
dispatch(mainMod .. " + P", hl.dsp.window.pseudo())
for _, item in ipairs({{"CTRL + D", "removemaster"}, {"I", "addmaster"}, {"J", "cyclenext"}, {"K", "cycleprev"}, {"CTRL + Return", "swapwithmaster"}}) do dispatch(mainMod .. " + " .. item[1], hl.dsp.layout(item[2])) end
cmd("M", "hyprctl dispatch splitratio 0.3")
cmd("G", "hyprctl dispatch togglegroup")
cmd("CTRL + tab", "hyprctl dispatch changegroupactive")
cmd("ALT + tab", "hyprctl dispatch cyclenext"); cmd("ALT + tab", "hyprctl dispatch bringactivetotop")
for _, item in ipairs({{"XF86AudioRaiseVolume", "Volume.sh --inc"}, {"XF86AudioLowerVolume", "Volume.sh --dec"}, {"XF86AudioMicMute", "Volume.sh --toggle-mic"}, {"XF86AudioMute", "Volume.sh --toggle"}, {"XF86Sleep", "systemctl suspend"}, {"XF86RFKill", "AirplaneMode.sh"}, {"XF86AudioPause", "MediaCtrl.sh --pause"}, {"XF86AudioPlay", "MediaCtrl.sh --pause"}, {"XF86AudioNext", "MediaCtrl.sh --nxt"}, {"XF86AudioPrev", "MediaCtrl.sh --prv"}, {"XF86AudioStop", "MediaCtrl.sh --stop"}}) do
    local command = item[2]:find("%.sh") and scripts .. "/" .. item[2] or item[2]
    bind(item[1], command, { locked = true, repeating = item[1]:find("volume") ~= nil })
end
for _, item in ipairs({{"Print", "--now"}, {"SHIFT + Print", "--area"}, {"CTRL + Print", "--in5"}, {"CTRL + SHIFT + Print", "--in10"}, {"ALT + Print", "--active"}, {"SHIFT + S", "--swappy"}}) do cmd(item[1], scripts .. "/ScreenShot.sh " .. item[2]) end
for _, item in ipairs({{"left", "-50 0"}, {"right", "50 0"}, {"up", "0 -50"}, {"down", "0 50"}}) do cmd("SHIFT + " .. item[1], "hyprctl dispatch resizeactive " .. item[2]) end
for _, item in ipairs({{"left", "l"}, {"right", "r"}, {"up", "u"}, {"down", "d"}}) do cmd("CTRL + " .. item[1], "hyprctl dispatch movewindow " .. item[2]) end
for _, item in ipairs({{"left", "left"}, {"right", "right"}, {"up", "up"}, {"down", "down"}}) do dispatch(mainMod .. " + " .. item[1], hl.dsp.focus({ direction = item[2] })) end
dispatch(mainMod .. " + tab", hl.dsp.focus({ workspace = "m+1" })); dispatch(mainMod .. " + SHIFT + tab", hl.dsp.focus({ workspace = "m-1" }))
dispatch(mainMod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "special" })); dispatch(mainMod .. " + U", hl.dsp.workspace.toggle_special("special"))
for i = 1, 10 do local key = "code:" .. (i == 10 and 19 or i + 9); dispatch(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i })); dispatch(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i })); dispatch(mainMod .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = i, silent = true })) end
for _, item in ipairs({{"bracketleft", "-1"}, {"bracketright", "+1"}}) do dispatch(mainMod .. " + SHIFT + " .. item[1], hl.dsp.window.move({ workspace = item[2] })); dispatch(mainMod .. " + CTRL + " .. item[1], hl.dsp.window.move({ workspace = item[2], silent = true })) end
for _, item in ipairs({{"mouse_down", "e+1"}, {"mouse_up", "e-1"}, {"period", "e+1"}, {"comma", "e-1"}}) do dispatch(mainMod .. " + " .. item[1], hl.dsp.focus({ workspace = item[2] })) end
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true }); hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
