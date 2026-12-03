#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Searchable enabled keybinds using rofi

# Kill yad to not interfere with this binds
pkill yad || true

# Define the config files (Lua config)
KEYBINDS_CONF="$HOME/.config/hypr/configs/Keybinds.lua"
USER_KEYBINDS_CONF="$HOME/.config/hypr/UserConfigs/UserKeybinds.lua"
LAPTOP_CONF="$HOME/.config/hypr/UserConfigs/Laptops.lua"

# Lines that create binds: cmd(...), bind(...), dispatch(...), hl.bind(...) and {"KEY", "script"} table entries
BIND_PATTERN='^\s*(cmd|bind|dispatch|hl\.bind)\(|^\s*\{"|\}, \{"'

# Combine the contents of the keybinds files and filter for keybinds
KEYBINDS=$(cat "$KEYBINDS_CONF" "$USER_KEYBINDS_CONF" | grep -E "$BIND_PATTERN" | grep -vE 'local function|bind\(key,')

# Check if Laptops.lua exists and add its keybinds if present
if [[ -f "$LAPTOP_CONF" ]]; then
    LAPTOP_BINDS=$(grep -E "$BIND_PATTERN" "$LAPTOP_CONF" | grep -vE 'local function|bind\(key,')
    KEYBINDS+=$'\n'"$LAPTOP_BINDS"
fi

# check for any keybinds to display
if [[ -z "$KEYBINDS" ]]; then
    echo "No keybinds found."
    exit 1
fi

# Use rofi to display the keybinds
echo "$KEYBINDS" | rofi -dmenu -i -p "Keybinds" -config ~/.config/rofi/config-keybinds.rasi