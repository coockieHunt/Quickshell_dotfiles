import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "panels/apps"
import "panels/controls"
import "panels/controls/ControlCenter"
import "panels/desktop"
import "panels/notifications"
import "services"
import "panels/shell"
import "./theme"




Scope {
    id: root

    Process {
        id: bootWallpaper
        command: ["sh", "-c",
            "rm -f ~/.cache/quickshell-theme-colors.json; " +
            "\"$1\" --scheme \"$2\" random > /tmp/qs-boot.log 2>&1",
            "sh", Theme.wallpaperScript, Theme.matugenScheme]
        running: false
    }

    Timer {
        interval: 1
        repeat: false
        running: Theme.configRevision > 0
        onTriggered: {
            if (Theme.randomWallpaperOnStartup)
                bootWallpaper.running = true
        }
    }

    property bool barVisible: true
    LoadingScreen {}
    Wallpaper {}
    DriftBackdrop {}
    LockScreen { id: lockscreen }
    HiddenWindows { id: hiddenWindows }
    LockScreenService {
        lockScreen: lockscreen
        timeout: Theme.autoLockTimeoutMinutes * 60
        autoLockEnabled: Theme.autoLockEnabled
        autoSleepEnabled: Theme.autoSleepEnabled
        sleepTimeout: Theme.autoSleepTimeoutMinutes * 60
        sleepAction: Theme.autoSleepAction
    }
    Launcher {
        id: launcher
        onSettingsRequested: pageKey => configEditor.openPage(pageKey, launcher)
    }
    WallpaperPicker { id: picker }
    ClipboardHistory {}
    ScreenshotDialog { id: screenshotDialog }
    ConfigEditor {
        id: configEditor
        controller: mainController
        wallpaperPicker: picker
    }
    PowerMenu { id: powerMenu }
    Macro { id: macro }
    RecordingService { id: recording }
    Watchers {}
    Controller {
        id: mainController
        performanceControl: bar.performanceSource
        macroControl: macro
        recordingControl: recording
        onScreenshotRequested: screenshotDialog.toggle()
    }
    Network {
        id: networkWindow
        networkService: mainController.networkService
        onManagerRequested: bar.popupManager(Theme.wifiApplication)
    }
    NotificationController {
        id: notificationBackend
    }
    OSD { deviceInfo: mainController.deviceInfo }

    GlobalShortcut {
        name: "closeActiveWindow"
        description: I18n.t("Fermer la fenêtre active")
        onPressed: {
            if (!ModalService.modalActive)
                Hyprland.dispatch("hl.dsp.window.close()")
        }
    }

    GlobalShortcut {
        name: "hideActiveWindow"
        description: I18n.t("Cacher la fenêtre active")
        onPressed: {
            if (!ModalService.modalActive)
                Hyprland.dispatch('hl.dsp.window.move({ workspace = "special:'
                    + Theme.hiddenWorkspaceName + '", follow = false })')
        }
    }

    GlobalShortcut {
        name: "showHiddenWorkspace"
        description: I18n.t("Aller au workspace des fenêtres cachées")
        onPressed: {
            if (!ModalService.modalActive)
                Hyprland.dispatch('hl.dsp.workspace.toggle_special("'
                    + Theme.hiddenWorkspaceName + '")')
        }
    }

    Bar {
        id: bar
        barVisible: root.barVisible && !mainController.panelOpen
        launcherControl: launcher
        hiddenWindowsControl: hiddenWindows
        wallpaperPicker: picker
        controller: mainController
        networkWindow: networkWindow
        notificationController: notificationBackend
        recordingControl: recording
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

    IpcHandler {
        target: "macro"
        function toggle(): void { macro.panelOpen = !macro.panelOpen }
    }

    IpcHandler {
        target: "notifications"
        function colorCopied(color: string): void {
            NotificationService.notify("colorCopied", { color: color })
        }
        function screenshotSaved(path: string): void {
            NotificationService.notify("screenshotSaved", { path: path }, path)
        }
        function screenshotDirectoryFailed(): void {
            NotificationService.notify("screenshotDirectoryFailed")
        }
    }

    IpcHandler {
        target: "hidden"
        function toggle(): void { hiddenWindows.shown = !hiddenWindows.shown }
    }
}
