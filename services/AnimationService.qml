pragma Singleton
import QtQuick
import "../theme"

// Animation service: manages animation durations based on Theme.animationMode
// Modes: disabled (0ms), normal (280ms), long (420ms)
// Used by Bar.qml for smooth slide-in/out animations
QtObject {
    id: root
    property int barShowDuration: calculateShowDuration()
    property int barHideDuration: calculateHideDuration()

    function calculateShowDuration() {
        let duration
        switch(Theme.animationMode) {
            case "disabled": duration = 0; break
            case "long": duration = 420; break
            case "normal":
            default: duration = 280; break
        }
        return duration
    }

    function calculateHideDuration() {
        switch(Theme.animationMode) {
            case "disabled": return 0
            case "long": return 280
            case "normal":
            default: return 220
        }
    }

    Component.onCompleted: {
        Theme.animationModeChanged.connect(function() {
            root.barShowDuration = root.calculateShowDuration()
            root.barHideDuration = root.calculateHideDuration()
        })
    }
}
