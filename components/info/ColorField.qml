import QtQuick
import QtQuick.Controls
import "../../theme"
import "../../services"
import "../action"

Row {
    id: root

    required property string path
    readonly property string current: String(ConfigStore.val(path, "#000000"))
    readonly property string typed: box.editing ? normalize(box.text) : ""
    property string draftHex: ""
    property real draftHue: 0
    property real draftSaturation: 1
    property real draftValue: 1

    function normalize(s) {
        let t = String(s).trim().replace(/^#/, "")
        if (/^[0-9a-fA-F]{3}$/.test(t))
            t = t[0] + t[0] + t[1] + t[1] + t[2] + t[2]
        return /^[0-9a-fA-F]{6}$/.test(t) ? "#" + t.toLowerCase() : ""
    }

    function setDraftFromHex(hex) {
        const color = Qt.color(hex)
        const max = Math.max(color.r, color.g, color.b)
        const min = Math.min(color.r, color.g, color.b)
        const delta = max - min
        let hue = 0

        if (delta !== 0) {
            if (max === color.r)
                hue = 60 * (((color.g - color.b) / delta) % 6)
            else if (max === color.g)
                hue = 60 * ((color.b - color.r) / delta + 2)
            else
                hue = 60 * ((color.r - color.g) / delta + 4)
        }

        draftHue = (hue + 360) % 360
        draftSaturation = max === 0 ? 0 : delta / max
        draftValue = max
        draftHex = hex
    }

    function updateDraftFromSpectrum() {
        draftHex = Qt.hsva(
            draftHue / 360, draftSaturation, draftValue, 1
        ).toString()
    }

    function updateHueFromX(x, width) {
        draftHue = Math.max(0, Math.min(359.99, x / width * 360))
        updateDraftFromSpectrum()
    }

    function updateSpectrumFromPoint(x, y, width, height) {
        draftSaturation = Math.max(0, Math.min(1, x / width))
        draftValue = 1 - Math.max(0, Math.min(1, y / height))
        updateDraftFromSpectrum()
    }

    // Enregistre la couleur choisie et ferme le popup (bouton Appliquer ou Entrée)
    function applyDraft() {
        if (!colorPicker.opened)
            return
        const selected = normalize(draftHex)
        if (selected === "")
            return
        ConfigStore.setVal(path, selected)
        colorPicker.close()
    }

    spacing: 8

    Rectangle {
        width: box.height
        height: box.height
        radius: Theme.cornerRadius
        color: root.typed !== "" ? root.typed
             : root.normalize(root.current) !== "" ? root.current
             : "transparent"
        border.width: 1
        border.color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.45)

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const initial = root.normalize(root.current) !== ""
                    ? root.current : Theme.accent.toString()
                root.setDraftFromHex(initial)
                colorPicker.open()
            }
        }
    }

    InputBox {
        id: box
        width: 120
        maxLength: 7
        value: root.current

        onEdited: entry => invalid = !/^#?[0-9a-fA-F]*$/.test(entry)

        onEntered: entry => {
            const hex = root.normalize(entry)
            if (hex === "") {
                invalid = true
            } else {
                invalid = false
                ConfigStore.setVal(root.path, hex)
                setText(hex)
            }
        }
    }

    Popup {
        id: colorPicker

        // Ancré à la fenêtre (et non au Row) pour ne jamais sortir de l'écran
        parent: Overlay.overlay
        readonly property real winW: parent ? parent.width : 400
        readonly property real winH: parent ? parent.height : 600

        modal: true
        focus: true
        padding: 20
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        width: Math.min(340, winW - 24)
        height: Math.min(implicitHeight, winH - 24)
        x: Math.round((winW - width) / 2)
        y: Math.round((winH - height) / 2)

        // Entrée / Entrée du pavé numérique = Appliquer
        Shortcut {
            sequences: ["Return", "Enter"]
            enabled: colorPicker.opened
            onActivated: root.applyDraft()
        }

        background: Rectangle {
            radius: Theme.cornerRadius
            color: Theme.componentBackground
            border.width: 1
            border.color: Theme.componentBorder
        }

        contentItem: Flickable {
            id: flick
            clip: true
            implicitHeight: content.implicitHeight
            contentWidth: width
            contentHeight: content.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: flick.contentHeight > flick.height
                        ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
            }

            Column {
                id: content
                width: flick.width
                spacing: 14

                Text {
                    text: I18n.t("Choisir une couleur")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 4
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    width: parent.width
                    height: 20
                    radius: Theme.cornerRadius

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.00; color: "#ff0000" }
                        GradientStop { position: 0.17; color: "#ffff00" }
                        GradientStop { position: 0.33; color: "#00ff00" }
                        GradientStop { position: 0.50; color: "#00ffff" }
                        GradientStop { position: 0.67; color: "#0000ff" }
                        GradientStop { position: 0.83; color: "#ff00ff" }
                        GradientStop { position: 1.00; color: "#ff0000" }
                    }

                    Rectangle {
                        x: parent.width * root.draftHue / 360 - width / 2
                        y: -2
                        width: 8
                        height: parent.height + 4
                        radius: 4
                        color: "transparent"
                        border.width: 2
                        border.color: "white"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: mouse => root.updateHueFromX(mouse.x, width)
                        onPositionChanged: mouse => {
                            if (pressed)
                                root.updateHueFromX(mouse.x, width)
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    // Plus petit sur petits écrans : entre 100 et 180 px
                    height: Math.max(100, Math.min(180, colorPicker.winH * 0.25))
                    radius: Theme.cornerRadius
                    clip: true
                    color: Qt.hsva(root.draftHue / 360, 1, 1, 1)

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: "white" }
                            GradientStop { position: 1; color: "transparent" }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: "transparent" }
                            GradientStop { position: 1; color: "black" }
                        }
                    }

                    Rectangle {
                        x: root.draftSaturation * parent.width - 6
                        y: (1 - root.draftValue) * parent.height - 6
                        width: 12
                        height: 12
                        radius: 6
                        color: "transparent"
                        border.width: 2
                        border.color: "white"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.CrossCursor
                        onPressed: mouse => root.updateSpectrumFromPoint(
                            mouse.x, mouse.y, width, height
                        )
                        onPositionChanged: mouse => {
                            if (pressed) {
                                root.updateSpectrumFromPoint(
                                    mouse.x, mouse.y, width, height
                                )
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: hexInput.height
                        radius: Theme.cornerRadius
                        color: root.normalize(root.draftHex) || "transparent"
                        border.width: 1
                        border.color: Theme.componentBorder
                    }

                    TextField {
                        id: hexInput
                        width: parent.width - 46
                        height: 36
                        text: root.draftHex
                        color: Theme.text
                        font.family: Theme.monoFont
                        font.pixelSize: Theme.fontSize
                        maximumLength: 7
                        selectByMouse: true
                        placeholderText: "#RRGGBB"

                        onTextEdited: {
                            const normalized = root.normalize(text)
                            if (normalized !== "")
                                root.setDraftFromHex(normalized)
                            else
                                root.draftHex = text
                        }

                        // Entrée dans le champ hex = Appliquer
                        onAccepted: root.applyDraft()

                        background: Rectangle {
                            radius: Theme.cornerRadius
                            color: Theme.componentSurface
                            border.width: 1
                            border.color: root.normalize(hexInput.text) === ""
                                          ? "#ef4444" : Theme.componentBorder
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 10

                    TextButton {
                        width: (parent.width - parent.spacing) / 2
                        text: I18n.t("Annuler")
                        stretched: true
                        onClicked: colorPicker.close()
                    }

                    TextButton {
                        width: (parent.width - parent.spacing) / 2
                        text: I18n.t("Appliquer")
                        highlighted: true
                        tint: 1
                        stretched: true
                        enabled: root.normalize(root.draftHex) !== ""
                        onClicked: root.applyDraft()
                    }
                }
            }
        }
    }
}
