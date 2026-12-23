import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "../../../components"
import "../../../components/action"
import "../../../services"
import "../../../theme"
import "../../shell"

Item {
    id: root

    required property var controller

    ScreenService {
        id: screenService
    }

    function updatePanelScreen() {
        const window = root.QsWindow.window
        if (window)
            window.screen = screenService.pickScreen()
    }

    Connections {
        target: controller

        function onHasDesktopChanged() {
            if (!controller.hasDesktop && controller.panelOpen)
                powerSlider.refresh()
        }

        function onPanelOpenChanged() {
            if (controller.panelOpen) {
                Hyprland.refreshMonitors()
                root.updatePanelScreen()
                if (!controller.hasDesktop)
                    powerSlider.refresh()
            }
        }
    }

    Process {
        id: openConfigWithDefaultApp
        command: ["xdg-open", Theme.configFilePath]

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("Opening config.jsonc with the default application failed:", exitCode, exitStatus)
                openConfigWithEditor.running = true
            }
        }
    }

    Process {
        id: openConfigWithEditor
        command: [Theme.textEditorApplication, Theme.configFilePath]

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Opening config.jsonc with the configured text editor failed:", exitCode, exitStatus)
        }
    }

    Rectangle {
        visible: controller.panelMode !== "performance"
        width: parent.width * 0.25     
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder

        anchors {
            top: parent.top
            right: parent.right
            bottom: parent.bottom
            margins: 4
        }

        MouseArea {
            anchors.fill: parent
        }

        Column {
            anchors.fill: parent
            anchors.margins: Theme.margin
            spacing: Theme.spacing

            Item {
                width: parent.width
                height: 28

                Text {
                    anchors.left: parent.left
                    anchors.rightMargin: Theme.spacing
                    text: I18n.t("Centre de contrôle")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 2
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Row {
                width: parent.width
                height: 72
                spacing: Theme.spacing

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Wi-Fi")
                    icon: "wifi"
                    active: controller.wifiEnabled
                    known: controller.wifiStateKnown
                    detail: controller.wifiNetworkName
                    onClicked: controller.toggleWifi()
                }

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Bluetooth")
                    icon: "bluetooth"
                    active: controller.bluetoothEnabled
                    known: controller.bluetoothStateKnown
                    detail: controller.bluetoothConnectedNames
                    onClicked: controller.toggleBluetooth()
                }
            }

            Row {
                width: parent.width
                height: 72
                spacing: Theme.spacing

                QuickSetting {
                    width: parent.width
                    label: I18n.t("Avion")
                    icon: "airplanemode_active"
                    active: controller.airplaneEnabled
                    known: controller.wifiStateKnown && controller.bluetoothStateKnown
                    onClicked: controller.toggleAirplane()
                }
            }

            Row {
                width: parent.width
                height: 72
                spacing: Theme.spacing

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Caféine")
                    icon: "coffee"
                    active: controller.caffeineEnabled
                    known: true
                    onClicked: controller.toggleCaffeine()
                }

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Lumière bleue")
                    icon: "nightlight"
                    active: controller.blueLightEnabled
                    known: controller.blueLightKnown
                    onClicked: controller.toggleBlueLight()
                }

            }

            Row {
                width: parent.width
                height: 72
                spacing: Theme.spacing

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Enregistrement vidéo")
                    icon: "screen_record"
                    active: controller.recordingControl.recording || controller.recordingControl.starting
                    known: !controller.recordingControl.stopping
                    onClicked: {
                        controller.panelOpen = false
                        controller.recordingControl.toggle()
                    }
                }

                QuickSetting {
                    width: (parent.width - parent.spacing) / 2
                    label: I18n.t("Capture d’écran")
                    icon: "photo_camera"
                    active: false
                    known: true
                    onClicked: {
                        controller.panelOpen = false
                        controller.screenshotRequested()
                    }
                }
            }

            PowerSlider {
                id: powerSlider
                width: parent.width
                hasDesktop: controller.hasDesktop
                visible: !controller.hasDesktop

                Connections {
                    target: powerSlider

                    function onProfileRequested(profile) {
                        controller.panelOpen = false
                    }

                    function onProfileChanged(profile) {
                        controller.handlePowerProfileSelected(
                            ["power-saver", "balanced", "performance"][profile])
                    }
                }
            }

            SegmentedControl {
                width: parent.width
                visible: !controller.hasDesktop
                options: [
                    { label: I18n.t("Déplacement") },
                    { label: "Safe" }
                ]
                selectedIndex: root.controller.tlpChargeMode === "deplacement" ? 0
                    : root.controller.tlpChargeMode === "safe" ? 1 : -1
                enabled: !root.controller.tlpChargeCommandRunning
                onSelected: index => root.controller.setTlpChargeMode(
                    ["deplacement", "safe"][index])
            }

            LevelSlider {
                width: parent.width
                icon: controller.soundMuted ? "volume_off" : "volume_up"
                iconClickable: controller.soundStateKnown
                iconDimmed: controller.soundMuted
                value: controller.audio ? controller.audio.volume : 0
                maximumValue: 1
                enabled: controller.audio !== null
                unavailableText: "0%"
                onIconClicked: controller.toggleSound()
                onDragged: value => {
                    if (controller.audio)
                        controller.audio.volume = value
                }
            }

            LevelSlider {
                width: parent.width
                visible: !controller.hasDesktop
                icon: controller.brightness <= 0.05 ? "brightness_low" : "brightness_6"
                iconClickable: controller.brightnessStateKnown
                iconDimmed: controller.brightness <= 0.05
                value: controller.brightness
                enabled: controller.brightnessStateKnown
                onIconClicked: controller.setBrightness(0.01)
                onDragged: value => controller.setBrightness(value)
            }

            LevelSlider {
                width: parent.width
                icon: controller.micMuted ? "mic_off" : "mic"
                iconClickable: controller.micStateKnown
                iconDimmed: controller.micMuted
                value: controller.mic ? controller.mic.volume : 0
                maximumValue: 1
                enabled: controller.mic !== null
                unavailableText: "0%"
                onIconClicked: controller.toggleMic()
                onDragged: value => {
                    if (controller.mic)
                        controller.mic.volume = value
                }
            }
        }
    }
}
