import QtQuick
import QtQuick.Effects
import Quickshell
import "../theme"
import "../services"
import "action"

Item {
    id: root

    property bool shown: false
    property bool showHint: true
    property color tint: Qt.rgba(0, 0, 0, 0.55)
    property string hintPosition: "top"
    property int hintMinWidth: 900
    property int hintMinHeight: 600
    property bool registered: false

    signal dismissed()

    visible: shown

    function updateRegistration() {
        if (registered === shown)
            return

        registered = shown
        if (registered)
            ModalService.registerBackdrop()
        else
            ModalService.unregisterBackdrop()
    }

    onShownChanged: updateRegistration()
    Component.onCompleted: updateRegistration()
    Component.onDestruction: {
        if (registered)
            ModalService.unregisterBackdrop()
    }

    Variants {
        model: Quickshell.screens

        ScreenDim {
            required property var modelData

            targetScreen: modelData
            active: root.shown
            tint: root.tint
            onDismissed: root.dismissed()
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.shown
        onClicked: root.dismissed()
    }

    Row {
        visible: root.showHint
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: Theme.margin
        anchors.topMargin: Theme.margin
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Appuyez sur")
            color: Qt.rgba(1, 1, 1, 0.8)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        KeyCap {
            anchors.verticalCenter: parent.verticalCenter
            keyText: I18n.t("Échap")
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("pour fermer")
            color: Qt.rgba(1, 1, 1, 0.8)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
}