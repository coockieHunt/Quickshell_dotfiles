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

    readonly property var applets: [webApplet, termApplet, calcApplet, emojiApplet]

    readonly property string activePrefix: activeApplet ? activeApplet.prefix + " " : ""

    readonly property string effectiveQuery: searchBox.searchText.trim()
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
    readonly property int detailsWidth: 280
    readonly property real launcherWidth: Math.min(
        Math.max(0, width - 32 - (detailsVisible ? detailsWidth : 0)),
        Math.max(560, Math.round(width * 0.35))
    )
    readonly property var selectedEntry: resultsArea.currentIndex >= 0
        && resultsArea.currentIndex < results.length ? results[resultsArea.currentIndex] : null

    onVisibleChanged: {
        if (visible) {
            root.activeApplet = null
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
