#!/usr/bin/env bash
# Keybind cheat sheet (SUPER + /)
pkill -x rofi && exit 0
cat <<'EOF' | rofi -dmenu -i -p "keybinds" -theme-str 'window {width: 620px;} listview {lines: 16;}' >/dev/null
Super + Enter          terminal (kitty)
Super + Space          app launcher
Super + B              Zen browser
Super + E              files
Super + Q              close window
Super + F              fullscreen
Super + T              float / tile window
Super + J              switch split direction
Super + ←↑↓→           move focus
Super + H              minimize window (dock icon brings it back)
Super + Shift + ←↑↓→   move window
Super + 1…0            go to workspace
Super + Shift + 1…0    send window to workspace
Super + Tab            next workspace
Super + S              scratchpad (Ctrl+Super+S to send)
Super + drag L / R     move / resize window
Super + M              music visualizer
Super + Shift + P      play / pause
Super + , / .          previous / next track
Super + N              notification center
Super + V              clipboard history
Super + Shift + S      screenshot region (edit)
Print                  screenshot to clipboard
Super + Shift + C      color picker
Super + L              lock
Super + Esc            power menu
Super + Shift + R      reload config
Super + Shift + Esc    quit Hyprland
EOF
