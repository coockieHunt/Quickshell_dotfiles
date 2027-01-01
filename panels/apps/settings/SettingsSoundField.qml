import QtQuick
import Quickshell.Io
import "../../../components/action"
import "../../../services"
import "../../../theme"

Column {
    id: root

    required property string path
    property string errorMessage: ""
    spacing: 4

    function play() {
        if (player.running || player.startPending)
            return

        const name = ConfigStore.val(path, "")
        const directory = ConfigStore.val("watchers.soundDir", Theme.soundDir)
        const extension = ConfigStore.val("watchers.soundExt", Theme.soundExt)
        if (typeof name !== "string" || !name.trim()
                || (!name.startsWith("/") && (typeof directory !== "string"
                    || !directory.trim() || typeof extension !== "string"
                    || !extension.replace(/^\./, "").trim()))) {
            errorMessage = I18n.t("Impossible de lire ce son.")
            console.warn("Sound preview: invalid sound configuration for", path)
            return
        }

        errorMessage = ""
        player.soundPath = Theme.resolveSoundPath(name, directory, extension)
        player.startPending = true
        player.running = true
    }

    Process {
        id: player
        property string soundPath: ""
        property bool startPending: false
        command: ["pw-play", soundPath]
        stderr: SplitParser {
            onRead: line => console.warn("Sound preview:", line)
        }
        onStarted: startPending = false
        onRunningChanged: {
            if (!running && startPending) {
                startPending = false
                root.errorMessage = I18n.t("Impossible de lire ce son.")
                console.warn("Sound preview could not start:", soundPath)
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 || exitStatus !== 0) {
                root.errorMessage = I18n.t("Impossible de lire ce son.")
                console.warn("Sound preview failed:", soundPath, exitCode, exitStatus)
            }
        }
    }

    Row {
        width: parent.width
        spacing: 8

        StringField {
            width: Math.min(340, Math.max(0, parent.width - playButton.width - parent.spacing))
            path: root.path
        }

        TextButton {
            id: playButton
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Lecture")
            icon: "play_arrow"
            enabled: !player.running && !player.startPending
            opacity: enabled ? 1 : 0.4
            onClicked: root.play()
        }
    }

    Text {
        width: parent.width
        visible: root.errorMessage !== ""
        text: root.errorMessage
        color: Theme.danger
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        wrapMode: Text.WordWrap
    }
}
