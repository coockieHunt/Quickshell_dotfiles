import QtQuick
import Quickshell.Hyprland
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var workspace

    property bool specialOpen: false
    property string specialLabel: ""

    readonly property bool active: root.workspace.focused
    readonly property bool occupied: root.workspace.occupied !== undefined
        ? root.workspace.occupied : false

    readonly property bool showSpecial: root.specialOpen && root.active
    readonly property bool showHidden: !root.specialOpen
        && root.workspace.id === Theme.hiddenWorkspaceId
        && root.workspace.monitor?.activeWorkspace?.id === root.workspace.id
    readonly property bool hidden: root.specialOpen
        ? !root.active
        : root.workspace.monitor?.activeWorkspace?.id === Theme.hiddenWorkspaceId
            && root.workspace.id !== Theme.hiddenWorkspaceId

    readonly property bool showNumber: !root.hidden && !root.showSpecial && !root.showHidden
        && (root.active || mouse.containsMouse || Theme.workspaceShowInactive)

    readonly property bool showDot: !root.hidden && !root.showSpecial
        && !root.showHidden && !root.showNumber

    implicitWidth: root.showSpecial || root.showHidden ? specialText.implicitWidth + 20
        : root.hidden ? 0
        : root.active ? Theme.workspaceSize * 1.4
        : 14
    implicitHeight: Theme.workspaceSize
    width: implicitWidth
    height: implicitHeight
    visible: width > 0
    clip: true

    Behavior on width { NumberAnimation { duration: AnimationService.duration(140); easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: Theme.workspaceSize * 0.8
        radius: height / 2
        color: root.active || root.showHidden ? Theme.accent : "transparent"

        Behavior on color { ColorAnimation { duration: AnimationService.duration(140) } }
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.occupied ? 6 : 4
        height: width
        radius: width / 2
        visible: root.showDot
        color: Theme.text
        opacity: root.occupied ? 0.85 : 0.4
    }

    Text {
        anchors.centerIn: parent
        text: root.workspace.id
        visible: root.showNumber
        color: root.active ? Theme.textOnAccent : Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        font.weight: root.active ? Font.DemiBold : Font.Normal
        opacity: (root.active || mouse.containsMouse) ? 1.0 : 0.9
    }

    Text {
        id: specialText
        anchors.centerIn: parent
        text: root.showSpecial ? root.specialLabel.toUpperCase() : "HIDDEN"
        visible: root.showSpecial || root.showHidden
        color: Theme.textOnAccent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        font.weight: Font.Bold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.showSpecial)
                Hyprland.dispatch("togglespecialworkspace " + root.specialLabel)
            else
                root.workspace.activate()
        }
    }
}