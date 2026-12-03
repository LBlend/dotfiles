require("wallust.wallust-hyprland")
hl.config({
    dwindle = { preserve_split = true },
    master = { new_status = "master", new_on_top = true, mfact = 0.5 },
    general = { border_size = 2, gaps_in = 6, gaps_out = 8, resize_on_border = true, layout = "dwindle" },
    input = {
        kb_layout = "no", kb_variant = "", kb_model = "", kb_options = "", kb_rules = "", repeat_rate = 50, repeat_delay = 300,
        sensitivity = 0, numlock_by_default = true, left_handed = false, follow_mouse = true, float_switch_override_focus = false,
        touchpad = { disable_while_typing = true, natural_scroll = false, clickfinger_behavior = false, middle_button_emulation = false, tap_to_click = true, drag_lock = false },
        touchdevice = { enabled = true }, tablet = { transform = 0, left_handed = false },
    },
    gestures = { workspace_swipe_distance = 500, workspace_swipe_invert = true, workspace_swipe_min_speed_to_force = 30, workspace_swipe_cancel_ratio = 0.5, workspace_swipe_create_new = true, workspace_swipe_forever = true },
    group = { col = { border_active = "rgb(C4C5BA)" }, groupbar = { col = { active = "rgb(323132)" } } },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, mouse_move_enables_dpms = true, enable_swallow = true, swallow_regex = "^(kitty)$", focus_on_activate = false, initial_workspace_tracking = 0, middle_click_paste = false },
    binds = { workspace_back_and_forth = true, allow_workspace_cycles = true, pass_mouse_when_bound = false },
    xwayland = { enabled = true, force_zero_scaling = true }, render = { direct_scanout = false },
    cursor = { no_hardware_cursors = true, enable_hyprcursor = true, warp_on_change_workspace = true, no_warps = true },
})
