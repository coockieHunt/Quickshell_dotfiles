import QtQuick
import "../../services"

InputBox {
    required property string path
    property string defaultValue: ""

    width: 340
    value: String(ConfigStore.val(path, defaultValue))

    onEdited: entry => ConfigStore.setVal(path, entry)
    onEntered: entry => ConfigStore.setVal(path, entry)
}
