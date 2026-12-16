import QtQuick
import "../../theme"
import "../../services"

Rectangle {
    id: root

    required property string path
    property bool defaultValue: false
    readonly property bool on: !!ConfigStore.val(path, defaultValue)

    width: 44
    height: 24
    radius: Theme.cornerRadius
    color: on ? Theme.accent : Theme.buttonHover
    border.width: 1
    border.color: on ? Theme.accent : Theme.componentBorder

    Rectangle {
        width: 18
        height: 18
        radius: Theme.cornerRadius
        y: 3
        x: root.on ? 23 : 3
        color: root.on ? Theme.textOnAccent : Theme.text

        Behavior on x { NumberAnimation { duration: AnimationService.duration(120) } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: ConfigStore.setVal(root.path, !root.on)
    }
}
