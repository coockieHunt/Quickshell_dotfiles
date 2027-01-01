import Quickshell
import QtQuick
import "../../../components/action"
import "../../../theme"

Row {
    id: footerRow
    property var launcher: null
    width: parent.width
    height: 20
    spacing: Theme.spacing / 2

    Text {
        width: Math.max(0, parent.width - desktopFolderButton.width - settingsButton.width
            - (launcher.appMode
                ? countLabel.implicitWidth + detailsButton.width + parent.spacing * 4
                    + (shortcutHintRow.visible
                        ? shortcutHintRow.implicitWidth + footerDivider.implicitWidth
                            + parent.spacing * 2 : 0)
                : parent.spacing * 2))
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: launcher.activeApplet ? launcher.activeApplet.label : (launcher.selectedEntry ? launcher.selectedEntry.id : "")
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 2
    }

    Row {
        id: shortcutHintRow
        height: parent.height
        spacing: 8
        visible: launcher.appMode && footerRow.width >= implicitWidth
            + footerDivider.implicitWidth + countLabel.implicitWidth + detailsButton.width
            + desktopFolderButton.width + settingsButton.width + footerRow.spacing * 6

        Repeater {
            model: launcher.applets

            delegate: Row {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.prefix
                    color: Theme.accent
                    font.family: Theme.monoFont
                    font.pixelSize: Theme.fontSize - 2
                    font.weight: Font.Bold
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.footerHint
                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.55)
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }
            }
        }
    }

    Text {
        id: footerDivider
        visible: shortcutHintRow.visible
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        text: "|"
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.25)
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize - 2
    }

    Text {
        id: countLabel
        visible: launcher.appMode
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        text: I18n.t(launcher.results.length === 1 ? "{n} application" : "{n} applications", {
            n: launcher.results.length
        })
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 2
    }

    BarButton {
        id: detailsButton
        visible: launcher.appMode
        width: 20
        height: 20
        label: "info"
        tooltip: launcher.detailsVisible ? I18n.t("Masquer les détails (Ctrl+I)") : I18n.t("Afficher les détails (Ctrl+I)")
        highlighted: launcher.detailsVisible
        onClicked: launcher.detailsVisible = !launcher.detailsVisible
    }

    BarButton {
        id: settingsButton
        width: 20
        height: 20
        label: "settings"
        tooltip: I18n.t("Paramètres")
        onClicked: launcher.settingsRequested("launcher")
    }

    BarButton {
        id: desktopFolderButton
        width: 20
        height: 20
        label: "folder_open"
        tooltip: I18n.t("Ouvrir les lanceurs personnalisés")
        onClicked: Quickshell.execDetached([Theme.openUserAppsScript, Theme.fileManagerApplication])
    }
}
