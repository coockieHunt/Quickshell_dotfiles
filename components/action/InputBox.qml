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
    signal edited(string entry)

    function setText(t) { input.text = t }

    implicitWidth: 160
    implicitHeight: 36
    radius: Theme.cornerRadius
    color: Theme.componentSurface
    border.width: 1
    border.color: invalid ? "#e5484d"
                : input.activeFocus ? Theme.accent
                : hover.hovered ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.4)
                : Theme.componentBorder

    Behavior on border.color { ColorAnimation { duration: 100 } }

    HoverHandler {
        id: hover
        cursorShape: Qt.IBeamCursor
    }

    TextInput {
        id: input

        anchors.fill: parent
        leftPadding: 10
        rightPadding: 10
        verticalAlignment: TextInput.AlignVCenter

        color: Theme.text
        selectionColor: Theme.accent
        selectedTextColor: Theme.textOnAccent
        selectByMouse: true
        clip: true
        maximumLength: root.maxLength
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize

        onEditingFinished: root.entered(text)

        onTextEdited: {
            root.invalid = false
            root.edited(text)
        }

        onActiveFocusChanged: if (!activeFocus) root.invalid = false

        Binding on text {
            when: !input.activeFocus
            value: root.value
        }
    }
}
