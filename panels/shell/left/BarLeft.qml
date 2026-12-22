import QtQuick
import Quickshell
import "../../../components"
import "../../../components/action"
import "../../../theme"
import "../../../components/info"
import "../../../components/tooltip"
import "../../../services"
import "services"

BarBlock {
    id: root

    required property var hostBar
    required property string screenName

    contentWidth: leftContent.implicitWidth

    WorkspaceService {
        id: workspaceService
        screenName: root.screenName
    }

    Row {
        id: leftContent
        anchors.centerIn: parent
        spacing: Theme.spacing

        Repeater {
            model: workspaceService.workspaces

            WorkspaceIndicator {
                required property var modelData
                workspace: modelData
                specialOpen: workspaceService.specialOpen
                specialLabel: workspaceService.specialLabel
            }
        }

        Item {
            visible: Theme.workspaceShowHiddenCount && workspaceService.hiddenWindowCount > 0
            anchors.verticalCenter: parent.verticalCenter
            width: hiddenCounterContent.implicitWidth
            height: hiddenCounterContent.implicitHeight

            Row {
                id: hiddenCounterContent
                spacing: 3

                Text {
                    text: "visibility_off"
                    color: Theme.accent
                    font.family: Theme.iconFont
                    font.pixelSize: Theme.iconSize - 2
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: workspaceService.hiddenWindowCount
                    color: hiddenCounterMouse.containsMouse ? Theme.accent : Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: hiddenCounterMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.hostBar.hiddenWindowsControl.shown = !root.hostBar.hiddenWindowsControl.shown
            }
        }

        BarButton {
            label: Theme.archLogo
            iconFont: Theme.brandFont
            iconColor: Theme.accent
            iconSize: Theme.iconSize - 2
            onClicked: root.hostBar.launcherControl.toggle()
        }

        BarSeparator {}

        BarButton {
            id: wallpaperButton
            label: "wallpaper"

            onClicked: root.hostBar.wallpaperPicker.toggle()
            onRightClicked: Quickshell.execDetached([
                Theme.wallpaperScript, "--directory", Theme.wallpaperDir,
                "--scheme", ConfigStore.val(
                    "wallpaper.matugenScheme", Theme.matugenScheme), "random"
            ])
            onMiddleClicked: Quickshell.execDetached([
                Theme.wallpaperScript, "--directory", Theme.wallpaperDir,
                "--scheme", ConfigStore.val(
                    "wallpaper.matugenScheme", Theme.matugenScheme), "delete-current"
            ])
        }

        MouseTooltip {
            anchorItem: wallpaperButton
            shown: wallpaperButton.hovered
            rows: [
                { label: I18n.t("Clic gauche"), value: I18n.t("Ouvrir le sélecteur"), button: "left" },
                { label: I18n.t("Clic droit"), value: I18n.t("Fond aléatoire"), button: "right" },
                { label: I18n.t("Clic molette"), value: I18n.t("Supprimer le fond actuel"), button: "middle" }
            ]
        }

        BarButton {
            id: floatToggleButton
            visible: Theme.toggleFloating
            label: FloatingWindowsService.allFloating ? "grid_view" : "picture_in_picture_alt"
            highlighted: FloatingWindowsService.allFloating
            onClicked: FloatingWindowsService.toggleAllFloating()
        }

        MouseTooltip {
            anchorItem: floatToggleButton
            shown: floatToggleButton.visible && floatToggleButton.hovered
            rows: [
                {
                    label: I18n.t("Clic gauche"),
                    value: FloatingWindowsService.allFloating
                        ? I18n.t("Remettre en mosaïque")
                        : I18n.t("Tout passer en flottant"),
                    button: "left"
                }
            ]
        }

        BarButton {
            label: "top_panel_close"
            onClicked: root.hostBar.hideRequested()
        }
    }
}