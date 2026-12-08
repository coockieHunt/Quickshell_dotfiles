import QtQuick
import QtQuick.Controls
import "../../services"
import "../../theme"

Item {
    id: root

    required property string path
    required property real minimumValue
    required property real maximumValue
    property real stepSize: 1
    property string unit: ""
    property bool integer: true
    property var defaultValue: minimumValue

    implicitWidth: 280
    implicitHeight: 36

    Slider {
        id: slider

        anchors {
            left: parent.left
            right: valueLabel.left
            top: parent.top
            bottom: parent.bottom
            rightMargin: 12
        }
        from: root.minimumValue
        to: root.maximumValue
        stepSize: root.stepSize
        snapMode: Slider.SnapAlways
        value: Math.max(root.minimumValue,
                        Math.min(root.maximumValue,
                                 Number(ConfigStore.val(root.path, root.defaultValue))))
        onMoved: ConfigStore.setVal(
            root.path,
            root.integer ? Math.round(value) : value
        )

        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + (slider.availableHeight - height) / 2
            width: slider.availableWidth
            height: 4
            radius: 2
            color: Theme.componentSurface

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition
                * (slider.availableWidth - width)
            y: slider.topPadding + (slider.availableHeight - height) / 2
            width: 14
            height: 14
            radius: width / 2
            color: Theme.accent
            border.width: 2
            border.color: Theme.componentBackground
        }
    }

    Text {
        id: valueLabel

        anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        width: 48
        text: (root.integer ? Math.round(slider.value) : slider.value.toFixed(1))
            + root.unit
        color: Theme.text
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize - 1
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
