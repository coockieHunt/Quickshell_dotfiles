import QtQuick
import "../../services"

InputBox {
    required property string path

    width: 340
    value: String(ConfigStore.val(path, ""))

    onEdited: entry => ConfigStore.setVal(path, entry)
    onEntered: entry => ConfigStore.setVal(path, entry)
}
