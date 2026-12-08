import QtQuick

QtObject {
    function isValidTheme(theme) {
        const keys = [
            "bg", "surface", "text",
            "accent", "textOnAccent", "buttonHover"
        ]

        const colorsOk = theme
            && keys.every(key =>
                typeof theme[key] === "string"
                && /^#?[0-9a-fA-F]{6}$/.test(theme[key])
            )

        if (!colorsOk)
            return false

        if (theme.useWallpaperColors !== undefined
                && typeof theme.useWallpaperColors !== "boolean") {
            console.warn("config.jsonc: theme.useWallpaperColors must be true or false, using true")
        }

        return true
    }
}