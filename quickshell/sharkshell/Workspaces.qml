import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

// GNOME-style workspace dots: active one is a wide white pill.
RowLayout {
    id: root
    spacing: 5
    readonly property int count: Math.max(4, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))

    Repeater {
        model: root.count

        Rectangle {
            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: Hyprland.focusedWorkspace?.id === wsId
            readonly property var ws: Hyprland.workspaces.values.find(w => w.id === wsId)
            readonly property bool occupied: ws !== undefined && ws.toplevels.values.length > 0

            Layout.alignment: Qt.AlignVCenter
            implicitWidth: active ? 30 : 7
            implicitHeight: 7
            radius: 3.5
            color: active ? Theme.fg : occupied ? Theme.dim : Theme.faint
            Behavior on implicitWidth { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    WheelHandler {
        onWheel: (e) => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${e.angleDelta.y < 0 ? "e+1" : "e-1"}" })`)
    }
}
