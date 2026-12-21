#!/usr/bin/env bash
# Runs a menu command, closed when the workspace changes: as a layer surface
# it would otherwise stay open on top of the new workspace

swaymsg -t subscribe '["workspace"]' >/dev/null &
watcher=$!

"$@" <&0 &
menu=$!

wait -n "$menu" "$watcher"
status=$?
kill "$menu" "$watcher" 2>/dev/null
exit "$status"
