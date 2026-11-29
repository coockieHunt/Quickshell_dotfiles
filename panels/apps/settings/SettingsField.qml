import QtQuick
import "../../../components/action"
import "../../../components/info"
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var field
    property real labelWidth: 240

    readonly property bool locked:
        !!root.field.disabledWhen
        && ConfigStore.val(root.field.disabledWhen, false) === true

    height: 38
    opacity: locked ? 0.4 : 1
    enabled: !locked

    Behavior on opacity { NumberAnimation { duration: 120 } }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: root.labelWidth
        elide: Text.ElideRight
        text: root.field.label
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Loader {
        anchors {
            left: parent.left
            leftMargin: root.labelWidth + 10
            verticalCenter: parent.verticalCenter
        }
        sourceComponent: {
            switch (root.field.type) {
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
        ChoiceField { path: root.field.path; options: root.field.options || [] }
    }
}