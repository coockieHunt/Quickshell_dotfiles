import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../../components"
import "../../../components/action"
import "../../../components/info"
import "../../../components/tooltip"
import "../../../theme"
import "../../controls"

BarBlock {
    id: root

    required property var hostBar
    required property var networkWindow
    property bool trayOpen: false
    property bool historyOpen: false
    readonly property Item trayAnchor: trayButton
    readonly property Item historyAnchor: historyButton

    readonly property bool hasDesktop: root.hostBar.controller.hasDesktop

    signal trayClicked()
    signal historyClicked()

    contentWidth: rightContent.implicitWidth

    Row {
        id: rightContent
        anchors.centerIn: parent
        spacing: Theme.spacing / 2

        Rectangle {
            visible: root.hostBar.recordingControl.recording
            width: visible ? recordingLabel.implicitWidth + 18 : 0
            height: Theme.buttonSize
            radius: Theme.cornerRadius
            color: "#b3261e"

            Text {
                id: recordingLabel
                anchors.centerIn: parent
                text: "● " + root.hostBar.recordingControl.duration
                color: "white"
                font.family: Theme.monoFont
                font.pixelSize: Theme.fontSize
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.hostBar.recordingControl.toggle()
            }
        }

        ConnectivityButton {
            icon: {
                const c = root.hostBar.controller
                if (c.activeConnectionType === "ethernet") return "lan"
                if (c.activeConnectionType === "wifi" || c.wifiNetworkName !== "") {
                    if (c.wifiSignal >= 75) return "signal_wifi_4_bar"
                    if (c.wifiSignal >= 50) return "network_wifi_3_bar"
                    if (c.wifiSignal >= 25) return "network_wifi_2_bar"
                    return "network_wifi_1_bar"
                }
                if (c.wiredConnected) return "lan"
                if (!c.wifiEnabled) return "wifi_off"
                if (c.wifiSignal >= 75) return "signal_wifi_4_bar"
                if (c.wifiSignal >= 50) return "network_wifi_3_bar"
                if (c.wifiSignal >= 25) return "network_wifi_2_bar"
                return "wifi"
            }
            title: root.hostBar.controller.activeConnectionType === "ethernet"
                ? I18n.t("Filaire") : I18n.t("Wi-Fi")
            networkWindow: root.networkWindow
            stateKnown: root.hostBar.controller.wifiStateKnown
            stateEnabled: root.hostBar.controller.wifiEnabled
            networkConnected: root.hostBar.controller.networkConnected
            networkStateKnown: root.hostBar.controller.networkStateKnown
            detail: root.hostBar.controller.activeConnectionType === "ethernet"
                ? root.hostBar.controller.wiredDevice
                : root.hostBar.controller.wifiNetworkName
            showWiredStatus: true
            wiredStateKnown: root.hostBar.controller.wiredStateKnown
            wiredConnected: root.hostBar.controller.wiredConnected
            signalPercent: root.hostBar.controller.wifiNetworkName !== ""
                ? root.hostBar.controller.wifiSignal : -1
            dbm: root.hostBar.controller.wifiSignalDbm
            emptyDetail: I18n.t("Non connecté")
            onClicked: root.hostBar.popupManager(Theme.wifiApplication)
            onRightClicked: {
                if (Theme.barWifiRightClick === "toggle")
                    root.hostBar.controller.toggleWifi()
            }
        }

        ConnectivityButton {
            icon: "bluetooth"
            title: I18n.t("Bluetooth")
            stateKnown: root.hostBar.controller.bluetoothStateKnown
            stateEnabled: root.hostBar.controller.bluetoothEnabled
            detail: root.hostBar.controller.bluetoothConnectedNames
            devices: root.hostBar.controller.bluetoothDevices.map(d => ({
                name: d.name,
                icon: root.hostBar.controller.bluetoothDeviceIcon(d.icon),
                battery: d.battery
            }))
            emptyDetail: I18n.t("Aucun appareil")
            onClicked: root.hostBar.popupManager(Theme.bluetoothApplication)
            onRightClicked: root.hostBar.controller.toggleBluetooth()
        }

        Item {
            width: Theme.buttonSize
            height: Theme.buttonSize

            BarButton {
                id: audioButton
                property bool open: false

                width: parent.width
                height: Math.min(Theme.barHeight, Theme.buttonSize + 4)
                anchors.verticalCenter: parent.verticalCenter
                iconSize: Theme.iconSize + 2

                function deviceName(node) {
                    return node ? (node.nickname || node.description || node.name)
                        : I18n.t("Aucun appareil")
                }

                label: {
                    const audio = root.hostBar.controller.audio
                    if (!audio || audio.muted || audio.volume === 0) return "volume_off"
                    return audio.volume < 0.5 ? "volume_down" : "volume_up"
                }
                highlighted: open
                onClicked: open = !open
                onRightClicked: {
                    if (Theme.barSoundRightClick === "toggle")
                        root.hostBar.controller.toggleSound()
                }

                PopupTooltip {
                    anchorItem: audioButton
                    shown: audioButton.hovered && !audioButton.open
                    title: I18n.t("Son")
                    icon: audioButton.label
                    rows: [
                        { label: I18n.t("Sortie audio"), value: audioButton.deviceName(Pipewire.defaultAudioSink) },
                        { label: I18n.t("Microphone"), value: audioButton.deviceName(Pipewire.defaultAudioSource) }
                    ]
                }

                AudioTooltip {
                    anchorItem: audioButton
                    audioService: root.hostBar.controller.audioService
                    shown: audioButton.open
                    onCloseRequested: audioButton.open = false
                    onManagerRequested: {
                        audioButton.open = false
                        root.hostBar.popupManager(Theme.soundManagerApplication)
                    }
                }
            }
        }

        BarSeparator {
            visible: !root.hasDesktop
        }

        Repeater {
            model: UPower.devices

            BatteryIndicator {
                required property var modelData
                visible: !root.hasDesktop && modelData.isLaptopBattery
                device: modelData
                tlpChargeMode: root.hostBar.controller.tlpChargeMode
            }
        }

        BarSeparator {}

        PerformanceIndicator {
            source: root.hostBar.performanceSource
        }

        BarSeparator {}

        BarButton {
            id: trayButton
            label: root.trayOpen ? "close" : "more_horiz"
            tooltip: root.trayOpen ? I18n.t("Masquer les icônes") : I18n.t("Applications arrière-plan")
            highlighted: root.trayOpen
            onClicked: root.trayClicked()
        }

        BarButton {
            id: historyButton
            label: root.hostBar.notificationController.notificationsMuted
                ? "notifications_paused" : "notifications"
            highlighted: root.historyOpen
            onClicked: root.historyClicked()

            Rectangle {
                id: badge
                readonly property int count: root.hostBar.notificationController.notificationCount
                visible: count > 0
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.bottomMargin: -3
                anchors.rightMargin: -3
                width: Math.max(height, badgeText.implicitWidth + 6)
                height: 13
                radius: height / 2
                color: Theme.accent
                border.width: 1
                border.color: Theme.bg

                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: badge.count > 99 ? "99+" : badge.count
                    color: Theme.textOnAccent
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                }
            }
        }

        BarButton {
            label: "view_cozy"
            highlighted: root.hostBar.controller.panelOpen
            onClicked: root.hostBar.controller.togglePanel()
        }

        MoreMenu {
            id: moreMenu
            hostBar: root.hostBar
        }
    }
}
