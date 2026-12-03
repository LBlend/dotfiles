local env = {
    EDITOR = "nvim", GTK_IM_MODULE = "fcitx", QT_IM_MODULE = "fcitx", XMODIFIERS = "fcitx",
    CLUTTER_BACKEND = "wayland", GDK_BACKEND = "wayland,x11", QT_AUTO_SCREEN_SCALE_FACTOR = "1",
    QT_QPA_PLATFORM = "wayland;xcb", QT_QPA_PLATFORMTHEME = "qt6ct", QT_SCALE_FACTOR = "1",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1", XDG_CURRENT_DESKTOP = "Hyprland",
    XDG_SESSION_DESKTOP = "Hyprland", XDG_SESSION_TYPE = "wayland", GDK_SCALE = "1",
    MOZ_ENABLE_WAYLAND = "1", ELECTRON_OZONE_PLATFORM_HINT = "auto",
    LIBVA_DRIVER_NAME = "nvidia", __GLX_VENDOR_LIBRARY_NAME = "nvidia", NVD_BACKEND = "direct",
}
for name, value in pairs(env) do hl.env(name, value) end
