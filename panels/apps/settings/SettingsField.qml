import QtQuick
import "../../../components/action"
import "../../../components/info"
import "../../../services"
import "../../../theme"
import "."

Item {
    id: root

    required property var field
    property var audioService: null
    property var keybindingStore: null

    signal actionTriggered(string action)

    property real labelWidth: 240
    property real controlGap: 16
    property real minRowHeight: 40

    readonly property bool stacked: root.field.layout === "stacked"
    readonly property bool hideLabel: root.field.type === "tabs"
        || root.field.type === "wallpaperPreview"
        || root.field.type === "keybindings"
    readonly property bool choice:
        root.field.type === "choice" || root.field.type === "select"
    readonly property bool wideControl:
        root.stacked || root.choice || root.field.type === "slider"
        || root.field.type === "tabs" || root.field.type === "timePair"
        || root.field.type === "sound"

    function revealTab(index) {
        if (root.field.type !== "tabs" || !fieldLoader.item
                || index < 0 || index >= (root.field.tabs || []).length) {
            console.warn("Unable to reveal settings tab:", index)
            return
        }
        fieldLoader.item.selectedTabIndex = index
        if (root.field.tabState)
            root.field.tabState.selectedIndex = index
        fieldLoader.item.forceLayout()
    }

    function enabledConditionMatches(condition) {
        if (typeof condition === "string")
            return ConfigStore.val(condition, false) === true
        if (condition && typeof condition === "object")
            return ConfigStore.val(condition.path, condition.defaultValue) === condition.value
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
            ? (root.hideLabel ? 0 : labelText.implicitHeight + controlGap)
                + fieldLoader.implicitHeight + (root.choice ? 0 : 12)
            : root.field.type === "timePair"
                ? fieldLoader.implicitHeight + 4
            : Math.max(minRowHeight, labelText.implicitHeight + 12,
                       root.choice || root.field.type === "slider"
                           || root.field.type === "color"
                           || root.field.type === "sound"
                           ? fieldLoader.implicitHeight + 4 : 0)
    opacity: locked ? 0.4 : 1
    enabled: !locked

    Behavior on opacity { NumberAnimation { duration: AnimationService.duration(120) } }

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

        visible: root.field.type !== "separator" && !root.hideLabel
        anchors {
            left: parent.left
            leftMargin: 12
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

    Rectangle {
        visible: root.field.path
            ? ConfigStore.isModified(root.field.path)
            : false
        width: 7
        height: 7
        radius: 3.5
        color: Theme.accent
        anchors {
            left: labelText.left
            leftMargin: -12
            verticalCenter: labelText.verticalCenter
        }
    }

    Loader {
        id: fieldLoader

        visible: root.field.type !== "separator"
        anchors {
            left: parent.left
            right: root.wideControl ? parent.right : undefined
            top: root.stacked
                 ? (root.hideLabel ? parent.top : labelText.bottom)
                 : undefined
            topMargin: root.stacked && !root.hideLabel ? root.controlGap : 0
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
            case "skeletonChoice": return skeletonChoiceField
            case "tabs": return tabsField
            case "timePair": return timePairField
            case "slider": return sliderField
            case "notificationPosition": return notificationPositionField
            case "audioDevice": return audioDeviceField
            case "sound": return soundField
            case "button": return buttonField
            case "wallpaperPreview": return wallpaperPreviewField
            case "keybindings": return keybindingsField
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
    Component {
        id: soundField
        SettingsSoundField {
            width: parent.width
            path: root.field.path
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
        id: wallpaperPreviewField
        SettingsWallpaperPreview {
            width: parent.width
            buttonLabel: root.field.buttonLabel
            buttonIcon: root.field.buttonIcon
            onOpenPicker: root.actionTriggered(root.field.action)
        }
    }
    Component {
        id: keybindingsField
        SettingsKeybindings {
            width: parent.width
            store: root.keybindingStore
        }
    }
    Component {
        id: numberField
        NumberField {
            path: root.field.path
            integer: root.field.type === "int"
            defaultValue: root.field.defaultValue ?? 0
            minimumValue: root.field.minimumValue ?? -Infinity
            maximumValue: root.field.maximumValue ?? Infinity
            strictInteger: root.field.strictInteger ?? false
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
        id: skeletonChoiceField
        SkeletonChoiceField {
            path: root.field.path
            options: root.field.options
            defaultValue: root.field.defaultValue
        }
    }
    Component {
        id: timePairField
        Row {
            width: parent ? parent.width : implicitWidth
            spacing: Theme.spacing

            Repeater {
                model: root.field.fields || []

                delegate: Column {
                    required property var modelData
                    width: (parent.width - parent.spacing) / 2
                    spacing: 4

                    Text {
                        width: parent.width
                        text: modelData.label
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }

                    StringField {
                        width: parent.width
                        path: modelData.path
                        defaultValue: modelData.defaultValue ?? ""
                        maxLength: 5
                    }
                }
            }
        }
    }
    Component {
        id: tabsField
        Column {
            id: tabsView
            width: parent ? parent.width : implicitWidth
            spacing: 8
            readonly property var tabs: root.field.tabs || []
            property int selectedTabIndex: root.field.tabState
                ? (root.field.tabState.selectedIndex ?? 0) : 0

            TabBar {
                width: parent.width
                height: 40
                tabs: tabsView.tabs.map(tab => ({
                    label: tab.label,
                    icon: tab.icon || ""
                }))
                selectedIndex: tabsView.selectedTabIndex
                onSelected: index => {
                    const selectedTab = tabsView.tabs[index]
                    if (!selectedTab)
                        return

                    tabsView.selectedTabIndex = index
                    if (root.field.tabState)
                        root.field.tabState.selectedIndex = index
                    if (selectedTab.onSelect)
                        ConfigStore.setValues(selectedTab.onSelect)
                }
            }
            Repeater {
                model: {
                    const selectedTab = tabsView.tabs[tabsView.selectedTabIndex]
                    return selectedTab ? selectedTab.elements || [] : []
                }

                delegate: SettingsFieldElement {
                    required property var modelData
                    width: tabsView.width
                    labelWidth: root.labelWidth
                    controlGap: root.controlGap
                    field: modelData
                    onActionTriggered: action => root.actionTriggered(action)
                }
            }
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
    Component {
        id: audioDeviceField
        SettingsAudioDevice {
            audioService: root.audioService
            input: root.field.input === true
        }
    }
}
