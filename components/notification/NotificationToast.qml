import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import "../../services"
import "../../theme"

Rectangle {
    id: root

    required property var notification

    property bool compact_notify: Theme.notificationCompact

    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property string iconSource: notification.image !== ""
        ? notification.image
        : (notification.appIcon !== "" ? Quickshell.iconPath(notification.appIcon, true) : "")

    readonly property int timeout: 5000
    readonly property int pad: compact_notify ? Math.round(Theme.margin / 2) : Theme.margin

    height: content.implicitHeight + pad * 2
    radius: Theme.cornerRadius
    color: Theme.componentBackground
    border.width: 2
    border.color: critical ? Theme.danger : (hover.hovered ? Theme.accent : Theme.componentBorder)
    clip: true

    Behavior on border.color { ColorAnimation { duration: AnimationService.duration(150) } }

    opacity: 0
    transform: Translate { id: slide; x: 30 }
    Component.onCompleted: appear.start()

    ParallelAnimation {
        id: appear
        NumberAnimation { target: root; property: "opacity"; to: 1; duration: AnimationService.duration(200); easing.type: Easing.OutCubic }
        NumberAnimation { target: slide; property: "x"; to: 0; duration: AnimationService.duration(250); easing.type: Easing.OutCubic }
    }

    NumberAnimation {
        id: countdown
        target: progress
        property: "width"
        from: root.width
        to: 0
        duration: root.timeout
        running: !root.critical && !hover.hovered
        onFinished: root.notification.dismiss()
    }

    HoverHandler { id: hover }

    Row {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.pad
        }
        spacing: root.pad

        Image {
            id: icon
            readonly property int size: root.compact_notify ? 24 : 40
            visible: root.iconSource !== ""
            width: visible ? size : 0
            height: size
            source: root.iconSource
            sourceSize: Qt.size(size * 2, size * 2)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
        }

        Column {
            width: parent.width - (icon.visible ? icon.width + parent.spacing : 0)
            spacing: root.compact_notify ? 2 : 4

            Item {
                visible: !root.compact_notify
                width: parent.width
                height: Math.max(appName.implicitHeight, closeBtn.implicitHeight)

                Text {
                    id: appName
                    anchors {
                        left: parent.left
                        right: parent.right
                        rightMargin: closeBtn.width + 8
                        verticalCenter: parent.verticalCenter
                    }
                    text: root.notification.appName
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 3
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 0.8
                    elide: Text.ElideRight
                }
            }

            Text {
                width: parent.width - (root.compact_notify ? closeBtn.width + 8 : 0)
                text: root.notification.summary
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: root.compact_notify ? Theme.fontSize - 1 : Theme.fontSize
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: root.compact_notify ? 1 : 2
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            NotificationBody {
                width: parent.width
                notification: root.notification
                maximumLineCount: root.compact_notify ? 1 : 4
            }

            Flow {
                width: parent.width
                spacing: 6
                visible: !root.compact_notify && root.notification.actions.length > 0

                Repeater {
                    model: root.notification.actions

                    Rectangle {
                        required property var modelData
                        width: actionText.implicitWidth + 16
                        height: actionText.implicitHeight + 8
                        radius: Theme.cornerRadius / 2
                        color: actionArea.containsMouse ? Theme.accent : "transparent"
                        border.width: 1
                        border.color: Theme.accent

                        Text {
                            id: actionText
                            anchors.centerIn: parent
                            text: parent.modelData.text
                            color: actionArea.containsMouse ? Theme.componentBackground : Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }

                        MouseArea {
                            id: actionArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: parent.modelData.invoke()
                        }
                    }
                }
            }
        }
    }

    Text {
        id: closeBtn
        anchors {
            top: parent.top
            right: parent.right
            topMargin: root.pad
            rightMargin: root.pad
        }
        text: "✕"
        color: closeArea.containsMouse ? Theme.danger : Theme.text
        opacity: closeArea.containsMouse ? 1 : 0.6
        font.pixelSize: root.compact_notify ? Theme.fontSize : Theme.fontSize + 6
        font.bold: true

        Behavior on color { ColorAnimation { duration: AnimationService.duration(120) } }
        Behavior on opacity { NumberAnimation { duration: AnimationService.duration(120) } }

        MouseArea {
            id: closeArea
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.notification.dismiss()
        }
    }

    Rectangle {
        id: progress
        visible: !root.critical
        height: root.compact_notify ? 2 : 3
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: root.width
        color: Theme.accent
        opacity: 0.6
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: root.notification.dismiss()
    }
}