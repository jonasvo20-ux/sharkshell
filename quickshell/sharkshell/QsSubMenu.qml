import QtQuick
import QtQuick.Layouts

Rectangle {
    id: sm
    default property alias items: list.data
    property bool shown: false
    property string title
    property string titleIcon
    Layout.fillWidth: true
    visible: shown
    implicitHeight: list.implicitHeight + 16
    radius: 20
    color: Qt.rgba(1, 1, 1, 0.05)
    ColumnLayout {
        id: list
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
        spacing: 2
        RowLayout {
            Layout.margins: 6
            spacing: 12
            Rectangle {
                implicitWidth: 32; implicitHeight: 32; radius: 16; color: Theme.accent
                QsIcon { anchors.centerIn: parent; name: sm.titleIcon }
            }
            Text { text: sm.title; color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
        }
    }
}
