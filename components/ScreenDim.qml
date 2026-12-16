import Quickshell
import Quickshell.Wayland
import QtQuick
import "../services"

PanelWindow {
    id: root

    property bool active: false
    property var targetScreen: null
    property color tint: Qt.rgba(0, 0, 0, 0.55)
    property real reveal: 0

    signal dismissed()

    screen: targetScreen
    visible: active && targetScreen !== null
    color: Qt.rgba(tint.r, tint.g, tint.b, tint.a * reveal)
    exclusionMode: ExclusionMode.Ignore

    onActiveChanged: {
        revealAnimation.stop()
        reveal = 0
        if (active)
            revealAnimation.start()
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

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-screen-dim"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }
}
