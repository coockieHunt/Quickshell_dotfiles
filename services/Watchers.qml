import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import "../theme"


Scope {
    id: root
    property bool ready: false
    property bool lowWarned: false

    readonly property string fallbackPath: Quickshell.shellPath("src/sond/fallback.wav")

    Timer {
        interval: 2000
        running: true
        onTriggered: root.ready = true
    }

    Component {
        id: playerComponent

        Process {
            id: player

            property string event: ""
            property string path: ""
            property bool isFallback: false

            running: true
            command: ["pw-play", player.path]

            onExited: (exitCode) => {
                if (exitCode !== 0) {
                    if (player.isFallback) {
                        console.warn("[Watchers] fallback sound failed for '" + player.event + "':", player.path)
                    } else {
                        console.warn("[Watchers] sound failed for '" + player.event + "':", player.path, "-> using fallback")
                        root.playFallback(player.event)
                    }
                }
                player.destroy()
            }
        }
    }

    function playFallback(event) {
        playerComponent.createObject(root, {
            event: event,
            path: root.fallbackPath,
            isFallback: true
        })
    }

    function playSound(event) {
        const path = Theme.soundPath(event)
        if (path === "") {
            console.warn("[Watchers] no sound configured for '" + event + "' -> using fallback")
            root.playFallback(event)
            return
        }
        playerComponent.createObject(root, { event: event, path: path, isFallback: false })
    }

    function notify(title, body, urgency) {
        Quickshell.execDetached(["notify-send", "-a", I18n.t("Système"), "-u", urgency || "normal", title, body || ""])
    }

    Connections {
        target: UPower
        function onOnBatteryChanged() {
            if (!root.ready) return
            if (UPower.onBattery) {
                root.playSound("unplug")
                root.notify(I18n.t("Chargeur débranché"), I18n.t("Sur batterie"))
            } else {
                root.playSound("plug")
                root.notify(I18n.t("Chargeur branché"), I18n.t("Système d'alimentation"))
            }
        }
    }

    Connections {
        target: UPower.displayDevice
        function onPercentageChanged() {
            const pct = Math.round(UPower.displayDevice.percentage * 100)
            if (pct <= 15 && UPower.onBattery && !root.lowWarned) {
                root.lowWarned = true
                root.playSound("batteryLow")
                root.notify(
                    I18n.t("Batterie faible"),
                    I18n.t("{pct} % restant", { pct: pct }),
                    "critical"
                )
            } else if (pct > 20) {
                root.lowWarned = false
            }
        }
    }

    Process {
        id: usbMonitor
        running: true
        command: ["udevadm", "monitor", "--udev", "--property",
                  "--subsystem-match=usb/usb_device"]

        property string action: ""
        property string devpath: ""
        property string model: ""
        property string dbModel: ""
        property string vendor: ""
        property bool external: false
        property var known: ({})

        function flush() {
            if (devpath === "") return
            if ((action === "add" || action === "bind") && external && known[devpath] === undefined) {
                const m = dbModel !== "" ? dbModel : model
                const n = ((vendor !== "" ? vendor + " " : "") + m).trim()
                    || I18n.t("Périphérique USB")
                known[devpath] = n
                if (root.ready) {
                    root.playSound("usbAdd")
                    root.notify(I18n.t("USB branché"), n)
                }
            } else if (action === "remove" && known[devpath] !== undefined) {
                if (root.ready) {
                    root.playSound("usbRemove")
                    root.notify(I18n.t("USB débranché"), known[devpath])
                }
                delete known[devpath]
            }
            action = ""; devpath = ""; model = ""; dbModel = ""
            vendor = ""; external = false
        }

        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("UDEV")) usbMonitor.flush()
                else if (line.startsWith("ACTION=")) usbMonitor.action = line.substring(7)
                else if (line.startsWith("DEVPATH=")) usbMonitor.devpath = line.substring(8)
                else if (line.startsWith("ID_MODEL=")) usbMonitor.model = line.substring(9).replace(/_/g, " ")
                else if (line.startsWith("ID_MODEL_FROM_DATABASE=")) usbMonitor.dbModel = line.substring(23)
                else if (line.startsWith("ID_VENDOR_FROM_DATABASE=")) usbMonitor.vendor = line.substring(24)
                else if (line === "ID_INTEGRATION=external") usbMonitor.external = true
                flushTimer.restart()
            }
        }
    }

    Timer {
        id: flushTimer
        interval: 300
        onTriggered: usbMonitor.flush()
    }
}