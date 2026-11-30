import QtQuick
import QtQuick.Effects
import Quickshell
import "../theme"
import "action"

Item {
    id: root

    property bool shown: false
    property bool showHint: true
    property color tint: Qt.rgba(0, 0, 0, 0.55)
    property string hintPosition: "top"
    property int hintMinWidth: 900
    property int hintMinHeight: 600

    signal dismissed()

    visible: shown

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
            text: "Appuyez sur"
            color: Qt.rgba(1, 1, 1, 0.8)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        KeyCap {
            anchors.verticalCenter: parent.verticalCenter
            keyText: "Échap"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "pour fermer"
            color: Qt.rgba(1, 1, 1, 0.8)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
}