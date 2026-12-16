pragma Singleton
import QtQuick
import "../theme"

QtObject {
    id: root
    property int barShowDuration: calculateShowDuration()
    property int barHideDuration: calculateHideDuration()

    function calculateShowDuration() {
        let duration
        switch(Theme.animationMode) {
            case "disabled": duration = 0; break
            case "long": duration = 420; break
            case "custom": duration = Theme.animationDuration; break
            case "normal":
            default: duration = 280; break
        }
        return duration
    }

    function calculateHideDuration() {
        switch(Theme.animationMode) {
            case "disabled": return 0
            case "long": return 280
            case "custom": return Math.round(Theme.animationDuration * 0.8)
            case "normal":
            default: return 220
        }
    }

    Component.onCompleted: {
        Theme.animationModeChanged.connect(function() {
            root.barShowDuration = root.calculateShowDuration()
            root.barHideDuration = root.calculateHideDuration()
        })
        Theme.animationDurationChanged.connect(function() {
            root.barShowDuration = root.calculateShowDuration()
            root.barHideDuration = root.calculateHideDuration()
        })
    }
}
