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

    FloatingWindowsService {
        id: floatingWindowsService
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
                Theme.wallpaperScript, "--directory", Theme.wallpaperDir, "random"
            ])
            onMiddleClicked: Quickshell.execDetached([
                Theme.wallpaperScript, "--directory", Theme.wallpaperDir, "delete-current"
            ])
        }

        MouseTooltip {
            anchorItem: wallpaperButton
            shown: wallpaperButton.hovered
            rows: [
                { label: "Clic gauche", value: "Ouvrir le sélecteur", button: "left" },
                { label: "Clic droit", value: "Fond aléatoire", button: "right" },
                { label: "Clic molette", value: "Supprimer le fond actuel", button: "middle" }
            ]
        }

        BarButton {
            id: floatToggleButton
            visible: Theme.toggleFloating
            label: floatingWindowsService.allFloating ? "grid_view" : "picture_in_picture_alt"
            highlighted: floatingWindowsService.allFloating
            onClicked: floatingWindowsService.toggleAllFloating()
        }

        MouseTooltip {
            anchorItem: floatToggleButton
            shown: floatToggleButton.visible && floatToggleButton.hovered
            rows: [
                {
                    label: "Clic gauche",
                    value: floatingWindowsService.allFloating
                        ? "Remettre en mosaïque"
                        : "Tout passer en flottant",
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