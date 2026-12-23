import QtQuick
import Quickshell
import "../../services"
import "../../theme"

PopupWindow {
    id: root

    required property Item anchorItem
    property bool shown: false
    property string title: ""
    property string icon: ""
    property string status: ""
    property string detail: ""
    property bool showWiredStatus: false
    property bool wiredStateKnown: false
    property bool wiredConnected: false

    property int signalPercent: -1
    property int dbm: 0

    property var devices: []

    anchor.window: anchorItem.QsWindow.window
    anchor.adjustment: PopupAdjustment.None
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.onAnchoring: {
        const content = anchorItem.QsWindow.contentItem
        const pos = content.mapFromItem(
            anchorItem,
            anchorItem.width / 2 - root.width / 2,
            anchorItem.height + 4
        )
        const maxX = Math.max(4, content.width - root.width - 4)
        anchor.rect.x = Math.max(4, Math.min(pos.x, maxX))
        anchor.rect.y = pos.y + Theme.dropdownGap
    }

    visible: shown
    color: "transparent"
    implicitWidth: 240
    implicitHeight: content.implicitHeight + 24

    Rectangle {
        anchors.fill: parent
        color: Theme.componentBackground
        radius: Theme.cornerRadius
        border.color: Theme.componentBorder
        border.width: 1
    }

    Row {
        id: content
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 12

        Text {
            id: statusIcon
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: Theme.accent
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize + 6
        }

        Column {
            width: parent.width - statusIcon.width - parent.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Item {
                width: parent.width
                height: titleText.implicitHeight

                Text {
                    id: titleText
                    anchors.left: parent.left
                    width: Math.min(implicitWidth, parent.width - statusText.implicitWidth - 8)
                    text: root.title
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    id: statusText
                    anchors.right: parent.right
                    anchors.baseline: titleText.baseline
                    text: root.status
                    color: Theme.text
                    opacity: 0.7
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }
            }

            Text {
                width: parent.width
                text: root.detail
                visible: root.detail.length > 0 && root.devices.length === 0
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Column {
                visible: root.devices.length > 0
                width: parent.width
                spacing: 5

                Repeater {
                    model: root.devices

                    delegate: Item {
                        id: deviceRow
                        required property var modelData
                        width: parent.width
                        height: Math.max(deviceIcon.implicitHeight, deviceName.implicitHeight)

                        Text {
                            id: deviceIcon
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: deviceRow.modelData.icon || ""
                            color: Theme.accent
                            font.family: Theme.iconFont
                            font.pixelSize: Theme.iconSize
                        }

                        Text {
                            id: deviceName
                            anchors.left: parent.left
                            anchors.leftMargin: deviceIcon.implicitWidth + 6
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - deviceIcon.implicitWidth - 6
                                - (batteryText.visible ? batteryText.implicitWidth + 8 : 0)
                            text: deviceRow.modelData.name
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 1
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            id: batteryText
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: deviceRow.modelData.battery >= 0
                            text: deviceRow.modelData.battery + " %"
                            color: Theme.text
                            opacity: 0.7
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }
                    }
                }
            }

            Column {
                visible: root.signalPercent >= 0
                width: parent.width
                spacing: 4

                Rectangle {
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.2)

                    Rectangle {
                        width: parent.width * Math.min(root.signalPercent, 100) / 100
                        height: parent.height
                        radius: 2
                        color: Theme.accent

                        Behavior on width { NumberAnimation { duration: AnimationService.duration(150) } }
                    }
                }

                Item {
                    width: parent.width
                    height: pctText.implicitHeight

                    Text {
                        id: pctText
                        anchors.left: parent.left
                        text: root.signalPercent + " %"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Text {
                        anchors.right: parent.right
                        visible: root.dbm !== 0
                        text: root.dbm + " dBm"
                        color: Theme.text
                        opacity: 0.6
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }
                }
            }

            Column {
                visible: root.showWiredStatus
                width: parent.width
                spacing: 4

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.componentBorder
                }

                Item {
                    width: parent.width
                    height: Math.max(wiredTitle.implicitHeight, wiredStatus.implicitHeight)

                    Text {
                        id: wiredTitle
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - wiredStatus.implicitWidth - 8)
                        text: I18n.t("Réseau filaire")
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                    }

                    Text {
                        id: wiredStatus
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, parent.width)
                        text: !root.wiredStateKnown
                            ? I18n.t("Lecture…")
                            : root.wiredConnected ? I18n.t("Connecté") : I18n.t("Non connecté")
                        color: Theme.text
                        opacity: 0.7
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                        elide: Text.ElideLeft
                    }
                }
            }
        }
    }
}
