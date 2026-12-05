import QtQuick
import QtQuick.Layouts

// Boot login (SDDM). Same look as the sharkshell lock screen: wallpaper, clock,
// greeting + password, weather (optional); session + power bottom right.
// Installed to /usr/share/sddm/themes/sharkshell. Settings live in theme.conf.
Rectangle {
    id: root
    width: 2560
    height: 1440
    color: "#16161e"

    readonly property string font: "Adwaita Sans"
    // last user, or the first user on the system
    Repeater { id: users; model: userModel; Item { property string userName: model.name } }
    readonly property string user: userModel.lastUser || (users.count > 0 ? users.itemAt(0).userName : "")
    property int sessionIndex: sessionModel.lastIndex
    property bool failed: false
    property bool busy: false

    Connections {
        target: sddm
        function onLoginFailed() { root.busy = false; root.failed = true; input.text = ""; shake.restart(); input.forceActiveFocus() }
    }

    function login() {
        if (busy || input.text.length === 0) return
        busy = true; failed = false
        sddm.login(root.user, input.text, root.sessionIndex)
    }

    // ── background ───────────────────────────────────────
    Image {
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
    }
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
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.10 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, "HH:mm")
            color: "white"; font.family: root.font; font.pixelSize: 132; font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, "dddd d MMMM")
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
            border.color: root.failed ? "#e01b24" : Qt.rgba(1, 1, 1, 0.22)

            TextInput {
                id: input
                anchors { left: parent.left; right: go.left; leftMargin: 22; rightMargin: 8; verticalCenter: parent.verticalCenter }
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: "white"; font.family: root.font; font.pixelSize: 17
                selectionColor: "#3584e4"
                clip: true
                onTextChanged: root.failed = false
                onAccepted: root.login()
                Component.onCompleted: forceActiveFocus()
                Text {
                    visible: !input.text
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.busy ? "Signing in…" : "Password"
                    color: Qt.rgba(1, 1, 1, 0.5); font: input.font
                }
            }
            Rectangle {
                id: go
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 38; height: 38; radius: 19
                color: gm.containsMouse ? Qt.rgba(1, 1, 1, 0.25) : Qt.rgba(1, 1, 1, 0.12)
                Icon { anchors.centerIn: parent; name: "go-next" }
                MouseArea { id: gm; anchors.fill: parent; hoverEnabled: true; onClicked: root.login() }
            }

            SequentialAnimation {
                id: shake
                loops: 2
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -10; duration: 45 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 10; duration: 90 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 45 }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.failed ? "Wrong password" : " "
            color: "#ff7b7b"; font.family: root.font; font.pixelSize: 15
        }
    }

    // ── weather (bottom left) ────────────────────────────
    QtObject {
        id: weather
        // theme.conf: weather=latitude,longitude,Place  (empty = no weather card)
        readonly property var parts: String(config.weather || "").split(",")
        readonly property bool enabled: parts.length >= 2 && !isNaN(parseFloat(parts[0])) && !isNaN(parseFloat(parts[1]))
        readonly property real lat: enabled ? parseFloat(parts[0]) : 0
        readonly property real lon: enabled ? parseFloat(parts[1]) : 0
        readonly property string place: parts.length >= 3 ? parts.slice(2).join(",").trim() : ""
        property bool ready: false
        property int temp: 0
        property int high: 0
        property int low: 0
        property int code: 0
        property bool day: true
        readonly property string text: ({
            0: "Clear", 1: "Mainly clear", 2: "Partly cloudy", 3: "Overcast", 45: "Fog", 48: "Fog",
            51: "Light drizzle", 53: "Drizzle", 55: "Heavy drizzle", 56: "Freezing drizzle", 57: "Freezing drizzle",
            61: "Light rain", 63: "Rain", 65: "Heavy rain", 66: "Freezing rain", 67: "Freezing rain",
            71: "Light snow", 73: "Snow", 75: "Heavy snow", 77: "Snow grains", 80: "Rain showers", 81: "Rain showers",
            82: "Heavy showers", 85: "Snow showers", 86: "Snow showers", 95: "Thunderstorm", 96: "Thunderstorm, hail", 99: "Thunderstorm, hail"
        })[code] ?? "—"
        readonly property string icon: {
            const c = code, n = !day
            if (c === 0) return n ? "weather-clear-night" : "weather-clear"
            if (c <= 2) return n ? "weather-few-clouds-night" : "weather-few-clouds"
            if (c === 3) return "weather-overcast"
            if (c === 45 || c === 48) return "weather-fog"
            if (c >= 51 && c <= 57) return "weather-showers-scattered"
            if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82)) return "weather-showers"
            if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "weather-snow"
            if (c >= 95) return "weather-storm"
            return "weather-overcast"
        }
        function fetch() {
            if (!enabled) return
            const x = new XMLHttpRequest()
            x.onreadystatechange = function() {
                if (x.readyState !== XMLHttpRequest.DONE || x.status !== 200) return
                const d = JSON.parse(x.responseText)
                weather.temp = Math.round(d.current.temperature_2m)
                weather.code = d.current.weather_code
                weather.day = d.current.is_day === 1
                weather.high = Math.round(d.daily.temperature_2m_max[0])
                weather.low = Math.round(d.daily.temperature_2m_min[0])
                weather.ready = true
            }
            x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + weather.lat + "&longitude=" + weather.lon
                   + "&current=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min"
                   + "&timezone=auto&forecast_days=1")
            x.send()
        }
    }
    // the network may come up a few seconds after the login screen: retry until it works
    Timer {
        interval: weather.ready ? 15 * 60 * 1000 : 5000
        running: weather.enabled; repeat: true; triggeredOnStart: true
        onTriggered: weather.fetch()
    }

    Card {
        anchors { left: parent.left; bottom: parent.bottom; margins: 40 }
        width: 330; height: 132
        visible: weather.ready
        RowLayout {
            anchors { fill: parent; margins: 22 }
            spacing: 18
            Icon { name: weather.icon; size: 64 }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                RowLayout {
                    spacing: 10
                    Text { text: weather.temp + "°"; color: "white"; font.family: root.font; font.pixelSize: 40; font.weight: Font.Bold }
                    Text {
                        Layout.alignment: Qt.AlignBottom; Layout.bottomMargin: 8
                        text: "H " + weather.high + "°  L " + weather.low + "°"
                        color: Qt.rgba(1, 1, 1, 0.7); font.family: root.font; font.pixelSize: 14
                    }
                }
                Text { text: weather.place ? weather.text + " · " + weather.place : weather.text; color: Qt.rgba(1, 1, 1, 0.85); font.family: root.font; font.pixelSize: 15; font.weight: Font.Medium }
            }
        }
    }

    // ── session + power (bottom right) ───────────────────
    Repeater { id: sessions; model: sessionModel; Item { property string sessionName: model.name } }

    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 40 }
        spacing: 12

        // click to cycle through sessions (Hyprland, GNOME, …)
        Rectangle {
            height: 52; radius: 26
            width: sessionLabel.implicitWidth + 64
            color: sm.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0.08, 0.08, 0.10, 0.55)
            border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.10)
            Text {
                id: sessionLabel
                anchors { left: parent.left; leftMargin: 22; verticalCenter: parent.verticalCenter }
                text: sessions.count > root.sessionIndex ? (sessions.itemAt(root.sessionIndex)?.sessionName ?? "") : ""
                color: "white"; font.family: root.font; font.pixelSize: 15; font.weight: Font.Medium
            }
            Icon {
                anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                name: "go-down"
            }
            MouseArea {
                id: sm; anchors.fill: parent; hoverEnabled: true
                onClicked: { root.sessionIndex = (root.sessionIndex + 1) % Math.max(1, sessions.count); input.forceActiveFocus() }
            }
        }
        PowerButton { icon: "suspend"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        PowerButton { icon: "system-reboot"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        PowerButton { icon: "system-shutdown"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    // ── pieces ───────────────────────────────────────────
    component Icon: Image {
        property string name
        property int size: 18
        source: name ? "icons/" + name + ".svg" : ""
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

    component PowerButton: Rectangle {
        id: pb
        property string icon
        signal clicked()
        width: 52; height: 52; radius: 26
        color: pbm.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0.08, 0.08, 0.10, 0.55)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.10)
        Image { anchors.centerIn: parent; source: "icons/" + pb.icon + ".svg"; sourceSize: Qt.size(40, 40); width: 20; height: 20 }
        MouseArea { id: pbm; anchors.fill: parent; hoverEnabled: true; onClicked: pb.clicked() }
    }
}
