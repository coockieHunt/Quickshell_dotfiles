import Quickshell
import Quickshell.Io
import QtQuick
import "../../components"
import "../../components/action"
import "../../theme"

DialogWindow {
    id: root

    property var networkService: null

    property int activeTab: 0
    property string statusMessage: ""
    property string errorMessage: ""

    dialogWidth: 560
    dialogHeight: 480
    waylandNamespace: "quickshell-network"
    onDismissed: root.visible = false

    function toggle() {
        visible = !visible
        if (visible) {
            refreshAll()
        }
    }

    function refreshAll(preserveStatus) {
        errorMessage = ""
        if (!preserveStatus)
            statusMessage = ""
        if (networkService && networkService.refresh) {
            networkService.refresh()
        }
    }

    Connections {
        target: root.networkService
        function onOperationFinished(message, success) {
            root.statusMessage = success ? message : ""
            root.errorMessage = success ? "" : message
        }
    }

    onVisibleChanged: {
        if (visible) {
            refreshAll()
            Qt.callLater(() => panelFocus.forceActiveFocus())
        }
    }

    IpcHandler {
        target: "network"
        function toggle(): void { root.toggle() }
    }

    Item {
        id: panelFocus
        anchors.fill: parent
        focus: root.visible
        Keys.onEscapePressed: root.close()

        Column {
            anchors.fill: parent
            anchors.margins: Theme.margin
            spacing: Theme.spacing

            Row {
                width: parent.width
                height: 32
                spacing: Theme.spacing

                Text {
                    width: parent.width - refreshBtn.width - parent.spacing
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: I18n.t("Réseau")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 2
                    font.weight: Font.DemiBold
                }

                BarButton {
                    id: refreshBtn
                    width: 28
                    height: 28
                    label: "refresh"
                    tooltip: I18n.t("Actualiser l’état réseau")
                    onClicked: root.refreshAll()
                }
            }

            Row {
                width: parent.width
                height: 38
                spacing: Theme.spacing

                TabBar {
                    width: parent.width - airplaneButton.width - parent.spacing
                    height: parent.height
                    tabs: [
                        { label: I18n.t("Wi-Fi"), icon: "wifi" },
                        { label: I18n.t("Filaire"), icon: "lan" }
                    ]
                    selectedIndex: root.activeTab
                    onSelected: index => {
                        root.activeTab = index
                        root.errorMessage = ""
                        if (root.networkService && root.networkService.refresh)
                            root.networkService.refresh()
                    }
                }

                BarButton {
                    id: airplaneButton
                    width: 30
                    height: parent.height
                    label: "airplanemode_active"
                    highlighted: !!(root.networkService && root.networkService.airplaneEnabled)
                    tooltip: root.networkService && root.networkService.airplaneEnabled
                        ? I18n.t("Désactiver le mode avion")
                        : I18n.t("Activer le mode avion")
                    onClicked: {
                        if (!root.networkService || !root.networkService.toggleAirplane)
                            return
                        root.errorMessage = ""
                        root.statusMessage = root.networkService.airplaneEnabled
                            ? I18n.t("Désactivation du mode avion…")
                            : I18n.t("Activation du mode avion…")
                        root.networkService.toggleAirplane()
                    }
                }
            }

            Item {
                id: tabContent
                width: parent.width
                height: parent.height - 32 - 38 - footer.height - Theme.spacing * 3

                Column {
                    visible: root.activeTab === 0
                    anchors.fill: parent
                    spacing: Theme.spacing * 2

                    Rectangle {
                        width: parent.width
                        height: 74
                        radius: Theme.cornerRadius
                        color: root.networkService && root.networkService.wifiEnabled
                            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18)
                            : Theme.componentSurface
                        border.width: 1
                        border.color: root.networkService && root.networkService.wifiEnabled
                            ? Theme.accent : Theme.componentBorder

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.networkService && root.networkService.wifiEnabled
                                    ? "wifi" : "wifi_off"
                                color: root.networkService && root.networkService.wifiEnabled
                                    ? Theme.accent : Theme.text
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize + 8
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - wifiToggleButton.width
                                    - parent.spacing - Theme.iconSize - 12
                                spacing: 3

                                Text {
                                    width: parent.width
                                    text: root.networkService && root.networkService.wifiEnabled
                                        ? I18n.t("Wi-Fi activé") : I18n.t("Wi-Fi désactivé")
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                    font.weight: Font.DemiBold
                                }

                                Text {
                                    width: parent.width
                                    text: root.networkService && root.networkService.wifiNetworkName
                                        ? I18n.t("Connecté à {network}", {
                                            network: root.networkService.wifiNetworkName
                                        })
                                        : I18n.t("État de la connexion Wi-Fi")
                                    color: Theme.text
                                    opacity: 0.65
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                    elide: Text.ElideRight
                                }
                            }

                            BarButton {
                                id: wifiToggleButton
                                anchors.verticalCenter: parent.verticalCenter
                                width: 32
                                height: 32
                                label: root.networkService && root.networkService.wifiEnabled
                                    ? "wifi_off" : "wifi"
                                tooltip: root.networkService && root.networkService.wifiEnabled
                                    ? I18n.t("Désactiver le Wi-Fi") : I18n.t("Activer le Wi-Fi")
                                enabled: !!(root.networkService && root.networkService.wifiStateKnown)
                                onClicked: {
                                    const enabling = !root.networkService.wifiEnabled
                                    root.errorMessage = ""
                                    root.statusMessage = enabling
                                        ? I18n.t("Activation du Wi-Fi…")
                                        : I18n.t("Désactivation du Wi-Fi…")
                                    root.networkService.toggleWifi()
                                }
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: I18n.t("Gérer les réseaux avec NetworkManager")
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        font.underline: true
                        horizontalAlignment: Text.AlignLeft

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Quickshell.execDetached([
                                    "hyprctl",
                                    "dispatch",
                                    'hl.dsp.exec_cmd("' + Theme.wifiApplication
                                        + '", { float = true, center = true, size = "700 500" })'
                                ])
                                root.visible = false
                            }
                        }
                    }
                }

                Column {
                    anchors.fill: parent
                    visible: root.activeTab === 1
                    spacing: Theme.spacing

                    Rectangle {
                        width: parent.width
                        height: 74
                        radius: Theme.cornerRadius
                        color: Theme.componentSurface
                        border.width: 1
                        border.color: root.networkService && root.networkService.wiredConnected
                            ? Theme.accent : Theme.componentBorder

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "lan"
                                color: root.networkService && root.networkService.wiredConnected
                                    ? Theme.accent : Theme.text
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize + 6
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - connectEthernetButton.width
                                    - parent.spacing - 26
                                spacing: 3

                                Text {
                                    width: parent.width
                                    text: root.networkService && root.networkService.wiredConnected
                                        ? I18n.t("Réseau filaire connecté")
                                        : (root.networkService && root.networkService.wiredDevice
                                            ? I18n.t("Réseau filaire désactivé")
                                            : I18n.t("Aucun appareil filaire détecté"))
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: root.networkService && root.networkService.wiredDevice
                                        ? root.networkService.wiredDevice
                                        : I18n.t("Branche un câble Ethernet pour te connecter.")
                                    color: Theme.text
                                    opacity: 0.65
                                    font.family: Theme.monoFont
                                    font.pixelSize: Theme.fontSize - 2
                                    elide: Text.ElideRight
                                }
                            }

                            BarButton {
                                id: connectEthernetButton
                                anchors.verticalCenter: parent.verticalCenter
                                width: 32
                                height: 32
                                label: root.networkService && root.networkService.wiredConnected
                                    ? "link_off" : "link"
                                tooltip: root.networkService && root.networkService.wiredConnected
                                    ? I18n.t("Désactiver le réseau filaire")
                                    : I18n.t("Activer le réseau filaire")
                                enabled: !!(root.networkService && root.networkService.wiredDevice)
                                onClicked: {
                                    root.errorMessage = ""
                                    const enabling = !root.networkService.wiredConnected
                                    if (!root.networkService.toggleEthernet()) {
                                        root.errorMessage = I18n.t("Aucun appareil filaire disponible.")
                                        return
                                    }
                                    root.statusMessage = enabling
                                        ? I18n.t("Activation du réseau filaire…")
                                        : I18n.t("Désactivation du réseau filaire…")
                                }
                            }
                        }
                    }

                }

            }

            Item {
                id: footer
                width: parent.width
                height: footerMessage.visible ? 22 : 0

                Text {
                    id: footerMessage
                    anchors.fill: parent
                    text: root.errorMessage.length > 0
                        ? root.errorMessage
                        : root.statusMessage
                    visible: root.errorMessage.length > 0 || root.statusMessage.length > 0
                    color: "#ffffff"
                    opacity: root.errorMessage.length > 0 ? 1 : 0.65
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }
}