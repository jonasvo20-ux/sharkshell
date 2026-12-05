# sharkshell
the complete build of my pc

A GNOME-looking desktop on **Hyprland** (0.57, Lua config) with a **Quickshell** bar,
dock, quick settings and lock screen, an **SDDM** login and a **GRUB** dual-boot menu
(WinTux theme). Arch Linux, NVIDIA (RTX 4060), 2560×1440 @ 165 Hz.

## What's in here

| Folder | Goes to | What it is |
|---|---|---|
| `hypr/` | `~/.config/hypr/` | Hyprland config, keybinds, idle/lock, startup terminals |
| `quickshell/` | `~/.config/quickshell/` | Top bar, dock, quick settings menu, video wallpaper |
| `quickshell/lock/` | `~/.config/quickshell/lock/` | Lock screen (clock, weather, music player) |
| `kitty/` | `~/.config/kitty/` | Terminal |
| `rofi/` | `~/.config/rofi/` | App launcher (tap Super) |
| `swaync/` | `~/.config/swaync/` | Notifications |
| `btop/` | `~/.config/btop/` | System monitor |
| `starship/starship.toml` | `~/.config/starship.toml` | Shell prompt |
| `shell/bashrc.sh` | append to `~/.bashrc` | Starship, fastfetch, "welcome sir" banner |
| `sddm/welcome-sir/` | `/usr/share/sddm/themes/welcome-sir/` | Login screen theme |
| `sddm/10-welcome-sir.conf` | `/etc/sddm.conf.d/` | Selects the login theme |
| `grub/grub.cfg` | `/boot/grub/grub.cfg` | Boot menu: Arch, Windows, firmware, shut down |
| `grub/wintux/theme.txt` | `/boot/grub/themes/wintux/` | WinTux theme config (with the key hint) |

## Packages

```
hyprland quickshell kitty rofi swaync hypridle hyprlock hyprpolkitagent hyprsunset
starship fastfetch figlet btop cava playerctl grim slurp swappy cliphist wl-clipboard
pavucontrol network-manager-applet nautilus sddm grub
ttf-jetbrains-mono-nerd adwaita-fonts papirus-icon-theme
```

## Things to know

- **Wallpaper is not in the repo.** The bar, lock screen and login expect
  `~/Videos/Wallpapers/glow-sunset.mp4` (live wallpaper) and
  `~/Videos/Wallpapers/glow-sunset-still.png` (still frame). The SDDM theme also needs
  that still copied to `sddm/welcome-sir/background.png`.
- **Weather** (lock screen and login) is for Duffel, via Open-Meteo (free, no key).
  Change `lat`/`lon` in `quickshell/lock/Weather.qml` and the URL in `sddm/welcome-sir/Main.qml`.
- **GRUB:** `grub.cfg` is hand-written. Don't run `grub-mkconfig`: it would add a
  broken Arch entry, because Arch boots from a UKI (`/EFI/Linux/arch-linux.efi`).
  The filesystem UUIDs in it (`A517-428E` Arch ESP, `A071-1F8A` Windows ESP) are for this PC.
  Keys: **Up/Down + Enter**, **W** Windows, **L** Linux, **F** firmware. No timeout.
- **WinTux theme** images and fonts come from
  [wintux-dualboot-grub-theme-updated](https://github.com/Harshil-Anuwadia/wintux-dualboot-grub-theme-updated)
  (artwork by ABOhiccups, design by AlexanderKh). Built for 2560×1440 at scale 2 with
  its `build.sh`; only `theme.txt` is kept here.
- **Minimize:** Hyprland ignores the title-bar "–" button. Use **Super + H** or click
  the focused app in the dock; click it again to bring it back.
- **Keybinds:** **Super + /** shows the cheat sheet.
