pragma Singleton
import QtQuick
import Quickshell

// GNOME-like: black top bar, white text, Adwaita Sans.
Singleton {
    readonly property color bar:      "#000000"
    readonly property color popup:    "#2a2a2a"
    readonly property color card:     "#383838"
    readonly property color hover:    Qt.rgba(1, 1, 1, 0.12)
    readonly property color pressed:  Qt.rgba(1, 1, 1, 0.20)
    readonly property color fg:       "#ffffff"
    readonly property color dim:      Qt.rgba(1, 1, 1, 0.55)
    readonly property color faint:    Qt.rgba(1, 1, 1, 0.25)
    readonly property color accent:   "#3584e4"   // GNOME blue, only for sliders/toggles
    readonly property color red:      "#e01b24"

    readonly property string font: "Adwaita Sans"
    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 14
    readonly property int barHeight: 32

    function icon(cp) { return String.fromCodePoint(cp) }
    readonly property string iPlay:    icon(0xF040A)
    readonly property string iPause:   icon(0xF03E4)
    readonly property string iNext:    icon(0xF04AD)
    readonly property string iPrev:    icon(0xF04AE)
    readonly property string iVolLow:  icon(0xF057F)
    readonly property string iVolMid:  icon(0xF0580)
    readonly property string iVolHi:   icon(0xF057E)
    readonly property string iMute:    icon(0xF075F)
    readonly property string iNet:     icon(0xF0200)
    readonly property string iPower:   icon(0xF0425)
    readonly property string iLock:    icon(0xF033E)
    readonly property string iShot:    icon(0xF0104)
    readonly property string iMixer:   icon(0xF0493)
    readonly property string iBell:    icon(0xF009A)
}
