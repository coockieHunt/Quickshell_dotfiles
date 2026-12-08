import QtQuick
import Quickshell
import "../.."
import "../../../../../theme"

LauncherApplet {
    id: applet

    property string terminal: Theme.terminalApplication || "kitty"

    label: I18n.t("Commande terminal")
    badge: "TERM"
    footerHint: "term"
    placeholder: I18n.t("Commande à exécuter...")
    monoMessage: true
    shortcutKeys: [Qt.Key_T]

    message: hasQuery
        ? I18n.t("Exécuter dans le terminal : {command}", { command: trimmedQuery })
        : I18n.t("Entrée pour exécuter")

    function run(customCmd) {
        const cmd = (customCmd !== undefined ? customCmd : trimmedQuery).trim()
        if (cmd.length === 0)
            return
        const shell = Quickshell.env("SHELL") || "/bin/sh"
        const terminalName = terminal.split("/").pop()
        if (terminalName === "kitty") {
            Quickshell.execDetached([terminal, "--hold", shell, "-c", cmd])
        } else {
            Quickshell.execDetached([
                terminal, "-e", shell, "-c", cmd + "; exec \"$0\" -i", shell
            ])
        }
        closeRequested()
    }

    function submit() { run() }
}
