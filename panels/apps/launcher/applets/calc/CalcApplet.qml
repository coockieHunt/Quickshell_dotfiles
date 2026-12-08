import QtQuick
import Quickshell
import "../.."
import "CalcEngine.js" as CalcEngine
import "../../../../../theme"

LauncherApplet {
    id: applet

    readonly property var evaluation: CalcEngine.evaluate(trimmedQuery)
    readonly property bool valid: evaluation.valid

    label: I18n.t("Calculatrice")
    badge: "CALC"
    footerHint: "calc"
    placeholder: I18n.t("Calcul (ex: (12 + 8) * 3, sqrt(144))...")
    monoInput: true
    monoMessage: true
    shortcutKeys: [Qt.Key_Equal, Qt.Key_C]

    emphasized: hasQuery && valid
    message: {
        if (!hasQuery)
            return I18n.t("Saisis une opération mathématique")
        if (valid)
            return "= " + evaluation.formatted
        return I18n.t(evaluation.error)
    }
    subMessage: valid ? I18n.t("Entrée pour copier le résultat") : ""

    function copyResult() {
        const text = String(evaluation.formatted || "")
        if (!valid || text.length === 0)
            return

        if (typeof Quickshell.clipboardText !== "undefined") {
            Quickshell.clipboardText = text
        } else {
            Quickshell.execDetached([
                "sh", "-c",
                "if command -v wl-copy >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | wl-copy; " +
                "elif command -v xclip >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | xclip -selection clipboard; " +
                "elif command -v xsel >/dev/null 2>&1; then " +
                "  printf '%s' \"$1\" | xsel -b; " +
                "fi",
                "sh", text
            ])
        }
        closeRequested()
    }

    function submit() { copyResult() }

    function handleShortcut(key) {
        if (key === Qt.Key_C) {
            copyResult()
            return true
        }
        return false
    }
}
