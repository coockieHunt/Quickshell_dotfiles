import QtQuick
import Quickshell.Io
import "../../../services"
import "../../../theme"

Item {
    id: root
    objectName: "settingsKeybindingStore"
    visible: false

    property var entries: []
    property var changes: ({})
    property string originalText: ""
    property string baselinePath: ""
    property string filePath: Theme.macrosFile
    property string error: ""
    property bool loaded: false
    property bool conflict: false
    property string phase: ""
    property string pendingText: ""
    readonly property bool dirty: Object.keys(changes).length > 0
    readonly property bool invalid: {
        for (const index of Object.keys(changes)) {
            if (!validShortcut(changes[index]))
                return true
        }
        return false
    }

    signal saveSucceeded()
    signal saveError(string error)

    function validShortcut(value) {
        return typeof value === "string" && value.trim() !== ""
            && !/["\\\x00-\x1f\x7f]/.test(value)
    }

    function setShortcut(entry, value) {
        if (entry.readOnly || phase !== "")
            return
        const next = Object.assign({}, changes)
        if (value === entry.rawShortcut)
            delete next[entry.lineIndex]
        else
            next[entry.lineIndex] = value
        changes = next
    }

    function reload() {
        if (phase !== "")
            return
        changes = ({})
        conflict = false
        loaded = false
        error = ""
        file.reload()
    }

    function fail(message) {
        phase = ""
        error = message
        saveError(message)
    }

    function save() {
        if (!dirty || phase !== "")
            return
        if (!loaded || conflict || baselinePath !== file.path) {
            fail(I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer."))
            return
        }
        if (invalid) {
            fail(I18n.t("Un raccourci est vide ou contient des caractères interdits."))
            return
        }
        const lines = originalText.split("\n")
        for (const entry of entries) {
            if (entry.type !== "binding" || changes[entry.lineIndex] === undefined)
                continue
            if (entry.readOnly || lines[entry.lineIndex] !== entry.originalLine) {
                fail(I18n.t("Impossible de modifier ce raccourci en sécurité."))
                return
            }
            lines[entry.lineIndex] = entry.originalLine.replace(
                /(\bkeys\s*=\s*")((?:\\.|[^"\\])*)(")/,
                (match, prefix, previous, suffix) => prefix + changes[entry.lineIndex] + suffix)
        }
        pendingText = lines.join("\n")
        phase = "checking"
        file.reload()
    }

    KeybindingParser { id: parser }

    FileView {
        id: file
        path: root.filePath
        watchChanges: true

        onFileChanged: {
            if (root.phase === "")
                reload()
            else if (root.phase === "ready") {
                root.conflict = true
                root.fail(I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer."))
            }
        }

        onPathChanged: {
            if (root.phase !== "" && root.baselinePath !== path) {
                root.conflict = true
                root.fail(I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer."))
            }
        }

        onLoaded: {
            const contents = text()
            if (root.phase === "checking") {
                if (contents !== root.originalText || root.baselinePath !== path) {
                    root.conflict = true
                    root.fail(I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer."))
                } else {
                    root.phase = "ready"
                    Qt.callLater(() => {
                        if (root.phase !== "ready")
                            return
                        if (root.baselinePath !== file.path) {
                            root.conflict = true
                            root.fail(I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer."))
                            return
                        }
                        root.phase = "writing"
                        file.setText(root.pendingText)
                    })
                }
            } else if (root.phase === "" && root.dirty) {
                if (contents !== root.originalText || root.baselinePath !== path)
                    root.conflict = true
            } else if (root.phase === "") {
                root.originalText = contents
                root.baselinePath = path
                root.entries = parser.parseKeybindings(contents, true)
                root.loaded = true
                root.conflict = false
                root.error = ""
            }
        }

        onLoadFailed: error => {
            root.loaded = false
            if (!root.dirty)
                root.entries = []
            const message = I18n.t("Impossible de lire le fichier des raccourcis : {error}",
                                   { error: FileViewError.toString(error) })
            if (root.phase !== "")
                root.fail(message)
            else
                root.error = message
        }

        onSaved: {
            if (root.phase !== "writing")
                return
            root.originalText = root.pendingText
            root.entries = parser.parseKeybindings(root.originalText, true)
            root.changes = ({})
            root.phase = ""
            root.error = ""
            root.saveSucceeded()
        }

        onSaveFailed: error => root.fail(
            I18n.t("Impossible d'enregistrer les raccourcis : {error}",
                   { error: FileViewError.toString(error) }))
    }
}
