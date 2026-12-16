import QtQuick
import QtQuick.Controls
import "../../services"
import "../../theme"

Item {
    id: root

    required property string path

    readonly property var positions: [
        { value: "top-left", label: I18n.t("Haut gauche"), x: 0.08, y: 0.14 },
        { value: "center", label: I18n.t("Haut centre"), x: 0.5, y: 0.14 },
        { value: "top-right", label: I18n.t("Haut droite"), x: 0.92, y: 0.14 },
        { value: "bottom-left", label: I18n.t("Bas gauche"), x: 0.08, y: 0.86 },
        { value: "bottom-right", label: I18n.t("Bas droite"), x: 0.92, y: 0.86 }
    ]
    readonly property string currentPosition: ConfigStore.val(path, "top-right")
    readonly property real previewWidth: Math.min(width, 360)
    readonly property real previewHeight: previewWidth * 0.5625

    implicitWidth: 360
    implicitHeight: previewHeight + selectedLabel.implicitHeight + 12

    Rectangle {
        id: screenPreview

        anchors.horizontalCenter: parent.horizontalCenter
        width: root.previewWidth
        height: root.previewHeight
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder

        Text {
            anchors.centerIn: parent
            text: I18n.t("ÉCRAN")
            color: Theme.text
            opacity: 0.35
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.bold: true
        }

        Repeater {
            model: root.positions

            delegate: Item {
                id: positionPoint

                required property var modelData

                width: 24
                height: 24
                x: screenPreview.width * modelData.x - width / 2
                y: screenPreview.height * modelData.y - height / 2

                Rectangle {
                    anchors.centerIn: parent
                    width: positionPoint.modelData.value === root.currentPosition ? 18 : 12
                    height: width
                    radius: width / 2
                    color: positionPoint.modelData.value === root.currentPosition
                        ? Theme.accent : Theme.componentSurface
                    border.width: 2
                    border.color: positionPoint.modelData.value === root.currentPosition
                        ? Theme.accent : Theme.text

                    Behavior on width { NumberAnimation { duration: AnimationService.duration(100) } }
                    Behavior on color { ColorAnimation { duration: AnimationService.duration(100) } }
                }

                MouseArea {
                    id: pointMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ConfigStore.setVal(root.path, positionPoint.modelData.value)
                }

                ToolTip.visible: pointMouse.containsMouse
                ToolTip.text: positionPoint.modelData.label
            }
        }
    }

    Text {
        id: selectedLabel

        anchors {
            top: screenPreview.bottom
            topMargin: 8
            horizontalCenter: parent.horizontalCenter
        }
        text: {
            const selected = root.positions.find(
                position => position.value === root.currentPosition
            )
            return selected ? selected.label : I18n.t("Position non définie")
        }
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }
}
