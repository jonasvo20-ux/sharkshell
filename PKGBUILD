# Maintainer: Jonas

pkgname=sharkshell-git
_pkgname=sharkshell
pkgver=r0
pkgrel=1
pkgdesc="GNOME-style Quickshell desktop for Hyprland: bar, dock, quick settings, lock screen and SDDM theme"
arch=('any')
url="https://github.com/jonasvo20-ux/sharkshell"
license=('MIT AND (CC-BY-SA-3.0 OR LGPL-3.0-only)')
depends=(
    # compositor + shell
    'hyprland>=0.57' 'quickshell' 'qt6-multimedia' 'qt6-svg'
    'hypridle' 'hyprlock' 'hyprsunset' 'hyprpicker' 'hyprpolkitagent'
    # apps the config launches
    'kitty' 'nautilus' 'rofi' 'swaync' 'pavucontrol' 'cava' 'btop' 'fastfetch' 'figlet' 'starship'
    # audio, media, network
    'wireplumber' 'playerctl' 'networkmanager' 'network-manager-applet'
    # screenshots + clipboard
    'grim' 'slurp' 'swappy' 'wl-clipboard' 'cliphist' 'libnotify'
    # helpers used by scripts and keybinds
    'jq' 'procps-ng' 'glib2' 'xdg-utils' 'gtk3' 'systemd'
    # fonts + icons
    'adwaita-fonts' 'ttf-jetbrains-mono-nerd' 'papirus-icon-theme'
)
makedepends=('git')
optdepends=(
    'gnome-control-center: Settings button in the quick settings menu'
    'sddm: login screen theme (/usr/share/sddm/themes/sharkshell)'
    'grub: themed dual-boot menu (see /usr/share/doc/sharkshell/examples/grub)'
)
provides=("$_pkgname")
conflicts=("$_pkgname")
source=("$_pkgname::git+$url.git")
sha256sums=('SKIP')

pkgver() {
    cd "$_pkgname"
    printf "r%s.%s" "$(git rev-list --count HEAD)" "$(git rev-parse --short=7 HEAD)"
}

package() {
    cd "$_pkgname"

    # Quickshell configs: `qs -c sharkshell` and `qs -c sharkshell-lock`.
    # A copy in ~/.config/quickshell/<name> overrides these.
    install -d "$pkgdir/etc/xdg/quickshell"
    cp -r --no-preserve=ownership quickshell/sharkshell quickshell/sharkshell-lock "$pkgdir/etc/xdg/quickshell/"

    # commands
    local f
    for f in bin/*; do
        install -Dm755 "$f" "$pkgdir/usr/bin/${f##*/}"
    done

    # default user configs, copied into ~/.config by `sharkshell-setup`
    install -d "$pkgdir/usr/share/$_pkgname"
    cp -r --no-preserve=ownership hypr kitty rofi swaync btop starship shell "$pkgdir/usr/share/$_pkgname/"

    # SDDM theme (installed, not activated; see the README)
    install -d "$pkgdir/usr/share/sddm/themes"
    cp -r --no-preserve=ownership sddm/sharkshell "$pkgdir/usr/share/sddm/themes/"

    # docs + examples
    install -Dm644 README.md THIRD-PARTY.md -t "$pkgdir/usr/share/doc/$_pkgname/"
    install -Dm644 sddm/10-sharkshell.conf -t "$pkgdir/usr/share/doc/$_pkgname/examples/sddm/"
    install -Dm644 examples/grub/grub.cfg -t "$pkgdir/usr/share/doc/$_pkgname/examples/grub/"
    install -Dm644 examples/grub/wintux/{theme.txt,LICENSE} -t "$pkgdir/usr/share/doc/$_pkgname/examples/grub/wintux/"

    # licences
    install -Dm644 LICENSE THIRD-PARTY.md -t "$pkgdir/usr/share/licenses/$pkgname/"
}
