import QtQuick
import Quickshell.Hyprland
import "../../../../theme"

QtObject {
    id: root

    required property string screenName

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0 && w.monitor?.name === root.screenName
            && (w.id !== Theme.hiddenWorkspaceId
                || w.monitor?.activeWorkspace?.id === w.id))
        .sort((x, y) => x.id - y.id)

    property string specialName: ""
    readonly property bool specialOpen: specialName !== ""
    readonly property string specialLabel: specialName.replace("special:", "")

    property var _conn: Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name !== "activespecial")
                return;

            const [name, monitor] = event.parse(2);
            if (monitor === root.screenName)
                root.specialName = name;
        }
    }
}