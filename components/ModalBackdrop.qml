import QtQuick
import QtQuick.Effects
import "../theme"
import "action"

Item {
    id: root

    signal dismissed()
    property color tint: Qt.rgba(0, 0, 0, 0.55)
    property string hintPosition: "top"

    property int hintMinWidth: 900
    property int hintMinHeight: 600

    Rectangle {
        anchors.fill: parent
        color: root.tint
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }

    Row {
        id: hintRow

        visible: root.width >= root.hintMinWidth && root.height >= root.hintMinHeight

        anchors {
            left: parent.left
            leftMargin: 10
            top: root.hintPosition === "top" ? parent.top : undefined
            topMargin: 6
            bottom: root.hintPosition === "bottom" ? parent.bottom : undefined
            bottomMargin: 6
        }
        spacing: 6

        layer.enabled: visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: 0.9
            shadowBlur: 0.9
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 1
            shadowScale: 1.05
        }

        Text {
            text: "Appuyer sur"
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
            anchors.verticalCenter: parent.verticalCenter
        }

        KeyCap {
            keyText: "ESC"
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "pour quitter"
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}