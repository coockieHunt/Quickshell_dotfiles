pragma ComponentBehavior: Bound
import QtQuick
import "../../../components/action"
import "../../../theme"

Column {
    id: root

    required property var audioService
    property bool input: false
    readonly property var devices: !audioService ? []
        : input ? audioService.inputs : audioService.outputs
    readonly property var defaultDevice: !audioService ? null
        : input ? audioService.defaultInput : audioService.defaultOutput
    readonly property var audio: !audioService ? null
        : input ? audioService.mic : audioService.audio

    width: parent ? parent.width : 0
    spacing: 4

    LevelSlider {
        width: parent.width
        icon: !root.audio || root.audio.muted
            ? (root.input ? "mic_off" : "volume_off")
            : (root.input ? "mic" : root.audio.volume < 0.5 ? "volume_down" : "volume_up")
        iconClickable: root.audio !== null
        iconDimmed: root.audio ? root.audio.muted : true
        value: root.audio ? root.audio.volume : 0
        enabled: root.audio !== null
        onIconClicked: {
            if (root.input)
                root.audioService.toggleMic()
            else
                root.audioService.toggleSound()
        }
        onDragged: value => {
            if (root.input)
                root.audioService.setMicVolume(value)
            else
                root.audioService.setSoundVolume(value)
        }
    }

    Text {
        visible: root.devices.length === 0
        width: parent.width
        text: root.audioService && root.audioService.ready
            ? I18n.t("Aucun appareil") : I18n.t("Service audio indisponible")
        color: Theme.text
        opacity: 0.6
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: root.devices

        delegate: Rectangle {
            id: deviceRow

            required property var modelData
            readonly property bool selected: modelData === root.defaultDevice

            width: root.width
            height: 36
            radius: Theme.cornerRadius
            color: selected
                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                : deviceMouse.containsMouse ? Theme.buttonHover : "transparent"

            Text {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                text: deviceRow.modelData.nickname || deviceRow.modelData.description
                    || deviceRow.modelData.name
                color: deviceRow.selected ? Theme.accent : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            MouseArea {
                id: deviceMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.input)
                        root.audioService.setInput(deviceRow.modelData)
                    else
                        root.audioService.setOutput(deviceRow.modelData)
                }
            }
        }
    }
}
