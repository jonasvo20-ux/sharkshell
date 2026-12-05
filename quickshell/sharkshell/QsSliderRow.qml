import QtQuick
import QtQuick.Layouts

RowLayout {
    id: sr
    property string icon
    property real value
    property bool checked: false
    signal iconClicked()
    signal arrowClicked()
    signal moved(real v)
    Layout.fillWidth: true
    spacing: 6

    Rectangle {
        implicitWidth: 36; implicitHeight: 36; radius: 18
        color: im.pressed ? Theme.pressed : im.containsMouse ? Theme.hover : "transparent"
        QsIcon { anchors.centerIn: parent; name: sr.icon }
        MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; onClicked: sr.iconClicked() }
    }
    Item {
        id: track
        Layout.fillWidth: true
        implicitHeight: 28
        readonly property real v: Math.max(0, Math.min(1, sr.value))
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width; height: 6; radius: 3
            color: Qt.rgba(1, 1, 1, 0.15)
            Rectangle { width: Math.max(height, parent.width * track.v); height: parent.height; radius: 3; color: Theme.accent }
        }
        Rectangle {
            x: (track.width - width) * track.v
            anchors.verticalCenter: parent.verticalCenter
            width: 20; height: 20; radius: 10
            color: "white"
        }
        MouseArea {
            anchors.fill: parent
            function set(mx) { sr.moved(Math.max(0, Math.min(1, mx / track.width))) }
            onPressed: (e) => set(e.x)
            onPositionChanged: (e) => { if (pressed) set(e.x) }
            onWheel: (e) => sr.moved(Math.max(0, Math.min(1, sr.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }
    Rectangle {
        implicitWidth: 36; implicitHeight: 36; radius: 18
        color: am.pressed ? Theme.pressed : sr.checked || am.containsMouse ? Theme.hover : "transparent"
        QsIcon {
                anchors.centerIn: parent; name: "go-next"
            rotation: sr.checked ? 90 : 0
            Behavior on rotation { NumberAnimation { duration: 150 } }
        }
        MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; onClicked: sr.arrowClicked() }
    }
}
