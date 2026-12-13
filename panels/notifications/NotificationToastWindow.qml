import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../components/notification"
import "../../services"
import "../../theme"

PanelWindow {
    id: win

    required property var notifications
    readonly property string position:
        ConfigStore.val("notifications.position", Theme.notificationPosition)
    readonly property int positionMargin:
        Math.max(0, Math.min(100, Number(ConfigStore.val("notifications.margin", 16))))
    property bool placementReady: true

    visible: placementReady && notifications.values.length > 0

    anchors {
        top: position === "center" || position.startsWith("top-")
        bottom: position.startsWith("bottom-")
        left: position.endsWith("-left")
        right: position.endsWith("-right")
    }

    margins {
        top: position === "center" || position.startsWith("top-")
            ? Theme.barHeight + Theme.spacing + positionMargin : 0
        bottom: position.startsWith("bottom-") ? positionMargin : 0
        left: position.endsWith("-left") ? positionMargin : 0
        right: position.endsWith("-right") ? positionMargin : 0
    }

    implicitWidth: 360
    implicitHeight: stack.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "notifications"

    onPositionChanged: {
        placementReady = false
        placementTimer.restart()
    }

    Timer {
        id: placementTimer
        interval: 1
        onTriggered: win.placementReady = true
    }

    Column {
        id: stack
        width: parent.width
        spacing: Theme.spacing

        Repeater {
            model: win.notifications

            delegate: NotificationToast {
                required property var modelData
                width: stack.width
                notification: modelData
                compact_notify: ConfigStore.val("notifications.compact_notify", Theme.notificationCompact)
            }
        }
    }
}
