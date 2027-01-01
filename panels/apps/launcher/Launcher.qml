import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Quickshell.Hyprland
import "../../../components"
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

    signal settingsRequested(string pageKey)

    readonly property var applets: [webApplet, termApplet, calcApplet, emojiApplet]

    readonly property string activePrefix: activeApplet ? activeApplet.prefix + " " : ""

    readonly property string effectiveQuery: searchBox.searchText.trim()
    readonly property bool hasQuery: effectiveQuery.length > 0

    function toggle() { visible = !visible }

    function runEntry(entry, floating) {
        if (floating) {
            if (floatingProcess.running) {
                console.warn("Launcher: a floating launch is already in progress")
                return
            }
            const args = Array.from(entry.command)
            if (args.length === 0) {
                console.warn("Launcher: application has no command:", entry.id)
                return
            }
            const quoteShell = value => "'" + value.replace(/'/g, "'\\''") + "'"
            const command = (entry.workingDirectory
                ? "cd " + quoteShell(entry.workingDirectory) + " && " : "")
                + "exec " + args.map(quoteShell).join(" ")
            const fraction = Theme.launcherFloatingSizePercent / 100
            const size = "monitor_w*" + fraction + " monitor_h*" + fraction
            if (Hyprland.usingLua) {
                const luaCommand = '"' + command.replace(/[\x00-\x1f\x7f\\"]/g, char => {
                    if (char === "\\" || char === '"')
                        return "\\" + char
                    return "\\" + String(char.charCodeAt(0)).padStart(3, "0")
                }) + '"'
                floatingProcess.command = ["hyprctl", "dispatch",
                    "hl.dsp.exec_cmd(" + luaCommand + ", { float = true, center = true, size = \"" + size + "\", max_size = \"" + size + "\" })"]
            } else {
                floatingProcess.command = ["hyprctl", "dispatch", "exec",
                    "[float;center;size " + size + ";max_size " + size + "] " + command]
            }
            floatingProcess.running = true
        } else {
            entry.execute()
        }
        root.visible = false
    }
    function launchEntry(entry, newWorkspace, floating) {
        if (!entry) return
        if (newWorkspace) {
            if (workspaceProcess.running) {
                console.warn("Launcher: a workspace change is already in progress")
                return
            }
            workspaceProcess.entry = entry
            workspaceProcess.floating = floating === true
            workspaceProcess.running = true
        } else {
            runEntry(entry, floating === true)
        }
    }

    Process {
        id: workspaceProcess
        property var entry: null
        property bool floating: false
        command: ["hyprctl", "dispatch", Hyprland.usingLua
            ? 'hl.dsp.focus({ workspace = "empty" })'
            : "workspace empty"]
        stdout: StdioCollector { id: workspaceOutput }
        stderr: SplitParser { onRead: line => console.warn("Launcher workspace:", line) }
        onExited: (exitCode, exitStatus) => {
            const pendingEntry = entry
            const pendingFloating = floating
            entry = null
            floating = false
            if (exitCode !== 0 || exitStatus !== 0) {
                console.warn("Launcher workspace change failed:", exitCode, exitStatus, workspaceOutput.text)
                return
            }
            if (pendingEntry) root.runEntry(pendingEntry, pendingFloating)
            else root.visible = false
        }
    }

    Process {
        id: floatingProcess
        stdout: StdioCollector { id: floatingOutput }
        stderr: SplitParser { onRead: line => console.warn("Launcher floating:", line) }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 || exitStatus !== 0)
                console.warn("Launcher floating launch failed:", exitCode, exitStatus, floatingOutput.text)
            else if (floatingOutput.text.trim() !== "ok")
                console.warn("Launcher floating launch:", floatingOutput.text.trim())
        }
    }

    function toggleApplet(applet) {
        root.activeApplet = (root.activeApplet === applet) ? null : applet
        resultsArea.currentIndex = 0
        searchBox.focusSearch()
    }

    function openApplet(name) {
        const appletsByName = {
            web: webApplet,
            term: termApplet,
            calc: calcApplet,
            emoji: emojiApplet
        }
        if (!Object.prototype.hasOwnProperty.call(appletsByName, name)) {
            console.warn("Launcher: unknown applet:", name)
            return
        }
        root.visible = true
        root.activeApplet = appletsByName[name]
        searchBox.searchText = ""
        resultsArea.currentIndex = 0
        searchBox.focusSearch()
    }

    property var results: {
        if (!appMode)
            return []
        if (desktopEntryParser.status !== Loader.Ready)
            return []
        return desktopEntryParser.item.filterApplications(
            DesktopEntries.applications.values, searchBox.searchText)
    }

    property bool detailsVisible: false
    readonly property bool showDetails: appMode && detailsVisible
    readonly property int detailsWidth: 280
    readonly property real launcherWidth: Math.min(
        Math.max(0, width - 32 - (showDetails ? detailsWidth : 0)),
        Math.max(560, Math.round(width * 0.35))
    )
    readonly property var selectedEntry: resultsArea.currentIndex >= 0
        && resultsArea.currentIndex < results.length ? results[resultsArea.currentIndex] : null

    onVisibleChanged: {
        if (visible) {
            root.activeApplet = null
            root.detailsVisible = Theme.launcherDetailsByDefault
            root.ctrlHeld = false
            root.altHeld = false
            searchBox.searchText = ""
            resultsArea.currentIndex = 0
            searchBox.focusSearch()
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
        function openApplet(name: string): void { root.openApplet(name) }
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
        query: root.effectiveQuery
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
        width: root.launcherWidth + (root.showDetails ? root.detailsWidth : 0)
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

                LauncherSearchBox {
                    id: searchBox
                    width: parent.width
                    launcher: root
                    webSearchApplet: webApplet
                    resultsView: resultsArea
                    emojiColumnCount: resultsArea.emojiColumnCount
                }

                LauncherResultsArea {
                    id: resultsArea
                    width: parent.width
                    height: Math.max(0, parent.height - searchBox.height - footerRow.height - Theme.spacing * 2)
                    launcher: root
                    emojiModeApplet: emojiApplet
                }

                LauncherFooter {
                    id: footerRow
                    width: parent.width
                    launcher: root
                }
            }
        }

        LauncherDetailsPanel {
            id: detailsPanel
            anchors.left: launcherPanel.right
            width: root.detailsWidth
            height: launcherPanel.height
            launcher: root
            parserLoader: desktopEntryParser
        }

        Rectangle {
            visible: root.showDetails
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
