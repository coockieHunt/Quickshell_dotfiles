import QtQuick
import "../../../components/action"
import "../../../services"
import "../../../theme"

Column {
    id: root
    required property var store
    spacing: 8
    readonly property var visibleEntries: {
        const entries = []
        let title = null
        for (const entry of root.store.entries) {
            if (entry.type === "title") {
                title = entry
            } else if (entry.type === "binding" && !entry.readOnly) {
                if (title) {
                    entries.push(title)
                    title = null
                }
                entries.push(entry)
            }
        }
        return entries
    }

    Text {
        width: parent.width
        visible: root.store.error !== "" || root.store.conflict || root.store.invalid
        text: root.store.error !== "" ? root.store.error
            : root.store.conflict
                ? I18n.t("Le fichier des raccourcis a changé. Recharge avant d'enregistrer.")
                : I18n.t("Un raccourci est vide ou contient des caractères interdits.")
        color: "#e5484d"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        wrapMode: Text.WordWrap
    }

    Text {
        width: parent.width
        visible: ConfigStore.isModified("macros.file")
        text: I18n.t("Enregistre le chemin du fichier avant de modifier ses raccourcis.")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: root.visibleEntries

        delegate: Item {
            id: row
            required property var modelData
            width: root.width
            height: modelData.type === "title" ? 36 : Math.max(40, name.implicitHeight + 8)

            Text {
                id: name
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: row.modelData.type === "title" ? parent.width : parent.width * 0.48
                text: row.modelData.type === "title" ? row.modelData.title
                    : row.modelData.description || I18n.t("Raccourci")
                wrapMode: Text.WordWrap
                color: row.modelData.type === "title" ? Theme.accent : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: row.modelData.type === "title"
            }

            InputBox {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.48
                visible: row.modelData.type === "binding"
                enabled: root.store.loaded && !root.store.conflict
                    && root.store.baselinePath === root.store.filePath
                    && !row.modelData.readOnly && !ConfigStore.isModified("macros.file")
                value: root.store.changes[row.modelData.lineIndex] !== undefined
                    ? root.store.changes[row.modelData.lineIndex]
                    : row.modelData.rawShortcut || ""
                onEdited: entry => root.store.setShortcut(row.modelData, entry)
            }
        }
    }
}
