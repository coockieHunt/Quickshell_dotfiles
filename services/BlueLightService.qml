import QtQuick
import Quickshell.Io
import "../theme"
import "."

Item {
    id: root

    property bool filterEnabled: false
    property bool known: false
    property bool pending: false
    property bool ready: false
    property string pendingOperation: ""
    property var lastScheduledState: null

    function runOperation(operation) {
        if (command.running) {
            console.warn("Blue-light filter command is already running")
            return
        }

        pendingOperation = operation
        pending = operation !== "status"
        command.exec(["python3", Theme.scriptsDir + "/hyprsunset-ctl.py", operation])
    }

    function setEnabled(value) {
        if (!root.ready || root.pending || root.filterEnabled === value)
            return
        root.runOperation(value ? "on" : "off")
    }

    function toggle() {
        if (root.known && !root.pending)
            root.setEnabled(!root.filterEnabled)
    }

    function checkSchedule() {
        if (!root.ready)
            return

        if (!ConfigStore.val("controlPanel.blueLightScheduleEnabled", false)) {
            root.lastScheduledState = null
            return
        }

        const activationTime = ConfigStore.val("controlPanel.blueLightActivationTime", "20:00")
        const deactivationTime = ConfigStore.val("controlPanel.blueLightDeactivationTime", "08:00")
        const activation = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(activationTime)
        const deactivation = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(deactivationTime)
        if (!activation || !deactivation)
            return

        const now = new Date()
        const currentMinutes = now.getHours() * 60 + now.getMinutes()
        const activationMinutes = Number(activation[1]) * 60 + Number(activation[2])
        const deactivationMinutes = Number(deactivation[1]) * 60 + Number(deactivation[2])
        const shouldBeEnabled = activationMinutes < deactivationMinutes
            ? currentMinutes >= activationMinutes && currentMinutes < deactivationMinutes
            : activationMinutes > deactivationMinutes
                && (currentMinutes >= activationMinutes || currentMinutes < deactivationMinutes)

        if (root.pending || shouldBeEnabled === root.lastScheduledState)
            return

        root.lastScheduledState = shouldBeEnabled
        root.setEnabled(shouldBeEnabled)
    }

    function handleCommandFinished(exitCode) {
        const operation = root.pendingOperation
        root.pendingOperation = ""

        if (exitCode !== 0) {
            console.warn("Blue-light filter command failed:", operation, exitCode)
            root.pending = false
            if (operation !== "status")
                root.lastScheduledState = null
            if (operation === "status") {
                root.ready = true
                root.known = true
                root.filterEnabled = false
                root.checkSchedule()
            }
            return
        }

        if (operation === "status") {
            const state = commandOutput.text.trim()
            if (state !== "on" && state !== "off") {
                console.warn("Blue-light filter returned an unexpected status:", state)
                root.filterEnabled = false
            } else {
                root.filterEnabled = state === "on"
            }
            root.known = true
            root.ready = true
            root.checkSchedule()
            return
        }

        root.filterEnabled = operation === "on"
        root.known = true
        root.pending = false
    }

    Process {
        id: command
        stdout: StdioCollector { id: commandOutput }
        stderr: SplitParser {
            onRead: line => console.warn("Blue-light filter:", line)
        }
        onExited: (exitCode, exitStatus) => root.handleCommandFinished(exitCode)
    }

    Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: root.checkSchedule()
    }

    Connections {
        target: ConfigStore
        function onRevChanged() {
            root.checkSchedule()
        }
    }

    Component.onCompleted: root.runOperation("status")
}
