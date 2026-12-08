import QtQuick
import Quickshell
import "../.."
import "../../../../../theme"

LauncherApplet {
    id: applet

    property string searchUrl: "https://duckduckgo.com/?q={query}"

    label: I18n.t("Recherche web")
    badge: "WEB"
    footerHint: "web"
    placeholder: I18n.t("Rechercher sur Internet...")
    shortcutKeys: [Qt.Key_W]

    message: hasQuery
        ? "Recherche web : " + trimmedQuery
        : I18n.t("Entrée pour rechercher")

    function search(customQuery) {
        const q = (customQuery !== undefined ? customQuery : trimmedQuery).trim()
        if (q.length === 0)
            return
        Quickshell.execDetached([
            "xdg-open",
            searchUrl.replace(/\{query\}/g, encodeURIComponent(q))
        ])
        closeRequested()
    }

    function submit() { search() }
}
