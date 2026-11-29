import QtQuick
import "../../theme"
import "../../services"

Row {
    id: root

    required property string path
    property var options: []

    spacing: 6

    InputBox {
        width: 160
        value: String(ConfigStore.val(root.path, ""))
        onEntered: entry => ConfigStore.setVal(root.path, entry)
    }

    Repeater {
        model: root.options

        delegate: Rectangle {
            id: chip
            required property string modelData
            readonly property bool selected: ConfigStore.val(root.path, "") === modelData

            width: chipText.implicitWidth + 16
            height: 28
            radius: Theme.cornerRadius
            color: selected ? Theme.accent : "transparent"
            border.width: 1
            border.color: selected ? Theme.accent : Theme.componentBorder

            Text {
                id: chipText
                anchors.centerIn: parent
                text: chip.modelData
                color: chip.selected ? Theme.textOnAccent : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: ConfigStore.setVal(root.path, chip.modelData)
            }
        }
    }
}
