import QtQuick
import "../../services"

InputBox {
    required property string path
    property bool integer: true
    property var defaultValue: 0
    property real minimumValue: -Infinity
    property real maximumValue: Infinity
    property bool strictInteger: false

    width: 140
    value: String(ConfigStore.val(path, root.defaultValue))

    onEdited: entry => {
        const trimmed = entry.trim()
        const n = Number(trimmed.replace(",", "."))
        const ok = trimmed !== "" && isFinite(n)
            && n >= minimumValue && n <= maximumValue
            && (!integer || !strictInteger || Number.isInteger(n))

        invalid = !ok

        if (ok)
            ConfigStore.setVal(path, integer ? Math.round(n) : n)
    }
}
