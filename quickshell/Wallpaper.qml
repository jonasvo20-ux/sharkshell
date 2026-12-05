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

    // change this to use another video
    readonly property string video: Quickshell.env("HOME") + "/Videos/Wallpapers/glow-sunset.mp4"
    readonly property string still: Quickshell.env("HOME") + "/Videos/Wallpapers/glow-sunset-still.png"

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "black"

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
