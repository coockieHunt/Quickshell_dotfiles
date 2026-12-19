import Quickshell
import QtQuick
import "../../../theme"

Rectangle {
    id: detailsPanel
    property var launcher: null
    property var parserLoader: null
    visible: launcher.detailsVisible
    color: "transparent"
    border.width: 0

    MouseArea {
        anchors.fill: parent
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.margin
        spacing: Theme.spacing

        Row {
            id: detailsHeader
            width: parent.width
            height: 44
            spacing: Theme.spacing

            Image {
                width: 32
                height: 32
                anchors.verticalCenter: parent.verticalCenter
                opacity: 0.62
                source: launcher.selectedEntry ? Quickshell.iconPath(launcher.selectedEntry.icon, "application-x-executable") : ""
            }

            Text {
                width: parent.width - 32 - parent.spacing
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: launcher.selectedEntry ? launcher.selectedEntry.name : I18n.t("Aucune application")
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 1
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        Rectangle {
            id: detailsDivider
            width: parent.width
            height: 1
            color: Theme.buttonHover
        }

        Flickable {
            width: parent.width
            height: Math.max(0, parent.height - detailsHeader.height - detailsDivider.height - Theme.spacing * 2)
            contentHeight: detailsColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: detailsColumn
                width: parent.width
                spacing: Theme.spacing

                Repeater {
                    model: launcher.selectedEntry && parserLoader.status === Loader.Ready ? parserLoader.item.detailsFor(launcher.selectedEntry) : []

                    delegate: Column {
                        required property var modelData
                        width: detailsColumn.width
                        spacing: 2

                        Text {
                            width: parent.width
                            text: modelData.label
                            color: Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }

                        Text {
                            width: parent.width
                            text: modelData.value
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 1
                            wrapMode: Text.Wrap
                            textFormat: Text.PlainText
                        }
                    }
                }
            }
        }
    }
}
