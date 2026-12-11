pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "../theme"

Singleton {
    id: root

    property var cfg: ({})
    property int rev: 0
    property bool dirty: false
    property string status: ""
    property string savedLanguage: "en"

    readonly property var sectionComments: ({
        theme: "Defines the main interface colors.",
        superHighlight: "Highlights the bar while the Super key is held.",
        watchers: "Defines system sounds and inactivity auto-lock settings.",
        fonts: "Defines global fonts and sizes.",
        ui: "Sets shared corner and border styles.",
        controlPanel: "Chooses the default control panel view.",
        launcher: "Sets the web search URL and launcher mode prefixes, including emoji.",
        weather: "Sets the weather shown in the bar (Open-Meteo, no API key needed).",
        apps: "Sets the network managers, terminal, and file-opening applications.",
        panel: "Sets bar actions. Use \"none\" to disable a right-click action.",
        keybindings: "Sets the Hyprland keybinding file shown in the macros panel.",
        performance: "Sets system statistics refresh intervals, in seconds.",
        powerProfile: "Configures low-battery power behavior and TLP charge limits.",
        device: "Selects automatic or forced desktop/mobile device mode.",
        wallpaper: "Sets the folder used by the wallpaper picker and wallpaper actions.",
        eco: "Defines eco and normal sound and brightness levels.",
        wallpaperPaletteLabels: "Provides labels for wallpaper palette colors.",
        notifications: "Sets the desktop notification position."
    })

    readonly property var sectionOrder: [
        "theme", "superHighlight", "watchers", "fonts", "ui", "controlPanel", "launcher",
        "weather", "notifications", "apps", "panel", "keybindings", "performance", "powerProfile",
        "device", "wallpaper", "eco", "wallpaperPaletteLabels"
    ]

    function val(path, def) {
        rev
        let o = cfg
        for (const p of path.split(".")) {
            if (o === undefined || o === null)
                return def
            o = o[p]
        }
        return (o === undefined || o === null) ? def : o
    }

    function setVal(path, v) {
        if (val(path, undefined) === v)
            return

        if (path === "launcher.webPrefix"
                || path === "launcher.termPrefix"
                || path === "launcher.calcPrefix"
                || path === "launcher.emojiPrefix") {
            const prefixPaths = [
                { path: "launcher.webPrefix", defaultValue: Theme.launcherWebPrefix },
                { path: "launcher.termPrefix", defaultValue: Theme.launcherTermPrefix },
                { path: "launcher.calcPrefix", defaultValue: Theme.launcherCalcPrefix },
                { path: "launcher.emojiPrefix", defaultValue: Theme.launcherEmojiPrefix }
            ]
            const prefixes = prefixPaths.map(prefix =>
                path === prefix.path ? v : val(prefix.path, prefix.defaultValue))
            if (prefixes.some(prefix =>
                    typeof prefix !== "string" || prefix.length !== 1 || /\s/.test(prefix))
                    || new Set(prefixes).size !== prefixes.length) {
                status = "Chaque préfixe doit être un caractère différent."
                return
            }
        }

        if (path === "theme.preset"
                && !Theme.presetOptions.some(option => option.value === v)) {
            console.warn("Unknown theme preset:", v)
            return
        }

        const parts = path.split(".")
        let o = cfg
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof o[parts[i]] !== "object" || o[parts[i]] === null)
                o[parts[i]] = {}
            o = o[parts[i]]
        }
        o[parts[parts.length - 1]] = v

        if (path === "theme.preset") {
            const theme = root.cfg.theme
            theme.useWallpaperColors = v === "wallpaper"
            theme.reduceBackGroundAccent =
                v === "wallpaper" && theme.reduceBackGroundAccent === true

            const presetColors = Theme.colorPresets[v]
            if (presetColors) {
                for (const key of Object.keys(presetColors))
                    theme[key] = presetColors[key]
            }
        }

        if (path === "floatingWindows.toggleFloating" && v === false) {
            const floatingWindows = root.cfg.floatingWindows
            floatingWindows.snapOnDrag = false
            floatingWindows.snapCorners = false
        }

        if (path === "theme.useWallpaperColors"
                && v === false
                && val("theme.reduceBackGroundAccent", false) === true) {
            root.cfg.theme.reduceBackGroundAccent = false
        }

        dirty = true
        status = "Modifications non enregistrées"
        rev++

        const isCustomColor = path.startsWith("theme.")
            && ["bg", "surface", "text", "accent", "textOnAccent", "buttonHover"]
                .includes(path.slice("theme.".length))
            && val("theme.preset", "wallpaper") === "custom"
        if (path === "theme.preset"
                || path === "theme.useWallpaperColors"
                || path === "theme.reduceBackGroundAccent"
                || isCustomColor) {
            Theme.previewThemeOptions(root.cfg.theme)
        }
    }

    function serialize() {
        const keys = sectionOrder.filter(k => cfg[k] !== undefined)
            .concat(Object.keys(cfg).filter(k => sectionOrder.indexOf(k) < 0))

        const blocks = keys.map(k => {
            const json = JSON.stringify(cfg[k], null, 4)
                .replace(/\n/g, "\n    ")
                .replace(/[\ue000-\uf8ff]/g,
                    c => "\\u" + c.charCodeAt(0).toString(16).padStart(4, "0"))
            const comment = sectionComments[k] ? "    // " + sectionComments[k] + "\n" : ""
            return comment + "    \"" + k + "\": " + json
        })

        return "{\n" + blocks.join(",\n\n") + "\n}\n"
    }

    function save() {
        const previousLanguage = savedLanguage
        const nextLanguage = val("ui.language", "en")
        file.setText(serialize())
        dirty = false
        status = "Enregistré, appliqué en direct"
        savedLanguage = nextLanguage
        if (nextLanguage !== previousLanguage) {
            Quickshell.execDetached([
                "notify-send", "-a", "Quickshell", "-u", "normal",
                I18n.t("Langue modifiée"),
                I18n.t("La langue a changé. L’interface va redémarrer.")
            ])
            languageReloadTimer.start()
        }
    }

    function reload() {
        dirty = false
        status = ""
        file.reload()
    }

    Timer {
        id: languageReloadTimer
        interval: 800
        onTriggered: Quickshell.reload(true)
    }

    JsoncParser { id: parser }

    FileView {
        id: file
        path: Theme.configFilePath
        watchChanges: true

        onFileChanged: if (!root.dirty) reload()

        onLoaded: {
            try {
                root.cfg = parser.parse(text())
                root.savedLanguage = root.cfg.ui && root.cfg.ui.language
                    ? root.cfg.ui.language : "en"
                if (root.cfg.theme) {
                    const preset = root.cfg.theme.preset
                    const knownPreset = Theme.presetOptions.some(
                        option => option.value === preset
                    )
                    if (!knownPreset) {
                        root.cfg.theme.preset =
                            root.cfg.theme.useWallpaperColors === false
                            ? "custom" : "wallpaper"
                    }
                    if (root.cfg.theme.preset !== "wallpaper")
                        root.cfg.theme.reduceBackGroundAccent = false
                }
                if (!root.cfg.notifications)
                    root.cfg.notifications = {}
                if (root.cfg.notifications.position === undefined)
                    root.cfg.notifications.position = "top-right"
                if (root.cfg.notifications.margin === undefined)
                    root.cfg.notifications.margin = 16

                const floatingWindows = root.cfg.floatingWindows
                if (floatingWindows && floatingWindows.toggleFloating === false) {
                    floatingWindows.snapOnDrag = false
                    floatingWindows.snapCorners = false
                }
                root.dirty = false
                root.rev++
                if (root.status === "")
                    root.status = "Configuration chargée"
            } catch (error) {
                root.status = "Erreur de lecture : " + error
            }
        }
    }
}
