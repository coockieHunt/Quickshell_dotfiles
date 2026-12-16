import Quickshell
import Quickshell.Wayland
import QtQuick
import "../services"
import "../theme"

PanelWindow {
    id: root

    visible: false
    property int dialogWidth: 620
    property int dialogHeight: 500
    property string waylandNamespace: "quickshell-dialog"
    property real reveal: 0
    default property alias content: contentContainer.data

    signal dismissed()

    function close() {
        dismissed()
        if (visible)
            visible = false
    }

    function updateAppearance() {
        revealAnimation.stop()
        reveal = 0
        if (visible)
            revealAnimation.start()
    }

    Component.onCompleted: updateAppearance()

    Connections {
        target: root
        function onVisibleChanged() { root.updateAppearance() }
    }

    NumberAnimation {
        id: revealAnimation
        target: root
        property: "reveal"
        from: 0
        to: 1
        duration: AnimationService.showDuration
        easing.type: Easing.OutCubic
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
        id: dialogCard

        anchors.centerIn: parent
        width: Math.min(root.dialogWidth, parent.width - Theme.margin * 2)
        height: Math.min(root.dialogHeight, parent.height - Theme.margin * 2)
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder
        clip: true
        transform: Translate {
            y: -(1 - root.reveal) * (root.height + dialogCard.height) / 2
        }

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: contentContainer
            anchors.fill: parent
        }
    }
}