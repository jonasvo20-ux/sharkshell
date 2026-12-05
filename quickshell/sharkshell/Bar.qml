import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Io

// GNOME-style top bar: workspaces left, clock center, status menu right.
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.bar
    WlrLayershell.namespace: "quickshell-bar"

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [bar.sink] }

    // ── left: workspaces (click = app menu, like Activities) ─
    Pill {
        anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
        padding: 12
        onClicked: Quickshell.execDetached(["sh", "-c", "pkill -x rofi || rofi -show drun"])
        Workspaces {}
    }

    // ── center: clock (click = notifications) ────────────────
    Pill {
        anchors.centerIn: parent
        onClicked: Quickshell.execDetached(["swaync-client", "-t", "-sw"])
        Clock {}
    }

    // ── right: tray + status menu ────────────────────────────
    RowLayout {
        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
        spacing: 4

        Tray { bar: bar; Layout.rightMargin: 8 }

        Pill {
            id: status
            checked: menu.visible
            onClicked: menu.visible = !menu.visible
            Row {
                spacing: 12
                QsIcon { name: Net.icon }
                QsIcon {
                    readonly property real v: bar.sink?.audio?.volume ?? 0
                    name: (bar.sink?.audio?.muted ?? false) || v === 0 ? "audio-volume-muted" : v < 0.34 ? "audio-volume-low" : v < 0.67 ? "audio-volume-medium" : "audio-volume-high"
                }
                QsIcon { name: "system-shutdown" }
            }
        }
    }

    // `qs -c sharkshell ipc call menu toggle` opens/closes the status menu (also handy for keybinds)
    IpcHandler {
        target: "menu"
        function toggle(): void { menu.visible = !menu.visible }
        // open with a section expanded: "out", "in" or "power"
        function expand(section: string): void { menu.visible = true; menu.expanded = section }
    }

    QuickSettings {
        id: menu
        screen: bar.screen
        sink: bar.sink
    }
}
