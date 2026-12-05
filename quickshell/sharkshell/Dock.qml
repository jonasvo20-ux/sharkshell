import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import Quickshell.Io

// Always-visible dock (windows tile above it). Pinned apps + running ones.
PanelWindow {
    id: root
    required property var modelData
    screen: modelData

    // Pinned apps (desktop file ids). Right-click an app to pin/unpin it; the list is saved in
    // ~/.local/share/sharkshell/pinned.json. Until that file exists, these defaults are used.
    readonly property var defaultPinned: ["zen-browser", "org.gnome.Nautilus", "kitty", "com.microsoft.VSCode", "code", "discord", "libreoffice-startcenter"]
    property var pinned: defaultPinned
    readonly property string pinFile: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/sharkshell/pinned.json"

    FileView {
        id: pinStore
        path: root.pinFile
        printErrors: false                       // a missing file just means "use the defaults"
        watchChanges: true                       // other screens' docks pick up changes too
        onFileChanged: reload()
        onLoaded: {
            try {
                const list = JSON.parse(text())
                if (Array.isArray(list)) root.pinned = list
            } catch (e) { console.warn("dock: ignoring broken", root.pinFile) }
        }
        onLoadFailed: root.pinned = root.defaultPinned
    }
    function isPinned(entry) { return pinned.some(id => DesktopEntries.byId(id)?.id === entry.id) }
    function setPinned(entry, on) {
        const list = pinned.filter(id => DesktopEntries.byId(id)?.id !== entry.id)
        if (on) list.push(entry.id)
        pinned = list
        pinStore.setText(JSON.stringify(list, null, 2) + "\n")
    }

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
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onClicked: (e) => {
                            if (e.button === Qt.RightButton) {
                                root.openMenu(app.modelData, app.wins, bg.x + row.x + app.x + app.width / 2)
                                return
                            }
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
                        visible: m.containsMouse && !menu.visible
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

    // ── right-click menu ─────────────────────────────────
    property var menuApp: null
    property var menuWins: []
    property real menuX: 0
    function openMenu(entry, wins, x) { menuWins = wins; menuX = x; menuApp = entry }
    function closeMenu() { menuApp = null }
    readonly property var menuItems: {
        const e = menuApp
        if (!e) return []
        const items = [{ label: menuWins.length ? "New window" : "Open", act: "open" }]
        items.push(isPinned(e) ? { label: "Unpin from dock", act: "unpin" } : { label: "Pin to dock", act: "pin" })
        if (menuWins.length) items.push({ label: menuWins.length > 1 ? `Quit ${menuWins.length} windows` : "Quit", act: "quit" })
        return items
    }
    function menuAction(act) {
        const e = menuApp, wins = menuWins
        closeMenu()
        if (!e) return
        if (act === "open") e.execute()
        else if (act === "pin") setPinned(e, true)
        else if (act === "unpin") setPinned(e, false)
        else if (act === "quit") for (const w of wins) w.close()
    }

    PopupWindow {
        id: menu
        visible: root.menuApp !== null
        anchor.window: root
        anchor.rect.x: root.menuX - implicitWidth / 2
        anchor.rect.y: -implicitHeight - 8
        implicitWidth: 200
        implicitHeight: menuCol.implicitHeight + 12
        color: "transparent"
        Rectangle {
            anchors.fill: parent
            radius: 12
            color: Qt.rgba(0.12, 0.12, 0.12, 0.97)
            border.color: Qt.rgba(1, 1, 1, 0.08)
            Column {
                id: menuCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
                Text {
                    width: parent.width
                    leftPadding: 10; topPadding: 4; bottomPadding: 6
                    text: root.menuApp?.name ?? ""
                    elide: Text.ElideRight
                    color: Qt.rgba(1, 1, 1, 0.55)
                    font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
                }
                Repeater {
                    model: root.menuItems
                    Rectangle {
                        required property var modelData
                        width: menuCol.width; height: 34; radius: 8
                        color: im.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                        Text {
                            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                            text: parent.modelData.label
                            color: "white"
                            font.family: Theme.font; font.pixelSize: 14
                        }
                        MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; onClicked: root.menuAction(parent.modelData.act) }
                    }
                }
            }
        }
    }
    // click anywhere else (or Esc) closes the menu
    HyprlandFocusGrab {
        windows: [menu]
        active: menu.visible
        onCleared: root.closeMenu()
    }
}
