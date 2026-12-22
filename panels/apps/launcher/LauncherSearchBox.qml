import QtQuick
import "../../../components/action"
import "../../../theme"

Rectangle {
    id: searchBox
    property var launcher: null
    property var webSearchApplet: null
    property var resultsView: null
    property int emojiColumnCount: 1
    property alias searchText: search.text

    function focusSearch() {
        search.forceActiveFocus()
    }
    width: parent.width
    height: 36
    radius: Theme.cornerRadius
    color: Theme.componentSurface

    Text {
        id: prefixOverlay
        visible: !launcher.appMode
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: launcher.activePrefix
        color: Theme.accent
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize
        font.weight: Font.Bold
        z: 2
    }

    TextInput {
        id: search
        anchors.fill: parent
        anchors.leftMargin: 10 + (!launcher.appMode ? prefixOverlay.implicitWidth : 0)
        anchors.rightMargin: launcher.appMode && !launcher.hasQuery ? 138 : 64
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        font.family: (launcher.activeApplet && launcher.activeApplet.monoInput) ? Theme.monoFont : Theme.fontFamily
        font.pixelSize: Theme.fontSize
        z: 1

        Keys.onEscapePressed: {
            if (!launcher.appMode && search.text.length > 0) {
                search.text = ""
            } else if (!launcher.appMode) {
                launcher.activeApplet = null
            } else {
                launcher.visible = false
            }
        }
        Keys.onDownPressed: {
            if (launcher.activeApplet && launcher.activeApplet.handleNavigation(Qt.Key_Down, Math.max(1, emojiColumnCount)))
                return
            resultsView.incrementCurrentIndex()
        }
        Keys.onUpPressed: {
            if (launcher.activeApplet && launcher.activeApplet.handleNavigation(Qt.Key_Up, Math.max(1, emojiColumnCount)))
                return
            resultsView.decrementCurrentIndex()
        }
        Keys.onLeftPressed: {
            if (launcher.activeApplet)
                launcher.activeApplet.handleNavigation(Qt.Key_Left, 1)
        }
        Keys.onRightPressed: {
            if (launcher.activeApplet)
                launcher.activeApplet.handleNavigation(Qt.Key_Right, 1)
        }
        Keys.onPressed: function (event) {
            if (event.key === Qt.Key_Control)
                launcher.ctrlHeld = true
            if (event.key === Qt.Key_Alt)
                launcher.altHeld = true

            if (event.key === Qt.Key_Backspace && !launcher.appMode && search.text.length === 0) {
                launcher.activeApplet = null
                event.accepted = true
                return
            }
            if (event.modifiers & Qt.ControlModifier) {
                if (event.key === Qt.Key_I && launcher.appMode) {
                    launcher.detailsVisible = !launcher.detailsVisible
                    event.accepted = true
                    return
                }
                const target = launcher.applets.find(a => a.shortcutKeys.indexOf(event.key) >= 0)
                if (target) {
                    const consumed = launcher.activeApplet === target && target.handleShortcut(event.key)
                    if (!consumed)
                        launcher.toggleApplet(target)
                    event.accepted = true
                }
            }
        }
        Keys.onReleased: function (event) {
            if (event.key === Qt.Key_Control)
                launcher.ctrlHeld = false
            if (event.key === Qt.Key_Alt)
                launcher.altHeld = false
        }
        Keys.onReturnPressed: function (event) {
            if (launcher.activeApplet) {
                launcher.activeApplet.submit()
            } else if (launcher.selectedEntry) {
                launcher.launchEntry(launcher.selectedEntry, (event.modifiers & Qt.ControlModifier) !== 0, (event.modifiers & Qt.AltModifier) !== 0)
            } else {
                webSearchApplet.search()
            }
        }

        onTextChanged: {
            if (launcher.appMode) {
                const match = launcher.applets.find(a => a.prefix.length > 0 && a.prefix === text)
                if (match) {
                    launcher.activeApplet = match
                    text = ""
                    return
                }
            }
            resultsView.currentIndex = 0
        }
    }

    Row {
        visible: launcher.appMode && !launcher.hasQuery
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        KeyCap {
            keyText: "Ctrl"
            height: 22
            accentColor: launcher.detailsVisible ? Theme.accent : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.72)
        }

        Text {
            text: "+"
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.5)
            font.family: Theme.monoFont
            font.pixelSize: Theme.fontSize - 2
        }

        KeyCap {
            keyText: "I"
            height: 22
            accentColor: launcher.detailsVisible ? Theme.accent : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.72)
        }

        Text {
            text: I18n.t("Informations")
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.65)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 2
        }
    }

    Rectangle {
        visible: !launcher.appMode
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: modeText.implicitWidth + 12
        height: 22
        radius: Theme.cornerRadius
        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)

        Text {
            id: modeText
            anchors.centerIn: parent
            text: launcher.activeApplet ? launcher.activeApplet.badge : ""
            color: Theme.accent
            font.family: Theme.monoFont
            font.pixelSize: Theme.fontSize - 2
            font.weight: Font.DemiBold
        }
    }

    Text {
        anchors.fill: parent
        anchors.leftMargin: 10 + (!launcher.appMode ? prefixOverlay.implicitWidth : 0)
        anchors.rightMargin: launcher.appMode && !launcher.hasQuery ? 138 : 64
        verticalAlignment: TextInput.AlignVCenter
        text: launcher.activeApplet ? launcher.activeApplet.placeholder : I18n.t("Rechercher une application...")
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.6)
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        visible: search.text.length === 0
        enabled: false
    }
}
