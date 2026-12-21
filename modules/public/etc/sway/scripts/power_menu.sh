#!/usr/bin/env bash

menu() {
    /etc/sway/scripts/menu.sh rofi -dmenu -no-custom -i -p ">" \
        -theme /etc/xdg/rofi/lstr.rasi \
        -theme-str "window { location: northeast; anchor: northeast; width: 320px; }
                    listview { lines: $1; }
                    textbox-title { content: \"◆ $2\"; }
                    textbox-hint { content: \"⏎ SELECT   ESC CLOSE\"; }"
}

SELECTION="$(printf "󰌾 Lock\n󰤄 Suspend\n󰍃 Log out\n󰜉 Reboot\n󰐥 Shutdown" | menu 5 "SYSTEM")"

confirm_action() {
    local action="$1"
    CONFIRMATION="$(printf "No\nYes" | menu 2 "${action^^}?")"
    [[ "$CONFIRMATION" == *"Yes"* ]]
}

case $SELECTION in
    *"󰌾 Lock"*)
        gtklock;;
    *"󰤄 Suspend"*)
        if confirm_action "Suspend"; then
            systemctl suspend
        fi;;
    *"󰍃 Log out"*)
        if confirm_action "Log out"; then
            systemctl --user stop sway-session.target; swaymsg exit
        fi;;
    *"󰜉 Reboot"*)
        if confirm_action "Reboot"; then
            systemctl reboot
        fi;;
    *"󰐥 Shutdown"*)
        if confirm_action "Shutdown"; then
            systemctl poweroff
        fi;;
esac
