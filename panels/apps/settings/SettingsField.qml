import QtQuick
import "../../../components/action"
import "../../../components/info"
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var field

    signal actionTriggered(string action)

    property real labelWidth: 240
    property real controlGap: 16
    property real minRowHeight: 40

    readonly property bool stacked: root.field.layout === "stacked"
    readonly property bool choice:
        root.field.type === "choice" || root.field.type === "select"
    readonly property bool wideControl:
        root.stacked || root.choice || root.field.type === "slider"

    function enabledConditionMatches(condition) {
        if (typeof condition === "string")
            return ConfigStore.val(condition, false) === true
        if (condition && typeof condition === "object")
            return ConfigStore.val(condition.path, undefined) === condition.value
        return true
    }

    readonly property bool locked:
        (!!root.field.disabledWhen
         && ConfigStore.val(root.field.disabledWhen, false) === true)
        || (!!root.field.enabledWhen
            && !root.enabledConditionMatches(root.field.enabledWhen))

    height: root.field.type === "separator"
        ? 13
        : root.stacked
            ? labelText.implicitHeight + controlGap + fieldLoader.implicitHeight
                + (root.choice ? 0 : 12)
            : Math.max(minRowHeight, labelText.implicitHeight + 12,
                       root.choice || root.field.type === "slider"
                           ? fieldLoader.implicitHeight + 4 : 0)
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
        anchors {
            left: parent.left
            top: root.stacked ? parent.top : undefined
            verticalCenter: root.stacked ? undefined : parent.verticalCenter
        }
        width: root.stacked ? parent.width : root.labelWidth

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
        id: fieldLoader

        visible: root.field.type !== "separator"
        anchors {
            left: parent.left
            right: root.wideControl ? parent.right : undefined
            top: root.stacked ? labelText.bottom + root.controlGap : undefined
            leftMargin: root.stacked ? 0 : root.labelWidth + root.controlGap
            verticalCenter: root.stacked ? undefined : parent.verticalCenter
        }

        sourceComponent: {
            switch (root.field.type) {
            case "separator": return null
            case "bool": return toggleField
            case "int":
            case "real": return numberField
            case "color": return colorField
            case "choice": return choiceField
            case "select": return selectField
            case "slider": return sliderField
            case "notificationPosition": return notificationPositionField
            case "button": return buttonField
            default: return stringField
            }
        }
    }

    Component {
        id: toggleField
        ToggleField {
            path: root.field.path
            defaultValue: root.field.defaultValue ?? false
        }
    }
    Component {
        id: stringField
        StringField {
            path: root.field.path
            defaultValue: root.field.defaultValue ?? ""
            maxLength: root.field.maxLength ?? 32767
        }
    }
    Component { id: colorField; ColorField { path: root.field.path } }
    Component {
        id: buttonField
        TextButton {
            text: root.field.buttonLabel || I18n.t("Exécuter")
            icon: root.field.buttonIcon || ""
            onClicked: root.actionTriggered(root.field.action || "")
        }
    }
    Component {
        id: numberField
        NumberField {
            path: root.field.path
            integer: root.field.type === "int"
            defaultValue: root.field.defaultValue ?? 0
        }
    }
    Component {
        id: choiceField
        ChoiceField {
            path: root.field.path
            options: root.field.options || []
            defaultValue: root.field.defaultValue ?? ""
            showInput: root.field.showInput !== false
            wrap: true
        }
    }
    Component {
        id: selectField
        SelectField {
            path: root.field.path
            options: root.field.options || []
            defaultValue: root.field.defaultValue ?? ""
        }
    }
    Component {
        id: sliderField
        SettingsSliderField {
            path: root.field.path
            minimumValue: root.field.minimumValue
            maximumValue: root.field.maximumValue
            stepSize: root.field.stepSize ?? 1
            unit: root.field.unit || ""
            integer: root.field.integer !== false
            defaultValue: root.field.defaultValue ?? root.field.minimumValue
        }
    }
    Component {
        id: notificationPositionField
        NotificationPositionField { path: root.field.path }
    }
}
