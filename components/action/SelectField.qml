import QtQuick
import QtQuick.Controls
import "../../services"
import "../../theme"

ComboBox {
    id: root

    required property string path
    property var options: []
    property var defaultValue: ""

    readonly property var normalizedOptions: options.map(option =>
        option && typeof option === "object"
            ? { label: String(option.label ?? option.value), value: option.value }
            : { label: String(option), value: option }
    )

    implicitHeight: 36
    textRole: "label"
    valueRole: "value"
    model: normalizedOptions
    currentIndex: {
        const value = ConfigStore.val(path, defaultValue)
        return normalizedOptions.findIndex(option => option.value === value)
    }

    onActivated: index => {
        const option = normalizedOptions[index]
        if (option)
            ConfigStore.setVal(path, option.value)
    }

    contentItem: Text {
        leftPadding: 12
        rightPadding: root.indicator.width + 8
        text: root.displayText
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Text {
        x: root.width - width - 10
        y: (root.height - height) / 2
        text: "expand_more"
        color: Theme.text
        font.family: Theme.iconFont
        font.pixelSize: Theme.iconSize
    }

    background: Rectangle {
        radius: Theme.cornerRadius
        color: Theme.componentSurface
        border.width: 1
        border.color: root.activeFocus ? Theme.accent : Theme.componentBorder
    }

    delegate: ItemDelegate {
        required property int index
        width: root.width
        highlighted: root.highlightedIndex === index
        contentItem: Text {
            text: root.normalizedOptions[index].label
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            color: parent.highlighted ? Theme.buttonHover : "transparent"
        }
    }

    popup: Popup {
        y: root.height
        width: root.width
        padding: 1
        implicitHeight: Math.min(contentItem.implicitHeight, 240)

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: root.popup.visible ? root.delegateModel : null
            currentIndex: root.highlightedIndex
            ScrollIndicator.vertical: ScrollIndicator {}
        }

        background: Rectangle {
            radius: Theme.cornerRadius
            color: Theme.componentSurface
            border.width: 1
            border.color: Theme.componentBorder
        }
    }
}
