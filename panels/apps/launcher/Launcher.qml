import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Quickshell.Hyprland
import "../../../components"
import "../../../components/action"
import "../../../services"
import "../../../theme"
import "."

PanelWindow {
    id: root
    visible: false

    property var activeApplet: null
    readonly property bool appMode: activeApplet === null

    property bool ctrlHeld: false
    property bool altHeld: false

    readonly property var applets: [webApplet, termApplet, calcApplet, emojiApplet]

    readonly property string activePrefix: activeApplet ? activeApplet.prefix + " " : ""

    readonly property string effectiveQuery: search.text.trim()
    readonly property bool hasQuery: effectiveQuery.length > 0

    function toggle() { visible = !visible }

    function runEntry(entry, fullscreen) {
        entry.execute()
        root.visible = false
        if (fullscreen)
            fullscreenTimer.restart()
    }
    function launchEntry(entry, newWorkspace, fullscreen) {
        if (!entry) return
        if (newWorkspace) {
            if (workspaceProcess.running) {
                console.warn("Launcher: a workspace change is already in progress")
                return
            }
            workspaceProcess.entry = entry
            workspaceProcess.fullscreen = fullscreen === true
            workspaceProcess.running = true
        } else {
            runEntry(entry, fullscreen === true)
        }
    }

    Process {
        id: workspaceProcess
        property var entry: null
        property bool fullscreen: false
        command: ["hyprctl", "dispatch", Hyprland.usingLua
            ? 'hl.dsp.focus({ workspace = "empty" })'
            : "workspace empty"]
        stdout: StdioCollector { id: workspaceOutput }
        stderr: SplitParser { onRead: line => console.warn("Launcher workspace:", line) }
        onExited: (exitCode, exitStatus) => {
            const pendingEntry = entry
            const pendingFullscreen = fullscreen
            entry = null
            fullscreen = false
            if (exitCode !== 0 || exitStatus !== 0) {
                console.warn("Launcher workspace change failed:", exitCode, exitStatus, workspaceOutput.text)
                return
            }
            if (pendingEntry) root.runEntry(pendingEntry, pendingFullscreen)
            else root.visible = false
        }
    }

    Timer {
        id: fullscreenTimer
        interval: Theme.launcherFullscreenDelayMs
        repeat: false
        onTriggered: fullscreenProcess.running = true
    }

    Process {
        id: fullscreenProcess
        command: Hyprland.usingLua
            ? ["hyprctl", "dispatch", 'hl.dsp.window.fullscreen({ action = "set", mode = "fullscreen" })']
            : ["hyprctl", "dispatch", "fullscreen", "0"]
        stdout: StdioCollector { id: fullscreenOutput }
        stderr: SplitParser { onRead: line => console.warn("Launcher fullscreen:", line) }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 || exitStatus !== 0)
                console.warn("Launcher fullscreen failed:", exitCode, exitStatus, fullscreenOutput.text)
            else if (fullscreenOutput.text.trim().startsWith("warning:"))
                console.warn("Launcher fullscreen:", fullscreenOutput.text.trim())
        }
    }

    function toggleApplet(applet) {
        root.activeApplet = (root.activeApplet === applet) ? null : applet
        list.currentIndex = 0
        search.forceActiveFocus()
    }

    property var results: {
        if (!appMode)
            return []
        if (desktopEntryParser.status !== Loader.Ready)
            return []
        return desktopEntryParser.item.filterApplications(
            DesktopEntries.applications.values, search.text)
    }

    property bool detailsVisible: false
    readonly property int detailsWidth: 280
    readonly property real launcherWidth: Math.min(
        Math.max(0, width - 32 - (detailsVisible ? detailsWidth : 0)),
        Math.max(560, Math.round(width * 0.35))
    )
    readonly property var selectedEntry: list.currentIndex >= 0
        && list.currentIndex < results.length ? results[list.currentIndex] : null

    onVisibleChanged: {
        if (visible) {
            root.activeApplet = null
            root.ctrlHeld = false
            root.altHeld = false
            search.text = ""
            list.currentIndex = 0
            search.forceActiveFocus()
        }
    }

    implicitWidth: 560
    implicitHeight: 420
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-launcher"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle() }
    }

    WebApplet {
        id: webApplet
        prefix: Theme.launcherWebPrefix
        searchUrl: Theme.launcherSearchUrl
        query: root.effectiveQuery
        onCloseRequested: root.visible = false
    }

    TermApplet {
        id: termApplet
        prefix: Theme.launcherTermPrefix
        query: root.effectiveQuery
        onCloseRequested: root.visible = false
    }

    CalcApplet {
        id: calcApplet
        prefix: (Theme.launcherCalcPrefix !== undefined && Theme.launcherCalcPrefix.length > 0)
            ? Theme.launcherCalcPrefix
            : "="
        query: root.effectiveQuery
        onCloseRequested: root.visible = false
    }

    EmojiApplet {
        id: emojiApplet
        prefix: Theme.launcherEmojiPrefix
        onCloseRequested: root.visible = false
    }

    Loader {
        id: desktopEntryParser
        source: Qt.resolvedUrl("../../../services/DesktopEntryParser.qml")
    }

    ModalBackdrop {
        anchors.fill: parent
        onDismissed: root.visible = false
        shown: root.visible
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.launcherWidth + (root.detailsVisible ? root.detailsWidth : 0)
        height: root.implicitHeight
        radius: Theme.cornerRadius
        color: Qt.rgba(
            Theme.componentBackground.r * 0.97 + Theme.accent.r * 0.03,
            Theme.componentBackground.g * 0.97 + Theme.accent.g * 0.03,
            Theme.componentBackground.b * 0.97 + Theme.accent.b * 0.03,
            Theme.componentBackground.a
        )
        border.color: Theme.componentBorder
        border.width: 1

        Behavior on width {
            NumberAnimation { duration: AnimationService.duration(140); easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: launcherPanel
            width: root.launcherWidth
            height: root.implicitHeight
            anchors.left: parent.left
            color: "transparent"
            border.width: 0

            MouseArea {
                anchors.fill: parent
            }

            Column {
                anchors.fill: parent
                anchors.margins: Theme.margin
                spacing: Theme.spacing

                Rectangle {
                    id: searchBox
                    width: parent.width
                    height: 36
                    radius: Theme.cornerRadius
                    color: Theme.componentSurface

                    Text {
                        id: prefixOverlay
                        visible: !root.appMode
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.activePrefix
                        color: Theme.accent
                        font.family: Theme.monoFont
                        font.pixelSize: Theme.fontSize
                        font.weight: Font.Bold
                        z: 2
                    }

                    TextInput {
                        id: search
                        anchors.fill: parent
                        anchors.leftMargin: 10 + (!root.appMode ? prefixOverlay.implicitWidth : 0)
                        anchors.rightMargin: root.appMode && !root.hasQuery ? 138 : 64
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: (root.activeApplet && root.activeApplet.monoInput)
                            ? Theme.monoFont
                            : Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        z: 1

                        Keys.onEscapePressed: {
                            if (!root.appMode && search.text.length > 0) {
                                search.text = ""
                            } else if (!root.appMode) {
                                root.activeApplet = null
                            } else {
                                root.visible = false
                            }
                        }
                        Keys.onDownPressed: {
                            if (root.activeApplet
                                && root.activeApplet.handleNavigation(
                                    Qt.Key_Down,
                                    Math.max(1, Math.floor(emojiPicker.width / 48))
                                ))
                                return
                            list.incrementCurrentIndex()
                        }
                        Keys.onUpPressed: {
                            if (root.activeApplet
                                && root.activeApplet.handleNavigation(
                                    Qt.Key_Up,
                                    Math.max(1, Math.floor(emojiPicker.width / 48))
                                ))
                                return
                            list.decrementCurrentIndex()
                        }
                        Keys.onLeftPressed: {
                            if (root.activeApplet)
                                root.activeApplet.handleNavigation(Qt.Key_Left, 1)
                        }
                        Keys.onRightPressed: {
                            if (root.activeApplet)
                                root.activeApplet.handleNavigation(Qt.Key_Right, 1)
                        }
                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_Control) root.ctrlHeld = true
                            if (event.key === Qt.Key_Alt) root.altHeld = true

                            if (event.key === Qt.Key_Backspace
                                && !root.appMode
                                && search.text.length === 0) {
                                root.activeApplet = null
                                event.accepted = true
                                return
                            }
                            if (event.modifiers & Qt.ControlModifier) {
                                if (event.key === Qt.Key_I) {
                                    root.detailsVisible = !root.detailsVisible
                                    event.accepted = true
                                    return
                                }
                                const target = root.applets.find(
                                    a => a.shortcutKeys.indexOf(event.key) >= 0)
                                if (target) {
                                    const consumed = root.activeApplet === target
                                        && target.handleShortcut(event.key)
                                    if (!consumed)
                                        root.toggleApplet(target)
                                    event.accepted = true
                                }
                            }
                        }
                        Keys.onReleased: function(event) {
                            if (event.key === Qt.Key_Control) root.ctrlHeld = false
                            if (event.key === Qt.Key_Alt) root.altHeld = false
                        }
                        Keys.onReturnPressed: function(event) {
                            if (root.activeApplet) {
                                root.activeApplet.submit()
                            } else if (root.selectedEntry) {
                                root.launchEntry(
                                    root.selectedEntry,
                                    (event.modifiers & Qt.ControlModifier) !== 0,
                                    (event.modifiers & Qt.AltModifier) !== 0
                                )
                            } else {
                                webApplet.search()
                            }
                        }

                        onTextChanged: {
                            if (root.appMode) {
                                const match = root.applets.find(
                                    a => a.prefix.length > 0 && a.prefix === text)
                                if (match) {
                                    root.activeApplet = match
                                    text = ""
                                    return
                                }
                            }
                            list.currentIndex = 0
                        }
                    }

                    Row {
                        visible: root.appMode && !root.hasQuery
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        KeyCap {
                            keyText: "Ctrl"
                            height: 22
                            accentColor: root.detailsVisible
                                ? Theme.accent
                                : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.72)
                        }

                        Text {
                            text: "+"
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                            font.family: Theme.monoFont
                            font.pixelSize: Theme.fontSize - 2
                        }

                        KeyCap {
                            keyText: "I"
                            height: 22
                            accentColor: root.detailsVisible
                                ? Theme.accent
                                : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.72)
                        }

                        Text {
                            text: I18n.t("Informations")
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }
                    }

                    Rectangle {
                        visible: !root.appMode
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: modeText.implicitWidth + 12
                        height: 22
                        radius: Theme.cornerRadius
                        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)

                        Text {
                            id: modeText
                            anchors.centerIn: parent
                            text: root.activeApplet ? root.activeApplet.badge : ""
                            color: Theme.accent
                            font.family: Theme.monoFont
                            font.pixelSize: Theme.fontSize - 2
                            font.weight: Font.DemiBold
                        }
                    }

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10 + (!root.appMode ? prefixOverlay.implicitWidth : 0)
                        anchors.rightMargin: root.appMode && !root.hasQuery ? 138 : 64
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.activeApplet
                            ? root.activeApplet.placeholder
                            : I18n.t("Rechercher une application...")
                        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        visible: search.text.length === 0
                        enabled: false
                    }
                }

                Item {
                    id: resultsArea
                    width: parent.width
                    height: Math.max(0, parent.height - searchBox.height - footerRow.height - Theme.spacing * 2)
                    ListView {
                        id: list
                        anchors.fill: parent
                        clip: true
                        model: root.results
                        currentIndex: 0
                        highlightMoveDuration: 80

                        onCountChanged: {
                            if (currentIndex < 0 && count > 0)
                                currentIndex = 0
                        }

                        Column {
                            anchors.centerIn: parent
                            width: parent.width - 32
                            spacing: 8
                            visible: !root.appMode && root.activeApplet !== emojiApplet
                            z: 1

                            Text {
                                width: parent.width
                                text: root.activeApplet ? root.activeApplet.message : ""
                                color: (root.activeApplet && root.activeApplet.emphasized)
                                    ? Theme.text
                                    : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.78)
                                font.family: (root.activeApplet && root.activeApplet.monoMessage)
                                    ? Theme.monoFont
                                    : Theme.fontFamily
                                font.pixelSize: (root.activeApplet && root.activeApplet.emphasized)
                                    ? Theme.fontSize + 10
                                    : Theme.fontSize
                                font.weight: (root.activeApplet && root.activeApplet.emphasized)
                                    ? Font.Bold
                                    : Font.Normal
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                visible: root.activeApplet && root.activeApplet.subMessage.length > 0
                                text: root.activeApplet ? root.activeApplet.subMessage : ""
                                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.58)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 32
                            visible: root.appMode && root.hasQuery && root.results.length === 0
                            text: I18n.t("0 trouvée\nAppuyez sur Entrée pour chercher sur Internet")
                            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            z: 1
                        }

                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            property bool selected: ListView.isCurrentItem

                            width: list.width
                            height: 36
                            radius: Theme.cornerRadius
                            color: selected
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                                : "transparent"

                            Image {
                                id: appIcon
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 22
                                height: 22
                                source: Quickshell.iconPath(
                                    modelData.icon,
                                    "application-x-executable"
                                )
                            }

                            Text {
                                anchors.left: appIcon.right
                                anchors.leftMargin: 10
                                anchors.right: selected ? workspaceHint.left : parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                elide: Text.ElideRight
                            }

                            Row {
                                id: workspaceHint
                                visible: selected && root.appMode
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                Text {
                                    visible: root.ctrlHeld || root.altHeld
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: root.altHeld
                                        ? I18n.t("Plein écran")
                                        : I18n.t("Nouveau workspace")
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                }

                                KeyCap {
                                    visible: root.ctrlHeld || !root.altHeld
                                    keyText: "Ctrl"
                                    height: 20
                                    accentColor: root.ctrlHeld
                                        ? Theme.accent
                                        : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                                }

                                Text {
                                    visible: !root.ctrlHeld && !root.altHeld
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "·"
                                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.4)
                                    font.family: Theme.monoFont
                                    font.pixelSize: Theme.fontSize - 2
                                }

                                KeyCap {
                                    visible: root.altHeld || !root.ctrlHeld
                                    keyText: "Alt"
                                    height: 20
                                    accentColor: root.altHeld
                                        ? Theme.accent
                                        : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "+"
                                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                                    font.family: Theme.monoFont
                                    font.pixelSize: Theme.fontSize - 2
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "[" + I18n.t("Lancer") + "]"
                                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
                                    font.family: Theme.monoFont
                                    font.pixelSize: Theme.fontSize - 2
                                }

                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true

                                onEntered: list.currentIndex = index

                                onClicked: function(mouse) {
                                    list.currentIndex = index
                                    root.launchEntry(
                                        modelData,
                                        (mouse.modifiers & Qt.ControlModifier) !== 0,
                                        (mouse.modifiers & Qt.AltModifier) !== 0
                                    )
                                }
                            }
                        }
                    }
                    Column {
                        id: emojiPicker
                        anchors.fill: parent
                        visible: root.activeApplet === emojiApplet
                        spacing: Theme.spacing
                        z: 2

                        Row {
                            width: parent.width
                            height: 62
                            spacing: Theme.spacing

                            Text {
                                width: 64
                                height: parent.height
                                text: emojiApplet.selectedEmoji
                                    ? emojiApplet.selectedEmoji.emoji
                                    : ""
                                color: Theme.text
                                font.pixelSize: 40
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 64 - parent.spacing
                                spacing: 4

                                Text {
                                    width: parent.width
                                    text: I18n.t("Appuie sur Entrée pour copier")
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                }

                                Text {
                                    width: parent.width
                                    text: I18n.t("{n} emojis", {
                                        n: emojiApplet.filteredEmojis.length
                                    })
                                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.58)
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: Math.max(0, parent.height - 62 - parent.spacing)
                            GridView {
                                id: emojiResultsGrid
                                anchors.fill: parent
                                cellWidth: 48
                                cellHeight: 48
                                clip: true
                                model: emojiApplet.filteredEmojis
                                currentIndex: emojiApplet.selectedIndex

                                delegate: Rectangle {
                                    required property var modelData
                                    required property int index
                                    width: emojiResultsGrid.cellWidth
                                    height: emojiResultsGrid.cellHeight
                                    radius: Theme.cornerRadius
                                    color: index === emojiApplet.selectedIndex
                                        ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18)
                                        : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.emoji
                                        font.pixelSize: 25
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onEntered: emojiApplet.select(index)
                                        onClicked: {
                                            emojiApplet.select(index)
                                            emojiApplet.submit()
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: emojiApplet.filteredEmojis.length === 0
                                text: I18n.t("Aucun emoji trouvé")
                                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                            }
                        }
                    }
                }

                Row {
                    id: footerRow
                    width: parent.width
                    height: 20
                    spacing: Theme.spacing / 2

                    Text {
                        width: Math.max(
                            0,
                            parent.width
                            - (root.appMode ? shortcutHintRow.implicitWidth : 0)
                            - footerDivider.implicitWidth
                            - countLabel.implicitWidth - detailsButton.width - desktopFolderButton.width
                            - parent.spacing * (root.appMode ? 5 : 4)
                        )
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        text: root.activeApplet
                            ? root.activeApplet.label
                            : (root.selectedEntry ? root.selectedEntry.id : "")
                        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Row {
                        id: shortcutHintRow
                        height: parent.height
                        spacing: 8
                        visible: root.appMode

                        Repeater {
                            model: root.applets

                            delegate: Row {
                                required property var modelData
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.prefix
                                    color: Theme.accent
                                    font.family: Theme.monoFont
                                    font.pixelSize: Theme.fontSize - 2
                                    font.weight: Font.Bold
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.footerHint
                                    color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.55)
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                }
                            }
                        }
                    }

                    Text {
                        id: footerDivider
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        text: "|"
                        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.25)
                        font.family: Theme.monoFont
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Text {
                        id: countLabel
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        text: I18n.t(
                            root.results.length === 1
                                ? "{n} application" : "{n} applications",
                            { n: root.results.length }
                        )
                        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    BarButton {
                        id: detailsButton
                        width: 20
                        height: 20
                        label: "info"
                        tooltip: root.detailsVisible
                            ? I18n.t("Masquer les détails (Ctrl+I)")
                            : I18n.t("Afficher les détails (Ctrl+I)")
                        highlighted: root.detailsVisible
                        onClicked: root.detailsVisible = !root.detailsVisible
                    }

                    BarButton {
                        id: desktopFolderButton
                        width: 20
                        height: 20
                        label: "folder_open"
                        tooltip: I18n.t("Ouvrir les lanceurs personnalisés")
                        onClicked: Quickshell.execDetached([
                            Theme.openUserAppsScript,
                            Theme.fileManagerApplication
                        ])
                    }
                }
            }
        }

        Rectangle {
            id: detailsPanel
            visible: root.detailsVisible
            anchors.left: launcherPanel.right
            width: root.detailsWidth
            height: launcherPanel.height
            color: "transparent"
            border.width: 0

            MouseArea {
                anchors.fill: parent
            }

            Column {
                anchors.fill: parent
                anchors.margins: Theme.margin
                spacing: Theme.spacing

                Row {
                    id: detailsHeader
                    width: parent.width
                    height: 44
                    spacing: Theme.spacing

                    Image {
                        width: 32
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: 0.62
                        source: root.selectedEntry
                            ? Quickshell.iconPath(root.selectedEntry.icon, "application-x-executable")
                            : ""
                    }

                    Text {
                        width: parent.width - 32 - parent.spacing
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        text: root.selectedEntry ? root.selectedEntry.name : I18n.t("Aucune application")
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize + 1
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    id: detailsDivider
                    width: parent.width
                    height: 1
                    color: Theme.buttonHover
                }

                Flickable {
                    width: parent.width
                    height: Math.max(
                        0,
                        parent.height - detailsHeader.height - detailsDivider.height - Theme.spacing * 2
                    )
                    contentHeight: detailsColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: detailsColumn
                        width: parent.width
                        spacing: Theme.spacing

                        Repeater {
                            model: root.selectedEntry && desktopEntryParser.status === Loader.Ready
                                ? desktopEntryParser.item.detailsFor(root.selectedEntry) : []

                            delegate: Column {
                                required property var modelData
                                width: detailsColumn.width
                                spacing: 2

                                Text {
                                    width: parent.width
                                    text: modelData.label
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                }

                                Text {
                                    width: parent.width
                                    text: modelData.value
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 1
                                    wrapMode: Text.Wrap
                                    textFormat: Text.PlainText
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            visible: root.detailsVisible
            anchors {
                left: launcherPanel.right
                top: parent.top
                bottom: parent.bottom
            }
            width: 1
            color: Theme.componentBorder
        }
    }
}
