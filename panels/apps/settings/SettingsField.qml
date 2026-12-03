import QtQuick
import "../../../components/action"
import "../../../components/info"
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var field

    property real labelWidth: 240
    property real controlGap: 16
    property real minRowHeight: 40

    readonly property bool locked:
        (!!root.field.disabledWhen
         && ConfigStore.val(root.field.disabledWhen, false) === true)
        || (!!root.field.enabledWhen
            && ConfigStore.val(root.field.enabledWhen, false) !== true)

    height: root.field.type === "separator"
        ? 13
        : Math.max(minRowHeight, labelText.implicitHeight + 12)
    opacity: locked ? 0.4 : 1
    enabled: !locked

    Behavior on opacity { NumberAnimation { duration: 120 } }

    Rectangle {
        visible: root.field.type === "separator"
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        height: 1
        color: Theme.componentBorder
        opacity: 0.5
    }

    Text {
        id: labelText

        visible: root.field.type !== "separator"
        anchors.verticalCenter: parent.verticalCenter
        width: root.labelWidth

        text: root.field.label || ""
        wrapMode: Text.WordWrap
        maximumLineCount: 2
        elide: Text.ElideRight
        lineHeight: 1.15

        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Loader {
        visible: root.field.type !== "separator"
        anchors {
            left: parent.left
            leftMargin: root.labelWidth + root.controlGap
            verticalCenter: parent.verticalCenter
        }

        sourceComponent: {
            switch (root.field.type) {
            case "separator": return null
            case "bool": return toggleField
            case "int":
            case "real": return numberField
            case "color": return colorField
            case "choice": return choiceField
            default: return stringField
            }
        }
    }

    Component { id: toggleField; ToggleField { path: root.field.path } }
    Component { id: stringField; StringField { path: root.field.path } }
    Component { id: colorField; ColorField { path: root.field.path } }
    Component {
        id: numberField
        NumberField { path: root.field.path; integer: root.field.type === "int" }
    }
    Component {
        id: choiceField
        ChoiceField {
            path: root.field.path
            options: root.field.options || []
            showInput: root.field.showInput !== false
        }
    }
}
