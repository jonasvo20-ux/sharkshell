import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

// GNOME quick settings: buttons row, volume + mic with device pickers,
// toggle tiles. Closes on click outside or Escape.
PanelWindow {
    id: root
    property var sink
    visible: false

    anchors { top: true; right: true }
    margins { top: Theme.barHeight + 4; right: 6 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 400
    implicitHeight: card.implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "quickshell-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.visible = false
    }

    // which sub-menu is open: "", "out", "in", "power"
    property string expanded: ""
    onVisibleChanged: {
        expanded = ""
        if (visible) { refresh(); card.opacity = 0; card.y = -8; openAnim.restart() }
    }

    function run(cmd) { root.visible = false; Quickshell.execDetached(cmd) }
    function sh(cmd) { Quickshell.execDetached(["sh", "-c", cmd]); refreshLater.restart() }

    // ── audio ─────────────────────────────────────────────
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.source] }
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream && !n.name.endsWith(".monitor"))
    // short GNOME-like device names
    function nodeName(n) {
        const d = n?.description || n?.nickname || n?.name || "Unknown"
        const mon = d.match(/\[(.+)\]/)
        if (mon) return "HDMI – " + mon[1]
        if (/IEC958|S\/PDIF/i.test(d)) return "Digital Output (S/PDIF)"
        if (/HD Audio Controller|High Definition Audio/i.test(d)) return n.isSink ? "Speakers" : "Line In / Microphone"
        return d.replace(/ (Analog|Digital) (Stereo|Surround.*)$| Mono$| Stereo$/, "")
    }
    function volIcon(v, m) { return m || v === 0 ? "audio-volume-muted" : v < 0.34 ? "audio-volume-low" : v < 0.67 ? "audio-volume-medium" : "audio-volume-high" }

    // ── system state (polled while open) ──────────────────
    property bool nightLight: false
    property bool dnd: false
    property bool dark: true

    function refresh() { Net.refresh(); nlProc.running = true; dndProc.running = true; darkProc.running = true }
    Timer { id: refreshLater; interval: 400; onTriggered: root.refresh() }
    Timer { interval: 3000; repeat: true; running: root.visible; onTriggered: root.refresh() }
    Process {
        id: nlProc
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: (code) => root.nightLight = code === 0
    }
    Process {
        id: dndProc
        command: ["swaync-client", "-D"]
        stdout: StdioCollector { onStreamFinished: root.dnd = text.trim() === "true" }
    }
    Process {
        id: darkProc
        command: ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"]
        stdout: StdioCollector { onStreamFinished: root.dark = text.includes("dark") }
    }

    // ── layout ────────────────────────────────────────────
    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: card; property: "opacity"; to: 1; duration: 140; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "y"; to: 0; duration: 180; easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: card
        width: parent.width
        implicitHeight: col.implicitHeight + 28
        radius: 28
        color: Theme.popup
        border.color: Qt.rgba(1, 1, 1, 0.07)
        focus: true
        Keys.onEscapePressed: root.visible = false

        ColumnLayout {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
            spacing: 12

            // top row: screenshot · settings · lock · power
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Item { Layout.fillWidth: true }
                QsCircleButton { icon: "camera-photo"; onClicked: root.run(["sh", "-c", "sleep 0.3; grim -g \"$(slurp)\" - | swappy -f -"]) }
                QsCircleButton { icon: "emblem-system"; onClicked: root.run(["env", "XDG_CURRENT_DESKTOP=GNOME", "gnome-control-center"]) }
                QsCircleButton { icon: "system-lock-screen"; onClicked: root.run(["loginctl", "lock-session"]) }
                QsCircleButton {
                    icon: "system-shutdown"
                    checked: root.expanded === "power"
                    onClicked: root.expanded = root.expanded === "power" ? "" : "power"
                }
            }

            QsSubMenu {
                shown: root.expanded === "power"
                title: "Power Off"
                titleIcon: "system-shutdown"
                QsMenuItem { text: "Suspend";     onClicked: root.run(["systemctl", "suspend"]) }
                QsMenuItem { text: "Restart…";    onClicked: root.run(["systemctl", "reboot"]) }
                QsMenuItem { text: "Power Off…";  onClicked: root.run(["systemctl", "poweroff"]) }
                Rectangle { Layout.fillWidth: true; Layout.margins: 6; implicitHeight: 1; color: Qt.rgba(1, 1, 1, 0.08) }
                QsMenuItem { text: "Log Out…";    onClicked: root.run(["hyprctl", "dispatch", "hl.dsp.exit()"]) }
            }

            // volume
            QsSliderRow {
                icon: root.volIcon(root.sink?.audio?.volume ?? 0, root.sink?.audio?.muted ?? false)
                value: (root.sink?.audio?.muted ?? false) ? 0 : (root.sink?.audio?.volume ?? 0)
                checked: root.expanded === "out"
                onIconClicked: if (root.sink) root.sink.audio.muted = !root.sink.audio.muted
                onMoved: (v) => { if (root.sink) { root.sink.audio.muted = false; root.sink.audio.volume = v } }
                onArrowClicked: root.expanded = root.expanded === "out" ? "" : "out"
            }
            QsSubMenu {
                shown: root.expanded === "out"
                title: "Sound Output"
                titleIcon: "audio-speakers"
                Repeater {
                    model: root.sinks
                    QsMenuItem {
                        required property var modelData
                        text: root.nodeName(modelData)
                        icon: /headset|headphone|arctis|wireless/i.test(text) ? "audio-headphones" : /hdmi|displayport/i.test(text) ? "video-display" : "audio-speakers"
                        selected: modelData === root.sink
                        onClicked: Pipewire.preferredDefaultAudioSink = modelData
                    }
                }
                QsMenuItem { text: "Sound Settings"; onClicked: root.run(["pavucontrol"]) }
            }

            // microphone
            QsSliderRow {
                visible: root.source !== null
                icon: (root.source?.audio?.muted ?? false) ? "microphone-sensitivity-muted" : "audio-input-microphone"
                value: (root.source?.audio?.muted ?? false) ? 0 : (root.source?.audio?.volume ?? 0)
                checked: root.expanded === "in"
                onIconClicked: if (root.source) root.source.audio.muted = !root.source.audio.muted
                onMoved: (v) => { if (root.source) { root.source.audio.muted = false; root.source.audio.volume = v } }
                onArrowClicked: root.expanded = root.expanded === "in" ? "" : "in"
            }
            QsSubMenu {
                shown: root.expanded === "in"
                title: "Sound Input"
                titleIcon: "audio-input-microphone"
                Repeater {
                    model: root.sources
                    QsMenuItem {
                        required property var modelData
                        text: root.nodeName(modelData)
                        icon: "audio-input-microphone"
                        selected: modelData === root.source
                        onClicked: Pipewire.preferredDefaultAudioSource = modelData
                    }
                }
            }

            // toggle tiles
            GridLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                columns: 2
                rowSpacing: 10
                columnSpacing: 10
                QsTile {
                    icon: Net.icon; title: "Wired"; subtitle: Net.label; checked: Net.up
                    onClicked: { Net.toggle(); refreshLater.restart() }
                }
                QsTile {
                    icon: "night-light"; title: "Night Light"; subtitle: root.nightLight ? "On" : ""; checked: root.nightLight
                    onClicked: root.sh("pkill -x hyprsunset || hyprsunset -t 4000 >/dev/null 2>&1 &")
                }
                QsTile {
                    icon: "weather-clear-night"; title: "Dark Style"; checked: root.dark
                    onClicked: root.sh(`gsettings set org.gnome.desktop.interface color-scheme ${root.dark ? "default" : "prefer-dark"}`)
                }
                QsTile {
                    icon: "notifications-disabled"; title: "Do Not Disturb"; checked: root.dnd
                    onClicked: root.sh("swaync-client -d -sw")
                }
            }
        }
    }
}
