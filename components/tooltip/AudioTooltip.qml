import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../../theme"
import "../action"

PopupWindow {
    id: root

    required property Item anchorItem
    required property var audioService
    property bool shown: false

    signal closeRequested()
    signal managerRequested()

    anchor.window: anchorItem.QsWindow.window
    anchor.adjustment: PopupAdjustment.None
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.onAnchoring: {
        const content = anchorItem.QsWindow.contentItem
        const pos = content.mapFromItem(
            anchorItem,
            anchorItem.width / 2 - root.width / 2,
            anchorItem.height + 4
        )
        const maxX = Math.max(4, content.width - root.width - 4)
        anchor.rect.x = Math.max(4, Math.min(pos.x, maxX))
        anchor.rect.y = pos.y + Theme.dropdownGap
    }

    visible: shown
    grabFocus: true
    color: "transparent"
    implicitWidth: 292
    implicitHeight: content.implicitHeight + 24

    onVisibleChanged: {
        if (!visible && shown)
            closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.componentBackground
        radius: Theme.cornerRadius
        border.color: Theme.componentBorder
        border.width: 1
    }

    Column {
        id: content
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Text {
            text: I18n.t("Son")
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
        }

        LevelSlider {
            width: parent.width
            icon: root.audioService.audio && !root.audioService.audio.muted
                ? (root.audioService.audio.volume < 0.5 ? "volume_down" : "volume_up")
                : "volume_off"
            iconClickable: root.audioService.soundStateKnown
            iconDimmed: root.audioService.soundMuted
            value: root.audioService.audio ? root.audioService.audio.volume : 0
            enabled: root.audioService.audio !== null
            onIconClicked: root.audioService.toggleSound()
            onDragged: value => {
                if (root.audioService.audio)
                    root.audioService.audio.volume = value
            }
        }

        Text {
            text: I18n.t("Sortie audio")
            color: Theme.text
            opacity: 0.75
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }

        Repeater {
            model: Pipewire.nodes

            delegate: Rectangle {
                id: outputRow
                required property var modelData
                readonly property bool available: modelData.audio
                    && modelData.isSink && !modelData.isStream
                readonly property string deviceName: modelData.nickname
                    || modelData.description || modelData.name

                visible: available
                width: content.width
                height: visible ? 30 : 0
                radius: Theme.cornerRadius
                color: modelData === Pipewire.defaultAudioSink
                    ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                    : outputMouse.containsMouse ? Theme.buttonHover : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    text: outputRow.deviceName
                    color: outputRow.modelData === Pipewire.defaultAudioSink
                        ? Theme.accent : Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: outputMouse
                    anchors.fill: parent
                    enabled: outputRow.available
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.audioService.setOutput(outputRow.modelData)
                }
            }
        }

        LevelSlider {
            width: parent.width
            icon: root.audioService.micMuted ? "mic_off" : "mic"
            iconClickable: root.audioService.micStateKnown
            iconDimmed: root.audioService.micMuted
            value: root.audioService.mic ? root.audioService.mic.volume : 0
            enabled: root.audioService.mic !== null
            onIconClicked: root.audioService.toggleMic()
            onDragged: value => root.audioService.setMicVolume(value)
        }

        Text {
            text: I18n.t("Microphone")
            color: Theme.text
            opacity: 0.75
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }

        Repeater {
            model: Pipewire.nodes

            delegate: Rectangle {
                id: inputRow
                required property var modelData
                readonly property bool available: modelData.audio
                    && !modelData.isSink && !modelData.isStream
                readonly property string deviceName: modelData.nickname
                    || modelData.description || modelData.name

                visible: available
                width: content.width
                height: visible ? 30 : 0
                radius: Theme.cornerRadius
                color: modelData === Pipewire.defaultAudioSource
                    ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                    : inputMouse.containsMouse ? Theme.buttonHover : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    text: inputRow.deviceName
                    color: inputRow.modelData === Pipewire.defaultAudioSource
                        ? Theme.accent : Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: inputMouse
                    anchors.fill: parent
                    enabled: inputRow.available
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.audioService.setInput(inputRow.modelData)
                }
            }
        }

        TextButton {
            width: content.width
            text: I18n.t("Ouvrir le gestionnaire audio")
            icon: "open_in_new"
            stretched: true
            onClicked: root.managerRequested()
        }
    }
}
