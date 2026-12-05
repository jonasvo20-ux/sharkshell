import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland

// Always-visible dock (windows tile above it). Pinned apps + running ones.
PanelWindow {
    id: root
    required property var modelData
    screen: modelData

    // edit this list to change pinned apps (desktop file ids)
    readonly property var pinned: ["zen-browser", "org.gnome.Nautilus", "kitty", "com.microsoft.VSCode", "code", "discord", "libreoffice-startcenter"]

    anchors.bottom: true
    margins.bottom: 8
    exclusiveZone: implicitHeight + 6
    implicitWidth: bg.width
    implicitHeight: 72
    color: "transparent"
    WlrLayershell.namespace: "quickshell-dock"

    readonly property var toplevels: ToplevelManager.toplevels.values

    // windows hidden with the "–" button live on special:minimized; bring them back
    function hyprOf(t) { return Hyprland.toplevels.values.find(h => h.wayland === t) }
    function isMinimized(t) { return (hyprOf(t)?.workspace?.name ?? "") === "special:minimized" }
    function raise(t) {
        const h = hyprOf(t)
        if (h && isMinimized(t)) {
            const ws = Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${ws}, window = "address:0x${h.address}" })`)
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${h.address}" })`)
            t.minimized = false
        } else {
            t.activate()
        }
    }

    function entryFor(appId) { return DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId) }
    function windowsOf(entry) {
        return toplevels.filter(t => {
            const e = entryFor(t.appId)
            return e !== null && e !== undefined && e.id === entry.id
        })
    }

    // pinned entries that exist, then running apps that aren't pinned
    readonly property var apps: {
        const list = []
        for (const id of pinned) {
            const e = DesktopEntries.byId(id)
            if (e && !list.some(x => x.id === e.id)) list.push(e)
        }
        for (const t of toplevels) {
            const e = entryFor(t.appId)
            if (e && !list.some(x => x.id === e.id)) list.push(e)
        }
        return list
    }

    Rectangle {
        id: bg
        anchors.horizontalCenter: parent.horizontalCenter
        width: row.width + 16
        height: parent.height
        radius: 22
        color: Qt.rgba(0.12, 0.12, 0.12, 0.85)
        border.color: Qt.rgba(1, 1, 1, 0.08)

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: root.apps

                Item {
                    id: app
                    required property var modelData
                    readonly property var wins: root.windowsOf(modelData)
                    width: 56; height: 56

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: m.pressed ? Qt.rgba(1, 1, 1, 0.18) : m.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 42
                        source: Quickshell.iconPath(app.modelData.icon, "application-x-executable")
                        scale: m.pressed ? 0.92 : 1
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                    // running indicator
                    Rectangle {
                        visible: app.wins.length > 0
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -5 }
                        width: app.wins.some(w => w.activated) ? 14 : 5
                        height: 4; radius: 2
                        color: "white"
                        Behavior on width { NumberAnimation { duration: 150 } }
                    }

                    MouseArea {
                        id: m
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: (e) => {
                            if (e.button === Qt.MiddleButton || app.wins.length === 0) {
                                app.modelData.execute()
                                return
                            }
                            const shown = app.wins.filter(w => !root.isMinimized(w))
                            const active = shown.find(w => w.activated)
                            // focused app with one window: click hides it (minimize)
                            if (active && shown.length === 1) { active.minimized = true; return }
                            // otherwise bring back a minimized window, or cycle through open ones
                            const mini = app.wins.find(w => root.isMinimized(w))
                            if (!active && mini) { root.raise(mini); return }
                            const i = shown.indexOf(active)
                            root.raise(shown.length ? shown[(i + 1) % shown.length] : mini)
                        }
                    }

                    // name tooltip
                    PopupWindow {
                        visible: m.containsMouse
                        anchor.window: root
                        anchor.rect.x: bg.x + row.x + app.x + app.width / 2 - implicitWidth / 2
                        anchor.rect.y: -implicitHeight - 6
                        implicitWidth: tip.implicitWidth + 20
                        implicitHeight: tip.implicitHeight + 10
                        color: "transparent"
                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: Qt.rgba(0.12, 0.12, 0.12, 0.95)
                            Text {
                                id: tip
                                anchors.centerIn: parent
                                text: app.modelData.name
                                color: "white"
                                font.family: Theme.font
                                font.pixelSize: 13
                            }
                        }
                    }
                }
            }
        }
    }
}
