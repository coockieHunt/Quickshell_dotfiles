pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string language: "en"
    property var translations: ({})

    function t(key, params) {
        let value = translations[key] === undefined ? key : translations[key]
        if (!params || typeof params !== "object")
            return value

        return value.replace(/\{(\w+)\}/g, (match, name) =>
            Object.prototype.hasOwnProperty.call(params, name)
                ? String(params[name])
                : match
        )
    }

    function updateLanguage() {
        try {
            const config = configParser.parse(configFile.text())
            const configuredLanguage = config.ui && config.ui.language
            if (typeof configuredLanguage === "string"
                    && /^[a-zA-Z0-9_-]+$/.test(configuredLanguage))
                language = configuredLanguage
        } catch (error) {
            console.warn("Failed to read configured language:", error)
        }
    }

    JsoncParser {
        id: configParser
    }

    FileView {
        id: configFile
        path: Quickshell.env("HOME") + "/.config/quickshell/config/config.jsonc"
        watchChanges: true

        onFileChanged: reload()
        onLoaded: root.updateLanguage()
    }

    FileView {
        id: translationFile
        path: Qt.resolvedUrl("../lang/" + root.language + ".json")
        watchChanges: true

        onLoaded: {
            try {
                const loaded = JSON.parse(text())
                if (!loaded || typeof loaded !== "object" || Array.isArray(loaded))
                    throw new Error("Translation file must contain a JSON object")
                root.translations = loaded
            } catch (error) {
                root.translations = ({})
                console.warn("Failed to load translations:", error)
            }
        }
    }
}
