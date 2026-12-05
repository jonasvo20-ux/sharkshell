import QtQuick
import QtQuick.Layouts

Rectangle {
    id: mi
    property string icon: ""
    property string text
    property bool selected: false
    signal clicked()
    Layout.fillWidth: true
    implicitHeight: 38
    radius: 10
    color: mim.pressed ? Theme.pressed : mim.containsMouse ? Theme.hover : "transparent"
    RowLayout {
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        spacing: 12
        QsIcon { visible: mi.icon !== ""; name: mi.icon }
        Text {
            Layout.fillWidth: true
            text: mi.text; elide: Text.ElideRight
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 14
        }
        QsIcon { visible: mi.selected; name: "object-select" }
    }
    MouseArea { id: mim; anchors.fill: parent; hoverEnabled: true; onClicked: mi.clicked() }
}
