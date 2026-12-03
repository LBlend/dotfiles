local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local mainMod = "SUPER"
local function bind(key, command, options)
    hl.bind(key, hl.dsp.exec_cmd(command), options)
end
bind("XF86KbdBrightnessDown", scripts .. "/BrightnessKbd.sh --dec", { repeating = true })
bind("XF86KbdBrightnessUp", scripts .. "/BrightnessKbd.sh --inc", { repeating = true })
bind("XF86Launch1", "rog-control-center")
bind("XF86Launch3", "asusctl led-mode -n")
bind("XF86Launch4", "asusctl profile -n")
bind("XF86MonBrightnessDown", scripts .. "/Brightness.sh --dec", { repeating = true })
bind("XF86MonBrightnessUp", scripts .. "/Brightness.sh --inc", { repeating = true })
bind("XF86TouchpadToggle", scripts .. "/TouchPad.sh")
for _, item in ipairs({{"F6", "--now"}, {"SHIFT + F6", "--area"}, {"CTRL + F6", "--in5"}, {"ALT + F6", "--in10"}}) do
    bind(mainMod .. " + " .. item[1], scripts .. "/ScreenShot.sh " .. item[2])
end
bind("ALT + F6", scripts .. "/ScreenShot.sh --active")
hl.device({ name = "asue1209:00-04f3:319f-touchpad", enabled = true })
