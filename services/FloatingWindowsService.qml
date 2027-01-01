

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../theme"

Singleton {
    id: root

    property bool allFloating: false
    property bool stateKnown: false
    property bool modeEnabled: false

    property bool snapTriggerEnabled: Theme.snapOnDrag

    property bool dragging: false
    property real cursorX: 0
    property real cursorY: 0
    property int dragThreshold: 6

    signal snapRequested()
    signal dragStarted()
    signal dragEnded()

    readonly property bool watchDrags:
        snapTriggerEnabled && allFloating && !dragging && !cooldownTimer.running

    readonly property string floatLuaCmd:
        "function() local pending = {}; for _, w in ipairs(hl.get_windows()) do if not w.floating then " +
        "table.insert(pending, { window = w, x = w.at.x, y = w.at.y, width = w.size.x, height = w.size.y }) " +
        "end end; for _, item in ipairs(pending) do " +
        "hl.dispatch(hl.dsp.window.float({ action = 'set', window = item.window })); " +
        "hl.dispatch(hl.dsp.window.resize({ x = item.width, y = item.height, window = item.window })); " +
        "hl.dispatch(hl.dsp.window.move({ x = item.x, y = item.y, window = item.window })) end end"

    readonly property string tileLuaCmd:
        "function() for _, w in ipairs(hl.get_windows()) do if w.floating then hl.dispatch(hl.dsp.window.float({ action = 'unset', window = w })) end end end"

    readonly property var _excludedClasses: ["rofi", "wofi", "quickshell"]

    property string floatNewLuaCmd: ""

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name !== "openwindow" || !root.modeEnabled)
                return
            const parts = (event.data || "").split(",")
            const addr = parts[0] || ""
            const wclass = (parts[2] || "").toLowerCase()
            if (!addr || root._excludedClasses.some(c => wclass.includes(c)))
                return
            const luaAddr = addr.startsWith("0x") ? addr : "0x" + addr
            root.floatNewLuaCmd =
                "function() for _, w in ipairs(hl.get_windows()) do " +
                "if tostring(w.address) == '" + luaAddr + "' and not w.floating then " +
                "hl.dispatch(hl.dsp.window.float({ action = 'set', window = w })) end end end"
            floatDelay.restart()
        }
    }

    Timer {
        id: floatDelay
        interval: 100
        onTriggered: floatNewProc.exec(["hyprctl", "dispatch", root.floatNewLuaCmd])
    }

    Process {
        id: floatNewProc
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Float new window failed:", exitCode, exitStatus)
        }
    }

    function setAllFloating() {
        root.modeEnabled = true
        floatDispatchProc.exec(["hyprctl", "dispatch", root.floatLuaCmd])
    }

    function unsetAllFloating() {
        root.modeEnabled = false
        endDrag()
        floatDispatchProc.exec(["hyprctl", "dispatch", root.tileLuaCmd])
    }

    function toggleAllFloating() {
        if (root.modeEnabled)
            unsetAllFloating()
        else
            setAllFloating()
    }

    function startDrag() {
        if (root.dragging)
            return
        root._prev = null
        root.dragging = true
        root.snapRequested()
        root.dragStarted()
        cursorProc.running = true
    }

    function endDrag() {
        if (!root.dragging)
            return
        root.dragging = false
        root._prev = null
        cooldownTimer.restart()
        root.dragEnded()
    }

    function refresh() {
        if (!clientsStatusProc.running)
            clientsStatusProc.running = true
    }

    Component.onCompleted: refresh()

    property var _prev: null

    function handleActiveWindow(w) {
        if (!w || !w.address || !w.floating || (w.fullscreen || 0) > 0) {
            root._prev = null
            return
        }
        const cur = { addr: w.address, x: w.at[0], y: w.at[1], w: w.size[0], h: w.size[1] }
        const p = root._prev
        if (p && p.addr === cur.addr && p.w === cur.w && p.h === cur.h) {
            const d = Math.abs(cur.x - p.x) + Math.abs(cur.y - p.y)
            if (d >= root.dragThreshold) {
                startDrag()
                return
            }
        }
        root._prev = cur
    }

    Timer {
        interval: 110
        repeat: true
        running: root.watchDrags
        onTriggered: if (!activeWindowProc.running) activeWindowProc.running = true
    }

    Timer {
        interval: 33
        repeat: true
        running: root.dragging
        onTriggered: if (!cursorProc.running) cursorProc.running = true
    }

    IpcHandler {
        target: "floatingDrag"
        function start(): void { root.startDrag() }
        function end(): void { root.endDrag() }
    }

    Timer {
        id: cooldownTimer
        interval: 700
    }

    Process {
        id: activeWindowProc
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.handleActiveWindow(JSON.parse(text))
                } catch (e) {
                    root._prev = null
                }
            }
        }
    }

    Process {
        id: cursorProc
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const c = JSON.parse(text)
                    root.cursorX = c.x
                    root.cursorY = c.y
                } catch (e) {}
            }
        }
    }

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
        stdout: StdioCollector { id: floatDispatchOutput }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("FloatingWindows command failed:", exitCode, exitStatus, floatDispatchOutput.text)
            else if (floatDispatchOutput.text.trim() !== "ok")
                console.warn("FloatingWindows command:", floatDispatchOutput.text.trim())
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