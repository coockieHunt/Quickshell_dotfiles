import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import QtQuick
import "../../components/action"
import "../../services"
import "../../theme"

PopupWindow {
    id: popup

    required property Item anchorItem
    property bool open: false
    property bool barVisible: true
    signal closeRequested()

    property var expanded: null  
    property var pending: null   

    property bool confirming: false
    property string appLabel: ""
    property var targetPids: []
    property var targetNames: []

    readonly property var aliases: ({
        "spotify-client": "spotify"
    })

    function norm(s) {
        return String(s || "").toLowerCase().replace(/[^a-z0-9]/g, "")
    }

    function nameOf(item) {
        const raw = item.tooltipTitle || item.title || item.id
        return raw.replace(/([_-](status|system|tray|icon))+([_-]?\d+)*$/i, "") || raw
    }

    function windowsOf(item) {
        const keys = [item.id, aliases[item.id], item.title, item.tooltipTitle, nameOf(item)]
            .map(norm).filter(k => k.length >= 3)
        return Hyprland.toplevels.values.filter(t => {
            const appId = t.wayland ? t.wayland.appId : ""
            if (!appId) return false
            return keys.includes(norm(appId)) || keys.includes(norm(appId.split(".").pop()))
        })
    }

    function clean(entries, appName) {
        const out = []
        for (const e of entries) {
            if (e.isSeparator) {
                if (out.length && !out[out.length - 1].isSeparator) out.push(e)
            } else if (e.hasChildren || norm(e.text) !== norm(appName)) {
                out.push(e)
            }
        }
        if (out.length && out[out.length - 1].isSeparator) out.pop()
        return out
    }

    function focusWindow(toplevel) {
        const target = toplevel.wayland
        closeRequested()
        Qt.callLater(() => { if (target) target.activate() })
    }

    function openItem(item) {
        const found = windowsOf(item)
        if (found.length > 0) {
            focusWindow(found[0])
        } else {
            item.activate()
            pending = item
            waitWindow.restart()
        }
    }

    function askClose(item) {
        appLabel = nameOf(item)
        targetPids = windowsOf(item)
            .map(t => t.lastIpcObject ? t.lastIpcObject.pid : 0)
            .filter((pid, i, all) => pid > 0 && all.indexOf(pid) === i)
        targetNames = [aliases[item.id], item.id, appLabel, item.title]
            .filter(n => n && n.length >= 3 && /^[\w .-]+$/.test(n))
        confirming = true
    }

    function killApp() {
        if (targetPids.length > 0)
            Quickshell.execDetached(["kill"].concat(targetPids.map(String)))
        else
            Quickshell.execDetached(["bash", "-c",
                'for n in "$@"; do pkill -ix -- "$n" && exit 0; done', "_"
            ].concat(targetNames))
    }

    Timer {
        id: waitWindow
        interval: 700
        onTriggered: {
            const item = popup.pending
            popup.pending = null
            if (!item) return
            const found = popup.windowsOf(item)
            if (found.length > 0) popup.focusWindow(found[0])
            else popup.closeRequested()
        }
    }

    anchor.window: anchorItem.QsWindow.window
    anchor.adjustment: PopupAdjustment.None
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.onAnchoring: {
        const content = anchorItem.QsWindow.contentItem
        const pos = content.mapFromItem(anchorItem,
            anchorItem.width / 2 - popup.width / 2, anchorItem.height)
        anchor.rect.x = Math.max(4, Math.min(pos.x, content.width - popup.width - 4))
        anchor.rect.y = pos.y + Theme.dropdownGap
    }

    visible: open && barVisible
    grabFocus: true
    implicitWidth: confirming ? 340 : 260
    implicitHeight: confirming ? 220 : Math.min(440, column.implicitHeight + footer.height + 16)
    color: "transparent"

    onConfirmingChanged: {
        if (visible && anchor.updateAnchor)
            anchor.updateAnchor()
    }

    onVisibleChanged: {
        if (visible) {
            Hyprland.refreshToplevels()
        } else {
            waitWindow.stop()
            pending = null
            expanded = null
            confirming = false
            closeRequested()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.cornerRadius
        color: Theme.componentBackground
        border.width: 1
        border.color: Theme.componentBorder

        Flickable {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: footer.top
            anchors.margins: 8
            anchors.bottomMargin: 0
            contentWidth: width
            contentHeight: column.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: column
                width: parent.width

                Repeater {
                    model: SystemTray.items.values

                    delegate: Column {
                        id: app
                        required property var modelData
                        readonly property bool unfolded: popup.expanded === modelData
                        property var sub: null  
                        width: column.width
                        onUnfoldedChanged: sub = null

                        QsMenuOpener {
                            id: menu
                            menu: app.unfolded ? app.modelData.menu : null
                        }

                        TrayLine {
                            label: popup.nameOf(app.modelData)
                            iconSource: app.modelData.icon
                            suffix: app.modelData.hasMenu ? (app.unfolded ? "⌄" : "›") : ""
                            onClicked: button => {
                                if (button === Qt.RightButton)
                                    popup.askClose(app.modelData)
                                else if (button === Qt.LeftButton && app.modelData.hasMenu)
                                    popup.expanded = app.unfolded ? null : app.modelData
                                else
                                    popup.openItem(app.modelData)
                            }
                        }

                        Column {
                            visible: app.unfolded
                            x: 16
                            width: app.width - 16

                            Repeater {
                                model: app.unfolded
                                    ? popup.clean(menu.children.values, popup.nameOf(app.modelData)) : []

                                delegate: Column {
                                    id: group
                                    required property var modelData
                                    readonly property bool unfolded: app.sub === modelData
                                    width: parent ? parent.width : 0

                                    TrayLine {
                                        height: group.modelData.isSeparator ? 9 : 34
                                        enabled: !group.modelData.isSeparator && group.modelData.enabled
                                        opacity: enabled || group.modelData.isSeparator ? 1 : 0.45
                                        label: group.modelData.isSeparator ? "" : group.modelData.text
                                        suffix: group.modelData.hasChildren ? (group.unfolded ? "⌄" : "›")
                                            : group.modelData.checkState === Qt.Checked ? "✓" : ""
                                        onClicked: {
                                            if (group.modelData.hasChildren) {
                                                app.sub = group.unfolded ? null : group.modelData
                                                return
                                            }
                                            const toggles = group.modelData.buttonType !== QsMenuButtonType.None
                                            group.modelData.triggered()
                                            if (!toggles) popup.closeRequested()
                                        }

                                        Rectangle {
                                            visible: group.modelData.isSeparator
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width
                                            height: 1
                                            color: Theme.componentBorder
                                        }
                                    }

                                    QsMenuOpener {
                                        id: subMenu
                                        menu: group.unfolded ? group.modelData : null
                                    }

                                    Column {
                                        visible: group.unfolded
                                        x: 16
                                        width: group.width - 16

                                        Repeater {
                                            model: group.unfolded
                                                ? popup.clean(subMenu.children.values, "") : []

                                            delegate: TrayLine {
                                                id: child
                                                required property var modelData
                                                height: modelData.isSeparator ? 9 : 34
                                                enabled: !modelData.isSeparator && modelData.enabled
                                                opacity: enabled || modelData.isSeparator ? 1 : 0.45
                                                label: modelData.isSeparator ? "" : modelData.text
                                                suffix: modelData.checkState === Qt.Checked ? "✓" : ""
                                                onClicked: {
                                                    modelData.triggered()
                                                    popup.closeRequested()
                                                }

                                                Rectangle {
                                                    visible: child.modelData.isSeparator
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: parent.width
                                                    height: 1
                                                    color: Theme.componentBorder
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                TrayLine {
                    visible: SystemTray.items.values.length === 0
                    enabled: false
                    label: I18n.t("Aucune icône disponible")
                }
            }
        }

        Item {
            id: footer
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 24

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.componentBorder
            }

            Text {
                anchors.centerIn: parent
                text: I18n.t("Clic gauche : menu · Clic droit : fermer")
                color: Theme.text
                opacity: 0.6
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 3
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
