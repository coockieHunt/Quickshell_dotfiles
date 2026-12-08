pragma Singleton
import Quickshell

Singleton {
    id: root

    property int activeBackdropCount: 0
    readonly property bool modalActive: activeBackdropCount > 0

    function registerBackdrop() {
        activeBackdropCount++
    }

    function unregisterBackdrop() {
        if (activeBackdropCount > 0)
            activeBackdropCount--
        else
            console.warn("Attempted to close an unregistered modal backdrop.")
    }
}
