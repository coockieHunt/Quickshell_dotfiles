import QtQuick
import "../../../components/action"
import "../../../components/info"
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var field
    required property real labelWidth
    required property real controlGap
    signal actionTriggered(string action)

    implicitWidth: contentLoader.implicitWidth
    implicitHeight: contentLoader.implicitHeight

    Rectangle {
        visible: root.field.path
            ? ConfigStore.isModified(root.field.path)
            : false
        width: 7
        height: 7
        radius: 3.5
        color: Theme.accent
        anchors {
            left: parent.left
            leftMargin: 0
            verticalCenter: parent.verticalCenter
        }
    }

    Loader {
        id: contentLoader
        width: parent.width

        sourceComponent: {
            switch (root.field.type) {
            case "bool": return toggleField
            case "button": return buttonField
            case "colorGrid": return colorGridField
            case "select": return selectField
            case "separator": return separatorField
            case "themeCards": return themeCardsField
            case "wallpaperPalette": return wallpaperPaletteField
            default: return null
            }
        }
    }

    Component {
        id: toggleField
        Row {
            width: parent.width
            spacing: root.controlGap

            Text {
                width: Math.min(
                    root.labelWidth,
                    Math.max(0, parent.width - toggleControl.width - parent.spacing)
                )
                leftPadding: ConfigStore.isModified(root.field.path) ? 12 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.field.label || ""
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
            }

            ToggleField {
                id: toggleControl
                anchors.verticalCenter: parent.verticalCenter
                path: root.field.path
                defaultValue: root.field.defaultValue ?? false
            }
        }
    }

    Component {
        id: selectField
        Row {
            width: parent.width
            spacing: root.controlGap

            Text {
                width: Math.min(root.labelWidth, Math.max(0, parent.width - parent.spacing))
                leftPadding: ConfigStore.isModified(root.field.path) ? 12 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.field.label || ""
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
            }

            SelectField {
                width: Math.max(0, parent.width - root.labelWidth - parent.spacing)
                path: root.field.path
                options: root.field.options || []
                defaultValue: root.field.defaultValue ?? ""
            }
        }
    }

    Component {
        id: buttonField
        Row {
            width: parent.width
            layoutDirection: root.field.alignRight
                ? Qt.RightToLeft : Qt.LeftToRight

            TextButton {
                text: root.field.buttonLabel || I18n.t("Exécuter")
                icon: root.field.buttonIcon || ""
                onClicked: root.actionTriggered(root.field.action || "")
            }
        }
    }

    Component {
        id: colorGridField
        Grid {
            id: colorsGrid
            width: parent.width
            columns: root.field.columns || 2
            spacing: root.field.spacing ?? 12

            Repeater {
                model: root.field.colors || []

                delegate: Rectangle {
                    required property var modelData
                    width: (colorsGrid.width
                            - colorsGrid.spacing * (colorsGrid.columns - 1))
                           / colorsGrid.columns
                    height: 64
                    radius: Theme.cornerRadius
                    color: Theme.componentSurface
                    border.width: 1
                    border.color: Theme.componentBorder

                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Rectangle {
                            visible: ConfigStore.isModified(modelData.path)
                            width: 7
                            height: 7
                            radius: 3.5
                            color: Theme.accent
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            width: parent.width - colorControl.implicitWidth - parent.spacing
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            elide: Text.ElideRight
                        }

                        ColorField {
                            id: colorControl
                            anchors.verticalCenter: parent.verticalCenter
                            path: modelData.path
                        }
                    }
                }
            }
        }
    }

    Component {
        id: separatorField
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.componentBorder
            opacity: 0.5
        }
    }

    Component {
        id: themeCardsField
        Item {
            width: parent.width
            implicitHeight: cardsFlow.childrenRect.height

            Flow {
                id: cardsFlow
                width: parent.width
                height: childrenRect.height
                spacing: root.field.spacing ?? 8

                Repeater {
                    model: root.field.options || []

                    delegate: ThemeCard {
                        required property var modelData

                        readonly property var colors: modelData.colors

                        themeName: modelData.label
                        accentColor: colors.accent
                        previewBackgroundColor: colors.bg
                        previewSurfaceColor: colors.surface
                        previewTextOnAccent: colors.textOnAccent
                        selected: Object.keys(modelData.values).every(
                            path => ConfigStore.val(path, undefined)
                                === modelData.values[path]
                        )
                        onThemeSelected: ConfigStore.setValues(modelData.values)
                    }
                }
            }
        }
    }

    Component {
        id: wallpaperPaletteField
        WallpaperPalette {
            width: parent.width
            height: root.field.height ?? 80
            colors: root.field.colors || []
            labels: root.field.labels || Theme.wallpaperPaletteLabels
            preview: root.field.preview ?? true
        }
    }
}
