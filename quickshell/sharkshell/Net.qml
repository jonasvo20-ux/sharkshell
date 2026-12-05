pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wired network state, shared by the bar and the menu.
Singleton {
    id: net
    property string device: ""
    property string state: ""          // connected / disconnected / connecting / unavailable
    readonly property bool up: state === "connected"
    readonly property string icon: up ? "network-wired" : state.startsWith("connecting") ? "network-wired-acquiring" : "network-wired-disconnected"
    readonly property string label: device === "" ? "Unavailable" : up ? "Connected" : state.startsWith("connecting") ? "Connecting…" : "Disconnected"

    function refresh() { proc.running = true }
    function toggle() {
        if (!device) return
        Quickshell.execDetached(["nmcli", "device", up ? "disconnect" : "connect", device])
        state = up ? "disconnected" : "connecting"
    }

    Timer { interval: 3000; running: true; repeat: true; triggeredOnStart: true; onTriggered: net.refresh() }
    Process {
        id: proc
        command: ["nmcli", "-t", "-f", "TYPE,STATE,DEVICE", "device"]
        stdout: StdioCollector {
            onStreamFinished: {
                const eth = text.trim().split("\n").map(l => l.split(":")).find(f => f[0] === "ethernet")
                net.device = eth ? eth[2] : ""
                net.state = eth ? eth[1].split(" ")[0] : "unavailable"
            }
        }
    }
}
