pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    JsoncParser { id: jsoncParser }
    ThemeValidator { id: themeValidator }
    ConfigValidator { id: configValidator }

    property bool themeReady: false
    property bool splashDone: false
    property bool minTimeElapsed: false

    property bool useWallpaperColors: true
    property bool reduceBackGroundAccent: false

    property color bg: Qt.rgba(0.157, 0.157, 0.157, 0.88)
    readonly property real backgroundOpacity: 0.88
    property color surface: "#3c3836"
    property color text: "#ebdbb2"
    property color accent: "#fabd2f"
    property color textOnAccent: "#282828"
    property color buttonHover: "#504945"
    property color danger: "#fb4934"

    property real cornerRadius: 2
    property bool accentBorders: true

    property bool superHighlightEnabled: true
    property string superHighlightVar: "superHeld"

    property string settingsScreen: "focused"

    readonly property color componentBackground: root.bg
    readonly property color componentSurface: root.surface
    readonly property color componentBorder: root.accentBorders
        ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
        : root.buttonHover

    property int statsRefreshSeconds: 2
    property int networkRefreshSeconds: 20
    property int performanceStatsRefreshSeconds: 1
    property int performanceProcessRefreshSeconds: 5
    property int performanceTemperatureRefreshSeconds: 10

    property bool batteryPerformanceFallbackEnabled: true
    property int batteryPerformanceFallbackThresholdPercent: 20
    property string batteryFallbackProfile: "balanced"
    property string deviceMode: "auto"

    property var tlpChargeModes: ({
        deplacement: { start: 0, stop: 95 },
        safe: { start: 75, stop: 80 }
    })

    property bool reduceBrightnessInEco: true
    property string controlPanelDefaultMode: "control"
    property string launcherSearchUrl: "https://duckduckgo.com/?q={query}"

    property var weather: ({
        enabled: true,
        latitude: 48.8566,
        longitude: 2.3522,
        refreshMinutes: 30
    })

    property string wifiApplication: "nm-connection-editor"
    property string barWifiRightClick: "toggle"
    property string bluetoothApplication: "blueman-manager"
    property string barBluetoothRightClick: "toggle"
    property string fileManagerApplication: "dolphin"
    property string textEditorApplication: "kate"

    property bool toggleFloating: true
    property bool snapOnDrag: true
    property bool snapCorners: true

    readonly property string configFilePath: Quickshell.env("HOME")
        + "/.config/quickshell/config/config.jsonc"
    readonly property string scriptsDir: Quickshell.env("HOME")
        + "/.config/quickshell/scripts"
    readonly property string powerProfileScript: scriptsDir + "/tlp-power-profile.sh"
    readonly property string wallpaperScript: scriptsDir + "/wallpaper-apply.sh"
    readonly property string openUserAppsScript: scriptsDir + "/open-apps-folder.sh"

    property var ecoSettings: ({
        ecoVolume: 30,
        ecoBrightness: 30,
        normalVolume: 60,
        normalBrightness: 100
    })

    property var wallpaperPaletteLabels: ({
        background: "Fond",
        surface: "Surface",
        primary: "Primaire",
        secondary: "Secondaire",
        tertiary: "Tertiaire"
    })

    property string soundDir: "/usr/share/sounds/freedesktop/stereo"
    property string soundExt: "oga"
    property var sounds: ({
        plug: "power-plug",
        unplug: "power-unplug",
        batteryLow: "battery-low",
        usbAdd: "device-added",
        usbRemove: "device-removed"
    })

    property int configRevision: 0

    property string wallpaper: ""
    property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/wallpapers"
    property string keybindingFile:
        Quickshell.env("HOME") + "/.config/hypr/keybinding.lua"

    readonly property int barHeight: 30
    readonly property int dropdownGap: 6
    readonly property int margin: 12
    readonly property int spacing: 8
    readonly property int workspaceSize: 20
    readonly property int buttonSize: 20

    property string fontFamily: "sans-serif"
    property string monoFont: "monospace"
    property int fontSize: 13
    property string iconFont: "Material Symbols Rounded"
    property string brandFont: "JetBrainsMono Nerd Font"
    property string archLogo: "\uf303"
    property int iconSize: 16

    property bool workspaceShowInactive: false

    function soundPath(event) {
        const name = root.sounds[event]
        if (!name)
            return ""

        if (name.startsWith("/"))
            return name

        return root.soundDir.replace(/\/+$/, "") + "/" + name + "." + root.soundExt
    }

    function isValidTheme(theme) {
        return themeValidator.isValidTheme(theme)
    }

    function applyThemeColors(theme) {
        if (!isValidTheme(theme)) {
            console.warn(
                "Thème invalide : les couleurs doivent être au format hexadécimal à 6 chiffres"
            )
            return false
        }

        const bgColor = Qt.color(theme.bg)
        const surfaceColor = Qt.color(theme.surface)

        if (root.reduceBackGroundAccent && root.useWallpaperColors) {
            // Assombrit les couleurs tout en gardant une légère teinte du thème.
            const tint = 0.12

            root.bg = Qt.rgba(
                bgColor.r * tint,
                bgColor.g * tint,
                bgColor.b * tint,
                root.backgroundOpacity
            )

            root.surface = Qt.rgba(
                Math.min(1.0, surfaceColor.r * 0.2 + 0.04),
                Math.min(1.0, surfaceColor.g * 0.2 + 0.04),
                Math.min(1.0, surfaceColor.b * 0.2 + 0.04),
                1.0
            )
        } else {
            root.bg = Qt.rgba(
                bgColor.r,
                bgColor.g,
                bgColor.b,
                root.backgroundOpacity
            )
            root.surface = theme.surface
        }

        root.text = theme.text
        root.accent = theme.accent
        root.textOnAccent = theme.textOnAccent
        root.buttonHover = theme.buttonHover

        const activeBorder = theme.accent.replace("#", "")
        const inactiveBorder = theme.buttonHover.replace("#", "")

        Quickshell.execDetached([
            "hyprctl",
            "eval",
            `hl.config({ general = { col = { active_border = "rgb(${activeBorder})", inactive_border = "rgb(${inactiveBorder})" } } })`
        ])

        return true
    }

    function previewThemeOptions(theme) {
        if (!isValidTheme(theme))
            return false

        root.useWallpaperColors =
            typeof theme.useWallpaperColors === "boolean"
                ? theme.useWallpaperColors
                : true
        root.reduceBackGroundAccent =
            typeof theme.reduceBackGroundAccent === "boolean"
                ? theme.reduceBackGroundAccent
                : false

        if (root.useWallpaperColors)
            colorsFile.reload()
        else
            root.applyThemeColors(theme)

        return true
    }

    function applyConfig(config, c) {
        const ui = config.ui
        const controlPanel = config.controlPanel
        const performance = config.performance
        const powerProfile = config.powerProfile
        const device = config.device
        const panel = config.panel || config.bar
        const wifiPanel = panel?.wifi
        const bluetoothPanel = panel?.bluetooth
        const apps = config.apps
        const launcher = config.launcher
        const watchers = config.watchers
        const fonts = config.fonts
        const superCfg = config.superHighlight
        const display = config.display

        root.settingsScreen =
            typeof display?.settingsScreen === "string"
                ? display.settingsScreen
                : "focused"

        const wasWallpaper = root.useWallpaperColors
        const wasReducedBackgroundAccent = root.reduceBackGroundAccent
        root.useWallpaperColors =
            typeof c.useWallpaperColors === "boolean" ? c.useWallpaperColors : true

        root.reduceBackGroundAccent =
            typeof c.reduceBackGroundAccent === "boolean"
                ? c.reduceBackGroundAccent
                : false

        if (!root.useWallpaperColors) {
            root.applyThemeColors(c)

            if (!root.themeReady) {
                root.themeReady = true
                settleTimer.start()
            }
        } else if (!root.themeReady) {
            root.applyThemeColors(c)
        } else if (
            !wasWallpaper
            || wasReducedBackgroundAccent !== root.reduceBackGroundAccent
        ) {
            colorsFile.reload()
        }

        root.cornerRadius = ui.cornerRadius
        root.accentBorders = ui.accentBorders

        root.performanceStatsRefreshSeconds = performance.statsRefreshSeconds
        root.performanceProcessRefreshSeconds = performance.processRefreshSeconds
        root.performanceTemperatureRefreshSeconds =
            performance.temperatureRefreshSeconds

        root.batteryPerformanceFallbackEnabled =
            powerProfile.batteryFallbackEnabled
        root.batteryPerformanceFallbackThresholdPercent =
            powerProfile.batteryFallbackThresholdPercent
        root.batteryFallbackProfile = powerProfile.batteryFallbackProfile
        root.tlpChargeModes = powerProfile.tlpChargeModes || root.tlpChargeModes
        root.reduceBrightnessInEco = powerProfile.reduceBrightnessInEco
        root.deviceMode = device?.mode || "auto"

        root.controlPanelDefaultMode =
            controlPanel.defaultMode === "notifications"
                ? "control"
                : controlPanel.defaultMode

        if (launcher)
            root.launcherSearchUrl = launcher.searchUrl

        root.weather = config.weather || {
            enabled: true,
            latitude: 48.8566,
            longitude: 2.3522,
            refreshMinutes: 30
        }

        if (watchers) {
            root.soundDir = watchers.soundDir.startsWith("~/")
                ? Quickshell.env("HOME") + watchers.soundDir.slice(1)
                : watchers.soundDir
            root.soundExt = watchers.soundExt.replace(/^\./, "")
            root.sounds = watchers.sounds
        }

        root.wifiApplication =
            apps?.wifi || wifiPanel?.application || "nm-connection-editor"
        root.barWifiRightClick = wifiPanel?.rightClick || "toggle"

        root.bluetoothApplication =
            apps?.bluetooth || bluetoothPanel?.application || "blueman-manager"
        root.barBluetoothRightClick =
            bluetoothPanel?.rightClick || "toggle"

        root.fileManagerApplication = apps?.fileManager || "dolphin"
        root.textEditorApplication = apps?.textEditor || "kate"

        const wallpaperDirectory =
            config.wallpaper?.directory || "~/Pictures/wallpapers"
        root.wallpaperDir = wallpaperDirectory.startsWith("~/")
            ? Quickshell.env("HOME") + wallpaperDirectory.slice(1)
            : wallpaperDirectory

        const keybindingPath =
            config.keybindings?.file || "~/.config/hypr/keybinding.lua"
        root.keybindingFile = keybindingPath.startsWith("~/")
            ? Quickshell.env("HOME") + keybindingPath.slice(1)
            : keybindingPath

        root.ecoSettings = config.eco
        root.wallpaperPaletteLabels = config.wallpaperPaletteLabels

        root.fontFamily = fonts?.text || "sans-serif"
        root.monoFont = fonts?.mono || "monospace"
        root.iconFont = fonts?.icons || "Material Symbols Rounded"
        root.brandFont = fonts?.brand || "JetBrainsMono Nerd Font"
        root.archLogo = fonts?.logo || "\uf303"
        root.fontSize = fonts?.textSize || 13
        root.iconSize = fonts?.iconSize || 16

        root.superHighlightEnabled =
            typeof superCfg?.enabled === "boolean" ? superCfg.enabled : true
        root.superHighlightVar =
            (typeof superCfg?.var === "string"
                && /^[A-Za-z0-9_]+$/.test(superCfg.var))
                ? superCfg.var
                : "superHeld"

        const floatingWindows = config.floatingWindows
        root.toggleFloating =
            typeof floatingWindows?.toggleFloating === "boolean"
                ? floatingWindows.toggleFloating
                : (typeof config.toggleFloating === "boolean"
                    ? config.toggleFloating
                    : true)
        root.snapOnDrag =
            typeof floatingWindows?.snapOnDrag === "boolean"
                ? floatingWindows.snapOnDrag
                : true
        root.snapCorners =
            typeof floatingWindows?.snapCorners === "boolean"
                ? floatingWindows.snapCorners
                : true

        root.workspaceShowInactive =
            typeof config.workspaceIndicator?.showInactive === "boolean"
                ? config.workspaceIndicator.showInactive
                : false

        root.configRevision++
    }

    FileView {
        id: configFile
        path: root.configFilePath
        watchChanges: true

        onFileChanged: reload()

        onLoaded: {
            try {
                const config = jsoncParser.parse(text())
                const c = config.theme

                if (!themeValidator.isValidTheme(c)) {
                    console.warn("config.jsonc: theme absent or invalid")
                    return
                }

                if (!configValidator.validate(config, root)) {
                    console.warn(
                        "config.jsonc: invalid or missing configuration values"
                    )
                    return
                }

                root.applyConfig(config, c)

                if (!root.useWallpaperColors && !root.themeReady) {
                    root.themeReady = true
                    settleTimer.start()
                }
            } catch (error) {
                console.warn("Failed to load config.jsonc:", error)
            }
        }
    }

    Timer {
        id: settleTimer
        interval: 200

        onTriggered: {
            if (root.minTimeElapsed)
                root.splashDone = true
        }
    }

    Timer {
        running: true
        interval: 1200

        onTriggered: {
            root.minTimeElapsed = true

            if (root.themeReady && !settleTimer.running)
                root.splashDone = true
        }
    }

    Timer {
        running: true
        interval: 8000

        onTriggered: {
            root.themeReady = true
            root.splashDone = true
        }
    }

    FileView {
        id: colorsFile
        path: Quickshell.env("HOME") + "/.cache/quickshell-theme-colors.json"
        watchChanges: true

        onFileChanged: reload()

        onLoaded: {
            if (!root.useWallpaperColors)
                return

            try {
                const loaded = root.applyThemeColors(JSON.parse(text()))

                if (loaded && !root.themeReady) {
                    root.themeReady = true
                    settleTimer.start()
                }
            } catch (error) {
                console.warn(
                    "Failed to load generated wallpaper colors:",
                    error
                )
            }
        }
    }

    Timer {
        running: !root.themeReady && root.useWallpaperColors
        repeat: true
        interval: 250

        onTriggered: colorsFile.reload()
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/qs-wallpaper"
        watchChanges: true

        onFileChanged: reload()
        onLoaded: root.wallpaper = text().trim()
    }
}
