import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Qt.labs.folderlistmodel
import QtQuick
import "../../components"
import "../../components/action"
import "../../components/info"
import "../../services"
import "../../theme"

PanelWindow {
    id: root

    visible: false
    property string hoveredWallpaper: ""
    property string wallpaperToDelete: ""
    property string deletionError: ""
    property bool deletingCurrentWallpaper: false
    property var previewPalette: []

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

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                if (root.hoveredWallpaper === root.wallpaperToDelete) {
                    root.hoveredWallpaper = ""
                    root.previewPalette = []
                }

                root.wallpaperToDelete = ""

                if (root.deletingCurrentWallpaper) {
                    Quickshell.execDetached([
                        Theme.wallpaperScript,
                        "--directory",
                        Theme.wallpaperDir,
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
        anchors.centerIn: parent
        width: Math.min(1000, root.screen.width * 0.88)
        height: Math.min(760, root.screen.height * 0.88)
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.color: Theme.componentBorder
        clip: true

        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: pickerContent

            anchors.fill: parent
            anchors.margins: Theme.margin

            GridView {
                id: grid

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    bottom: paletteFooter.top
                    bottomMargin: Theme.spacing
                }

                cellWidth: Math.max(160, Math.floor(width / 4))
                cellHeight: Math.round(cellWidth * 0.62)
                clip: true
                cacheBuffer: cellHeight

                model: FolderListModel {
                    folder: "file://" + Theme.wallpaperDir
                    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                    showDirs: false
                }

                delegate: Item {
                    id: wallpaperItem

                    required property string filePath

                    property var paletteColors: []

                    readonly property bool nearViewport:
                        y + height >= grid.contentY - grid.cacheBuffer
                        && y <= grid.contentY + grid.height + grid.cacheBuffer

                    readonly property bool hovered: itemHover.hovered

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
                            "--source-color-index",
                            "0",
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

                                    if (root.hoveredWallpaper === filePath)
                                        root.previewPalette = palette
                                } catch (error) {
                                    console.warn(
                                        "Error parsing palette for wallpaper",
                                        filePath,
                                        ":",
                                        error
                                    )
                                }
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
                        anchors.margins: 3
                        color: "transparent"
                        border.width: filePath === Theme.wallpaper ? 3 : 1
                        border.color: filePath === Theme.wallpaper
                            ? Theme.accent
                            : wallpaperItem.hovered ? Theme.text : "transparent"
                        z: 1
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
                            NumberAnimation { duration: 120 }
                        }

                        icon: filePath === Theme.wallpaper ? "check" : ""
                        text: filePath === Theme.wallpaper ? I18n.t("Actuel") : I18n.t("Supprimer")
                        enabled: filePath !== Theme.wallpaper
                        highlighted: filePath === Theme.wallpaper
                        warning: filePath !== Theme.wallpaper
                        tint: 1.0
                        filledTextColor: "white"
                        buttonColor: filePath === Theme.wallpaper
                            ? Theme.accent
                            : Theme.danger
                        paddingH: Theme.margin * 0.6
                        contentHeight: 24

                        onClicked: {
                            root.wallpaperToDelete = filePath
                            root.deletingCurrentWallpaper = filePath === Theme.wallpaper
                            root.deletionError = ""
                        }
                    }

                    HoverHandler {
                        id: itemHover

                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                        onHoveredChanged: {
                            if (hovered) {
                                root.hoveredWallpaper = filePath
                                root.previewPalette = wallpaperItem.paletteColors
                                wallpaperItem.loadPalette()
                            } else if (root.hoveredWallpaper === filePath) {
                                root.hoveredWallpaper = ""
                                root.previewPalette = []
                            }
                        }
                    }

                    MouseArea {
                        id: wallpaperMouse

                        anchors.fill: parent
                        z: 3
                        hoverEnabled: true

                        onClicked: {
                            Quickshell.execDetached([
                                Theme.wallpaperScript,
                                "--directory",
                                Theme.wallpaperDir,
                                "set",
                                filePath
                            ])
                            root.visible = false
                        }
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

                height: 76
                clip: true

                WallpaperPalette {
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        bottom: parent.bottom
                        rightMargin: Theme.margin * 2
                    }

                    colors: root.previewPalette.length > 0
                        ? root.previewPalette
                        : root.currentPalette

                    labels: root.paletteLabels
                    preview: root.previewPalette.length > 0
                }

                Row {
                    id: footerActions

                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.buttonSize + Theme.spacing
                    spacing: Theme.spacing
                    z: 1

                    BarButton {
                        height: parent.height
                        label: "shuffle"
                        tooltip: I18n.t("Choisir un fond d’écran au hasard")

                        onClicked: {
                            Quickshell.execDetached([
                                Theme.wallpaperScript,
                                "--directory",
                                Theme.wallpaperDir,
                                "random"
                            ])
                            root.visible = false
                        }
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

                    TextButton {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("Supprimer le fond actuel")
                        warning: true
                        tint: 0.12
                        buttonColor: Theme.danger
                        paddingH: Theme.margin * 0.6
                        contentHeight: 26
                        enabled: Theme.wallpaper !== ""

                        onClicked: {
                            root.wallpaperToDelete = Theme.wallpaper
                            root.deletingCurrentWallpaper = true
                            root.deletionError = ""
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible
        onActivated: root.visible = false
    }

    ConfirmDialog {
        opened: root.wallpaperToDelete !== ""
        title: I18n.t("Supprimer ce fond d’écran ?")
        message: root.deletionError || I18n.t("Cette action est définitive.")
        confirmText: I18n.t("Supprimer")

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
