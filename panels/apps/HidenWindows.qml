import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../components"
import "../../components/action"
import "../../theme"

Scope {
    id: root
    property bool shown: false

    function restore(toplevel) {
        const ws = Hyprland.focusedMonitor?.activeWorkspace?.id
        if (ws === undefined || ws <= 0) {
            console.error("Cannot restore hidden window: no active normal workspace")
            return
        }
        const cmd = 'hl.dsp.window.move({ workspace = ' + ws
            + ', window = "address:0x' + toplevel.address + '" })'
        console.log("DISPATCH:", cmd)
        Hyprland.dispatch(cmd)
        root.shown = false
    }

    onShownChanged: {
        if (shown) {
            list.currentIndex = 0
            list.forceActiveFocus()
        }
    }

    DialogWindow {
        visible: root.shown
        dialogWidth: 560
        dialogHeight: 360
        onDismissed: root.shown = false

        Row {
            id: dialogHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.margin
            height: 32
            spacing: Theme.spacing

            Text {
                width: parent.width - countLabel.width - parent.spacing
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: I18n.t("Fenêtres cachées")
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 2
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                id: countLabel
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: I18n.t("{n} élément(s)", { n: list.count })
                color: Theme.text
                opacity: 0.6
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
            }
        }

        ListView {
            id: list
            anchors.top: dialogHeader.bottom
            anchors.bottom: dialogFooter.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Theme.margin
            anchors.rightMargin: Theme.margin
            anchors.topMargin: Theme.spacing
            anchors.bottomMargin: Theme.spacing
            spacing: 6
            clip: true
            focus: true
            keyNavigationEnabled: true
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds

            Keys.onReturnPressed: if (currentItem) root.restore(currentItem.modelData)
            Keys.onEnterPressed: if (currentItem) root.restore(currentItem.modelData)
            Keys.onSpacePressed: if (currentItem) root.restore(currentItem.modelData)
            Keys.onEscapePressed: root.shown = false
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Q && event.modifiers === Qt.ControlModifier) {
                    if (!event.isAutoRepeat && currentItem) {
                        Hyprland.dispatch('hl.dsp.window.close({ window = "address:0x'
                            + currentItem.modelData.address + '" })')
                    }
                    event.accepted = true
                }
            }

            model: ScriptModel {
                values: Hyprland.toplevels.values.filter(
                    t => t.workspace && t.workspace.name === "special:" + Theme.hiddenWorkspaceName)
            }

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: list.width
                height: 44
                radius: Theme.cornerRadius
                color: ListView.isCurrentItem
                    ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                    : rowMouse.containsMouse ? Theme.buttonHover : Theme.componentSurface
                border.color: ListView.isCurrentItem ? Theme.accent : Theme.componentBorder
                border.width: 1

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.margin
                    anchors.rightMargin: Theme.margin
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.title
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: list.currentIndex = index
                    onClicked: root.restore(modelData)
                }
            }

        }

        Text {
            anchors.centerIn: list
            width: list.width
            visible: list.count === 0
            text: I18n.t("Aucune fenêtre cachée")
            color: Theme.text
            opacity: 0.6
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        Flow {
            id: dialogFooter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Theme.margin
            height: childrenRect.height
            spacing: Theme.spacing * 3
            layoutDirection: Qt.RightToLeft

            Row {
                spacing: 4
                KeyCap { keyText: "Ctrl"; height: 22 }
                KeyCap { keyText: "Q"; height: 22 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("Fermer l’application")
                    color: Theme.text
                    opacity: 0.75
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }
            }

            Row {
                spacing: 4
                KeyCap { keyText: I18n.t("Entrée"); height: 22 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "·"
                    color: Theme.text
                    opacity: 0.6
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.fontSize - 2
                }
                KeyCap { keyText: I18n.t("Espace"); height: 22 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("Restaurer")
                    color: Theme.text
                    opacity: 0.75
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }
            }

        }
    }
}