import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    required property var lockScreen
    property int timeout: 600
    property bool autoLockEnabled: true
    property bool caffeineEnabled: false
    property bool systemIdleInhibited: true

    function updateSystemIdleInhibitors(output) {
        try {
            const inhibitors = JSON.parse(output)
            if (!Array.isArray(inhibitors))
                throw new Error("Expected an inhibitor list")
            systemIdleInhibited = inhibitors.some(inhibitor =>
                typeof inhibitor.what === "string"
                && inhibitor.what.split(":").includes("idle"))
        } catch (error) {
            console.warn("[LockScreenService] Could not parse systemd inhibitors:", error)
        }
    }

    Process {
        id: idleInhibitorCheck
        command: ["systemd-inhibit", "--list", "--no-pager", "--json=short"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.updateSystemIdleInhibitors(text)
        }
        stderr: SplitParser {
            onRead: line => console.warn("[LockScreenService] systemd-inhibit:", line)
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            if (!idleInhibitorCheck.running)
                idleInhibitorCheck.running = true
        }
    }

    IdleMonitor {
        timeout: root.timeout
        enabled: root.autoLockEnabled
            && !root.caffeineEnabled
            && !root.systemIdleInhibited
        onIsIdleChanged: {
            if (isIdle && !root.lockScreen.locked)
                root.lockScreen.lock()
        }
    }

    IpcHandler {
        target: "lockscreen"
        function lock(): void { root.lockScreen.lock() }
    }
}
