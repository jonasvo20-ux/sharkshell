import QtQuick

Rectangle {
    id: cb
    property string icon
    property bool checked: false
    signal clicked()
    implicitWidth: 44; implicitHeight: 44
    radius: 22
    color: cbm.pressed ? Qt.lighter(Theme.card, 1.5) : checked || cbm.containsMouse ? Qt.lighter(Theme.card, 1.25) : Theme.card
    Behavior on color { ColorAnimation { duration: 100 } }
    QsIcon { anchors.centerIn: parent; name: cb.icon }
    MouseArea { id: cbm; anchors.fill: parent; hoverEnabled: true; onClicked: cb.clicked() }
}
