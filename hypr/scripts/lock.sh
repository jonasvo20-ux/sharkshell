#!/usr/bin/env bash
# Lock the screen with the Quickshell lock screen (~/.config/quickshell/lock).
# -n: never start a second one. If it doesn't come up, fall back to hyprlock.
qs -p "$HOME/.config/quickshell/lock" -n -d
sleep 2
qs list --all 2>/dev/null | grep -q "quickshell/lock/shell.qml" || exec hyprlock
