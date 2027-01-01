import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "../../theme"
import "../../services"

PanelWindow {
    id: win

    readonly property var service: FloatingWindowsService

    property int outerGap: 6
    property int panelW: 170
    property int panelH: 96
    property int panelGap: 14
    property int edge: 32

    readonly property bool cornersEnabled: Theme.snapCorners
    readonly property int cornerW: panelW   
    readonly property int cornerH: panelH
    property int cornerInset: 16
    readonly property var cornerIds: ["topLeft", "topRight", "bottomLeft", "bottomRight"]
    readonly property var cornerLabels: ({
        topLeft: I18n.t("Haut gauche"), topRight: I18n.t("Haut droite"),
        bottomLeft: I18n.t("Bas gauche"), bottomRight: I18n.t("Bas droite")
    })

    readonly property var zoneIds: ["left", "full", "right"]
    readonly property var zoneLabels: ({
        left: I18n.t("Gauche"),
        full: I18n.t("Plein écran"),
        right: I18n.t("Droite")
    })

    property string zone: ""
    property bool armed: false

    visible: service ? service.dragging : false
    screen: Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-floating-snap"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    function reservedArea() {
        const mon = Hyprland.monitorFor(win.screen)
        const r = mon && mon.lastIpcObject ? mon.lastIpcObject.reserved : null
        return r ? r : [0, 0, 0, 0]
    }

    readonly property real topMargin: reservedArea()[1] + 16
    readonly property real bottomMargin: reservedArea()[3] + 16

    function zoneAt(x, y) {
        if (cornersEnabled) {
            const hw = cornerW + cornerInset
            const top = y < topMargin + cornerH + 10
            const bottom = y > height - bottomMargin - cornerH - 10
            if (x < hw && top) return "topLeft"
            if (x > width - hw && top) return "topRight"
            if (x < hw && bottom) return "bottomLeft"
            if (x > width - hw && bottom) return "bottomRight"
        }
        const n = zoneIds.length
        const rowW = n * panelW + (n - 1) * panelGap
        const rx = (width - rowW) / 2
        if (y >= topMargin && y <= topMargin + panelH && x >= rx && x <= rx + rowW) {
            const i = Math.floor((x - rx) / (panelW + panelGap))
            const off = (x - rx) - i * (panelW + panelGap)
            if (i >= 0 && i < n && off <= panelW)
                return zoneIds[i]
        }
        if (x < edge) return "left"
        if (x > width - edge) return "right"
        if (y < edge) return "full"
        return ""
    }

    function previewRect(z) {
        const r = reservedArea()
        const g = outerGap
        const aw = width - r[0] - r[2]
        const ah = height - r[1] - r[3]
        const half = Math.floor(aw / 2)
        const halfH = Math.floor(ah / 2)
        let x = r[0] + g
        let y = r[1] + g
        let w = aw - g * 2
        let h = ah - g * 2
        if (z === "left") {
            w = half - g * 2
        } else if (z === "right") {
            x += half
            w = aw - half - g * 2
        } else if (z.startsWith("top") || z.startsWith("bottom")) {
            const isLeft = z.endsWith("Left")
            const isTop = z.startsWith("top")
            w = isLeft ? half - g * 2 : aw - half - g * 2
            h = isTop ? halfH - g * 2 : ah - halfH - g * 2
            if (!isLeft) x += half
            if (!isTop) y += halfH
        }
        return Qt.rect(x, y, w, h)
    }

    function pickScreen(gx, gy) {
        for (let i = 0; i < Quickshell.screens.length; i++) {
            const s = Quickshell.screens[i]
            if (gx >= s.x && gx < s.x + s.width && gy >= s.y && gy < s.y + s.height) {
                if (win.screen !== s)
                    win.screen = s
                return s
            }
        }
        return win.screen
    }

    function updateZone() {
        if (!service || !visible)
            return
        const s = pickScreen(service.cursorX, service.cursorY)
        win.zone = zoneAt(service.cursorX - s.x, service.cursorY - s.y)
    }

    Connections {
        target: win.service
        function onCursorXChanged() { win.updateZone() }
        function onCursorYChanged() { win.updateZone() }
    }

    Component.onCompleted: {
        if (!service)
            console.warn("[FloatingSnapOverlay] 'service' not defined, overlay will not work")
    }

    onVisibleChanged: {
        armed = false
        zone = ""
        if (visible) {
            Hyprland.refreshMonitors()
            updateZone()
            armTimer.restart()
        }
    }

    Timer {
        id: armTimer
        interval: 250
        onTriggered: win.armed = true
    }

    function luaSnap(r, screenX, screenY) {
        const x = Math.round(screenX + r.x)
        const y = Math.round(screenY + r.y)
        const w = Math.max(100, Math.round(r.width))
        const h = Math.max(100, Math.round(r.height))
        return "function() hl.dispatch(hl.dsp.window.resize({ x = " + w + ", y = " + h + " })); hl.dispatch(hl.dsp.window.move({ x = " + x + ", y = " + y + " })) end"
    }

    function drop(x, y) {
        if (!armed || !service || !service.dragging)
            return
        const z = zoneAt(x, y)
        const cmd = z !== "" ? luaSnap(previewRect(z), win.screen.x, win.screen.y) : ""
        service.endDrag()
        if (cmd !== "") {
            snapProc.exec(["hyprctl", "dispatch", cmd])
        }
    }

    Process {
        id: snapProc
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Floating snap failed:", exitCode, exitStatus)
        }
        stdout: SplitParser { onRead: line => console.warn("Floating snap:", line) }
        stderr: SplitParser { onRead: line => console.warn("Floating snap:", line) }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: win.drop(mouseX, mouseY)
        onPositionChanged: mouse => win.drop(mouse.x, mouse.y)
    }

    Rectangle {
        visible: win.zone !== ""
        readonly property rect pr: win.zone === "" ? Qt.rect(0, 0, 0, 0) : win.previewRect(win.zone)
        x: pr.x
        y: pr.y
        width: pr.width
        height: pr.height
        radius: Theme.cornerRadius
        color: Qt.alpha(Theme.accent, 0.18)
        border.width: 2
        border.color: Theme.accent

        Behavior on x { NumberAnimation { duration: AnimationService.duration(120); easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: AnimationService.duration(120); easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: AnimationService.duration(120); easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: AnimationService.duration(120); easing.type: Easing.OutCubic } }
    }

    Repeater {
        model: win.cornersEnabled ? win.cornerIds : []

        Rectangle {
            id: corner
            required property string modelData
            readonly property bool hovered: win.zone === modelData
            readonly property bool isLeft: modelData.endsWith("Left")
            readonly property bool isTop: modelData.startsWith("top")

            visible: Theme.snapIndicators
            width: win.cornerW
            height: win.cornerH
            x: isLeft ? win.cornerInset : win.width - width - win.cornerInset
            y: isTop ? win.topMargin : win.height - height - win.bottomMargin
            radius: Theme.cornerRadius
            color: hovered ? Qt.alpha(Theme.accent, 0.25) : Theme.componentSurface
            border.width: hovered ? 2 : 1
            border.color: hovered ? Theme.accent : Theme.componentBorder
            scale: hovered ? 1.04 : 1.0

            Behavior on scale { NumberAnimation { duration: AnimationService.duration(100) } }

            Column {
                anchors.centerIn: parent
                spacing: Theme.spacing

                Rectangle {
                    width: 56
                    height: 34
                    radius: Theme.cornerRadius
                    color: "transparent"
                    border.width: 1
                    border.color: corner.hovered ? Theme.accent : Theme.componentBorder
                    anchors.horizontalCenter: parent.horizontalCenter

                    Rectangle {
                        x: corner.isLeft ? 1 : parent.width / 2
                        y: corner.isTop ? 1 : parent.height / 2
                        width: parent.width / 2 - 1
                        height: parent.height / 2 - 1
                        radius: 1
                        color: Theme.accent
                        opacity: corner.hovered ? 1.0 : 0.6
                    }
                }

                Text {
                    text: win.cornerLabels[corner.modelData]
                    color: corner.hovered ? Theme.accent : Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.bold: corner.hovered
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }

    Row {
        id: targets
        visible: Theme.snapIndicators
        spacing: win.panelGap
        y: win.topMargin
        anchors.horizontalCenter: parent.horizontalCenter

        Repeater {
            model: win.zoneIds

            Rectangle {
                id: card
                required property string modelData
                readonly property bool hovered: win.zone === modelData

                width: win.panelW
                height: win.panelH
                radius: Theme.cornerRadius
                color: hovered ? Qt.alpha(Theme.accent, 0.25) : Theme.componentSurface
                border.width: hovered ? 2 : 1
                border.color: hovered ? Theme.accent : Theme.componentBorder
                scale: hovered ? 1.04 : 1.0

                Behavior on scale { NumberAnimation { duration: AnimationService.duration(100) } }

                Column {
                    anchors.centerIn: parent
                    spacing: Theme.spacing

                    Rectangle {
                        width: 56
                        height: 34
                        radius: Theme.cornerRadius
                        color: "transparent"
                        border.width: 1
                        border.color: card.hovered ? Theme.accent : Theme.componentBorder
                        anchors.horizontalCenter: parent.horizontalCenter

                        Rectangle {
                            x: card.modelData === "right" ? parent.width / 2 : 1
                            y: 1
                            width: card.modelData === "full" ? parent.width - 2 : parent.width / 2 - 1
                            height: parent.height - 2
                            radius: Theme.cornerRadius
                            color: Theme.accent
                            opacity: card.hovered ? 1.0 : 0.6
                        }
                    }

                    Text {
                        text: win.zoneLabels[card.modelData]
                        color: card.hovered ? Theme.accent : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: card.hovered
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }
    }
}
