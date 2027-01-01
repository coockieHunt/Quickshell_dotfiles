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

    readonly property var colorThemeOptions: [
        { label: "Gruvbox", value: "gruvbox" },
        { label: "Nord", value: "nord" },
        { label: "Dracula", value: "dracula" },
        { label: "Catppuccin Mocha", value: "catppuccin" },
        { label: "Tokyo Night", value: "tokyoNight" },
        { label: "Solarized Dark", value: "solarizedDark" },
        { label: "One Dark", value: "oneDark" },
        { label: "Everforest", value: "everforest" },
        { label: "Rosé Pine", value: "rosePine" },
        { label: "Kanagawa", value: "kanagawa" },
        { label: "Ayu Dark", value: "ayuDark" }
    ]

    readonly property var colorPalettes: ({
        gruvbox: {
            bg: "#282828",
            surface: "#3c3836",
            text: "#ebdbb2",
            accent: "#fabd2f",
            textOnAccent: "#282828",
            buttonHover: "#504945"
        },
        nord: {
            bg: "#2e3440",
            surface: "#3b4252",
            text: "#eceff4",
            accent: "#88c0d0",
            textOnAccent: "#2e3440",
            buttonHover: "#434c5e"
        },
        dracula: {
            bg: "#282a36",
            surface: "#343746",
            text: "#f8f8f2",
            accent: "#bd93f9",
            textOnAccent: "#282a36",
            buttonHover: "#44475a"
        },
        catppuccin: {
            bg: "#1e1e2e",
            surface: "#313244",
            text: "#cdd6f4",
            accent: "#cba6f7",
            textOnAccent: "#1e1e2e",
            buttonHover: "#45475a"
        },
        tokyoNight: {
            bg: "#1a1b26",
            surface: "#24283b",
            text: "#c0caf5",
            accent: "#7aa2f7",
            textOnAccent: "#1a1b26",
            buttonHover: "#414868"
        },
        solarizedDark: {
            bg: "#002b36",
            surface: "#073642",
            text: "#93a1a1",
            accent: "#268bd2",
            textOnAccent: "#fdf6e3",
            buttonHover: "#586e75"
        },
        oneDark: {
            bg: "#282c34",
            surface: "#21252b",
            text: "#abb2bf",
            accent: "#61afef",
            textOnAccent: "#282c34",
            buttonHover: "#3e4451"
        },
        everforest: {
            bg: "#2d353b",
            surface: "#343f44",
            text: "#d3c6aa",
            accent: "#a7c080",
            textOnAccent: "#2d353b",
            buttonHover: "#3d484d"
        },
        rosePine: {
            bg: "#191724",
            surface: "#1f1d2e",
            text: "#e0def4",
            accent: "#c4a7e7",
            textOnAccent: "#191724",
            buttonHover: "#26233a"
        },
        kanagawa: {
            bg: "#1f1f28",
            surface: "#2a2a37",
            text: "#dcd7ba",
            accent: "#7e9cd8",
            textOnAccent: "#1f1f28",
            buttonHover: "#363646"
        },
        ayuDark: {
            bg: "#0b0e14",
            surface: "#11151c",
            text: "#bfbdb6",
            accent: "#e6b450",
            textOnAccent: "#0b0e14",
            buttonHover: "#1c212b"
        }
    })

    property color bg: Qt.rgba(0.157, 0.157, 0.157, 0.88)
    readonly property real backgroundOpacity: 0.88
    property color surface: "#3c3836"
    property color text: "#ebdbb2"
    property color accent: "#fabd2f"
    property color textOnAccent: "#282828"
    property color buttonHover: "#504945"
    property color danger: "#fb4934"
    property color warning: "#fe8019"

    property real cornerRadius: 2
    property bool accentBorders: true
    property string barStyle: "islands"
    property string barLayout: "expanded"
    property string barScreens: "all"

    property bool superHighlightEnabled: true
    property string superHighlightVar: "superHeld"

    property string settingsScreen: "focused"
    property bool autoLockEnabled: true
    property int autoLockTimeoutMinutes: 20
    property bool lockScreenParticlesEnabled: true
    property bool autoSleepEnabled: false
    property int autoSleepTimeoutMinutes: 10
    property string autoSleepAction: "suspend"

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
    property bool criticalBatteryActionEnabled: true
    property int criticalBatteryThresholdPercent: 5
    property string criticalBatteryAction: "hibernate"
    property string deviceMode: "auto"

    property var tlpChargeModes: ({
        deplacement: { start: 0, stop: 95 },
        safe: { start: 75, stop: 80 }
    })

    property bool reduceBrightnessInEco: true
    property string controlPanelDefaultMode: "control"
    property string notificationPosition: "top-right"
    property bool notificationCompact: false
    property string launcherSearchUrl: "https://duckduckgo.com/?q={query}"
    property string launcherWebPrefix: "?"
    property string launcherTermPrefix: ">"
    property string launcherCalcPrefix: "="
    property string launcherEmojiPrefix: ":"
    property bool launcherDetailsByDefault: false
    property int launcherFloatingSizePercent: 80

    property var weather: ({
        enabled: true,
        latitude: 48.8566,
        longitude: 2.3522,
        refreshMinutes: 30
    })

    property string wifiApplication: "nmtui"
    property string barWifiRightClick: "toggle"
    property string bluetoothApplication: "bluetuith"
    property string barBluetoothRightClick: "toggle"
    property string barSoundRightClick: "toggle"
    property string soundManagerApplication: "wiremix"
    property string terminalApplication: "kitty"
    property string fileManagerApplication: "dolphin"
    property string textEditorApplication: "kate"

    property bool toggleFloating: true
    property bool snapOnDrag: true
    property bool snapCorners: true
    property bool snapIndicators: true
    property int hiddenWorkspaceId: 999
    readonly property string hiddenWorkspaceName: "hidden-" + hiddenWorkspaceId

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
    property string matugenScheme: "scheme-vibrant"
    property bool randomWallpaperOnStartup: true
    property string macrosFile:
        Quickshell.env("HOME") + "/.config/hypr/keybinding.lua"
    property string screenshotDirectory: ""
    property string recordingDirectory: Quickshell.env("HOME") + "/Videos/Recordings"
    property string recordingFormat: "mp4"
    property bool recordingSystemAudio: false
    property bool recordingMicrophone: false

    property int barHeight: 30
    property int spacing: 8
    readonly property int dropdownGap: 6
    readonly property int margin: 12
    readonly property int workspaceSize: 20
    readonly property int buttonSize: 20

    property string animationMode: "normal"

    property string fontFamily: "sans-serif"
    property string monoFont: "monospace"
    property int fontSize: 13
    property string iconFont: "Material Symbols Rounded"
    property string brandFont: "JetBrainsMono Nerd Font"
    property string archLogo: "\uf303"
    property int iconSize: 16

    property bool workspaceShowInactive: false
    property bool workspaceShowHiddenCount: true

    function resolveSoundPath(name, directory, extension) {
        if (!name)
            return ""

        if (name.startsWith("/"))
            return name

        const soundDirectory = directory.startsWith("~/")
            ? Quickshell.env("HOME") + directory.slice(1) : directory
        return soundDirectory.replace(/\/+$/, "") + "/" + name + "."
            + extension.replace(/^\./, "")
    }

    function soundPath(event) {
        return root.resolveSoundPath(root.sounds[event], root.soundDir, root.soundExt)
    }

    function isValidTheme(theme) {
        return themeValidator.isValidTheme(theme)
    }

    function applyThemeColors(theme) {
        if (!isValidTheme(theme)) {
            console.warn(
                "Invalid theme: colors must be 6-digit hexadecimal values"
            )
            return false
        }

        const bgColor = Qt.color(theme.bg)
        const surfaceColor = Qt.color(theme.surface)

        if (root.reduceBackGroundAccent && root.useWallpaperColors) {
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

    function applyConfig(config, c) {
        const ui = config.ui
        const controlPanel = config.controlPanel
        const performance = config.performance
        const powerProfile = config.powerProfile
        const device = config.device
        const panel = config.panel || config.bar
        const notifications = config.notifications
        const wifiPanel = panel?.wifi
        const bluetoothPanel = panel?.bluetooth
        const soundPanel = panel?.sound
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
        root.autoLockEnabled =
            typeof watchers?.autoLockEnabled === "boolean"
                ? watchers.autoLockEnabled
                : true
        root.autoLockTimeoutMinutes =
            Number.isInteger(watchers?.autoLockTimeoutMinutes)
                && watchers.autoLockTimeoutMinutes >= 1
                && watchers.autoLockTimeoutMinutes <= 2147483647
                ? watchers.autoLockTimeoutMinutes
                : 20
        root.lockScreenParticlesEnabled =
            typeof watchers?.lockScreenParticlesEnabled === "boolean"
                ? watchers.lockScreenParticlesEnabled
                : true
        root.autoSleepEnabled =
            typeof watchers?.autoSleepEnabled === "boolean"
                ? watchers.autoSleepEnabled
                : false
        root.autoSleepTimeoutMinutes =
            Number.isInteger(watchers?.autoSleepTimeoutMinutes)
                && watchers.autoSleepTimeoutMinutes >= 1
                && watchers.autoSleepTimeoutMinutes <= 2147483647
                ? watchers.autoSleepTimeoutMinutes
                : 10
        root.autoSleepAction =
            ["suspend", "hibernate"].includes(watchers?.autoSleepAction)
                ? watchers.autoSleepAction
                : "suspend"

        const wasWallpaper = root.useWallpaperColors
        const wasReducedBackgroundAccent = root.reduceBackGroundAccent
        root.useWallpaperColors = c.useWallpaperColors !== false
        root.reduceBackGroundAccent = root.useWallpaperColors
            && typeof c.reduceBackGroundAccent === "boolean"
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
        } else if (wasWallpaper
                   && wasReducedBackgroundAccent !== root.reduceBackGroundAccent) {
            colorsFile.reload()
        }

        root.cornerRadius = ui.cornerRadius
        root.accentBorders = ui.accentBorders
        root.barStyle = ui.barStyle ?? "islands"
        root.barLayout = ui.barLayout ?? "expanded"
        root.barScreens = ui.barScreens ?? "all"
        root.animationMode = ui.animationMode ?? "normal"

        root.performanceStatsRefreshSeconds = performance.statsRefreshSeconds
        root.performanceProcessRefreshSeconds = performance.processRefreshSeconds
        root.performanceTemperatureRefreshSeconds =
            performance.temperatureRefreshSeconds

        root.batteryPerformanceFallbackEnabled =
            powerProfile.batteryFallbackEnabled
        root.batteryPerformanceFallbackThresholdPercent =
            powerProfile.batteryFallbackThresholdPercent
        root.batteryFallbackProfile = powerProfile.batteryFallbackProfile
        root.criticalBatteryActionEnabled = powerProfile.criticalBatteryActionEnabled ?? true
        root.criticalBatteryThresholdPercent = powerProfile.criticalBatteryThresholdPercent ?? 5
        root.criticalBatteryAction = powerProfile.criticalBatteryAction ?? "hibernate"
        root.tlpChargeModes = powerProfile.tlpChargeModes || root.tlpChargeModes
        root.reduceBrightnessInEco = powerProfile.reduceBrightnessInEco
        root.deviceMode = device?.mode || "auto"

        root.controlPanelDefaultMode =
            controlPanel.defaultMode === "notifications"
                ? "control"
                : controlPanel.defaultMode
        root.notificationPosition = notifications?.position || "top-right"
        root.notificationCompact = notifications?.compact_notify ?? false
        root.launcherDetailsByDefault = launcher?.detailsByDefault ?? false
        root.launcherFloatingSizePercent = launcher?.floatingSizePercent ?? 80

        if (launcher) {
            root.launcherSearchUrl = launcher.searchUrl
            root.launcherWebPrefix = launcher.webPrefix ?? "?"
            root.launcherTermPrefix = launcher.termPrefix ?? ">"
            root.launcherCalcPrefix = launcher.calcPrefix ?? "="
            const configuredPrefixes = [
                root.launcherWebPrefix,
                root.launcherTermPrefix,
                root.launcherCalcPrefix
            ]
            const emojiPrefixFallback = [":", ";", "~", "^"].find(
                prefix => !configuredPrefixes.includes(prefix)
            )
            root.launcherEmojiPrefix = launcher.emojiPrefix ?? emojiPrefixFallback
        }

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
            apps?.wifi || wifiPanel?.application || "nmtui"
        root.barWifiRightClick = wifiPanel?.rightClick || "toggle"

        root.bluetoothApplication =
            apps?.bluetooth || bluetoothPanel?.application || "bluetuith"
        root.barBluetoothRightClick =
            bluetoothPanel?.rightClick || "toggle"
        root.barSoundRightClick = soundPanel?.rightClick || "toggle"

        root.terminalApplication = apps?.terminal || "kitty"
        root.fileManagerApplication = apps?.fileManager || "dolphin"
        root.soundManagerApplication = apps?.sound?.trim() || "wiremix"
        root.textEditorApplication = apps?.textEditor || "kate"

        const wallpaperDirectory =
            config.wallpaper?.directory || "~/Pictures/wallpapers"
        root.wallpaperDir = wallpaperDirectory.startsWith("~/")
            ? Quickshell.env("HOME") + wallpaperDirectory.slice(1)
            : wallpaperDirectory
        root.matugenScheme =
            config.wallpaper?.matugenScheme || "scheme-vibrant"
        root.randomWallpaperOnStartup =
            typeof config.wallpaper?.randomOnStartup === "boolean"
                ? config.wallpaper.randomOnStartup
                : true

        const macrosPath = config.macros?.file || "~/.config/hypr/keybinding.lua"
        root.macrosFile = macrosPath.startsWith("~/")
            ? Quickshell.env("HOME") + macrosPath.slice(1)
            : macrosPath

        const screenshotPath = config.screenshot?.directory || ""
        root.screenshotDirectory = screenshotPath.startsWith("~/")
            ? Quickshell.env("HOME") + screenshotPath.slice(1) : screenshotPath

        const recordingPath = config.recording?.directory || "~/Videos/Recordings"
        root.recordingDirectory = recordingPath.startsWith("~/")
            ? Quickshell.env("HOME") + recordingPath.slice(1) : recordingPath
        root.recordingFormat = config.recording?.format || "mp4"
        root.recordingSystemAudio = config.recording?.systemAudio === true
        root.recordingMicrophone = config.recording?.microphone === true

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
            root.toggleFloating
                && typeof floatingWindows?.snapOnDrag === "boolean"
                ? floatingWindows.snapOnDrag
                : root.toggleFloating
        root.snapCorners =
            root.toggleFloating
                && typeof floatingWindows?.snapCorners === "boolean"
                ? floatingWindows.snapCorners
                : root.toggleFloating
        root.snapIndicators =
            typeof floatingWindows?.snapIndicators === "boolean"
                ? floatingWindows.snapIndicators
                : true

        root.workspaceShowInactive =
            typeof config.workspaceIndicator?.showInactive === "boolean"
                ? config.workspaceIndicator.showInactive
                : false
        root.workspaceShowHiddenCount =
            typeof config.workspaceIndicator?.showHiddenCount === "boolean"
                ? config.workspaceIndicator.showHiddenCount
                : true

        root.hiddenWorkspaceId = config.hiddenWindows?.workspaceId ?? 999

        root.barHeight = 
            config.ui?.barHeight === undefined
                ? 30
                : config.ui.barHeight

        root.spacing = config.ui?.spacing === undefined
            ? 8
            : config.ui.spacing

        if (!root.useWallpaperColors) {
            root._restoringWallpaperColors = false
            const color = "#" + c.accent.replace(/^#/, "").toLowerCase()
            const key = color + "|" + root.matugenScheme
            if (root._manualMatugenKey !== key) {
                root._manualMatugenKey = key
                root.syncManualColors()
            }
        } else {
            root._manualMatugenKey = ""
            if (!wasWallpaper) {
                root._pendingMatugen = null
                root._restoringWallpaperColors = true
                root.restoreWallpaperColors()
            }
        }

        root.configRevision++
    }

    property string _manualMatugenKey: ""
    property bool _restoringWallpaperColors: false
    property var _pendingMatugen: null

    function requestMatugen(args, wallpaperColors) {
        root._pendingMatugen = { args: args, wallpaperColors: wallpaperColors }
        root.startMatugen()
    }

    function startMatugen() {
        if (matugenProcess.running || !root._pendingMatugen)
            return
        const request = root._pendingMatugen
        root._pendingMatugen = null
        matugenProcess.wallpaperColors = request.wallpaperColors
        matugenProcess.manualKey = request.wallpaperColors ? "" : root._manualMatugenKey
        matugenProcess.exec(["matugen"].concat(request.args))
    }

    function syncManualColors() {
        const color = root._manualMatugenKey.split("|")[0]
        const args = ["color", "hex", color, "-m", "dark", "-t", root.matugenScheme]
        if (root.wallpaper)
            args.push("--import-json-string", JSON.stringify({ image: root.wallpaper }))
        root.requestMatugen(args, false)
    }

    function restoreWallpaperColors() {
        if (!root.wallpaper) {
            console.warn("Cannot restore wallpaper colors: no wallpaper is set")
            return
        }
        root.requestMatugen(["image", root.wallpaper, "-m", "dark",
                             "-t", root.matugenScheme, "-r", "nearest",
                             "--prefer", "saturation"], true)
    }

    Process {
        id: matugenProcess
        property bool wallpaperColors: false
        property string manualKey: ""
        stderr: SplitParser { onRead: line => console.warn("Matugen:", line) }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("Matugen theme synchronization failed:", exitCode, exitStatus)
                if (!wallpaperColors && manualKey === root._manualMatugenKey
                        && !root._pendingMatugen)
                    root._manualMatugenKey = ""
            } else if (wallpaperColors && root.useWallpaperColors && !root._pendingMatugen) {
                root._restoringWallpaperColors = false
                colorsFile.reload()
            }
            Qt.callLater(root.startMatugen)
        }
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

    function shouldShowBarOn(screen) {
        const mode = root.barScreens
        if (mode === "all") return true
        if (mode === "primary") return screen.x === 0 && screen.y === 0
        return screen.name === mode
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
            if (!root.useWallpaperColors || root._restoringWallpaperColors)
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
        onLoaded: {
            root.wallpaper = text().trim()
            if (root.configRevision === 0)
                return
            if (!root.useWallpaperColors && root._manualMatugenKey) {
                root.syncManualColors()
            } else if (root.useWallpaperColors && root._restoringWallpaperColors) {
                root.restoreWallpaperColors()
            }
        }
    }
}
