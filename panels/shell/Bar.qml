import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../../components"
import "../../theme"
import "../../services"
import "../notifications"
import "../apps"
import "../controls"
import "left"
import "center"
import "right"

Scope {
    id: barRoot
    required property bool barVisible
    required property var launcherControl
    required property var wallpaperPicker
    required property var controller
    required property var networkWindow
    required property var notificationController
    property bool superHeld: false
    property real reveal: 0
    signal hideRequested()

    // Trigger bar reveal animation on startup after brief delay
    Timer {
        id: startupTimer
        interval: 100
        running: true
        onTriggered: {
            if (barRoot.barVisible) {
                barRoot.reveal = 1
            }
        }
    }

    // Smooth slide animation: duration varies based on animation mode (disabled/normal/long)
    // Easing: OutCubic for show (smooth deceleration), InCubic for hide
    Behavior on reveal {
        NumberAnimation {
            duration: barRoot.reveal > 0.5 ? AnimationService.barShowDuration : AnimationService.barHideDuration
            easing.type: barRoot.reveal > 0.5 ? Easing.OutCubic : Easing.InCubic
        }
    }

    GlobalShortcut {
        name: Theme.superHighlightVar
        description: I18n.t("État d’appui de la touche Super pour la barre")
        onPressed: barRoot.superHeld = Theme.superHighlightEnabled
        onReleased: barRoot.superHeld = false
    }

    onBarVisibleChanged: {
        startupTimer.stop()
        barRoot.reveal = barRoot.barVisible ? 1 : 0
    }

    function popup(cmd, size) {
        const s = size || "700 500"
        Quickshell.execDetached(["hyprctl", "dispatch",
            'hl.dsp.exec_cmd("' + cmd + '", { float = true, center = true, size = "' + s + '" })'])
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    WeatherService {
        id: weather
    }

    PerformanceService {
        id: performance
    }

    property var performanceSource: performance

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            id: panelWindow
            property bool trayPopupOpen: false
            property bool historyOpen: false
            property bool calendarOpen: false
            property bool weatherOpen: false
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
                bottom: false
            }
            implicitHeight: Theme.barHeight
            color: "transparent"
            WlrLayershell.namespace: "quickshell-bar"
            // Keep window visible during animation to allow smooth slide effect
            visible: barRoot.barVisible && Theme.shouldShowBarOn(modelData) && (barRoot.reveal > 0.001 || Theme.animationMode === "disabled")

            // Bar content with slide-in/out transform animation
            Item {
                id: barContent
                anchors.fill: parent
                property real p: barRoot.reveal
                // Translate Y: when p=0 (hidden), bar is above screen; when p=1 (shown), bar is at normal position
                transform: Translate {
                    y: -(1 - barContent.p) * Theme.barHeight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: -1
                    visible: Theme.barStyle === "full"
                    color: Qt.rgba(Theme.componentBackground.r, Theme.componentBackground.g,
                                   Theme.componentBackground.b, 0.95)
                    border.width: 0.5
                    border.color: Theme.superHighlightEnabled && barRoot.superHeld
                        ? Theme.accent
                        : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.1)

                    Behavior on border.color {
                        ColorAnimation { duration: 120 }
                    }
                }

                BarBlock {
                    x: leftBlock.x
                    width: leftBlock.width + clockBlock.width + rightBlock.width
                    visible: Theme.barLayout === "compact" && Theme.barStyle === "islands"
                    borderColor: clockBlock.borderColor

                    Behavior on border.color {
                        ColorAnimation { duration: 120 }
                    }
                }

                BarLeft {
                    id: leftBlock
                    anchors.top: parent.top
                    backgroundEnabled: Theme.barLayout !== "compact"
                    x: Theme.barLayout === "compact"
                        ? (panelWindow.width - width - clockBlock.width - rightBlock.width) / 2
                        : 5
                    hostBar: barRoot
                    screenName: modelData.name
                }

                BarCenter {
                    id: clockBlock
                    anchors.verticalCenter: parent.verticalCenter
                    backgroundEnabled: Theme.barLayout !== "compact"
                    x: Theme.barLayout === "compact"
                        ? leftBlock.x + leftBlock.width
                        : (panelWindow.width - width) / 2
                    hostBar: barRoot
                    weatherService: weather
                    systemClock: clock
                    weatherOpen: panelWindow.weatherOpen
                    onCalendarClicked: {
                        panelWindow.weatherOpen = false
                        panelWindow.calendarOpen = !panelWindow.calendarOpen
                    }
                    onWeatherClicked: {
                        panelWindow.calendarOpen = false
                        panelWindow.weatherOpen = !panelWindow.weatherOpen
                    }
                }

                BarRight {
                    id: rightBlock
                    anchors.top: parent.top
                    backgroundEnabled: Theme.barLayout !== "compact"
                    x: Theme.barLayout === "compact"
                        ? clockBlock.x + clockBlock.width
                        : panelWindow.width - width - 5
                    hostBar: barRoot
                    networkWindow: barRoot.networkWindow
                    trayOpen: panelWindow.trayPopupOpen
                    historyOpen: panelWindow.historyOpen
                    onTrayClicked: panelWindow.trayPopupOpen = !panelWindow.trayPopupOpen
                    onHistoryClicked: panelWindow.historyOpen = !panelWindow.historyOpen
                }
            }

            SystemTrayPanel {
                anchorItem: rightBlock.trayAnchor
                open: panelWindow.trayPopupOpen
                barVisible: barRoot.barVisible
                onCloseRequested: panelWindow.trayPopupOpen = false
            }

            NotificationHistoryPanel {
                anchorItem: rightBlock.historyAnchor
                notificationController: barRoot.notificationController
                open: panelWindow.historyOpen
                barVisible: barRoot.barVisible
                onCloseRequested: panelWindow.historyOpen = false
            }

            LazyLoader {
                active: panelWindow.calendarOpen

                Calendar {
                    anchorItem: clockBlock
                    onClosed: panelWindow.calendarOpen = false
                }
            }

            LazyLoader {
                active: panelWindow.weatherOpen

                Weather {
                    anchorItem: clockBlock.weatherAnchor
                    service: weather
                    onClosed: panelWindow.weatherOpen = false
                }
            }
        }
    }
}
