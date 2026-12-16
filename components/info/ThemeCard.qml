import QtQuick
import "../../services"
import "../../theme"

Rectangle {
    id: root

    required property string themeName
    property color accentColor: Theme.accent
    property color previewBackgroundColor: Theme.bg
    property color previewSurfaceColor: Theme.surface
    property color previewTextOnAccent: Theme.textOnAccent
    property bool selected: false
    signal themeSelected()

    implicitWidth: 152
    implicitHeight: 116
    radius: Theme.cornerRadius
    color: root.previewSurfaceColor
    border.width: selected ? 2 : 1
    border.color: selected || mouseArea.containsMouse
                  ? root.accentColor
                  : Theme.componentBorder

    Item {
        id: preview
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 6
        }
        height: parent.height - footer.height - 12

        Rectangle {
            anchors.fill: parent
            radius: Theme.cornerRadius
            color: root.previewBackgroundColor
            border.width: 1
            border.color: Qt.rgba(
                root.accentColor.r,
                root.accentColor.g,
                root.accentColor.b,
                0.18
            )
        }

        Rectangle {
            anchors { top: parent.top; left: parent.left; right: parent.right
                      leftMargin: 2; rightMargin: 2 }
            height: 6
            radius: 2
            color: root.accentColor
            opacity: 0.85
        }

        Row {
            id: contentPreview
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom
                leftMargin: 6
                rightMargin: 6
                topMargin: 14
                bottomMargin: 5
            }
            spacing: 5

            Rectangle {
                width: (contentPreview.width - contentPreview.spacing) * 0.64
                height: contentPreview.height * 0.72
                anchors.verticalCenter: parent.verticalCenter
                radius: Theme.cornerRadius - 2
                color: root.previewSurfaceColor

                Column {
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 4

                    Rectangle {
                        width: parent.width * 0.46
                        height: 3
                        radius: 2
                        color: root.accentColor
                    }
                    Rectangle {
                        width: parent.width * 0.82
                        height: 3
                        radius: 2
                        color: root.previewTextOnAccent
                        opacity: 0.55
                    }
                    Rectangle {
                        width: parent.width * 0.62
                        height: 3
                        radius: 2
                        color: root.previewTextOnAccent
                        opacity: 0.35
                    }
                }
            }

            Column {
                width: (contentPreview.width - contentPreview.spacing) * 0.36
                height: contentPreview.height * 0.72
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Rectangle {
                    width: parent.width
                    height: parent.height * 0.58
                    radius: Theme.cornerRadius - 2
                    color: root.accentColor
                    opacity: 0.85
                }
                Rectangle {
                    width: parent.width * 0.72
                    height: 3
                    radius: 2
                    color: root.previewTextOnAccent
                    opacity: 0.45
                }
            }
        }
    }

    Rectangle {
        id: footer
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 4
            rightMargin: 4
            bottomMargin: 3
        }
        height: 29
        radius: 2
        color: root.previewBackgroundColor

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            height: 1
            color: root.accentColor
            opacity: root.selected || mouseArea.containsMouse ? 0.9 : 0.45
        }

        Text {
            anchors.centerIn: parent
            text: root.themeName
            color: root.accentColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 1
            font.weight: Font.Bold
            elide: Text.ElideRight
            width: parent.width - 6
            horizontalAlignment: Text.AlignHCenter
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.themeSelected()
    }

    Behavior on border.color { ColorAnimation { duration: AnimationService.duration(150) } }
    Behavior on scale { NumberAnimation { duration: AnimationService.duration(100) } }

    scale: mouseArea.pressed ? 0.96 : 1.0
}
