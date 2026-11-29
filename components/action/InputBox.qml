import QtQuick
import "../../theme"

Rectangle {
    id: root

    property string value: ""
    property int maxLength: 32767
    property bool invalid: false
    property alias text: input.text
    readonly property bool editing: input.activeFocus

    signal entered(string entry)

    function setText(t) { input.text = t }

    implicitWidth: 160
    implicitHeight: 28
    radius: Theme.cornerRadius
    color: Theme.componentSurface
    border.width: 1
    border.color: invalid ? "#e5484d"
                : input.activeFocus ? Theme.accent
                : Theme.componentBorder

    TextInput {
        id: input
        anchors { fill: parent; margins: 6 }
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        selectByMouse: true
        clip: true
        maximumLength: root.maxLength
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize

        onEditingFinished: root.entered(text)

        onActiveFocusChanged: if (!activeFocus) root.invalid = false

        Binding on text {
            when: !input.activeFocus
            value: root.value
        }
    }
}