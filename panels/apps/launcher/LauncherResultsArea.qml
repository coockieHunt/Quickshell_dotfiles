import Quickshell
import QtQuick
import "../../../components/action"
import "../../../theme"

Item {
    id: resultsArea
    property var launcher: null
    property var emojiModeApplet: null
    property alias currentIndex: list.currentIndex
    readonly property int emojiColumnCount: Math.max(1, Math.floor(emojiPicker.width / 48))

    function incrementCurrentIndex() {
        list.incrementCurrentIndex()
    }
    function decrementCurrentIndex() {
        list.decrementCurrentIndex()
    }
    width: parent.width
    ListView {
        id: list
        anchors.fill: parent
        clip: true
        model: launcher.results
        currentIndex: 0
        highlightMoveDuration: 80

        onCountChanged: {
            if (currentIndex < 0 && count > 0)
                currentIndex = 0
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 8
            visible: !launcher.appMode && launcher.activeApplet !== emojiModeApplet
            z: 1

            Text {
                width: parent.width
                text: launcher.activeApplet ? launcher.activeApplet.message : ""
                color: (launcher.activeApplet && launcher.activeApplet.emphasized) ? Theme.text : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.78)
                font.family: (launcher.activeApplet && launcher.activeApplet.monoMessage) ? Theme.monoFont : Theme.fontFamily
                font.pixelSize: (launcher.activeApplet && launcher.activeApplet.emphasized) ? Theme.fontSize + 10 : Theme.fontSize
                font.weight: (launcher.activeApplet && launcher.activeApplet.emphasized) ? Font.Bold : Font.Normal
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }

            Text {
                width: parent.width
                visible: launcher.activeApplet && launcher.activeApplet.subMessage.length > 0
                text: launcher.activeApplet ? launcher.activeApplet.subMessage : ""
                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.58)
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Text {
            anchors.centerIn: parent
            width: parent.width - 32
            visible: launcher.appMode && launcher.hasQuery && launcher.results.length === 0
            text: I18n.t("0 trouvée\nAppuyez sur Entrée pour chercher sur Internet")
            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            z: 1
        }

        delegate: Rectangle {
            required property var modelData
            required property int index
            property bool selected: ListView.isCurrentItem

            width: list.width
            height: 36
            radius: Theme.cornerRadius
            color: selected ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14) : "transparent"

            Image {
                id: appIcon
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                source: Quickshell.iconPath(modelData.icon, "application-x-executable")
            }

            Text {
                anchors.left: appIcon.right
                anchors.leftMargin: 10
                anchors.right: selected ? workspaceHint.left : parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.name
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
            }

            Row {
                id: workspaceHint
                visible: selected && launcher.appMode
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    visible: launcher.ctrlHeld || launcher.altHeld
                    anchors.verticalCenter: parent.verticalCenter
                    text: launcher.altHeld ? I18n.t("Mode flottant") : I18n.t("Nouveau workspace")
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }

                KeyCap {
                    visible: launcher.ctrlHeld || !launcher.altHeld
                    keyText: "Ctrl"
                    height: 20
                    accentColor: launcher.ctrlHeld ? Theme.accent : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                }

                Text {
                    visible: !launcher.ctrlHeld && !launcher.altHeld
                    anchors.verticalCenter: parent.verticalCenter
                    text: "·"
                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.4)
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.fontSize - 2
                }

                KeyCap {
                    visible: launcher.altHeld || !launcher.ctrlHeld
                    keyText: "Alt"
                    height: 20
                    accentColor: launcher.altHeld ? Theme.accent : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "+"
                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.fontSize - 2
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "[" + I18n.t("Lancer") + "]"
                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.fontSize - 2
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true

                onEntered: list.currentIndex = index

                onClicked: function (mouse) {
                    list.currentIndex = index
                    launcher.launchEntry(modelData, (mouse.modifiers & Qt.ControlModifier) !== 0, (mouse.modifiers & Qt.AltModifier) !== 0)
                }
            }
        }
    }
    Column {
        id: emojiPicker
        anchors.fill: parent
        visible: launcher.activeApplet === emojiModeApplet
        spacing: Theme.spacing
        z: 2

        Row {
            width: parent.width
            height: 62
            spacing: Theme.spacing

            Text {
                width: 64
                height: parent.height
                text: emojiModeApplet.selectedEmoji ? emojiModeApplet.selectedEmoji.emoji : ""
                color: Theme.text
                font.pixelSize: 40
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 64 - parent.spacing
                spacing: 4

                Text {
                    width: parent.width
                    text: emojiModeApplet.selectedEmoji
                        ? emojiModeApplet.selectedName
                        : I18n.t("Aucun emoji trouvé")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: I18n.t("Appuie sur Entrée pour copier") + " · "
                        + I18n.t("{n} emojis", {
                            n: emojiModeApplet.filteredEmojis.length
                        })
                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.58)
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                    elide: Text.ElideRight
                }
            }
        }

        Item {
            width: parent.width
            height: Math.max(0, parent.height - 62 - parent.spacing)
            GridView {
                id: emojiResultsGrid
                anchors.fill: parent
                cellWidth: 48
                cellHeight: 48
                clip: true
                model: emojiModeApplet.filteredEmojis
                currentIndex: emojiModeApplet.selectedIndex

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: emojiResultsGrid.cellWidth
                    height: emojiResultsGrid.cellHeight
                    radius: Theme.cornerRadius
                    color: index === emojiModeApplet.selectedIndex ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18) : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData.emoji
                        font.pixelSize: 25
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: emojiModeApplet.select(index)
                        onClicked: {
                            emojiModeApplet.select(index)
                            emojiModeApplet.submit()
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: emojiModeApplet.filteredEmojis.length === 0
                text: I18n.t("Aucun emoji trouvé")
                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
