# sharkshell

A GNOME-style desktop for **Hyprland** (0.57+, Lua config), built with **Quickshell**:

- **Top bar**: workspace dots, clock, tray, and a quick settings menu with
  volume and mic sliders and output/input pickers, Wired / Night Light / Dark Style /
  Do Not Disturb toggles, and screenshot, settings, lock and power (Suspend, Restart,
  Power Off, Log Out) buttons
- **Dock** that is always visible, with pinned and running apps. Clicking the focused app
  minimizes it. Right-click an app to pin/unpin it, open a new window or quit it
  (pins are saved in `~/.local/share/sharkshell/pinned.json`).
- **Live video wallpaper** that pauses when a fullscreen app covers it
- **Lock screen** with clock, password, weather and a music player (cover, play/pause, skip)
- **SDDM login theme** in the same style
- Startup layout of three tiled terminals: shell, fastfetch and btop
- Optional: themed **GRUB** dual-boot menu (WinTux) as an example config

## Install (Arch)

```sh
git clone https://github.com/jonasvo20-ux/sharkshell.git
cd sharkshell
makepkg -si
sharkshell-setup        # copies the default configs into ~/.config (backs up what's there)
```

Then log in to Hyprland. All dependencies are in the official repositories.

### What goes where

| Installed to | What |
|---|---|
| `/etc/xdg/quickshell/sharkshell/` | bar, dock, quick settings, wallpaper (`qs -c sharkshell`) |
| `/etc/xdg/quickshell/sharkshell-lock/` | lock screen (`qs -c sharkshell-lock`) |
| `/usr/bin/sharkshell-*` | `setup`, `lock`, `startup` (terminal layout), `keybinds` (cheat sheet) |
| `/usr/share/sharkshell/` | default configs for hypr, kitty, rofi, swaync, btop, starship, bash |
| `/usr/share/sddm/themes/sharkshell/` | login theme |
| `/usr/share/doc/sharkshell/examples/` | SDDM activation snippet, GRUB dual-boot example |

To change the shell itself, copy `/etc/xdg/quickshell/sharkshell` to
`~/.config/quickshell/sharkshell` and edit it there. Your copy takes priority.

## Configuration

Set these at the top of `~/.config/hypr/hyprland.lua` (examples are in the file):

| Setting | What it does |
|---|---|
| `SHARKSHELL_WEATHER="lat,lon,Place"` | Weather card on the lock screen (Duffel by default). Remove the line to hide the card. |
| `~/.local/share/sharkshell/wallpaper.mp4` | Live wallpaper |
| `~/.local/share/sharkshell/wallpaper.png` | Still frame shown while the video loads, also used by the lock screen |
| `SHARKSHELL_WALLPAPER` / `SHARKSHELL_WALLPAPER_STILL` | Use files somewhere else instead |

Other notes:
- **NVIDIA:** the NVIDIA settings switch on by themselves when the NVIDIA driver is loaded.
- **Monitors:** every screen runs at its highest refresh rate, scale 1. Pin one with `hl.monitor` (example in the file).

**Login screen (SDDM):** copy `/usr/share/doc/sharkshell/examples/sddm/10-sharkshell.conf` to `/etc/sddm.conf.d/`.
Optionally put a `background.png` there and change the `weather=` line (Duffel by default) in
`/usr/share/sddm/themes/sharkshell/theme.conf`.

**GRUB dual boot:** see `examples/grub/grub.cfg`. Replace the two UUID placeholders, build
the WinTux theme from [its repo](https://github.com/Harshil-Anuwadia/wintux-dualboot-grub-theme-updated)
and use the `theme.txt` here. The config is hand-written because Arch boots from a UKI, so don't
run `grub-mkconfig` on it. Keys: **Up/Down + Enter**, **W** Windows, **L** Linux, **T** Linux LTS (backup kernel, needs `linux-lts`), **F** firmware. keep in mind that this is made for dualboots where you have to storage devices in your pc if you dont have these you will have to make changes i am working on releasing a version that works when you just have one ssd and dualboot.

## Keys

**Super + /** shows the full cheat sheet. The basics:

| Key | What it does |
|---|---|
| tap **Super** | App launcher |
| **Super + Enter** | Terminal |
| **Super + Q** | Close window |
| **Super + H** | Minimize. Click the app in the dock to bring it back. |
| **Super + L** | Lock |
| **Super + Esc** | Power menu |

Hyprland ignores the "–" minimize button in title bars, so use **Super + H** instead.

## Licence

MIT. See `LICENSE`. The bundled Adwaita icons (CC-BY-SA-3.0 or LGPL-3.0) and the WinTux
`theme.txt` (MIT, Harshil Anuwadia) keep their own licences. See `THIRD-PARTY.md`.
