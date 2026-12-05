import QtQuick

// GNOME top-bar button: rounded highlight on hover/press.
Rectangle {
    id: root
    default property alias content: inner.data
    signal clicked()
    property bool checked: false
    property int padding: 12

    implicitWidth: inner.childrenRect.width + padding * 2
    implicitHeight: Theme.barHeight - 6
    radius: height / 2
    color: mouse.pressed || checked ? Theme.pressed : mouse.containsMouse ? Theme.hover : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }

    Item {
        id: inner
        anchors.centerIn: parent
        width: childrenRect.width
        height: childrenRect.height
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
