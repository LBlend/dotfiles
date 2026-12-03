local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local userScripts = home .. "/.config/hypr/UserScripts"
local mainMod = "SUPER"
local function cmd(key, command, options)
	hl.bind(mainMod .. " + " .. key, hl.dsp.exec_cmd(command), options)
end
cmd("R", "pkill walker || walker")
cmd("A", "pkill rofi || true && ags -t 'overview'")
cmd("T", "alacritty")
cmd("E", "nautilus --new-window")
cmd("ALT + C", userScripts .. "/RofiCalc.sh")
cmd("SHIFT + Return", "pypr toggle term")
cmd("Z", "pypr zoom")
cmd("SHIFT + O", userScripts .. "/ZshChangeTheme.sh")
hl.bind("ALT_L + SHIFT_L", hl.dsp.exec_cmd(scripts .. "/SwitchKeyboardLayout.sh"))
cmd("C", "hyprpicker -a")
hl.bind("code:191", hl.dsp.exec_cmd(userScripts .. "/ToggleVmUSB.sh"))
