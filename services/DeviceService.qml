import QtQuick
import Quickshell.Io

Item {
    id: root

    property string mode: "auto"
    property bool detectedDesktop: true
    readonly property bool hasDesktop: mode === "desktop"
        ? true
        : mode === "mobile" ? false : detectedDesktop

    Process {
        command: [
            "sh", "-c",
            "chassis_type=$(cat /sys/class/dmi/id/chassis_type 2>/dev/null); " +
            "case \"$chassis_type\" in 3|4|5|6|7|13|15|16|17|23|24|35|36) exit 0 ;; esac; " +
            "for d in /sys/class/power_supply/*; do " +
            "[ -r \"$d/type\" ] || continue; " +
            "[ \"$(cat \"$d/type\")\" = Battery ] || continue; " +
            "case \"$(basename \"$d\")\" in hidpp_*) continue ;; esac; " +
            "exit 1; done; exit 0"
        ]
        running: true
        onExited: (exitCode, exitStatus) => {
            root.detectedDesktop = exitCode !== 1
        }
    }
}
