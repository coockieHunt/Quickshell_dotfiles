import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    property bool active: false
    property var targetScreen: null
    property color tint: Qt.rgba(0, 0, 0, 0.55)


    signal dismissed()

    screen: targetScreen
    visible: active && targetScreen !== null
    color: tint
    exclusionMode: ExclusionMode.Ignore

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
