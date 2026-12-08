import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../../theme"

Item {
    id: root

    required property string appVersion
    required property string repoUrl
    required property string authorName

    property string systemInfoState: "loading"
    property string operatingSystem: ""
    property string kernelVersion: ""
    property string architecture: ""
    property string hostname: ""

    readonly property string desktopSession: Quickshell.env("XDG_CURRENT_DESKTOP")
        || Quickshell.env("DESKTOP_SESSION")
        || "Inconnue"

    implicitHeight: aboutColumn.implicitHeight

    function parseSystemInfo(output) {
        const lines = output.trim().split("\n")
        if (lines.length < 4 || lines.some(line => !line.trim())) {
            systemInfoState = "error"
            console.warn("Incomplete system information:", output)
            return
        }

        operatingSystem = lines[0].trim()
        kernelVersion = lines[1].trim()
        architecture = lines[2].trim()
        hostname = lines[3].trim()
        systemInfoState = "loaded"
    }

    Process {
        id: systemInfoProcess
        command: [
            "sh", "-c",
            "if [ -r /etc/os-release ]; then . /etc/os-release; " +
            "printf '%s\\n' \"${PRETTY_NAME:-Linux}\"; " +
            "else printf '%s\\n' Linux; fi; uname -r; uname -m; uname -n"
        ]
        stdout: StdioCollector {
            id: systemInfoOutput
        }
        stderr: SplitParser {
            onRead: line => console.warn("System information:", line)
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.systemInfoState = "error"
                console.warn("Failed to read system information:", exitCode)
                return
            }
            root.parseSystemInfo(systemInfoOutput.text)
        }
    }

    Component.onCompleted: systemInfoProcess.running = true

    Column {
        id: aboutColumn
        width: parent.width
        spacing: 16

        Row {
            width: parent.width
            spacing: 16
            height: 72

            Item {
                width: 64
                height: 64
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    id: logoMask
                    anchors.fill: parent
                    source: "../../../src/svg/logo.svg"
                    fillMode: Image.PreserveAspectFit
                    visible: false
                }

                Rectangle {
                    id: logoTint
                    anchors.fill: logoMask
                    color: Theme.accent
                    visible: false
                }

                MultiEffect {
                    anchors.fill: logoMask
                    source: logoTint
                    maskEnabled: true
                    maskSource: logoMask
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 80
                spacing: 4

                Text {
                    width: parent.width
                    text: "Quickshell Dotfiles"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 6
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Text {
                    width: parent.width
                    text: I18n.t("Version {version}", { version: root.appVersion })
                    color: Theme.text
                    opacity: 0.65
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            }
        }

        Rectangle {
            width: parent.width
            height: projectColumn.implicitHeight + 32
            radius: Theme.cornerRadius
            color: Qt.rgba(
                Theme.componentSurface.r,
                Theme.componentSurface.g,
                Theme.componentSurface.b,
                0.5
            )
            border.width: 1
            border.color: Qt.rgba(
                Theme.componentBorder.r,
                Theme.componentBorder.g,
                Theme.componentBorder.b,
                0.25
            )

            Column {
                id: projectColumn
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 16
                }
                spacing: 10

                Text {
                    text: I18n.t("À propos du projet")
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.bold: true
                }

                Text {
                    width: parent.width
                    text: I18n.t("J'ai construit cette configuration autour de mes propres besoins, avec une attention particulière portée à la modularité.\n\nC'est avant tout un projet personnel, né d'une envie d'apprendre, d'expérimenter et de construire exactement l'environnement que je souhaite utiliser. J'aime comprendre comment les choses fonctionnent, les démonter, les modifier et parfois repartir de zéro. Tout n'est pas parfait, loin de là, mais c'est aussi ce qui fait partie du plaisir.\n\nJe partage ce travail pour que chacun puisse en faire ce qu'il veut : l'utiliser tel quel, récupérer certains composants, le modifier ou simplement s'en inspirer. Il n'y a pas de bonne manière de l'utiliser, ni de configuration à reproduire.\n\nAprès tout, si je ne trouve pas exactement ce que je veux, autant le construire moi-même.")
                    color: Theme.text
                    opacity: 0.8
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    wrapMode: Text.WordWrap
                    lineHeight: 1.3
                }

                Text {
                    text: I18n.t("Créateur : {name}", { name: root.authorName })
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }

                Text {
                    width: parent.width
                    text: I18n.t(
                        "Dépôt Git : <a href=\"{url}\">coockieHunt/Quickshell_dotfiles</a>",
                        { url: root.repoUrl }
                    )
                    textFormat: Text.RichText
                    color: Theme.text
                    linkColor: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    wrapMode: Text.NoWrap
                    onLinkActivated: link => Qt.openUrlExternally(link)
                }
            }
        }

        Rectangle {
            width: parent.width
            height: systemColumn.implicitHeight + 32
            radius: Theme.cornerRadius
            color: Qt.rgba(
                Theme.componentSurface.r,
                Theme.componentSurface.g,
                Theme.componentSurface.b,
                0.5
            )
            border.width: 1
            border.color: Qt.rgba(
                Theme.componentBorder.r,
                Theme.componentBorder.g,
                Theme.componentBorder.b,
                0.25
            )

            Column {
                id: systemColumn
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 16
                }
                spacing: 10

                Text {
                    text: I18n.t("Informations système")
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.bold: true
                }

                Text {
                    visible: root.systemInfoState !== "loaded"
                    width: parent.width
                    text: root.systemInfoState === "loading"
                        ? I18n.t("Chargement des informations système...")
                        : I18n.t("Impossible de récupérer toutes les informations système.")
                    color: root.systemInfoState === "error" ? Theme.danger : Theme.text
                    opacity: root.systemInfoState === "error" ? 1 : 0.65
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    wrapMode: Text.WordWrap
                }

                Repeater {
                    model: root.systemInfoState === "loaded" ? [
                        { label: I18n.t("Système"), value: root.operatingSystem },
                        { label: I18n.t("Noyau"), value: root.kernelVersion },
                        { label: I18n.t("Architecture"), value: root.architecture },
                        { label: I18n.t("Nom de la machine"), value: root.hostname },
                        { label: I18n.t("Session"), value: root.desktopSession }
                    ] : []

                    delegate: Row {
                        required property var modelData
                        width: systemColumn.width
                        spacing: 12

                        Text {
                            width: 120
                            text: modelData.label
                            color: Theme.text
                            opacity: 0.6
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                        }

                        Text {
                            width: parent.width - 132
                            text: modelData.value
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }
        }
    }
}
