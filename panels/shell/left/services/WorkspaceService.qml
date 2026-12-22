import QtQuick
import Quickshell.Hyprland
import "../../../../theme"

QtObject {
    id: root

    required property string screenName

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0 && w.monitor?.name === root.screenName)
        .sort((x, y) => x.id - y.id)
    readonly property int hiddenWindowCount: Hyprland.toplevels.values.filter(
        t => t.workspace && t.workspace.name === "special:" + Theme.hiddenWorkspaceName).length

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