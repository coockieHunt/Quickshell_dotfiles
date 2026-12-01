import QtQuick
import "../../theme"
import "../../services"
import "../action"

Row {
    id: root

    required property string path
    readonly property string current: String(ConfigStore.val(path, "#000000"))
    readonly property string typed: box.editing ? normalize(box.text) : ""

    function normalize(s) {
        let t = String(s).trim().replace(/^#/, "")
        if (/^[0-9a-fA-F]{3}$/.test(t))
            t = t[0] + t[0] + t[1] + t[1] + t[2] + t[2]
        return /^[0-9a-fA-F]{6}$/.test(t) ? "#" + t.toLowerCase() : ""
    }

    spacing: 8

    Rectangle {
        width: box.height
        height: box.height
        radius: Theme.cornerRadius
        color: root.typed !== "" ? root.typed
             : root.normalize(root.current) !== "" ? root.current
             : "transparent"
        border.width: 1
        border.color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.45)
    }

    InputBox {
        id: box
        width: 120
        maxLength: 7
        value: root.current

        onEdited: entry => invalid = !/^#?[0-9a-fA-F]*$/.test(entry)

        onEntered: entry => {
            const hex = root.normalize(entry)
            if (hex === "") {
                invalid = true
            } else {
                invalid = false
                ConfigStore.setVal(root.path, hex)
                setText(hex)
            }
        }
    }
}
