import Quickshell
import Quickshell.Io
import "panels/apps"
import "panels/controls"
import "panels/controls/ControlCenter"
import "panels/desktop"
import "panels/notifications"
import "services"
import "panels/shell"


Scope {
    id: root
    property bool barVisible: true
    LoadingScreen {}
    Wallpaper {}
    DriftBackdrop {}
    Launcher { id: launcher }
    WallpaperPicker { id: picker }
    ConfigEditor {
        controller: mainController
    }
    PowerMenu { id: powerMenu }
    Macro { id: macro }
    Watchers {}
    Controller {
        id: mainController
        performanceControl: bar.performanceSource
        macroControl: macro
    }
    NotificationController {
        id: notificationBackend
        panelOpen: mainController.panelOpen
    }
    OSD { deviceInfo: mainController.deviceInfo }

    Bar {
        id: bar
        barVisible: root.barVisible && !mainController.panelOpen
        launcherControl: launcher
        wallpaperPicker: picker
        controller: mainController
        notificationController: notificationBackend
        onHideRequested: root.barVisible = false
    }

    FloatingSnapOverlay {
        id: floatingSnapOverlay
    }

    IpcHandler {
        target: "bar"
        function toggle(): void { root.barVisible = !root.barVisible }
        function show(): void { root.barVisible = true }
        function hide(): void { root.barVisible = false }
    }
}
