pragma Singleton
import QtQuick
import "../theme"

QtObject {
    id: root
    property int barShowDuration: calculateShowDuration()
    property int barHideDuration: calculateHideDuration()

    function calculateShowDuration() {
        switch(Theme.animationMode) {
            case "disabled": return 0
            case "long": return 420
            case "custom": return Theme.animationDuration
            case "normal":
            default: return 280
        }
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
