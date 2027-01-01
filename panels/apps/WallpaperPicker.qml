import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Controls
import "../../components"
import "../../components/action"
import "../../components/info"
import "../../services"
import "../../theme"

PanelWindow {
    id: root

    visible: false
    property string selectedWallpaper: ""
    property string wallpaperToDelete: ""
    property string deletionError: ""
    property string randomError: ""
    property bool deletingCurrentWallpaper: false
    property bool keyboardNavigation: false
    property var previewPalette: []
    property real reveal: 0

    signal settingsRequested(string pageKey)

    readonly property string matugenScheme:
        ConfigStore.val("wallpaper.matugenScheme", Theme.matugenScheme)
    readonly property var paletteLabels: Theme.wallpaperPaletteLabels
    readonly property var currentPalette: [
        { key: "background", color: Theme.bg },
        { key: "surface", color: Theme.componentSurface },
        { key: "primary", color: Theme.accent },
        { key: "secondary", color: Theme.buttonHover },
        { key: "tertiary", color: Theme.text }
    ]

    ScreenService {
        id: screenService
    }

    function toggle() {
        if (!visible) {
            Hyprland.refreshMonitors()
            screen = screenService.pickScreen()
        }

        visible = !visible
    }

    function previewWallpaper(item) {
        if (!item)
            return

        const changed = selectedWallpaper !== item.filePath
        selectedWallpaper = item.filePath
        grid.currentIndex = item.index
        if (changed)
            paletteTimer.restart()
    }

    function updatePalette(item) {
        if (!visible || !item || item.filePath !== selectedWallpaper)
            return

        if (item.paletteColors.length > 0)
            previewPalette = item.paletteColors
        else
            item.loadPalette()
    }

    function applyWallpaper(wallpaper) {
        Quickshell.execDetached([
            Theme.wallpaperScript,
            "--directory",
            Theme.wallpaperDir,
            "--scheme",
            root.matugenScheme,
            "set",
            wallpaper
        ])
        visible = false
    }

    function applySelectedWallpaper() {
        if (selectedWallpaper)
            applyWallpaper(selectedWallpaper)
    }

    function requestWallpaperDeletion(wallpaper) {
        if (!wallpaper || deleteProcess.running)
            return

        deletionError = ""
        deletingCurrentWallpaper = wallpaper === Theme.wallpaper
        wallpaperToDelete = wallpaper
    }

    function randomWallpaper() {
        if (randomProcess.running)
            return

        randomError = ""
        randomProcess.running = true
    }

    onVisibleChanged: {
        revealAnimation.stop()
        reveal = 0
        if (visible) {
            revealAnimation.start()
            keyboardNavigation = false
            randomError = ""
            grid.currentIndex = -1
            Qt.callLater(() => {
                if (root.visible)
                    grid.forceActiveFocus()
            })
        } else {
            paletteTimer.stop()
            selectedWallpaper = ""
            previewPalette = []
        }
    }

    NumberAnimation {
        id: revealAnimation
        target: root
        property: "reveal"
        from: 0
        to: 1
        duration: AnimationService.showDuration
        easing.type: Easing.OutCubic
    }

    Timer {
        id: paletteTimer

        interval: 250
        onTriggered: root.updatePalette(grid.currentItem)
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            root.toggle()
        }
    }

    Process {
        id: deleteProcess

        command: [
            Theme.wallpaperScript,
            "--directory",
            Theme.wallpaperDir,
            "delete",
            root.wallpaperToDelete
        ]

        stderr: SplitParser {
            onRead: line => console.warn("Wallpaper deletion:", line)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                if (root.selectedWallpaper === root.wallpaperToDelete) {
                    paletteTimer.stop()
                    root.selectedWallpaper = ""
                    root.previewPalette = []
                    root.keyboardNavigation = false
                    grid.currentIndex = -1
                }

                root.wallpaperToDelete = ""

                if (root.deletingCurrentWallpaper) {
                    Quickshell.execDetached([
                        Theme.wallpaperScript,
                        "--directory",
                        Theme.wallpaperDir,
                        "--scheme",
                        root.matugenScheme,
                        "random"
                    ])
                }

                root.deletingCurrentWallpaper = false
            } else {
                root.deletionError = I18n.t("La suppression du fond d’écran a échoué.")
                console.warn(
                    "Error during wallpaper change :",
                    root.wallpaperToDelete
                )
            }
        }
    }

    Process {
        id: randomProcess

        command: [
            Theme.wallpaperScript,
            "--directory",
            Theme.wallpaperDir,
            "--scheme",
            root.matugenScheme,
            "random"
        ]

        stderr: SplitParser {
            onRead: line => console.warn("Random wallpaper:", line)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.visible = false
            } else {
                root.randomError = I18n.t("Impossible de choisir un fond d’écran aléatoire.")
                console.warn("Random wallpaper failed (exit code", exitCode, ")")
            }
        }
    }

    screen: Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-wallpaper-picker"
    WlrLayershell.keyboardFocus: root.visible
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    ModalBackdrop {
        anchors.fill: parent
        onDismissed: root.visible = false
        shown: root.visible
    }

    Rectangle {
        id: pickerCard

        anchors.centerIn: parent
        width: Math.min(1000, root.screen.width * 0.88)
        height: Math.min(760, root.screen.height * 0.88)
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.color: Theme.componentBorder
        clip: true
        transform: Translate {
            y: -(1 - root.reveal) * (root.height + pickerCard.height) / 2
        }

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: pickerContent

            anchors.fill: parent
            anchors.margins: Theme.margin

            HoverHandler {
                id: pointerTracker

                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                property point lastPosition: Qt.point(-1, -1)

                onPointChanged: {
                    const position = point.scenePosition
                    if (position.x === lastPosition.x && position.y === lastPosition.y)
                        return
                    lastPosition = position
                    if (!root.keyboardNavigation)
                        return

                    root.keyboardNavigation = false
                    const gridPosition = grid.mapFromItem(null, position.x, position.y)
                    const inside = gridPosition.x >= 0 && gridPosition.x < grid.width
                        && gridPosition.y >= 0 && gridPosition.y < grid.height
                    root.previewWallpaper(inside
                        ? grid.itemAt(gridPosition.x, gridPosition.y + grid.contentY)
                        : null)
                }
            }

            GridView {
                id: grid

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    rightMargin: scrollBar.width
                    bottom: paletteFooter.top
                }

                cellWidth: Math.max(160, Math.floor(width / 4))
                cellHeight: Math.round(cellWidth * 0.62)
                clip: true
                cacheBuffer: cellHeight
                currentIndex: -1

                ScrollBar.vertical: ScrollBar {
                    id: scrollBar

                    parent: pickerContent
                    anchors.top: grid.top
                    anchors.bottom: grid.bottom
                    anchors.right: parent.right
                    width: 8
                    minimumSize: 0.06
                    policy: ScrollBar.AsNeeded
                    visible: grid.contentHeight > grid.height
                    hoverEnabled: true

                    background: Rectangle {
                        radius: width / 2
                        color: Theme.componentSurface
                    }

                    contentItem: Rectangle {
                        radius: width / 2
                        color: scrollBar.pressed || scrollBar.hovered
                            ? Theme.accent : Theme.text
                        opacity: scrollBar.pressed || scrollBar.hovered ? 1 : 0.55
                    }
                }

                onCurrentItemChanged: {
                    if (root.visible && root.keyboardNavigation)
                        root.previewWallpaper(currentItem)
                }

                Keys.onReturnPressed: root.applySelectedWallpaper()
                Keys.onEnterPressed: root.applySelectedWallpaper()
                Keys.onPressed: event => {
                    if (event.modifiers === Qt.NoModifier
                            && (event.key === Qt.Key_Left || event.key === Qt.Key_Right
                                || event.key === Qt.Key_Up || event.key === Qt.Key_Down)) {
                        root.keyboardNavigation = true
                        root.previewWallpaper(currentItem)
                    }
                }

                model: FolderListModel {
                    folder: "file://" + Theme.wallpaperDir
                    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                    showDirs: false
                }

                delegate: Item {
                    id: wallpaperItem

                    required property int index
                    required property string filePath

                    property var paletteColors: []

                    readonly property bool nearViewport:
                        y + height >= grid.contentY - grid.cacheBuffer
                        && y <= grid.contentY + grid.height + grid.cacheBuffer

                    readonly property bool hovered: !root.keyboardNavigation && itemHover.hovered
                    readonly property bool highlighted: filePath === root.selectedWallpaper

                    width: grid.cellWidth
                    height: grid.cellHeight

                    function loadPalette() {
                        if (paletteColors.length === 0 && !paletteProcess.running)
                            paletteProcess.running = true
                    }

                    Process {
                        id: paletteProcess

                        command: [
                            "matugen",
                            "image",
                            "--dry-run",
                            "--json",
                            "hex",
                            "--mode",
                            "dark",
                            "-t",
                            root.matugenScheme,
                            "-r",
                            "nearest",
                            "--prefer",
                            "saturation",
                            filePath
                        ]

                        stdout: StdioCollector {
                            onStreamFinished: {
                                try {
                                    const colors = JSON.parse(text).colors
                                    const palette = [
                                        {
                                            key: "background",
                                            color: colors.background.dark.color
                                        },
                                        {
                                            key: "surface",
                                            color: colors.surface.dark.color
                                        },
                                        {
                                            key: "primary",
                                            color: colors.primary.dark.color
                                        },
                                        {
                                            key: "secondary",
                                            color: colors.secondary.dark.color
                                        },
                                        {
                                            key: "tertiary",
                                            color: colors.tertiary.dark.color
                                        }
                                    ]

                                    wallpaperItem.paletteColors = palette

                                    if (root.selectedWallpaper === filePath && !paletteTimer.running)
                                        root.previewPalette = palette
                                } catch (error) {
                                    if (root.selectedWallpaper === filePath && !paletteTimer.running)
                                        root.previewPalette = []
                                    console.warn(
                                        "Error parsing palette for wallpaper",
                                        filePath,
                                        ":",
                                        error
                                    )
                                }
                            }
                        }

                        stderr: SplitParser {
                            onRead: line => console.warn("Wallpaper palette:", line)
                        }

                        onExited: (exitCode, exitStatus) => {
                            if (exitCode !== 0) {
                                if (root.selectedWallpaper === filePath && !paletteTimer.running)
                                    root.previewPalette = []
                                console.warn("Wallpaper palette failed:", filePath, exitCode)
                            }
                        }
                    }

                    Image {
                        id: thumbnail

                        anchors.fill: parent
                        anchors.margins: 4

                        source: root.visible && wallpaperItem.nearViewport
                            ? "file://" + filePath
                            : ""

                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: grid.cellWidth - 8
                        sourceSize.height: grid.cellHeight - 8
                        asynchronous: true
                        cache: false
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        visible: thumbnail.status !== Image.Ready
                        color: Theme.componentSurface

                        Text {
                            anchors.centerIn: parent
                            text: thumbnail.status === Image.Error
                                ? "Image indisponible"
                                : I18n.t("Chargement…")
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        visible: wallpaperItem.highlighted
                        color: "transparent"
                        border.width: 4
                        border.color: "#b0000000"
                        z: 1
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        color: wallpaperItem.highlighted ? "#1fffffff" : "transparent"
                        border.width: wallpaperItem.highlighted ? 2
                            : filePath === Theme.wallpaper ? 3 : 0
                        border.color: Theme.accent
                        z: 2
                    }

                    TextButton {
                        id: wallpaperBadge

                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.margins: 8
                        z: 4
                        visible: opacity > 0
                        opacity: (filePath === Theme.wallpaper || wallpaperItem.hovered)
                            ? 1
                            : 0

                        Behavior on opacity {
                            NumberAnimation { duration: AnimationService.duration(120) }
                        }

                        icon: filePath === Theme.wallpaper ? "check" : ""
                        text: filePath === Theme.wallpaper ? I18n.t("Actuel") : I18n.t("Appliquer")
                        enabled: filePath !== Theme.wallpaper
                        highlighted: true
                        tint: 1.0
                        filledTextColor: "white"
                        buttonColor: Theme.accent
                        paddingH: Theme.margin * 0.6
                        contentHeight: 24

                        onClicked: root.applyWallpaper(filePath)
                    }

                    HoverHandler {
                        id: itemHover

                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                        onHoveredChanged: {
                            if (root.keyboardNavigation)
                                return
                            if (hovered)
                                root.previewWallpaper(wallpaperItem)
                        }
                    }

                    MouseArea {
                        id: wallpaperMouse

                        anchors.fill: parent
                        z: 3
                        hoverEnabled: true

                        onClicked: root.applyWallpaper(filePath)
                    }
                }
            }

            Item {
                id: paletteFooter

                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                height: 112
                clip: true

                WallpaperPalette {
                    anchors {
                        left: parent.left
                        top: parent.top
                    }
                    width: Math.min(320, parent.width * 0.45)
                    height: 76

                    colors: root.previewPalette.length > 0
                        ? root.previewPalette
                        : root.currentPalette

                    labels: root.paletteLabels
                    preview: root.previewPalette.length > 0
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: Math.min(320, parent.width * 0.45) + Theme.spacing
                        right: parent.right
                        top: parent.top
                        topMargin: Theme.spacing
                    }
                    visible: root.randomError !== ""
                    text: root.randomError
                    color: Theme.danger
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                    wrapMode: Text.WordWrap
                }

                Text {
                    anchors {
                        left: parent.left
                        right: footerActions.left
                        rightMargin: Theme.spacing
                        verticalCenter: footerActions.verticalCenter
                    }
                    readonly property string wallpaper: root.selectedWallpaper || Theme.wallpaper
                    text: wallpaper.substring(wallpaper.lastIndexOf("/") + 1)
                    color: Theme.text
                    opacity: 0.6
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideMiddle
                }

                Row {
                    id: footerActions

                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.buttonSize + Theme.spacing
                    spacing: Theme.spacing
                    z: 1

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        KeyCap {
                            keyText: "Ctrl"
                            height: 22
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "+"
                            color: Theme.text
                            opacity: 0.6
                            font.family: Theme.monoFont
                            font.pixelSize: Theme.fontSize - 2
                        }

                        KeyCap {
                            keyText: "R"
                            height: 22
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("Fond aléatoire")
                        color: Theme.text
                        opacity: 0.75
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        KeyCap {
                            keyText: "Ctrl"
                            height: 22
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "+"
                            color: Theme.text
                            opacity: 0.6
                            font.family: Theme.monoFont
                            font.pixelSize: Theme.fontSize - 2
                        }

                        KeyCap {
                            keyText: "D"
                            height: 22
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("Supprimer")
                        color: Theme.text
                        opacity: root.selectedWallpaper !== "" ? 0.75 : 0.4
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "|"
                        color: Theme.text
                        opacity: 0.4
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }

                    BarButton {
                        height: parent.height
                        label: "folder_open"
                        tooltip: I18n.t("Ouvrir le dossier des fonds d’écran")

                        onClicked: {
                            Quickshell.execDetached([
                                Theme.fileManagerApplication,
                                Theme.wallpaperDir
                            ])
                            root.visible = false
                        }
                    }

                    BarButton {
                        height: parent.height
                        label: "settings"
                        tooltip: I18n.t("Paramètres")
                        onClicked: root.settingsRequested("wallpaper")
                    }

                    BarButton {
                        height: parent.height
                        label: "delete"
                        tooltip: I18n.t("Supprimer le fond actuel")
                        iconColor: "white"
                        hoverIconColor: "white"
                        enabled: Theme.wallpaper !== "" && !deleteProcess.running
                            && !randomProcess.running
                        opacity: enabled ? 1 : 0.4
                        onClicked: root.requestWallpaperDeletion(Theme.wallpaper)
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible && root.wallpaperToDelete === ""
        onActivated: root.visible = false
    }

    Shortcut {
        sequence: "Ctrl+R"
        enabled: root.visible && root.wallpaperToDelete === "" && !randomProcess.running
        onActivated: root.randomWallpaper()
    }

    Shortcut {
        sequence: "Ctrl+D"
        enabled: root.visible && root.wallpaperToDelete === "" && !randomProcess.running
        onActivated: root.requestWallpaperDeletion(root.selectedWallpaper)
    }

    ConfirmDialog {
        opened: root.wallpaperToDelete !== ""
        title: I18n.t("Supprimer ce fond d’écran ?")
        message: root.deletionError || I18n.t("Cette action est définitive.") + "\n"
            + root.wallpaperToDelete.substring(root.wallpaperToDelete.lastIndexOf("/") + 1)
        confirmText: I18n.t("Supprimer")

        onOpenedChanged: {
            if (!opened && root.visible)
                grid.forceActiveFocus()
        }

        onConfirmed: {
            if (deleteProcess.running)
                return

            root.deletionError = ""
            deleteProcess.running = true
        }

        onCancelled: {
            if (deleteProcess.running)
                return

            root.wallpaperToDelete = ""
            root.deletingCurrentWallpaper = false
            root.deletionError = ""
        }
    }
}
