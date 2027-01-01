import QtQuick
import Qt.labs.folderlistmodel
import "../../../components/action"
import "../../../theme"

Column {
    id: root

    required property string buttonLabel
    required property string buttonIcon
    signal openPicker()

    spacing: 16

    readonly property string fileName: Theme.wallpaper.substring(
        Theme.wallpaper.lastIndexOf("/") + 1
    )
    readonly property string format: {
        const dot = fileName.lastIndexOf(".")
        return dot > 0 && dot < fileName.length - 1
            ? fileName.substring(dot + 1).toUpperCase()
            : I18n.t("Indisponible")
    }
    readonly property var fileSize: {
        if (wallpaperFiles.status !== FolderListModel.Ready || !fileName)
            return null
        for (let i = 0; i < wallpaperFiles.count; i++) {
            if (wallpaperFiles.get(i, "fileName") === fileName)
                return wallpaperFiles.get(i, "fileSize")
        }
        return null
    }

    function formatSize(bytes) {
        if (bytes === null || bytes === undefined)
            return I18n.t("Indisponible")
        if (bytes < 1024)
            return bytes + " B"
        if (bytes < 1024 * 1024)
            return (bytes / 1024).toFixed(1) + " KiB"
        return (bytes / (1024 * 1024)).toFixed(1) + " MiB"
    }

    FolderListModel {
        id: wallpaperFiles
        folder: Theme.wallpaper !== ""
            ? "file://" + Theme.wallpaper.substring(0, Theme.wallpaper.lastIndexOf("/") || 1)
            : ""
        showDirs: false
        showHidden: true
    }

    Flow {
        id: details
        width: parent.width
        spacing: 20
        readonly property bool compact: width < 500

        Rectangle {
            id: thumbnail
            width: details.compact ? details.width
                : Math.min((details.width - details.spacing) * 0.46, 420)
            height: Math.max(100, width * 9 / 16)
            color: Theme.componentSurface
            radius: Theme.cornerRadius
            clip: true

            Image {
                id: wallpaperImage
                anchors.fill: parent
                source: Theme.wallpaper !== "" ? "file://" + Theme.wallpaper : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                cache: false
            }

            Text {
                anchors.centerIn: parent
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                visible: wallpaperImage.status !== Image.Ready
                text: Theme.wallpaper === ""
                    ? I18n.t("Aucun fond d’écran sélectionné")
                    : wallpaperImage.status === Image.Error
                        ? I18n.t("Image indisponible")
                        : I18n.t("Chargement…")
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }

        Column {
            width: details.compact ? details.width
                : Math.max(0, details.width - thumbnail.width - details.spacing)
            spacing: 16

            Column {
                width: parent.width
                spacing: 4

                Text {
                    text: I18n.t("Nom")
                    color: Theme.text
                    opacity: 0.6
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                }
                Text {
                    width: parent.width
                    text: root.fileName || I18n.t("Indisponible")
                    wrapMode: Text.WrapAnywhere
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: Font.DemiBold
                }
            }

            Grid {
                id: metadata
                width: parent.width
                columns: width < 240 ? 1 : 2
                spacing: 12

                Repeater {
                    model: [
                        { label: I18n.t("Format"), value: root.format },
                        { label: I18n.t("Dimensions"), value: wallpaperImage.status === Image.Ready
                            ? wallpaperImage.sourceSize.width + " × " + wallpaperImage.sourceSize.height + " px"
                            : I18n.t("Indisponible") },
                        { label: I18n.t("Taille"), value: root.formatSize(root.fileSize) }
                    ]

                    delegate: Column {
                        required property var modelData
                        width: Math.max(0, (metadata.width - metadata.spacing * (metadata.columns - 1))
                            / metadata.columns)
                        spacing: 4

                        Text {
                            text: modelData.label
                            color: Theme.text
                            opacity: 0.6
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 1
                        }
                        Text {
                            width: parent.width
                            text: modelData.value
                            wrapMode: Text.WrapAnywhere
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                        }
                    }
                }
            }
        }
    }

    TextButton {
        text: root.buttonLabel
        icon: root.buttonIcon
        highlighted: true
        onClicked: root.openPicker()
    }
}
