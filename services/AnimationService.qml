pragma Singleton
import QtQuick
import "../theme"

QtObject {
    readonly property int showDuration: {
        switch (Theme.animationMode) {
            case "disabled": return 0
            case "short": return 160
            case "long": return 420
            default: return 280
        }
    }

    readonly property int hideDuration: {
        switch (Theme.animationMode) {
            case "disabled": return 0
            case "short": return 120
            case "long": return 280
            default: return 220
        }
    }

    function duration(normalDuration) {
        return Math.round(normalDuration * showDuration / 280)
    }
}
