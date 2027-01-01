pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "../theme"
import "."

Singleton {
    id: root

    property var cfg: ({})
    property var baseline: ({})
    property int rev: 0
    property bool dirty: false
    property string status: ""
    property string savedLanguage: "en"
    property bool saving: false
    property var savingBaseline: ({})
    property string savingLanguage: ""

    signal saveSucceeded()
    signal saveError(string error)

    readonly property var sectionComments: ({
        theme: "Defines the main interface colors.",
        superHighlight: "Highlights the bar while the Super key is held.",
        watchers: "Defines system sounds, inactivity locking, and automatic sleep settings.",
        fonts: "Defines global fonts and sizes.",
        ui: "Sets shared corner and border styles.",
        controlPanel: "Chooses the default control panel view and blue-light filter schedule.",
        screenshot: "Sets the screenshot directory; an empty path uses the system Pictures folder.",
        recording: "Sets the recording directory, format and audio sources.",
        launcher: "Sets the launcher search URL, mode prefixes, and floating window size.",
        weather: "Sets the weather shown in the bar (Open-Meteo, no API key needed).",
        apps: "Sets the network and sound managers, terminal, and file-opening applications.",
        panel: "Sets bar actions. Use \"none\" to disable a right-click action.",
        keybindings: "Sets the Hyprland keybinding file shown in the macros panel.",
        performance: "Sets system statistics refresh intervals, in seconds.",
        powerProfile: "Configures low-battery power behavior and TLP charge limits.",
        device: "Selects automatic or forced desktop/mobile device mode.",
        wallpaper: "Sets the wallpaper folder, Matugen color scheme, and random startup behavior.",
        eco: "Defines eco and normal sound and brightness levels.",
        wallpaperPaletteLabels: "Provides labels for wallpaper palette colors.",
        notifications: "Sets the desktop notification position and appearance.",
        hiddenWindows: "Sets the identifier of the special workspace for hidden windows."
    })

    readonly property var sectionOrder: [
        "theme", "superHighlight", "watchers", "fonts", "ui", "controlPanel", "screenshot", "recording", "launcher",
        "weather", "notifications", "apps", "panel", "keybindings", "performance", "powerProfile",
        "device", "wallpaper", "eco", "wallpaperPaletteLabels", "hiddenWindows"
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

    function baselineVal(path, def) {
        let o = baseline
        for (const p of path.split(".")) {
            if (o === undefined || o === null)
                return def
            o = o[p]
        }
        return (o === undefined || o === null) ? def : o
    }

    function sameValue(a, b) {
        return JSON.stringify(a) === JSON.stringify(b)
    }

    function isModified(path) {
        rev
        if (!path)
            return false
        return !sameValue(val(path, undefined), baselineVal(path, undefined))
    }

    function refreshDirtyState() {
        dirty = !sameValue(cfg, baseline)
        status = dirty ? "Modifications non enregistrées" : "Configuration chargée"
    }

    function setVal(path, v, updateThemePreview) {
        if (updateThemePreview === undefined)
            updateThemePreview = true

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

        if ((path === "controlPanel.blueLightActivationTime"
                    || path === "controlPanel.blueLightDeactivationTime")
                && (typeof v !== "string" || !/^([01]\d|2[0-3]):([0-5]\d)$/.test(v))) {
            status = "L’heure doit être au format HH:mm (00:00–23:59)."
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

        if (path === "floatingWindows.toggleFloating" && v === false) {
            const floatingWindows = root.cfg.floatingWindows
            floatingWindows.snapOnDrag = false
            floatingWindows.snapCorners = false
        }

        dirty = true
        status = "Modifications non enregistrées"
        rev++
        refreshDirtyState()

        if (updateThemePreview && path.startsWith("theme."))
            Theme.previewTheme(root.cfg.theme)
    }

    function setValues(values) {
        let themeChanged = false
        for (const path of Object.keys(values || {})) {
            if (path.startsWith("theme.")
                    && val(path, undefined) !== values[path])
                themeChanged = true
            setVal(path, values[path], false)
        }
        if (themeChanged)
            Theme.previewTheme(root.cfg.theme)
    }

    function resetCustomThemeColors() {
        const colors = Theme.colorPalettes.gruvbox
        if (!root.cfg.theme || typeof root.cfg.theme !== "object")
            root.cfg.theme = {}

        const theme = root.cfg.theme
        let changed = theme.useWallpaperColors !== false
            || theme.reduceBackGroundAccent !== false
        theme.useWallpaperColors = false
        theme.reduceBackGroundAccent = false

        for (const key of Object.keys(colors)) {
            if (theme[key] !== colors[key])
                changed = true
            theme[key] = colors[key]
        }

        if (!changed)
            return

        dirty = true
        status = "Modifications non enregistrées"
        rev++
        refreshDirtyState()
        Theme.previewTheme(theme)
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
        if (saving)
            return
        savingBaseline = JSON.parse(JSON.stringify(cfg))
        savingLanguage = val("ui.language", "en")
        saving = true
        file.setText(serialize())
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

        onSaved: {
            const previousLanguage = root.savedLanguage
            root.baseline = root.savingBaseline
            root.savedLanguage = root.savingLanguage
            root.saving = false
            root.refreshDirtyState()
            if (!root.dirty)
                root.status = "Enregistré, appliqué en direct"
            root.rev++
            if (root.savedLanguage !== previousLanguage) {
                NotificationService.notify("languageChanged")
                languageReloadTimer.start()
            }
            root.saveSucceeded()
        }

        onSaveFailed: error => {
            root.saving = false
            const message = FileViewError.toString(error)
            root.status = "Erreur d'enregistrement : " + message
            root.saveError(message)
        }

        onLoaded: {
            try {
                root.cfg = parser.parse(text())
                root.savedLanguage = root.cfg.ui && root.cfg.ui.language
                    ? root.cfg.ui.language : "en"
                if (!root.cfg.notifications)
                    root.cfg.notifications = {}
                if (root.cfg.notifications.position === undefined)
                    root.cfg.notifications.position = "top-right"
                if (root.cfg.notifications.margin === undefined)
                    root.cfg.notifications.margin = 16
                if (root.cfg.notifications.compact_notify === undefined)
                    root.cfg.notifications.compact_notify = false

                const floatingWindows = root.cfg.floatingWindows
                if (floatingWindows && floatingWindows.toggleFloating === false) {
                    floatingWindows.snapOnDrag = false
                    floatingWindows.snapCorners = false
                }
                root.baseline = JSON.parse(JSON.stringify(root.cfg))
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
