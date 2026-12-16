import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import "../../components/action"
import "../../services"
import "../../theme"

PopupWindow {
    id: popup

    required property Item anchorItem
    property bool open: false
    property bool barVisible: true

    property bool confirming: false
    property string appLabel: ""
    property var appNames: []
    property var focusKeys: []
    property int targetPid: 0
    property string pendingAction: ""

    readonly property int maxListHeight: 400

    readonly property var aliases: ({
        "chrome_status_icon_1": "google-chrome",
        "spotify-client": "spotify"
    })

    signal closeRequested()

    function trayKeys(item) {
        const raw = [item.id, item.title, item.tooltipTitle]
        const out = []
        for (const r of raw) {
            if (!r) continue
            out.push(aliases[r] || r)
            const last = r.split(".").pop()
            if (last && last !== r) out.push(last)
            out.push(r.replace(/[-_]?\d+$/, ""))
        }
        return out.filter((v, i) => v && v.length > 0 && out.indexOf(v) === i)
    }

    function findWindowCmd(keys) {
        const script =
            "hyprctl clients -j | jq -r --args '" +
            "def norm: ascii_downcase | gsub(\"[^a-z0-9]\"; \"\");" +
            "($ARGS.positional | map(norm) | map(select(length >= 3))) as $keys" +
            " | [ .[] as $w" +
            "   | ([($w.class // \"\"), ($w.initialClass // \"\"), ($w.title // \"\"), ($w.initialTitle // \"\")] | map(norm)) as $fields" +
            "   | select(any($keys[]; . as $k | any($fields[]; . == $k or contains($k) or (($k | contains(.)) and (length >= 3)))))" +
            "   | $w ]" +
            " | .[0] // empty | \"\\(.address) \\(.pid) \\(.workspace.id)\"' \"$@\""
        return ["bash", "-c", script, "_"].concat(keys)
    }

    function askClose(item) {
        appLabel = item.tooltipTitle || item.title || item.id
        appNames = trayKeys(item)
        targetPid = 0
        pendingAction = "close"
        finder.command = findWindowCmd(appNames)
        finder.running = true
        confirming = true
    }

    function focusItem(item) {
        focusKeys = trayKeys(item)
        pendingAction = "focus"
        focusTimer.attempts = 0
        focusTimer.interval = 250
        focusTimer.restart()
    }

    function killApp() {
        if (targetPid > 0) {
            killer.command = ["bash", "-c", `kill -15 ${targetPid} || kill -9 ${targetPid}`]
        } else {
            killer.command = [
                "bash", "-c",
                'for n in "$@"; do pkill -ix -- "$n" && exit 0; done; exit 1',
                "_"
            ].concat(appNames)
        }
        killer.running = true
    }

    function focusWindow(address, workspaceId) {
        focuser.command = [
            "bash", "-c",
            'if [ -n "$1" ]; then hyprctl dispatch "hl.dsp.focus({ workspace = \\"$1\\" })"; fi; ' +
            'hyprctl dispatch "hl.dsp.focus({ window = \\"address:$2\\" })"',
            "_", isNaN(workspaceId) ? "" : String(workspaceId), String(address)
        ]
        focuser.running = true
    }

    Timer {
        id: focusTimer
        property int attempts: 0
        interval: 250
        repeat: false
        onTriggered: {
            finder.found = false
            finder.command = popup.findWindowCmd(popup.focusKeys)
            finder.running = true
        }
    }

    Process {
        id: finder
        property bool found: false

        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split(" ")
                if (parts.length < 2) return
                const address = parts[0]
                const pid = parseInt(parts[1])
                const ws = parts.length > 2 ? parseInt(parts[2]) : NaN
                finder.found = true

                if (popup.pendingAction === "close") {
                    if (!isNaN(pid) && pid > 0)
                        popup.targetPid = pid
                } else if (popup.pendingAction === "focus") {
                    popup.focusWindow(address, (!isNaN(ws) && ws > 0) ? ws : NaN)
                }
            }
        }
        onExited: {
            if (popup.pendingAction === "focus" && !found && focusTimer.attempts < 4) {
                focusTimer.attempts++
                focusTimer.interval = 400
                focusTimer.restart()
            }
        }
    }

    Process {
        id: focuser
    }

    Process {
        id: killer
    }

    anchor.window: anchorItem.QsWindow.window
    anchor.adjustment: PopupAdjustment.None
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.onAnchoring: {
        const content = anchorItem.QsWindow.contentItem
        const pos = content.mapFromItem(
            anchorItem,
            anchorItem.width / 2 - popup.width / 2,
            anchorItem.height
        )
        anchor.rect.x = Math.max(4, Math.min(pos.x, content.width - popup.width - 4))
        anchor.rect.y = pos.y + Theme.dropdownGap
    }

    visible: open && barVisible
    grabFocus: true
    implicitWidth: confirming ? 340 : 220
    implicitHeight: confirming
        ? 220
        : Math.min(maxListHeight, Math.max(48, trayContent.implicitHeight + 16))
    color: "transparent"
    onVisibleChanged: {
        if (!visible) {
            confirming = false
            closeRequested()
        }
    }
    onConfirmingChanged: {
        if (visible && anchor.updateAnchor)
            anchor.updateAnchor()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder

        Flickable {
            id: flick
            anchors.fill: parent
            anchors.margins: 8
            contentWidth: width
            contentHeight: trayContent.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height

            Column {
                id: trayContent
                width: flick.width
                spacing: 0

                Repeater {
                    model: SystemTray.items

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index

                        width: trayContent.width
                        height: 34
                        radius: Theme.cornerRadius
                        color: rowHover.hovered ? Theme.buttonHover : "transparent"

                        HoverHandler {
                            id: rowHover
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 36
                            spacing: 8

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 20
                                height: 20
                                source: row.modelData.icon
                                    || "image://icon/application-x-executable"
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 28
                                text: row.modelData.tooltipTitle
                                    || row.modelData.title
                                    || row.modelData.id
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    row.modelData.secondaryActivate()
                                    popup.closeRequested()
                                } else if (row.modelData.onlyMenu
                                        || (mouse.button === Qt.RightButton && row.modelData.hasMenu)) {
                                    row.modelData.display(popup, Math.round(mouse.x), Math.round(mouse.y))
                                } else if (mouse.button === Qt.LeftButton) {
                                    row.modelData.activate()
                                    popup.focusItem(row.modelData)
                                    popup.closeRequested()
                                }
                            }
                        }

                        Rectangle {
                            visible: row.index < SystemTray.items.values.length - 1
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            height: 1
                            color: Theme.componentBorder
                            opacity: 0.5
                        }

                        Rectangle {
                            id: closeButton
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: 24
                            radius: Theme.cornerRadius
                            z: 10

                            opacity: rowHover.hovered ? 1 : 0
                            enabled: opacity > 0
                            Behavior on opacity {
                                NumberAnimation { duration: AnimationService.duration(120) }
                            }

                            color: closeMouse.containsMouse
                                ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.28)
                                : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "close"
                                color: Theme.danger
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize - 2
                            }

                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.askClose(row.modelData)
                            }
                        }
                    }
                }

                Text {
                    visible: SystemTray.items.values.length === 0
                    width: trayContent.width
                    height: 32
                    text: I18n.t("Aucune icône disponible")
                    color: Theme.text
                    opacity: 0.7
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    ConfirmDialog {
        opened: popup.confirming
        title: I18n.t("Fermer {app} ?", { app: popup.appLabel })
        message: I18n.t("L’application sera arrêtée. Les données non enregistrées seront perdues.")
        cancelText: I18n.t("Annuler")
        confirmText: I18n.t("Fermer")

        onConfirmed: {
            popup.killApp()
            popup.confirming = false
            popup.closeRequested()
        }
        onCancelled: popup.confirming = false
    }
}
