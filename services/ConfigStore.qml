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

    readonly property var sectionComments: ({
        theme: "Defines the main interface colors.",
        superHighlight: "Highlights the bar while the Super key is held.",
        watchers: "Defines sounds triggered by usb/battery/charger events.",
        fonts: "Defines global fonts and sizes.",
        ui: "Sets shared corner and border styles.",
        controlPanel: "Chooses the default control panel view.",
        launcher: "Sets the web search URL; {query} is replaced with the encoded search text.",
        weather: "Sets the weather shown in the bar (Open-Meteo, no API key needed).",
        apps: "Sets the applications used by the bar and file-opening actions.",
        panel: "Sets bar actions. Use \"none\" to disable a right-click action.",
        keybindings: "Sets the Hyprland keybinding file shown in the macros panel.",
        performance: "Sets system statistics refresh intervals, in seconds.",
        powerProfile: "Configures low-battery power behavior and TLP charge limits.",
        device: "Selects automatic or forced desktop/mobile device mode.",
        wallpaper: "Sets the folder used by the wallpaper picker and wallpaper actions.",
        eco: "Defines eco and normal sound and brightness levels.",
        wallpaperPaletteLabels: "Provides labels for wallpaper palette colors."
    })

    readonly property var sectionOrder: [
        "theme", "superHighlight", "watchers", "fonts", "ui", "controlPanel", "launcher",
        "weather", "apps", "panel", "keybindings", "performance", "powerProfile",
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

        const parts = path.split(".")
        let o = cfg
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof o[parts[i]] !== "object" || o[parts[i]] === null)
                o[parts[i]] = {}
            o = o[parts[i]]
        }
        o[parts[parts.length - 1]] = v

        if (path === "theme.useWallpaperColors"
                && v === false
                && val("theme.reduceBackGroundAccent", false) === true) {
            root.cfg.theme.reduceBackGroundAccent = false
        }

        dirty = true
        status = "Modifications non enregistrées"
        rev++

        if (path === "theme.useWallpaperColors"
                || path === "theme.reduceBackGroundAccent") {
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
        file.setText(serialize())
        dirty = false
        status = "Enregistré, appliqué en direct"
    }

    function reload() {
        dirty = false
        status = ""
        file.reload()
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
