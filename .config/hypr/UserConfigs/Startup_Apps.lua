local home = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"
local userScripts = home .. "/.config/hypr/UserScripts"
local wallDir = home .. "/Pictures/wallpapers"
local commands = {
	"hyprpaper",
	"swww-daemon --format xrgb & sleep 0.5",
	userScripts .. "/WallpaperAutoChange.sh " .. wallDir,
	"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
	"systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
	"systemctl --user start hyprpolkitagent",
	"waybar &",
	"nm-applet --indicator &",
	"swaync &",
	"ags &",
	"wl-paste --type text --watch cliphist store",
	"wl-paste --type image --watch cliphist store",
	userScripts .. "/RainbowBorders.sh &",
	"hypridle &",
	"pypr &",
	"gsettings set org.gnome.desktop.interface color-scheme prefer-dark",
	"elephant &",
	"walker --gapplication-service",
	"fcitx5 &",
	"xwaylandvideobridge",
	"streamcontroller -b &",
	"com.core447.StreamController &",
	"pika-backup-monitor &",
	"com.github.wwmm.easyeffects --gapplication-service &",
	"sleep 60 && rm -f ~/.config/obs-studio/.sentinel/run_* && obs --startreplaybuffer --minimize-to-tray",
}
hl.on("hyprland.start", function()
	for _, command in ipairs(commands) do
		hl.exec_cmd(command)
	end
end)
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
