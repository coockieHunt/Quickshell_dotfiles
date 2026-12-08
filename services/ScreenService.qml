import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../theme"

QtObject {
    function pickScreen() {
        const screens = Quickshell.screens
        const wanted = Theme.settingsScreen

        if (screens.length === 0)
            return null

        if (wanted !== "focused" && wanted !== "primary") {
            const byName = screens.find(screen => screen.name === wanted)
            if (byName)
                return byName
        }

        if (wanted === "primary") {
            const primary = screens.find(screen => screen.x === 0 && screen.y === 0)
            return primary ?? screens[0]
        }

        const focusedName = Hyprland.focusedMonitor?.name
        const focused = screens.find(screen => screen.name === focusedName)

        return focused ?? screens[0]
    }
}
