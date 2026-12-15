import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    required property var lockScreen
    property int timeout: 1200
    property bool autoLockEnabled: true
    property bool autoSleepEnabled: false
    property int sleepTimeout: 600
    property string sleepAction: "suspend"
    property bool hypridleStarted: false
    property bool hypridleRestartPending: false

    function configContents() {
        let listener = ""
        if (root.autoLockEnabled) {
            listener = `

listener {
    timeout = ${root.timeout}
    on-timeout = qs ipc call lockscreen lock
}`
        }

        let sleepListener = ""
        if (root.autoSleepEnabled) {
            const timeout = root.sleepTimeout
                + (root.autoLockEnabled ? root.timeout : 0)
            const action = root.sleepAction === "hibernate" ? "hibernate" : "suspend"
            sleepListener = `

listener {
    timeout = ${timeout}
    on-timeout = systemctl ${action}
}`
        }

        return `general {
    lock_cmd = qs ipc call lockscreen lock
    before_sleep_cmd = qs ipc call lockscreen lock
    after_sleep_cmd = hyprctl dispatch dpms on
    ignore_dbus_inhibit = false
    ignore_systemd_inhibit = false
}${listener}${sleepListener}
`
    }

    function scheduleConfigUpdate() {
        configUpdateTimer.restart()
    }

    function writeHypridleConfig() {
        const content = configContents()
        if (hypridleConfig.loaded && hypridleConfig.text() === content) {
            if (!hypridleStarted) {
                hypridleStarted = true
                runHypridle()
            }
            return
        }
        hypridleConfig.setText(content)
    }

    function runHypridle() {
        if (hypridleProcess.running) {
            hypridleRestartPending = true
            return
        }
        hypridleProcess.running = true
    }

    onTimeoutChanged: scheduleConfigUpdate()
    onAutoLockEnabledChanged: scheduleConfigUpdate()
    onAutoSleepEnabledChanged: scheduleConfigUpdate()
    onSleepTimeoutChanged: scheduleConfigUpdate()
    onSleepActionChanged: scheduleConfigUpdate()

    Timer {
        id: configUpdateTimer
        interval: 150
        onTriggered: root.writeHypridleConfig()
    }

    FileView {
        id: hypridleConfig
        path: Quickshell.env("HOME") + "/.config/hypr/hypridle.conf"
        watchChanges: false

        onLoaded: root.scheduleConfigUpdate()
        onLoadFailed: error => {
            console.warn("[LockScreenService] Could not load hypridle.conf:", error)
            root.scheduleConfigUpdate()
        }
        onSaved: {
            root.hypridleStarted = true
            root.runHypridle()
        }
        onSaveFailed: error =>
            console.warn("[LockScreenService] Could not save hypridle.conf:", error)
    }

    Process {
        id: hypridleProcess
        command: [
            "systemctl", "--user", "restart", "hypridle.service"
        ]
        stderr: SplitParser {
            onRead: line => console.warn("[LockScreenService] hypridle:", line)
        }
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.hypridleStarted = false
                console.warn("[LockScreenService] Could not manage hypridle:", exitCode)
            } else {
                root.hypridleStarted = true
            }
            if (root.hypridleRestartPending) {
                root.hypridleRestartPending = false
                root.runHypridle()
            }
        }
    }

    IpcHandler {
        target: "lockscreen"
        function lock(): void { root.lockScreen.lock() }
    }
}
