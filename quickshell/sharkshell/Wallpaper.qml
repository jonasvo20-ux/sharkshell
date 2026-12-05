import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Live video wallpaper. Pauses while a fullscreen window covers it.
PanelWindow {
    id: root
    required property var modelData
    screen: modelData

    // ~/.local/share/sharkshell/wallpaper.mp4 (live) + wallpaper.png (still, shown while
    // the video loads). Override with SHARKSHELL_WALLPAPER / SHARKSHELL_WALLPAPER_STILL.
    // Without either you get a plain dark background.
    readonly property string dataDir: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/sharkshell"
    readonly property string video: Quickshell.env("SHARKSHELL_WALLPAPER") || dataDir + "/wallpaper.mp4"
    readonly property string still: Quickshell.env("SHARKSHELL_WALLPAPER_STILL") || dataDir + "/wallpaper.png"

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#16161e"

    readonly property bool covered: {
        const mon = Hyprland.monitorFor(root.screen)
        return mon?.activeWorkspace?.hasFullscreen ?? false
    }

    // still frame underneath: shown instantly at login and while the video loads
    Image {
        anchors.fill: parent
        source: "file://" + root.still
        fillMode: Image.PreserveAspectCrop
    }

    Video {
        id: player
        anchors.fill: parent
        source: "file://" + root.video
        fillMode: VideoOutput.PreserveAspectCrop
        loops: MediaPlayer.Infinite
        muted: true
        autoPlay: true
    }

    onCoveredChanged: covered ? player.pause() : player.play()
}
