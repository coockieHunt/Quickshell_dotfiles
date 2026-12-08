import QtQuick
import "../theme"

Item {
    id: root

    property string title
    property real titleSize: Theme.fontSize + 2

    width: parent ? parent.width : 200
    height: 32


    Text {
        id: titleText
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: root.titleSize
        font.weight: Font.DemiBold
        font.letterSpacing: 0.5
    }

    Rectangle {
        anchors.left: titleText.right
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 10
        height: 1
        color: Theme.buttonHover
        opacity: 0.9
    }

}
