import QtQuick
import QtQuick.Layouts

// GNOME (Adwaita) symbolic icon, pre-coloured white, from ./icons
Image {
    property string name
    property int size: 16
    source: name ? Qt.resolvedUrl("icons/" + name + ".svg") : ""
    sourceSize: Qt.size(size * 2, size * 2)
    width: size; height: size
    Layout.preferredWidth: size; Layout.preferredHeight: size
    fillMode: Image.PreserveAspectFit
    smooth: true
}
