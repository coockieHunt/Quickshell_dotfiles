import QtQuick
import "../../theme"
import "../../services"

Flow {
    id: root

    required property string path
    property var options: []
    property var defaultValue: ""
    property bool showInput: true
    property bool wrap: false

    spacing: 8

    InputBox {
        id: box

        visible: root.showInput
        width: 160
        value: String(ConfigStore.val(root.path, root.defaultValue))
        onEntered: entry => ConfigStore.setVal(root.path, entry)
    }

    Repeater {
        model: root.options

        delegate: Rectangle {
            id: chip

            required property var modelData
            readonly property var optionValue:
                modelData && typeof modelData === "object" ? modelData.value : modelData
            readonly property string optionLabel:
                modelData && typeof modelData === "object" ? modelData.label : String(modelData)
            readonly property bool selected:
                ConfigStore.val(root.path, root.defaultValue) === optionValue

            width: root.wrap
                ? Math.min(root.width, chipText.implicitWidth + 24)
                : chipText.implicitWidth + 24
            height: box.height
            radius: Theme.cornerRadius

            color: selected
                   ? Theme.accent
                   : (chipMouse.containsMouse ? Theme.buttonHover : "transparent")

            border.width: 1
            border.color: selected ? Theme.accent : Theme.componentBorder

            Behavior on color { ColorAnimation { duration: AnimationService.duration(100) } }

            Text {
                id: chipText

                anchors.centerIn: parent
                width: root.wrap ? Math.max(0, parent.width - 24) : implicitWidth
                text: chip.optionLabel
                elide: Text.ElideRight
                color: chip.selected ? Theme.textOnAccent : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
            }

            MouseArea {
                id: chipMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ConfigStore.setVal(root.path, chip.optionValue)
            }
        }
    }
}
