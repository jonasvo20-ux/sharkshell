import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris

// What every locked monitor shows: mountain, clock, greeting + password,
// weather (bottom left) and the music player (bottom right).
Item {
    id: root
    required property var auth          // the Auth object from shell.qml
    anchors.fill: parent

    readonly property string font: "Adwaita Sans"
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.includes("playerctld"))
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players[0] ?? null

    // ── background ───────────────────────────────────────
    Rectangle { anchors.fill: parent; color: "#16161e" }   // shown when there is no wallpaper.png
    Image {
        id: bg
        anchors.fill: parent
        // same still as the desktop wallpaper (see Wallpaper.qml in the sharkshell config)
        source: "file://" + (Quickshell.env("SHARKSHELL_WALLPAPER_STILL")
                || (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/sharkshell/wallpaper.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    // soft shade so text stays readable without hiding the mountain
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.45) }
            GradientStop { position: 0.35; color: Qt.rgba(0, 0, 0, 0.10) }
            GradientStop { position: 0.65; color: Qt.rgba(0, 0, 0, 0.15) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.60) }
        }
    }

    // ── clock ────────────────────────────────────────────
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.10 }
        spacing: 0
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: "white"; font.family: root.font; font.pixelSize: 132; font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "dddd d MMMM")
            color: Qt.rgba(1, 1, 1, 0.85); font.family: root.font; font.pixelSize: 26; font.weight: Font.Medium
        }
    }

    // ── greeting + password ──────────────────────────────
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: 60 }
        spacing: 22

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Welcome sir"
            color: "white"; font.family: root.font; font.pixelSize: 38; font.weight: Font.DemiBold
        }

        Rectangle {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340; height: 50; radius: 25
            color: Qt.rgba(1, 1, 1, input.activeFocus ? 0.18 : 0.12)
            border.width: 1
            border.color: root.auth.failed ? "#e01b24" : Qt.rgba(1, 1, 1, 0.22)

            TextInput {
                id: input
                anchors { left: parent.left; right: go.left; leftMargin: 22; rightMargin: 8; verticalCenter: parent.verticalCenter }
                focus: true
                enabled: !root.auth.busy
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: "white"; font.family: root.font; font.pixelSize: 17
                selectionColor: "#3584e4"
                clip: true
                onTextChanged: root.auth.failed = false
                onAccepted: if (text.length) { root.auth.submit(text); text = "" }
                Text {
                    visible: !input.text
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.auth.busy ? "Checking…" : "Password"
                    color: Qt.rgba(1, 1, 1, 0.5); font: input.font
                }
            }
            Rectangle {
                id: go
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 38; height: 38; radius: 19
                color: gm.containsMouse ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(1, 1, 1, 0.12)
                Icon { anchors.centerIn: parent; name: "go-next" }
                MouseArea { id: gm; anchors.fill: parent; hoverEnabled: true; onClicked: input.accepted() }
            }

            // shake on wrong password
            SequentialAnimation {
                id: shake
                loops: 2
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -10; duration: 45 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 10; duration: 90 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 45 }
            }
            Connections { target: root.auth; function onFailedChanged() { if (root.auth.failed) shake.restart() } }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.auth.failed ? "Wrong password" : " "
            color: "#ff7b7b"; font.family: root.font; font.pixelSize: 15
        }
    }

    // typing anywhere goes to the password field
    MouseArea { anchors.fill: parent; z: -1; onClicked: input.forceActiveFocus() }

    // ── weather (bottom left) ────────────────────────────
    Card {
        anchors { left: parent.left; bottom: parent.bottom; margins: 40 }
        width: 330; height: 132
        visible: Weather.ready
        RowLayout {
            anchors { fill: parent; margins: 22 }
            spacing: 18
            Icon { name: Weather.icon; size: 64 }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                RowLayout {
                    spacing: 10
                    Text { text: Weather.temp + "°"; color: "white"; font.family: root.font; font.pixelSize: 40; font.weight: Font.Bold }
                    Text {
                        Layout.alignment: Qt.AlignBottom; Layout.bottomMargin: 8
                        text: "H " + Weather.high + "°  L " + Weather.low + "°"
                        color: Qt.rgba(1, 1, 1, 0.7); font.family: root.font; font.pixelSize: 14
                    }
                }
                Text { text: Weather.place ? Weather.text + " · " + Weather.place : Weather.text; color: Qt.rgba(1, 1, 1, 0.85); font.family: root.font; font.pixelSize: 15; font.weight: Font.Medium }
            }
        }
    }

    // ── music (bottom right) ─────────────────────────────
    Card {
        id: music
        anchors { right: parent.right; bottom: parent.bottom; margins: 40 }
        width: 440; height: 132
        visible: root.player !== null && (root.player.trackTitle ?? "") !== ""

        RowLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 16

            ClippingRectangle {
                Layout.preferredWidth: 100; Layout.preferredHeight: 100
                radius: 14
                color: Qt.rgba(1, 1, 1, 0.08)
                Icon { anchors.centerIn: parent; name: "audio-x-generic"; size: 36; visible: cover.status !== Image.Ready; opacity: 0.6 }
                Image {
                    id: cover
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(200, 200)
                    asynchronous: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle ?? ""
                    color: "white"; elide: Text.ElideRight
                    font.family: root.font; font.pixelSize: 17; font.weight: Font.Bold
                }
                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackArtist || root.player?.identity || ""
                    color: Qt.rgba(1, 1, 1, 0.7); elide: Text.ElideRight
                    font.family: root.font; font.pixelSize: 14
                }
                // progress
                Rectangle {
                    Layout.fillWidth: true; Layout.topMargin: 6
                    visible: (root.player?.length ?? 0) > 0
                    implicitHeight: 4; radius: 2
                    color: Qt.rgba(1, 1, 1, 0.2)
                    Rectangle {
                        height: parent.height; radius: 2; color: "white"
                        width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                    }
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10
                    MediaButton { icon: "media-skip-backward"; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
                    MediaButton { icon: root.player?.isPlaying ? "media-playback-pause" : "media-playback-start"; big: true; onClicked: root.player.togglePlaying() }
                    MediaButton { icon: "media-skip-forward"; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
                }
            }
        }
        // position isn't pushed continuously; poll it while playing
        Timer { running: music.visible && (root.player?.isPlaying ?? false); interval: 1000; repeat: true; onTriggered: root.player.positionChanged() }
    }

    // ── pieces ───────────────────────────────────────────
    component Icon: Image {
        property string name
        property int size: 18
        source: name ? Qt.resolvedUrl("icons/" + name + ".svg") : ""
        sourceSize: Qt.size(size * 2, size * 2)
        width: size; height: size
        Layout.preferredWidth: size; Layout.preferredHeight: size
        smooth: true
    }

    component Card: Rectangle {
        radius: 26
        color: Qt.rgba(0.08, 0.08, 0.10, 0.55)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
    }

    component MediaButton: Rectangle {
        id: mb
        property string icon
        property bool big: false
        signal clicked()
        implicitWidth: big ? 40 : 34; implicitHeight: implicitWidth
        radius: width / 2
        opacity: enabled ? 1 : 0.35
        color: big ? (mbm.containsMouse ? Qt.rgba(1, 1, 1, 0.32) : Qt.rgba(1, 1, 1, 0.2)) : (mbm.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent")
        Image {
            anchors.centerIn: parent
            source: Qt.resolvedUrl("icons/" + mb.icon + ".svg")
            sourceSize: Qt.size(32, 32); width: 16; height: 16
        }
        MouseArea { id: mbm; anchors.fill: parent; hoverEnabled: true; enabled: mb.enabled; onClicked: mb.clicked() }
    }
}
