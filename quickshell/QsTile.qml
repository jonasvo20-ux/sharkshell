import QtQuick
import QtQuick.Layouts

Rectangle {
    id: t
    property string icon
    property string title
    property string subtitle: ""
    property bool checked: false
    signal clicked()
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 56
    radius: 28
    color: checked ? (tm.pressed ? Qt.darker(Theme.accent, 1.2) : tm.containsMouse ? Qt.lighter(Theme.accent, 1.1) : Theme.accent)
                   : (tm.pressed ? Qt.lighter(Theme.card, 1.5) : tm.containsMouse ? Qt.lighter(Theme.card, 1.25) : Theme.card)
    Behavior on color { ColorAnimation { duration: 120 } }
    RowLayout {
        anchors { fill: parent; leftMargin: 20; rightMargin: 14 }
        spacing: 12
        QsIcon { name: t.icon }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: t.title; elide: Text.ElideRight
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.Bold
            }
            Text {
                visible: t.subtitle !== ""
                Layout.fillWidth: true
                text: t.subtitle; elide: Text.ElideRight
                color: Qt.rgba(1, 1, 1, 0.75); font.family: Theme.font; font.pixelSize: 12
            }
        }
    }
    MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; onClicked: t.clicked() }
}
