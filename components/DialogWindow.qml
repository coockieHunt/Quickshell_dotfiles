import Quickshell
import Quickshell.Wayland
import QtQuick
import "../theme"

PanelWindow {
    id: root

    visible: false
    property int dialogWidth: 620
    property int dialogHeight: 500
    property string waylandNamespace: "quickshell-dialog"
    default property alias content: contentContainer.data

    signal dismissed()

    function close() {
        visible = false
        dismissed()
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: root.waylandNamespace
    WlrLayershell.keyboardFocus: root.visible
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    ModalBackdrop {
        anchors.fill: parent
        onDismissed: root.close()
        shown: root.visible
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(root.dialogWidth, parent.width - Theme.margin * 2)
        height: Math.min(root.dialogHeight, parent.height - Theme.margin * 2)
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder
        clip: true

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: contentContainer
            anchors.fill: parent
        }
    }
}