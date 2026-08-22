#!/bin/bash
# Find the active Hyprland instance signature if missing
if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    export HYPRLAND_INSTANCE_SIGNATURE=$(ls -1t /run/user/$(id -u)/hypr/ 2>/dev/null | grep -v "\.sock" | head -n 1)
fi

# Ensure runtime directory is explicitly defined
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

# Cycle displays and force a refresh
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    hyprctl dispatch dpms off
    sleep 0.5
    hyprctl dispatch dpms on
    hyprctl reload
else
    exit 1
fi
