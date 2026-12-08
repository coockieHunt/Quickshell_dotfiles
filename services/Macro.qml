import Quickshell
import Quickshell.Io
import QtQuick
import "../components"
import "../components/action"
import "../theme"

Scope {
    id: root
    property bool panelOpen: false
    property var keybindings: []
    property string keybindingsState: "idle"

    readonly property int keysColumnWidth: 210

    onPanelOpenChanged: {
        if (panelOpen)
            beginKeybindingsLoad()
    }

    KeybindingParser {
        id: keybindingParser
    }

    readonly property int macroCount: {
        let count = 0
        for (let i = 0; i < keybindings.length; i++) {
            if (keybindings[i].type === "binding")
                count++
        }
        return count
    }

    function openPanel() {
        panelOpen = true
    }

    function updateKeybindings(contents) {
        keybindings = keybindingParser.parseKeybindings(contents)
        keybindingsState = "loaded"
    }

    function beginKeybindingsLoad() {
        keybindings = []
        keybindingsState = "loading"
    }

    function failKeybindingsLoad() {
        keybindings = []
        keybindingsState = "error"
        console.warn("Lua keybindings file not found:", Theme.macrosFile)
    }

    Component {
        id: keybindingsFileView

        FileView {
            path: Theme.macrosFile
            watchChanges: true
            onPathChanged: root.beginKeybindingsLoad()
            onFileChanged: {
                root.beginKeybindingsLoad()
                reload()
            }
            onLoaded: root.updateKeybindings(text())
            onLoadFailed: root.failKeybindingsLoad()
        }
    }

    Loader {
        active: root.panelOpen
        sourceComponent: keybindingsFileView
    }

    DialogWindow {
        visible: root.panelOpen
        dialogWidth: 680
        dialogHeight: 600
        waylandNamespace: "quickshell-macros"
        onDismissed: root.panelOpen = false

        onVisibleChanged: {
            if (visible)
                Qt.callLater(() => focusItem.forceActiveFocus())
        }

        Item {
            id: focusItem
            anchors.fill: parent
            focus: root.panelOpen
            Keys.onEscapePressed: root.panelOpen = false

            Item {
                id: header
                anchors { top: parent.top; left: parent.left; right: parent.right }
                height: 56

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "keyboard"
                        color: Theme.accent
                        font.family: Theme.iconFont
                        font.pixelSize: Theme.iconSize + 4
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("Raccourcis clavier")
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize + 3
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: counterText.implicitWidth + 20
                    height: 26
                    radius: 0
                    color: Qt.rgba(
                        Theme.accent.r,
                        Theme.accent.g,
                        Theme.accent.b,
                        0.15
                    )

                    Text {
                        id: counterText
                        anchors.centerIn: parent
                        text: I18n.t(
                            root.macroCount > 1 ? "{n} macros" : "{n} macro",
                            { n: root.macroCount }
                        )
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
                    height: 1
                    color: Theme.componentBorder
                }
            }

            ListView {
                id: list
                anchors {
                    top: header.bottom
                    bottom: parent.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: 8
                    bottomMargin: 12
                    leftMargin: 20
                    rightMargin: 12
                }
                clip: true
                spacing: 2
                model: root.keybindings
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool isTitle: modelData.type === "title"

                    width: ListView.view.width - 8
                    height: isTitle ? 40 : 38

                    Text {
                        visible: row.isTitle
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        text: (row.modelData.title ?? "").toUpperCase()
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        font.weight: Font.Bold
                        font.letterSpacing: 1.2
                    }

                    Rectangle {
                        visible: !row.isTitle
                        anchors.fill: parent
                        radius: Theme.cornerRadius
                        color: rowMouse.containsMouse ? Theme.buttonHover : "transparent"

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }

                        Row {
                            id: keysRow
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            Repeater {
                                id: keysRepeater
                                model: row.isTitle ? [] :
                                    (row.modelData.shortcut ?? "")
                                        .split("+")
                                        .map(s => s.trim())
                                        .filter(s => s.length > 0)

                                delegate: Row {
                                    id: keyItem
                                    required property string modelData
                                    required property int index
                                    spacing: 4

                                    KeyCap {
                                        keyText: keyItem.modelData
                                    }

                                    Text {
                                        visible: keyItem.index < keysRepeater.count - 1
                                        text: "+"
                                        color: Theme.text
                                        opacity: 0.35
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSize - 2
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 8 + root.keysColumnWidth + 12
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.description ?? ""
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Text {
                visible: root.panelOpen
                    && (root.keybindingsState !== "loaded" || root.keybindings.length === 0)
                anchors.centerIn: parent
                width: parent.width - Theme.margin * 2
                text: {
                    if (root.keybindingsState === "loading")
                        return I18n.t("Chargement des raccourcis...")
                    if (root.keybindingsState === "error")
                        return "Impossible de lire le fichier des raccourcis :\n"
                            + Theme.macrosFile
                    return I18n.t("Aucun raccourci clavier trouvé.")
                }
                color: Theme.text
                opacity: root.keybindingsState === "error" ? 1 : 0.6
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }
        }
    }
}