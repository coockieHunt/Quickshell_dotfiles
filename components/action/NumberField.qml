import QtQuick
import "../../services"

InputBox {
    required property string path
    property bool integer: true

    width: 120
    value: String(ConfigStore.val(path, 0))

    onEntered: entry => {
        const n = Number(entry.replace(",", "."))
        if (entry.trim() !== "" && !isNaN(n))
            ConfigStore.setVal(path, integer ? Math.round(n) : n)
    }
}
