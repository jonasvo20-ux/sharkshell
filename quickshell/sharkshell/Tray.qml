import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: root
    required property var bar
    spacing: 10

    Repeater {
        model: SystemTray.items

        IconImage {
            id: item
            required property SystemTrayItem modelData
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 16
            source: modelData.icon
            opacity: mouse.containsMouse ? 1 : 0.75

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (e) => {
                    if (e.button === Qt.RightButton || item.modelData.onlyMenu) {
                        const p = item.mapToItem(null, 0, item.height + 6)
                        item.modelData.display(root.bar, p.x, p.y)
                    } else {
                        item.modelData.activate()
                    }
                }
            }
        }
    }
}
