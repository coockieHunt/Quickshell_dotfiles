import QtQuick
import QtQuick.Controls
import "../info"
import "../../services"
import "../../theme"

Item {
    id: root

    required property string path
    property var options: []
    property var defaultValue: ""

    readonly property real cardWidth: Math.min(160, width)
    implicitHeight: cardsFlow.implicitHeight

    Flow {
        id: cardsFlow
        readonly property int columns: root.options.length === 0 || root.cardWidth <= 0
            ? 0
            : Math.min(root.options.length, Math.max(1,
                Math.floor((root.width + spacing) / (root.cardWidth + spacing))))
        anchors.left: parent.left
        width: columns > 0 ? columns * root.cardWidth + (columns - 1) * spacing : 0
        height: implicitHeight
        spacing: 8

        Repeater {
            model: root.options

            delegate: Button {
                id: card

                required property var modelData
                readonly property bool selected:
                    ConfigStore.val(root.path, root.defaultValue) === modelData.value

                width: root.cardWidth
                height: Math.max(116, 90 + cardLabel.implicitHeight)
                padding: 6
                hoverEnabled: true
                onClicked: ConfigStore.setVal(root.path, modelData.value)

                background: Rectangle {
                    radius: Theme.cornerRadius
                    color: card.hovered && !card.selected ? Theme.buttonHover : Theme.componentSurface
                    border.width: card.selected ? 2 : 1
                    border.color: card.selected || card.hovered || card.activeFocus
                        ? Theme.accent : Theme.componentBorder

                    Behavior on color { ColorAnimation { duration: AnimationService.duration(120) } }
                    Behavior on border.color { ColorAnimation { duration: AnimationService.duration(120) } }
                }

                contentItem: Column {
                    spacing: 6

                    SkeletonPreview {
                        width: parent.width
                        height: 72
                        shapes: card.modelData.shapes
                    }

                    Text {
                        id: cardLabel
                        width: parent.width
                        text: card.modelData.label
                        color: card.selected ? Theme.accent : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: card.selected
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
