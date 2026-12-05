#!/usr/bin/env bash
# Login layout on workspace 1:
#   ┌──────────────┬─────────────┐
#   │              │  fastfetch  │
#   │    shell     ├─────────────┤
#   │              │    btop     │
#   └──────────────┴─────────────┘
# Dwindle splits the *focused* window, so before opening each terminal we
# focus the exact window it should split. Windows are tracked by the PID of
# the kitty we started (never by class), so existing terminals are ignored.
# Usage: startup-terms.sh [workspace]   (default 1)

WS=${1:-1}

addr_of_pid() {  # wait for the window of this PID, print its address
  for _ in $(seq 80); do
    a=$(hyprctl clients -j | jq -r --argjson p "$1" '.[] | select(.pid == $p) | .address' | head -1)
    [[ -n $a ]] && { echo "$a"; return 0; }
    sleep 0.1
  done
  return 1
}
focus() { hyprctl dispatch "hl.dsp.focus({ window = \"address:$1\" })" >/dev/null; sleep 0.15; }
# apps open maximized by a window rule; that rule can misfire on these terminals
# (kitty sometimes maps before its class is set), so force them back to tiled.
unmax() { hyprctl dispatch "hl.dsp.window.fullscreen_state({ internal = 0, client = 0, window = \"address:$1\" })" >/dev/null; }

# wait until the bar/dock are up so the work area is final
for _ in $(seq 50); do hyprctl layers -j 2>/dev/null | grep -q quickshell-dock && break; sleep 0.1; done

hyprctl dispatch "hl.dsp.focus({ workspace = $WS })" >/dev/null

# 1. main shell (fastfetch gets its own window)
FASTFETCH_SHOWN=1 WELCOME_BANNER=1 kitty --class term-main >/dev/null 2>&1 &
MAIN=$(addr_of_pid $!) || exit 1
unmax "$MAIN"

# 2. fastfetch: splits the shell -> right half
focus "$MAIN"
env -u FASTFETCH_SHOWN -u WELCOME_BANNER kitty --class term-fetch >/dev/null 2>&1 &
FETCH=$(addr_of_pid $!) || exit 1
unmax "$FETCH"

# 3. btop system monitor: splits fastfetch -> bottom right
focus "$FETCH"
env -u WELCOME_BANNER kitty --class term-btop -o font_size=9 -o window_padding_width=6 btop >/dev/null 2>&1 &
BTOP=$(addr_of_pid $!) || exit 1
unmax "$BTOP"

# final pass in case a rule applied late
sleep 0.5
for a in "$MAIN" "$FETCH" "$BTOP"; do unmax "$a"; done
focus "$MAIN"
