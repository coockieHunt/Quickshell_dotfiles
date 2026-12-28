import QtQuick
import "../../theme"

Rectangle {
    id: root

    // Shape coordinates use the canvas dimensions and scale with the preview.
    property real canvasWidth: 160
    property real canvasHeight: 76
    property var shapes: []

    implicitWidth: canvasWidth
    implicitHeight: canvasHeight
    radius: Theme.cornerRadius
    color: Theme.bg
    border.width: 1
    border.color: Theme.componentBorder
    clip: true

    Repeater {
        model: root.shapes

        Rectangle {
            required property var modelData

            x: modelData.x * root.width / root.canvasWidth
            y: modelData.y * root.height / root.canvasHeight
            width: modelData.width * root.width / root.canvasWidth
            height: modelData.height * root.height / root.canvasHeight
            radius: (modelData.radius ?? 0) * Math.min(
                root.width / root.canvasWidth, root.height / root.canvasHeight)
            color: modelData.color
            border.width: modelData.borderWidth ?? 0
            border.color: modelData.borderColor ?? "transparent"
            opacity: modelData.opacity ?? 1
        }
    }
}
