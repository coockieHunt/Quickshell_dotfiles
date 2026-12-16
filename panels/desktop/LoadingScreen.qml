import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../services"
import "../../theme"

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: splash

        required property var modelData
        screen: modelData

        readonly property int minDurationMs: 1500
        readonly property bool isPrimaryScreen:
            modelData.x === 0 && modelData.y === 0


        property int elapsedMs: 0
        property real fade: 1

        readonly property real target: Theme.splashDone
            ? 1.0
            : (Theme.themeReady ? 0.98 : 0.92)

        property real p: 0
        readonly property int cells: 24
        readonly property int filled: Math.round(p * cells)

        readonly property color fg:
            Theme.themeReady ? Theme.text : "#d9d2cf"

        readonly property color dim:
            Theme.themeReady
                ? Qt.tint(Theme.text, Qt.rgba(0, 0, 0, 0.55))
                : "#8a807b"

        readonly property color fill:
            Theme.themeReady ? Theme.accent : "#d9d2cf"

        visible: fade > 0

        Behavior on fade {
            NumberAnimation {
                duration: AnimationService.duration(350)
                easing.type: Easing.OutQuad
            }
        }

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-splash"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Item {
            anchors.fill: parent
            opacity: splash.fade

            Rectangle {
                anchors.fill: parent
                color: "#000000"
            }

            Column {
                visible: splash.isPrimaryScreen

                anchors {
                    top: parent.top
                    left: parent.left
                    margins: 24
                }

                spacing: 6

                Text {
                    text: Theme.archLogo
                    textFormat: Text.RichText
                    font.family: Theme.monoFont
                    font.pixelSize: 22
                    color: splash.fill
                }

                Text {
                    textFormat: Text.RichText
                    font.family: Theme.monoFont
                    font.pixelSize: 14
                    text: "<font color='" + splash.fg
                        + "'>booting</font> <font color='" + splash.dim
                        + "'>quickshell…</font>"
                }

                Text {
                    textFormat: Text.RichText
                    font.family: Theme.monoFont
                    font.pixelSize: 14
                    text: "<font color='" + splash.dim
                        + "'>palette</font>  <font color='" + splash.fill + "'>"
                        + (Theme.themeReady
                            ? (Theme.useWallpaperColors ? "ok" : "static")
                            : "..")
                        + "</font>"
                }

                Text {
                    textFormat: Text.RichText
                    font.family: Theme.monoFont
                    font.pixelSize: 14
                    text: "<font color='" + splash.dim + "'>"
                        + I18n.t("Chargement de la langue…")
                        + "</font>"
                }

                Text {
                    textFormat: Text.RichText
                    font.family: Theme.monoFont
                    font.pixelSize: 14
                    text: "<font color='" + splash.dim + "'>[</font>"
                        + "<font color='" + splash.fill + "'>"
                        + "█".repeat(splash.filled)
                        + "</font><font color='#4a4441'>"
                        + "░".repeat(splash.cells - splash.filled)
                        + "]</font>  <font color='" + splash.fg + "'>"
                        + (splash.filled === splash.cells
                            ? 100
                            : Math.round(splash.p * 100))
                        + "%</font>"
                }
            }

            Text {
                visible: splash.isPrimaryScreen

                anchors {
                    bottom: parent.bottom
                    left: parent.left
                    margins: 24
                }

                textFormat: Text.RichText
                font.family: Theme.monoFont
                font.pixelSize: 11
                text: "<font color='" + splash.dim
                    + "'>if it doesn't exist, build it.</font>"
            }
        }

        Timer {
            running: splash.visible
            repeat: true
            interval: 30

            onTriggered: {
                splash.elapsedMs += 30

                if (splash.isPrimaryScreen) {
                    const duration = AnimationService.duration(200)
                    splash.p = duration === 0 ? splash.target
                        : splash.p + (splash.target - splash.p)
                            * (1 - Math.pow(0.85, 200 / duration))
                }

                if (Theme.splashDone
                        && splash.elapsedMs >= splash.minDurationMs) {
                    splash.fade = 0
                }
            }
        }
    }
}
