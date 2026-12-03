require("wallust.wallust-hyprland")
hl.config({
    decoration = {
        rounding = 10, active_opacity = 1.0, inactive_opacity = 0.9, fullscreen_opacity = 1.0,
        dim_inactive = true, dim_strength = 0.1, dim_special = 0.8,
        blur = { enabled = true, size = 6, passes = 2, ignore_opacity = true, new_optimizations = true, special = true },
    },
    animations = { enabled = true },
})
local curves = {
    wind = {0.05, 0.9, 0.1, 1.05}, winIn = {0.1, 1.1, 0.1, 1.1}, winOut = {0.3, -0.3, 0, 1},
    liner = {1, 1, 1, 1}, overshot = {0.05, 0.9, 0.1, 1.05}, smoothOut = {0.5, 0, 0.99, 0.99}, smoothIn = {0.5, -0.5, 0.68, 1.5},
}
for name, points in pairs(curves) do hl.curve(name, { type = "bezier", points = {{points[1], points[2]}, {points[3], points[4]}} }) end
for _, animation in ipairs({
    {leaf="windows",speed=6,bezier="wind",style="slide"}, {leaf="windowsIn",speed=5,bezier="winIn",style="slide"},
    {leaf="windowsOut",speed=3,bezier="smoothOut",style="slide"}, {leaf="windowsMove",speed=5,bezier="wind",style="slide"},
    {leaf="border",speed=1,bezier="liner"}, {leaf="borderangle",speed=100,bezier="liner",style="loop"},
    {leaf="fade",speed=3,bezier="smoothOut"}, {leaf="workspaces",speed=5,bezier="overshot"},
    {leaf="workspacesIn",speed=5,bezier="winIn",style="slide"}, {leaf="workspacesOut",speed=5,bezier="winOut",style="slide"},
}) do animation.enabled = true; hl.animation(animation) end
