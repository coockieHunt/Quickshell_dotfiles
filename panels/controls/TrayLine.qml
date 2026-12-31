import Quickshell.Widgets
import QtQuick
import "../../components/info"
import "../../theme"

Rectangle {
    id: line

    property string label: ""
    property string iconSource: ""
    property string suffix: ""
    property bool closable: false
    property bool menuButton: false
    signal clicked(int button)
    signal closeClicked()
    signal menuClicked()

    width: parent ? parent.width : 0
    height: 34
    radius: Theme.cornerRadius
    color: hover.hovered && enabled ? Theme.buttonHover : "transparent"
    opacity: enabled ? 1 : 0.45

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => line.clicked(mouse.button)
    }

    IconImage {
        id: picture
        visible: line.iconSource !== ""
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18
        source: line.iconSource
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: picture.visible ? 34 : 8
        anchors.right: parent.right
        anchors.rightMargin: 38
        anchors.verticalCenter: parent.verticalCenter
        text: line.label
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Text {
        visible: !line.closable && !line.menuButton
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: line.suffix
        color: Theme.text
    }

    Rectangle {
        visible: line.closable
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        radius: Theme.cornerRadius
        color: closeHover.hovered ? Theme.componentBorder : "transparent"

        HoverHandler { id: closeHover }

        Text {
            anchors.centerIn: parent
            text: "✕"
            color: Theme.text
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: line.closeClicked()
        }
    }

    Rectangle {
        visible: line.menuButton
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        radius: Theme.cornerRadius
        color: menuHover.hovered ? Theme.componentBorder : "transparent"

        HoverHandler { id: menuHover }

        MouseIcon {
            anchors.centerIn: parent
            highlight: hover.hovered && !menuHover.hovered ? "left" : "right"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: line.menuClicked()
        }
    }
}
