import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Lock screen. Runs as its own process (`qs -c sharkshell-lock`) so reloading or
// crashing the bar never touches it; the process exits after unlocking.
// LOCK_PREVIEW=1 shows it as a normal overlay instead of locking (for testing).
ShellRoot {
    id: shell
    readonly property bool preview: Quickshell.env("LOCK_PREVIEW") === "1"

    // Never hot-reload a lock screen: editing this file while locked would destroy the lock
    // and create a new one (locking the screen again, or leaving a dead lock behind).
    Component.onCompleted: Quickshell.watchFiles = false

    QtObject {
        id: authState
        property bool busy: false
        property bool failed: false
        property string pending: ""
        function submit(pw) {
            if (busy) return
            pending = pw; failed = false; busy = true
            pam.start()
        }
    }

    PamContext {
        id: pam
        config: "hyprlock"     // /etc/pam.d/hyprlock -> same rules as the login password
        onResponseRequiredChanged: if (responseRequired) { respond(authState.pending); authState.pending = "" }
        onCompleted: (result) => {
            authState.busy = false
            if (result === PamResult.Success) shell.unlock()
            else authState.failed = true
        }
        onError: { authState.busy = false; authState.failed = true }
    }

    function unlock() {
        if (preview) { console.log("LOCK unlocked (preview)"); Qt.quit(); return }
        console.log("LOCK unlocked")
        lock.locked = false
        quitTimer.start()   // exit after unlocking (onLockedChanged doesn't fire here)
    }

    WlSessionLock {
        id: lock
        locked: !shell.preview
        onLockedChanged: if (!locked) quitTimer.start()
        WlSessionLockSurface {
            color: "black"
            LockScreen { auth: authState }
        }
    }
    Timer { id: quitTimer; interval: 200; onTriggered: Qt.quit() }

    // preview window (never used for real locking)
    Variants {
        model: shell.preview ? Quickshell.screens : []
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "lock-preview"
            // never take the keyboard in preview: it is for looking only (test unlocks via IPC)
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            LockScreen { auth: authState }
        }
    }

    IpcHandler {
        target: "lockpreview"
        function submit(pw: string): void { if (shell.preview) authState.submit(pw) }
        function quit(): void { if (shell.preview) Qt.quit() }
    }
}
