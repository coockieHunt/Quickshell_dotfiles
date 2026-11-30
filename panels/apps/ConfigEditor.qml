import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Controls
import "../../components"
import "../../components/action"
import "../../components/tooltip"
import "../../services"
import "../../theme"
import "settings"

PanelWindow {
    id: win
    visible: false

    readonly property real cardAlpha: 0.97
    readonly property bool navRight: false
    property bool navCollapsed: false

    property int page: 0
    readonly property var sections: schema.pages[page].sections
    readonly property int aboutPageIndex: schema.pages.length - 1

    property string pendingAction: ""
    readonly property bool confirming: pendingAction !== ""

    function pickScreen() {
        const mode = Theme.settingsScreen

        if (mode === "focused") {
            const name = Hyprland.focusedMonitor?.name
            const found = Quickshell.screens.find(s => s.name === name)
            if (found)
                return found
        } else if (mode !== "primary") {
            const found = Quickshell.screens.find(s => s.name === mode)
            if (found)
                return found
        }

        return Quickshell.screens[0]
    }

    function toggle() {
        if (!visible)
            screen = pickScreen()
        visible = !visible
    }

    function requestSave() {
        if (ConfigStore.dirty)
            pendingAction = "save"
    }

    function requestReload() {
        if (ConfigStore.dirty)
            pendingAction = "reload"
        else
            ConfigStore.reload()
    }

    function requestClose() {
        if (ConfigStore.dirty)
            pendingAction = "close"
        else
            visible = false
    }

    screen: Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-config"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    SettingsSchema { id: schema }

    IpcHandler {
        target: "config"
        function toggle(): void { win.toggle() }
    }

    Shortcut {
        sequence: "Escape"
        enabled: win.visible && !win.confirming
        onActivated: win.requestClose()
    }

    Shortcut {
        sequences: ["Ctrl+Return", "Ctrl+Enter"]
        enabled: win.visible && ConfigStore.dirty && !win.confirming
        onActivated: win.requestSave()
    }

    Shortcut {
        sequence: "Ctrl+R"
        enabled: win.visible && !win.confirming
        onActivated: win.requestReload()
    }

    Shortcut {
        sequence: "Ctrl+B"
        enabled: win.visible && !win.confirming
        onActivated: win.navCollapsed = !win.navCollapsed
    }

    Shortcut {
        sequence: "Ctrl+PgDown"
        enabled: win.visible && !win.confirming
        onActivated: win.page = Math.min(win.page + 1, schema.pages.length - 1)
    }

    Shortcut {
        sequence: "Ctrl+PgUp"
        enabled: win.visible && !win.confirming
        onActivated: win.page = Math.max(win.page - 1, 0)
    }

    onPageChanged: flick.contentY = 0

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 0
        color: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, win.cardAlpha)
        clip: true

        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: sidebar
            x: win.navRight ? card.width - width : 0
            y: 0
            width: win.navCollapsed ? 48 : 180
            height: card.height
            color: Theme.componentSurface

            Behavior on width {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }

            Item {
                anchors {
                    fill: parent
                    topMargin: win.navCollapsed ? 6 : 0
                    bottomMargin: win.navCollapsed ? 6 : 0
                }

                Column {
                    id: topNav
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: 2

                    Item {
                        width: parent.width
                        height: 36

                        Text {
                            visible: !win.navCollapsed
                            anchors {
                                left: parent.left
                                leftMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            text: "Paramètres"
                            color: Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize + 4
                            font.bold: true
                        }

                        Rectangle {
                            id: collapseBtn
                            width: 32
                            height: 32
                            radius: Math.min(Theme.cornerRadius, 6)
                            color: collapseMouse.containsMouse
                                   ? Theme.buttonHover
                                   : "transparent"
                            anchors {
                                verticalCenter: parent.verticalCenter
                                right: win.navCollapsed ? undefined : parent.right
                                rightMargin: win.navCollapsed ? 0 : 4
                                horizontalCenter: win.navCollapsed
                                                  ? parent.horizontalCenter
                                                  : undefined
                            }

                            Text {
                                anchors.centerIn: parent
                                text: win.navCollapsed
                                      ? (win.navRight ? "chevron_left" : "chevron_right")
                                      : (win.navRight ? "chevron_right" : "chevron_left")
                                color: Theme.text
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize
                            }

                            Rectangle {
                                visible: ConfigStore.dirty && win.navCollapsed
                                width: 8
                                height: 8
                                radius: 4
                                color: Theme.accent
                                anchors {
                                    top: parent.top
                                    right: parent.right
                                    topMargin: 2
                                    rightMargin: 2
                                }
                            }

                            PopupTooltip {
                                anchorItem: collapseBtn
                                text: win.navCollapsed
                                      ? "Déplier (Ctrl+B)"
                                      : "Replier (Ctrl+B)"
                                shown: collapseMouse.containsMouse
                            }

                            MouseArea {
                                id: collapseMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.navCollapsed = !win.navCollapsed
                            }
                        }
                    }

                    Repeater {
                        model: win.aboutPageIndex

                        delegate: Item {
                            id: navCell
                            required property int index
                            readonly property var pageData: schema.pages[index]
                            readonly property bool selected: win.page === index

                            width: topNav.width
                            height: win.navCollapsed ? 36 : 32

                            Rectangle {
                                id: navItem
                                anchors {
                                    fill: parent
                                    leftMargin: win.navCollapsed ? 4 : 0
                                    rightMargin: win.navCollapsed ? 4 : 0
                                }
                                radius: win.navCollapsed
                                        ? Math.min(Theme.cornerRadius, 6)
                                        : 0
                                color: navCell.selected
                                       ? Theme.accent
                                       : (navMouse.containsMouse
                                          ? Theme.buttonHover
                                          : "transparent")

                                Row {
                                    anchors {
                                        verticalCenter: parent.verticalCenter
                                        left: win.navCollapsed ? undefined : parent.left
                                        leftMargin: win.navCollapsed ? 0 : 8
                                        horizontalCenter: win.navCollapsed
                                                          ? parent.horizontalCenter
                                                          : undefined
                                    }
                                    spacing: 8

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: navCell.pageData.icon || "tune"
                                        color: navCell.selected
                                               ? Theme.textOnAccent
                                               : Theme.text
                                        font.family: Theme.iconFont
                                        font.pixelSize: Theme.iconSize
                                    }

                                    Text {
                                        visible: !win.navCollapsed
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: navCell.pageData.name
                                        color: navCell.selected
                                               ? Theme.textOnAccent
                                               : Theme.text
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSize
                                        font.bold: navCell.selected
                                    }
                                }

                                PopupTooltip {
                                    anchorItem: navItem
                                    title: navCell.pageData.name
                                    icon: navCell.pageData.icon || "tune"
                                    shown: win.navCollapsed && navMouse.containsMouse
                                }

                                MouseArea {
                                    id: navMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: win.page = navCell.index
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: aboutCell.top
                        leftMargin: win.navCollapsed ? 8 : 0
                        rightMargin: win.navCollapsed ? 8 : 0
                        bottomMargin: 2
                    }
                    height: 1
                    color: Theme.componentBorder
                    opacity: 0.3
                }

                Item {
                    id: aboutCell
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                    }
                    height: win.navCollapsed ? 36 : 32
                    readonly property bool selected: win.page === win.aboutPageIndex

                    Rectangle {
                        id: aboutNav
                        anchors {
                            fill: parent
                            leftMargin: win.navCollapsed ? 4 : 0
                            rightMargin: win.navCollapsed ? 4 : 0
                        }
                        radius: win.navCollapsed
                                ? Math.min(Theme.cornerRadius, 6)
                                : 0
                        color: aboutCell.selected
                               ? Theme.accent
                               : (aboutMouse.containsMouse
                                  ? Theme.buttonHover
                                  : "transparent")

                        Row {
                            anchors {
                                verticalCenter: parent.verticalCenter
                                left: win.navCollapsed ? undefined : parent.left
                                leftMargin: win.navCollapsed ? 0 : 8
                                horizontalCenter: win.navCollapsed
                                                  ? parent.horizontalCenter
                                                  : undefined
                            }
                            spacing: 8

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: schema.pages[win.aboutPageIndex].icon || "info"
                                color: aboutCell.selected
                                       ? Theme.textOnAccent
                                       : Theme.text
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.iconSize
                            }

                            Text {
                                visible: !win.navCollapsed
                                anchors.verticalCenter: parent.verticalCenter
                                text: schema.pages[win.aboutPageIndex].name
                                color: aboutCell.selected
                                       ? Theme.textOnAccent
                                       : Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                font.bold: aboutCell.selected
                            }

                            Text {
                                visible: !win.navCollapsed
                                anchors.verticalCenter: parent.verticalCenter
                                text: "v" + (schema.appVersion || "")
                                color: aboutCell.selected
                                       ? Theme.textOnAccent
                                       : Theme.text
                                opacity: 0.5
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                            }
                        }

                        PopupTooltip {
                            anchorItem: aboutNav
                            title: schema.pages[win.aboutPageIndex].name
                            icon: schema.pages[win.aboutPageIndex].icon || "info"
                            shown: win.navCollapsed && aboutMouse.containsMouse
                        }

                        MouseArea {
                            id: aboutMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.page = win.aboutPageIndex
                        }
                    }
                }
            }
        }

        Flickable {
            id: flick
            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                top: parent.top
                bottom: footer.top
                topMargin: 8
                bottomMargin: 8
            }
            contentWidth: width
            contentHeight: content.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            Column {
                id: content
                width: flick.width
                spacing: 8

                Repeater {
                    model: win.sections

                    delegate: Rectangle {
                        id: sec
                        required property var modelData

                        width: content.width
                        height: secColumn.height + 32
                        radius: 0
                        color: "transparent"

                        Column {
                            id: secColumn
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                leftMargin: 20
                                rightMargin: 20
                                topMargin: 8
                            }
                            spacing: 6

                            Text {
                                text: sec.modelData.title
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize + 1
                                font.bold: true
                            }

                            Text {
                                visible: !!sec.modelData.description
                                width: parent.width
                                text: sec.modelData.description || ""
                                wrapMode: Text.WordWrap
                                color: Theme.text
                                opacity: 0.6
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                bottomPadding: 2
                            }

                            Repeater {
                                model: sec.modelData.fields

                                delegate: SettingsField {
                                    required property var modelData
                                    width: secColumn.width
                                    field: modelData
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: Theme.componentBorder
                                opacity: 0.15
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: footer
            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                bottom: parent.bottom
            }
            height: 55
            color: Qt.rgba(
                       Theme.componentSurface.r,
                       Theme.componentSurface.g,
                       Theme.componentSurface.b,
                       0.45
                   )

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }
                height: 1
                color: Theme.componentBorder
                opacity: 0.15
            }

            Text {
                anchors {
                    left: parent.left
                    leftMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                text: "Échap · Fermer"
                color: Theme.text
                opacity: 0.5
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
            }

            Text {
                anchors {
                    left: parent.left
                    leftMargin: 130
                    verticalCenter: parent.verticalCenter
                }
                text: ConfigStore.dirty
                      ? "●  " + ConfigStore.status
                      : ConfigStore.status
                color: ConfigStore.dirty ? Theme.accent : Theme.text
                opacity: ConfigStore.dirty ? 1 : 0.7
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            Row {
                anchors {
                    right: parent.right
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                spacing: Theme.spacing

                TextButton {
                    text: "Recharger"
                    keycap: "Ctrl+R"
                    paddingH: Theme.margin * 0.8
                    paddingV: 4
                    contentHeight: 30
                    onClicked: win.requestReload()
                }

                TextButton {
                    text: "Enregistrer"
                    keycap: "Ctrl+Entrée"
                    highlighted: true
                    enabled: ConfigStore.dirty
                    paddingH: Theme.margin * 0.8
                    paddingV: 4
                    contentHeight: 30
                    onClicked: win.requestSave()
                }
            }
        }

        ConfirmDialog {
            id: confirmDialog
            opened: win.confirming
            destructive: win.pendingAction !== "save"

            title: win.pendingAction === "save"
                   ? "Enregistrer la configuration ?"
                   : win.pendingAction === "close"
                     ? "Quitter sans enregistrer ?"
                     : "Recharger la configuration ?"

            message: win.pendingAction === "save"
                     ? "Les modifications seront écrites dans le fichier et appliquées en direct."
                     : "Les modifications non enregistrées seront perdues."

            cancelText: "Annuler"

            confirmText: win.pendingAction === "save"
                         ? "Enregistrer"
                         : win.pendingAction === "close"
                           ? "Quitter"
                           : "Recharger"

            onConfirmed: {
                const action = win.pendingAction
                win.pendingAction = ""

                if (action === "save") {
                    ConfigStore.save()
                } else if (action === "reload") {
                    ConfigStore.reload()
                } else if (action === "close") {
                    ConfigStore.reload()
                    win.visible = false
                }
            }

            onCancelled: win.pendingAction = ""
        }
    }
}
