import QtQuick
import Quickshell.Io
import "../theme"

Item {
    id: root

    signal operationFinished(string message, bool success)

    property bool wifiEnabled: false
    property bool wiredConnected: false
    property string wiredDevice: ""
    property bool wiredStateKnown: false
    property bool bluetoothEnabled: false
    property string wifiNetworkName: ""
    property string wifiDevice: ""
    property string defaultRouteDevice: ""
    property bool wifiConnected: false
    property string bluetoothConnectedNames: ""
    property var bluetoothDevices: []
    property int wifiSignal: 0
    property int wifiSignalDbm: 0
    property bool wifiStateKnown: false
    property bool bluetoothStateKnown: false
    property bool airplaneModeEnabled: false
    readonly property bool airplaneEnabled: wifiStateKnown && bluetoothStateKnown
        && airplaneModeEnabled
    readonly property string activeConnectionType: {
        if (defaultRouteDevice && defaultRouteDevice === wiredDevice)
            return "ethernet"
        if (defaultRouteDevice && defaultRouteDevice === wifiDevice)
            return "wifi"
        return ""
    }
    readonly property bool networkConnected: wifiConnected || wiredConnected
    readonly property bool networkStateKnown: wiredStateKnown

    function refresh() {
        if (!wifiStatus.running) wifiStatus.running = true
        if (!wifiConnectionStatus.running) wifiConnectionStatus.running = true
        if (!wiredStatus.running) wiredStatus.running = true
        if (!ipv4Route.running) ipv4Route.running = true
        if (!wifiDbmStatus.running) wifiDbmStatus.running = true
        if (!bluetoothStatus.running) bluetoothStatus.running = true
        if (!bluetoothConnectionStatus.running) bluetoothConnectionStatus.running = true
    }

    function setWifi(enable, operationLabel) {
        wifiEnabled = enable
        wifiOperationLabel = operationLabel || I18n.t(enable ? "Wi-Fi activé." : "Wi-Fi désactivé.")
        wifiCommand.command = ["nmcli", "radio", "wifi", enable ? "on" : "off"]
        wifiCommand.running = true
    }

    function setEthernet(enable) {
        if (!wiredDevice) {
            console.warn("No wired network device is available")
            return false
        }
        ethernetCommand.command = [
            "nmcli", "device", enable ? "connect" : "disconnect", wiredDevice
        ]
        ethernetCommand.running = true
        return true
    }

    function setBluetooth(enable, operationLabel) {
        bluetoothEnabled = enable
        bluetoothOperationLabel = operationLabel
            || I18n.t(enable ? "Bluetooth activé." : "Bluetooth désactivé.")
        bluetoothCommand.command = ["bluetoothctl", "power", enable ? "on" : "off"]
        bluetoothCommand.running = true
    }

    function toggleWifi() {
        airplaneModeEnabled = false
        setWifi(!wifiEnabled)
    }

    function toggleBluetooth() {
        airplaneModeEnabled = false
        setBluetooth(!bluetoothEnabled)
    }

    function toggleEthernet() {
        return setEthernet(!wiredConnected)
    }

    function toggleAirplane() {
        const enable = !airplaneModeEnabled
        airplaneModeEnabled = enable
        const label = enable ? I18n.t("Mode avion activé.") : I18n.t("Mode avion désactivé.")
        setWifi(!enable, label)
        setBluetooth(!enable, label)
    }

    property string wifiOperationLabel: "Wi-Fi"
    property string bluetoothOperationLabel: "Bluetooth"

    Process {
        id: wifiStatus
        command: ["nmcli", "-t", "-f", "WIFI", "radio"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled = text.trim() === "enabled"
                root.wifiStateKnown = true
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Wi-Fi status:", line) }
    }

    Process {
        id: wifiConnectionStatus
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL", "dev", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const active = text.split("\n").find(line => line.startsWith("*:"))
                if (active) {
                    const parts = active.split(":")
                    root.wifiNetworkName = parts[1].trim()
                    root.wifiSignal = parseInt(parts[parts.length - 1]) || 0
                } else {
                    root.wifiNetworkName = ""
                    root.wifiSignal = 0
                }
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Wi-Fi connection status:", line) }
    }

    Process {
        id: wiredStatus
        command: [
            "nmcli", "-t", "-f",
            "GENERAL.DEVICE,GENERAL.TYPE,GENERAL.STATE", "device", "show"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const wiredDevices = text.split(/\n\s*\n/)
                    .map(block => {
                        const values = {}
                        block.split("\n").forEach(line => {
                            const separator = line.indexOf(":")
                            if (separator > 0)
                                values[line.slice(0, separator)] = line.slice(separator + 1)
                        })
                        return {
                            name: values["GENERAL.DEVICE"] || "",
                            type: values["GENERAL.TYPE"] || "",
                            state: parseInt(values["GENERAL.STATE"]) || 0
                        }
                    })
                    .filter(device => device.name.length > 0)
                const ethernetDevices = wiredDevices.filter(device => device.type === "ethernet")
                const wifiDevices = wiredDevices.filter(device => device.type === "wifi")
                const connectedDevice = ethernetDevices.find(device => device.state === 100)
                const targetDevice = connectedDevice
                    || ethernetDevices.find(device => device.state > 20)
                    || ethernetDevices[0]

                root.wiredConnected = !!connectedDevice
                root.wiredDevice = targetDevice ? targetDevice.name : ""
                const connectedWifi = wifiDevices.find(device => device.state === 100)
                    || wifiDevices.find(device => device.state > 20)
                root.wifiConnected = !!(connectedWifi && connectedWifi.state === 100)
                root.wifiDevice = connectedWifi ? connectedWifi.name : ""
                root.wiredStateKnown = true
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Wired network status:", line) }
    }

    Process {
        id: ipv4Route
        command: ["ip", "route", "get", "1.1.1.1"]
        stdout: StdioCollector { id: ipv4RouteOutput }
        onExited: (exitCode, exitStatus) => {
            const route = ipv4RouteOutput.text.match(/\bdev\s+(\S+)/)
            if (exitCode === 0 && route) {
                root.defaultRouteDevice = route[1]
            } else if (!ipv6Route.running) {
                ipv6Route.running = true
            }
        }
        stderr: SplitParser { onRead: line => console.warn("IPv4 route:", line) }
    }

    Process {
        id: ipv6Route
        command: ["ip", "-6", "route", "get", "2606:4700:4700::1111"]
        stdout: StdioCollector { id: ipv6RouteOutput }
        onExited: (exitCode, exitStatus) => {
            const route = ipv6RouteOutput.text.match(/\bdev\s+(\S+)/)
            root.defaultRouteDevice = exitCode === 0 && route ? route[1] : ""
        }
        stderr: SplitParser { onRead: line => console.warn("IPv6 route:", line) }
    }

    Process {
        id: ethernetCommand
        onExited: (exitCode, exitStatus) => {
            const success = exitCode === 0
            if (!success)
                console.warn("Ethernet toggle failed:", exitCode, exitStatus)
            root.operationFinished(
                I18n.t(success ? "État du réseau filaire mis à jour."
                    : "Impossible de modifier le réseau filaire."),
                success
            )
            root.refresh()
        }
        stderr: SplitParser { onRead: line => console.warn("Ethernet toggle:", line) }
    }

    Process {
        id: wifiDbmStatus
        command: ["cat", "/proc/net/wireless"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.split("\n")[2]
                if (!line) {
                    root.wifiSignalDbm = 0
                    return
                }
                let level = parseFloat(line.trim().split(/\s+/)[3])
                if (isNaN(level) || level === 0) {
                    root.wifiSignalDbm = 0
                    return
                }
                if (level > 0) level -= 256
                root.wifiSignalDbm = Math.round(level)
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Wi-Fi dBm:", line) }
    }

    Process {
        id: bluetoothStatus
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/^\s*Powered:\s*(yes|no)\s*$/m)
                if (match) {
                    root.bluetoothEnabled = match[1] === "yes"
                    root.bluetoothStateKnown = true
                } else {
                    root.bluetoothStateKnown = false
                }
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Bluetooth status:", line) }
    }

    Process {
        id: bluetoothConnectionStatus
        command: ["sh", "-c",
            "for m in $(bluetoothctl devices Connected | awk '{print $2}'); do " +
            "bluetoothctl info \"$m\"; echo '---'; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const devices = text.split("---")
                    .map(block => {
                        const mac  = block.match(/^Device\s+(\S+)/m)
                        const name = block.match(/^\s*Name:\s*(.+)$/m)
                        const icon = block.match(/^\s*Icon:\s*(.+)$/m)
                        const batt = block.match(/^\s*Battery Percentage:.*\((\d+)\)/m)
                        if (!mac || !name) return null
                        return {
                            mac: mac[1],
                            name: name[1].trim(),
                            icon: icon ? icon[1].trim() : "",
                            battery: batt ? parseInt(batt[1]) : -1
                        }
                    })
                    .filter(d => d)

                root.bluetoothDevices = devices
                root.bluetoothConnectedNames = devices.map(d => d.name).join(", ")
            }
        }
        stderr: SplitParser { onRead: line => console.warn("Bluetooth connection status:", line) }
    }

    Process {
        id: wifiCommand
        onExited: (exitCode, exitStatus) => {
            const success = exitCode === 0
            if (!success)
                console.warn("Wi-Fi toggle failed:", exitCode, exitStatus)
            root.operationFinished(
                success ? root.wifiOperationLabel : I18n.t("Échec de l’action Wi-Fi."),
                success
            )
            root.refresh()
        }
        stderr: SplitParser { onRead: line => console.warn("Wi-Fi toggle:", line) }
    }

    Process {
        id: bluetoothCommand
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Bluetooth toggle failed:", exitCode, exitStatus)
            root.operationFinished(
                exitCode === 0
                    ? root.bluetoothOperationLabel
                    : I18n.t("Échec de l’action Bluetooth."),
                exitCode === 0
            )
            root.refresh()
        }
        stderr: SplitParser { onRead: line => console.warn("Bluetooth toggle:", line) }
    }
}
