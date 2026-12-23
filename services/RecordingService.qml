import Quickshell
import Quickshell.Io
import QtQuick
import "../theme"

Scope {
    id: root

    property bool recording: false
    property bool starting: false
    property bool stopping: false
    property double startedAt: 0
    property int elapsed: 0
    property string outputFile: ""
    readonly property string duration: {
        const hours = Math.floor(elapsed / 3600)
        const minutes = Math.floor(elapsed / 60) % 60
        const seconds = elapsed % 60
        return (hours > 0 ? String(hours).padStart(2, "0") + ":" : "")
            + String(minutes).padStart(2, "0") + ":" + String(seconds).padStart(2, "0")
    }

    ScreenService { id: screenService }

    function toggle() {
        if (stopping)
            return
        if (recording || starting) {
            stopping = true
            if (recording && !startupGrace.running)
                recorder.signal(2)
            return
        }
        const screen = screenService.pickScreen()
        if (!screen) {
            NotificationService.notify("recordingFailed")
            console.warn("Recording: no screen available")
            return
        }
        starting = true
        outputFile = ""
        elapsed = 0
        recorder.command = ["sh", Theme.scriptsDir + "/record-screen.sh",
                            Theme.recordingDirectory, screen.name,
                            String(Theme.recordingSystemAudio), String(Theme.recordingMicrophone),
                            Theme.recordingFormat]
        recorder.running = true
    }

    IpcHandler {
        target: "recording"
        function toggle(): void { root.toggle() }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.recording && !root.stopping
        onTriggered: root.elapsed = Math.floor((Date.now() - root.startedAt) / 1000)
    }

    Timer {
        id: startupGrace
        interval: 1000
        onTriggered: if (root.stopping && recorder.running) recorder.signal(2)
    }

    Process {
        id: recorder
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("READY ")) {
                    root.outputFile = line.slice(6)
                    root.starting = false
                    root.recording = true
                    root.startedAt = Date.now()
                    startupGrace.start()
                }
            }
        }
        stderr: SplitParser {
            onRead: line => console.warn("Recording:", line)
        }
        onExited: (exitCode, exitStatus) => {
            const success = root.stopping && root.recording && exitCode === 0 && exitStatus === 0
            startupGrace.stop()
            root.starting = false
            root.recording = false
            root.stopping = false
            if (success)
                NotificationService.notify("recordingSaved", { path: root.outputFile })
            else
                NotificationService.notify("recordingFailed")
        }
    }
}
