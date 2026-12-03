-- See the Hyprland wiki for workspace rule examples.

-- Replaces the deprecated dwindle.special_scale_factor = 0.8: pad special workspaces
-- by ~10% per side (sized for 2560x1440).
hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 72, right = 128, bottom = 72, left = 128 } })
