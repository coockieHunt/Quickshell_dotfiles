import QtQuick
import Quickshell.Io

Item {
    id: root

    property bool allFloating: false
    property bool stateKnown: false

    readonly property string floatLuaCmd:
        "function() for _, w in ipairs(hl.get_windows()) do if not w.floating then hl.dispatch(hl.dsp.window.float({ action = 'set', window = w })) end end end"

    readonly property string tileLuaCmd:
        "function() for _, w in ipairs(hl.get_windows()) do if w.floating then hl.dispatch(hl.dsp.window.float({ action = 'unset', window = w })) end end end"

    function setAllFloating() {
        root.allFloating = true
        floatDispatchProc.exec(["hyprctl", "dispatch", root.floatLuaCmd])
    }

    function unsetAllFloating() {
        root.allFloating = false
        floatDispatchProc.exec(["hyprctl", "dispatch", root.tileLuaCmd])
    }

    function toggleAllFloating() {
        if (root.allFloating)
            unsetAllFloating()
        else
            setAllFloating()
    }

    function refresh() {
        if (!clientsStatusProc.running)
            clientsStatusProc.running = true
    }

    Component.onCompleted: refresh()

    Process {
        id: clientsStatusProc
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const clients = JSON.parse(text)
                    if (Array.isArray(clients)) {
                        const mapped = clients.filter(w => w && w.mapped !== false)
                        root.allFloating = mapped.length > 0 && mapped.every(w => Boolean(w.floating))
                        root.stateKnown = true
                    }
                } catch (e) {
                    console.warn("FloatingWindowsService parse error:", e)
                }
            }
        }
        stderr: SplitParser { onRead: line => console.warn("FloatingWindows status:", line) }
    }

    Process {
        id: floatDispatchProc
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("FloatingWindows command failed:", exitCode, exitStatus)
            refreshTimer.restart()
        }
        stderr: SplitParser { onRead: line => console.warn("FloatingWindows:", line) }
    }

    Timer {
        id: refreshTimer
        interval: 80
        onTriggered: root.refresh()
    }
}