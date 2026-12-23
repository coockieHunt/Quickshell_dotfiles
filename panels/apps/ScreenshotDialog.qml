pragma ComponentBehavior: Bound

import Quickshell.Io
import QtQuick
import "../../components"
import "../../components/action"
import "../../theme"

DialogWindow {
    id: root

    dialogWidth: 520
    dialogHeight: 230
    waylandNamespace: "quickshell-screenshot"
    onDismissed: root.visible = false

    property int currentIndex: 0
    property string pendingMode: ""
    property bool pendingSatty: false
    property string errorText: ""

    readonly property var modes: [
        { id: "region", key: "1", label: I18n.t("Zone") },
        { id: "window", key: "2", label: I18n.t("Fenêtre") },
        { id: "screen", key: "3", label: I18n.t("Écran") }
    ]

    function toggle() {
        if (captureProcess.running || delay.running)
            return
        visible = !visible
    }

    IpcHandler {
        target: "screenshot"
        function toggle(): void { root.toggle() }
        function region(): void { root.capture("region", false) }
        function window(): void { root.capture("window", false) }
        function screen(): void { root.capture("screen", false) }
        function regionSatty(): void { root.capture("region", true) }
        function windowSatty(): void { root.capture("window", true) }
        function screenSatty(): void { root.capture("screen", true) }
        function directory(): string { return Theme.screenshotDirectory }
    }

    function capture(mode, withSatty) {
        if (captureProcess.running || delay.running)
            return

        errorText = ""
        pendingMode = mode
        pendingSatty = withSatty
        visible = false
        delay.start()
    }

    function captureFromInput(mode, event) {
        capture(mode, (event.modifiers & Qt.ControlModifier) !== 0)
    }

    function move(step) {
        currentIndex = (currentIndex + step + modes.length) % modes.length
    }

    onVisibleChanged: {
        if (visible) {
            currentIndex = 0
            Qt.callLater(() => dialogContent.forceActiveFocus())
        }
    }

    Timer {
        id: delay
        interval: 250
        onTriggered: {
            const command = ["sh", Theme.scriptsDir + "/shot-" + root.pendingMode + ".sh"]
            if (root.pendingSatty)
                command.push("--satty")
            captureProcess.command = command
            captureProcess.running = true
        }
    }

    Process {
        id: captureProcess
        environment: ({ QUICKSHELL_SCREENSHOT_DIR: Theme.screenshotDirectory })

        stderr: SplitParser {
            onRead: line => console.warn("Screenshot:", line)
        }

        onExited: exitCode => {
            if (exitCode !== 0 && exitCode !== 130) {
                root.errorText = I18n.t("La capture a échoué. Vérifiez grim, slurp, jq, wl-copy et Satty.")
                root.visible = true
            }
        }
    }

    Column {
        id: dialogContent
        anchors.fill: parent
        anchors.margins: Theme.margin
        spacing: Theme.spacing
        focus: true

        Keys.onEscapePressed: root.close()
        Keys.onLeftPressed: root.move(-1)
        Keys.onRightPressed: root.move(1)
        Keys.onTabPressed: root.move(1)
        Keys.onBacktabPressed: root.move(-1)
        Keys.onReturnPressed: event =>
            root.captureFromInput(root.modes[root.currentIndex].id, event)
        Keys.onEnterPressed: event =>
            root.captureFromInput(root.modes[root.currentIndex].id, event)
        Keys.onPressed: event => {
            const xkbNumberRowFirst = 10
            const xkbNumberRowLast = xkbNumberRowFirst + root.modes.length - 1
            const index = event.nativeScanCode >= xkbNumberRowFirst && event.nativeScanCode <= xkbNumberRowLast
                ? event.nativeScanCode - xkbNumberRowFirst : event.key - Qt.Key_1
            if (index >= 0 && index < root.modes.length) {
                root.captureFromInput(root.modes[index].id, event)
                event.accepted = true
            }
        }

        Text {
            width: parent.width
            height: 32
            verticalAlignment: Text.AlignVCenter
            text: I18n.t("Capture d’écran")
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 2
            font.weight: Font.DemiBold
        }

        Row {
            id: choices
            width: parent.width
            height: parent.height - 32 - 22 - dialogContent.spacing * 2
            spacing: Theme.spacing

            Repeater {
                model: root.modes

                delegate: Rectangle {
                    id: card
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.currentIndex === index

                    width: (choices.width - choices.spacing * 2) / 3
                    height: choices.height
                    radius: Theme.cornerRadius
                    color: selected
                        ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                        : Theme.componentSurface
                    border.width: selected ? 1 : 0
                    border.color: Theme.accent

                    Column {
                        anchors.centerIn: parent
                        spacing: 10

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 72
                            height: 46
                            radius: 3
                            color: card.modelData.id === "screen"
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55)
                                : "transparent"
                            border.width: 1
                            border.color: Theme.text

                            Rectangle {
                                visible: card.modelData.id !== "screen"
                                x: card.modelData.id === "window" ? 10 : 22
                                y: card.modelData.id === "window" ? 8 : 14
                                width: card.modelData.id === "window" ? 50 : 34
                                height: card.modelData.id === "window" ? 30 : 22
                                color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55)
                                border.width: card.modelData.id === "region" ? 1 : 0
                                border.color: Theme.accent

                                Rectangle {
                                    visible: card.modelData.id === "window"
                                    width: parent.width
                                    height: 6
                                    color: Theme.text
                                }
                            }
                        }

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 22
                            spacing: 6

                            KeyCap {
                                id: shortcutKey
                                keyText: card.modelData.key
                                height: parent.height
                            }

                            Text {
                                width: Math.min(implicitWidth,
                                    Math.max(0, card.width - shortcutKey.width - parent.spacing - 8))
                                height: parent.height
                                text: card.modelData.label
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.currentIndex = card.index
                        onClicked: mouse => root.captureFromInput(card.modelData.id, mouse)
                    }
                }
            }
        }

        Text {
            width: parent.width
            height: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.errorText.length > 0
                ? root.errorText
                : I18n.t("Entrée : capturer · Ctrl : Satty · Échap : fermer")
            color: root.errorText.length > 0 ? Theme.danger : Theme.text
            opacity: root.errorText.length > 0 ? 1 : 0.6
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
            elide: Text.ElideRight
        }
    }
}
