#!/usr/bin/env bash

INTERVAL=60
DIRS=(
    "$HOME/.local/share/backgrounds/enabled"
    "$HOME/.local/share/backgrounds"
    "/etc/backgrounds"
    "/etc/backgrounds/enabled"
)

# Runs as a systemd user service (see modules/public/system/desktop/sway.nix),
# which keeps one copy per user and stops it when sway exits.

IMAGE_DIR=""
for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
        IMAGE_DIR="$dir"
        break
    fi
done

if [ -z "$IMAGE_DIR" ]; then
    echo "Error: no valid background directory found" >&2
    exit 1
fi

BG_PID=""

rotate() {
    img=$(find -L "$IMAGE_DIR" -type f | shuf | head -n1)
    [ -z "$img" ] && return
    old="$BG_PID"
    swaybg -i "$img" -m fill &
    BG_PID=$!
    # Stop the previous wallpaper only after the new one is up.
    if [ -n "$old" ]; then
        sleep 1
        kill "$old" 2>/dev/null
    fi
}

while true; do
    rotate
    sleep "${INTERVAL}m"
done
