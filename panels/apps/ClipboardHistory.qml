import Quickshell
import Quickshell.Io
import QtQuick
import "../../components"
import "../../theme"

DialogWindow {
    id: root

    dialogWidth: 620
    dialogHeight: 500
    waylandNamespace: "quickshell-clipboard-history"
    onDismissed: root.visible = false

    property var entries: []
    property string historyState: "idle"
    property string copyError: ""
    readonly property var filteredEntries: {
        const query = search.text.trim().toLowerCase()
        return query.length === 0
            ? root.entries
            : root.entries.filter(entry => entry.text.toLowerCase().includes(query))
    }

    function toggle() {
        visible = !visible
        if (visible)
            refresh()
    }

    function refresh() {
        if (historyProcess.running)
            return

        entries = []
        copyError = ""
        historyState = "loading clipboard"
        historyProcess.running = true
    }

    function copyEntry(entry) {
        if (!entry || copyProcess.running)
            return

        copyError = ""
        copyProcess.command = [
            "bash",
            "-o",
            "pipefail",
            "-c",
            "cliphist list | awk -F '\\t' -v id=\"$1\" '$1 == id { print $0 }' | cliphist decode | wl-copy",
            "clipboard-history",
            entry.id
        ]
        copyProcess.running = true
    }

    onVisibleChanged: {
        if (visible) {
            search.text = ""
            Qt.callLater(() => search.forceActiveFocus())
        }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.toggle() }
    }

    Process {
        id: historyProcess
        command: ["cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.entries = text.split("\n")
                    .map(line => {
                        const separator = line.indexOf("\t")
                        if (separator < 1)
                            return null

                        const id = line.slice(0, separator)
                        if (!/^\d+$/.test(id))
                            return null

                        return {
                            id: id,
                            text: line.slice(separator + 1)
                        }
                    })
                    .filter(entry => entry !== null)
                root.historyState = "loaded"
            }
        }

        stderr: SplitParser {
            onRead: line => console.warn("Clipboard history:", line)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.historyState = "error"
                console.warn("Could not read clipboard history (exit code", exitCode, ")")
            }
        }
    }

    Process {
        id: copyProcess

        stderr: SplitParser {
            onRead: line => console.warn("Clipboard copy:", line)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.close()
            } else {
                root.copyError = I18n.t("Impossible de copier cet élément.")
                console.warn("Could not copy clipboard history item (exit code", exitCode, ")")
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.margin
        spacing: Theme.spacing

        Row {
            width: parent.width
            height: 32
            spacing: Theme.spacing

            Text {
                width: parent.width - countLabel.width - parent.spacing
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: I18n.t("Historique du presse-papiers")
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 2
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                id: countLabel
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: I18n.t("{n} élément(s)", { n: root.filteredEntries.length })
                color: Theme.text
                opacity: 0.6
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
            }
        }

        Rectangle {
            width: parent.width
            height: 36
            radius: Theme.cornerRadius
            color: Theme.componentSurface

            TextInput {
                id: search
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                selectByMouse: true
                Keys.onEscapePressed: root.close()
                Keys.onDownPressed: historyList.incrementCurrentIndex()
                Keys.onUpPressed: historyList.decrementCurrentIndex()
                Keys.onReturnPressed: {
                    if (historyList.currentIndex >= 0)
                        root.copyEntry(root.filteredEntries[historyList.currentIndex])
                }
                onTextChanged: historyList.currentIndex =
                    root.filteredEntries.length > 0 ? 0 : -1

                Text {
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    text: I18n.t("Rechercher dans l’historique…")
                    color: Theme.text
                    opacity: 0.45
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    visible: search.text.length === 0
                    enabled: false
                }
            }
        }

        ListView {
            id: historyList
            width: parent.width
            height: parent.height - 32 - 36 - Theme.spacing * 3 - footer.height
            clip: true
            spacing: 3
            model: root.filteredEntries
            currentIndex: root.filteredEntries.length > 0 ? 0 : -1
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: historyList.width
                height: 56
                radius: Theme.cornerRadius
                color: historyList.currentIndex === index
                    ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                    : rowMouse.containsMouse ? Theme.buttonHover : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    text: modelData.text.length > 0 ? modelData.text : I18n.t("(vide)")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: historyList.currentIndex = index
                    onClicked: root.copyEntry(modelData)
                }
            }
        }

        Item {
            id: footer
            width: parent.width
            height: 22

            Text {
                anchors.fill: parent
                text: root.copyError.length > 0
                    ? root.copyError
                    : root.historyState === "loading"
                        ? I18n.t("Chargement de l’historique…")
                        : root.historyState === "error"
                            ? I18n.t("Impossible de lire l’historique. Vérifiez que cliphist est installé.")
                            : root.filteredEntries.length === 0
                                ? I18n.t("Aucun élément dans l’historique.")
                                : I18n.t("↑ ↓ pour naviguer · Entrée pour copier · Échap pour fermer")
                color: "#ffffff"
                opacity: root.copyError.length > 0 || root.historyState === "error"
                    ? 1 : 0.6
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}