local rules = {
    { name="remote-monitor-focus", match={ title=".*Remote Monitor.*" }, stay_focused=true },
    -- Resolve closes its dialogs (e.g. Normalize Audio Levels) as soon as they lose focus, and
    -- follow_mouse handed focus back to the main window the moment the cursor moved over it.
    -- no_follow_mouse stops hover from taking focus; clicks still do. (Replaces stay_focused,
    -- which fixed the dialogs but locked focus to Resolve so no other window could be clicked.)
    { name="resolve-no-follow-mouse", match={ class="^resolve$" }, no_follow_mouse=true },
    { name="thunar-progress-center", match={ class="[Tt]hunar", title="File Operation Progress" }, center=true, float=true },
    { name="thunar-confirm-center", match={ class="[Tt]hunar", title="Confirm to replace files" }, center=true, float=true },
    { name="rog-center", match={ title="^(ROG Control)$" }, center=true, float=true, size="60% 70%" },
    { name="keybindings-center", match={ title="^(Keybindings)$" }, center=true },
    { name="pip-position", match={ title="^(Picture-in-Picture)$" }, move="72% 7%", float=true, pin=true, keep_aspect_ratio=true },
    { name="virt-manager-workspace", match={ class="^(virt-manager)$" }, workspace="6" },
    { name="audacious-workspace", match={ class="^([Aa]udacious)$" }, workspace="9" },
    { name="easyeffects-workspace", match={ class="^(com.github.wwmm.easyeffects)$" }, workspace="9" },
    { name="discord-workspace", match={ class="discord" }, workspace="2 silent" },
}
local floatClasses = {"org.kde.polkit-kde-authentication-agent-1", "[Zz]oom|onedriver|onedriver-launcher", "xdg-desktop-portal-gtk", "org.gnome.Calculator", "codium|codium-url-handler|VSCodium|code-oss", "electron", "^[Rr]ofi$", "eog|org.gnome.Loupe", "pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol", "nwg-look|qt5ct|qt6ct", "mpv|com.github.rafostar.Clapper", "nm-applet|nm-connection-editor|blueman-manager", "gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter", "[Yy]ad", "wihotspot(-gui)?", "evince", "file-roller|org.gnome.FileRoller", "[Bb]aobab|org.gnome.[Bb]aobab", "[Qq]alculate-gtk", "[Ff]erdium", "hyprgui"}
for index, className in ipairs(floatClasses) do table.insert(rules, { name="float-" .. index, match={ class="^(" .. className .. ")$" }, float=true }) end
for _, size in ipairs({
    {"gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter", "70% 70%"}, {"xdg-desktop-portal-gtk", "70% 70%"}, {"qt6ct", "60% 70%"}, {"evince|wihotspot(-gui)?", "70% 70%"}, {"file-roller|org.gnome.FileRoller", "60% 70%"}, {"[Ww]hatsapp-for-linux", "60% 70%"}, {"[Ff]erdium", "60% 70%"}, {"hyprgui", "60% 70%"}
}) do table.insert(rules, { name="size-" .. size[1], match={ class="^(" .. size[1] .. ")$" }, size=size[2] }) end
for _, rule in ipairs(rules) do hl.window_rule(rule) end
