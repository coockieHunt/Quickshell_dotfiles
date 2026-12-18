import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../../components"
import "../../components/action"
import "../../services"
import "../../theme"

WlSessionLock {
    id: sessionLock
    locked: false

    property string clockTime: ""
    property string dateText: ""

    function updateDateTime() {
        const now = new Date()
        clockTime = Qt.formatDateTime(now, "HH:mm")
        dateText = Qt.formatDateTime(
            now, "dddd, d MMMM", Qt.locale(I18n.language)
        )
    }

    function lock() {
        sessionLock.locked = true
    }

    WlSessionLockSurface {
        color: Theme.bg

        Item {
            id: surface
            anchors.fill: parent

            property string authMessage: ""
            property string authMessageSource: "qs"

            property real intro: 0
            property real introLeft: 0
            property real introRight: 0

            readonly property int idleDelay: 5000
            readonly property real idleOpacity: 0.4
            readonly property int fadeOutDuration: 3200
            readonly property int fadeInDuration: 450
            property bool idle: false
            property real formOpacity: idle ? idleOpacity : 1.0

            Behavior on formOpacity {
                NumberAnimation {
                    duration: AnimationService.duration(
                        surface.idle
                            ? surface.fadeOutDuration
                            : surface.fadeInDuration
                    )
                    easing.type: surface.idle
                        ? Easing.InOutQuad
                        : Easing.OutCubic
                }
            }

            function textAlpha(alpha) {
                return Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, alpha)
            }

            function wake() {
                idle = false
                idleTimer.restart()
            }

            function authenticate() {
                if (pam.active)
                    return

                authMessage = ""
                authMessageSource = "qs"
                password.forceActiveFocus()
                if (!pam.start()) {
                    authMessage = I18n.t(
                        "Impossible de démarrer l'authentification."
                    )
                    return
                }

                if (pam.responseRequired)
                    pam.respond(password.text)
            }

            Component.onCompleted: introAnim.start()

            ParallelAnimation {
                id: introAnim

                NumberAnimation {
                    target: surface; property: "intro"; to: 1
                    duration: AnimationService.duration(500)
                    easing.type: Easing.OutCubic
                }

                SequentialAnimation {
                    PauseAnimation { duration: AnimationService.duration(120) }
                    NumberAnimation {
                        target: surface; property: "introLeft"; to: 1
                        duration: AnimationService.duration(600)
                        easing.type: Easing.OutCubic
                    }
                }

                SequentialAnimation {
                    PauseAnimation { duration: AnimationService.duration(220) }
                    NumberAnimation {
                        target: surface; property: "introRight"; to: 1
                        duration: AnimationService.duration(600)
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Timer {
                id: idleTimer
                interval: surface.idleDelay
                running: true
                onTriggered: {
                    if (!pam.active)
                        surface.idle = true
                }
            }

            Timer {
                interval: 1000
                repeat: true
                running: true
                triggeredOnStart: true
                onTriggered: sessionLock.updateDateTime()
            }

            HoverHandler {
                property real lastX: -100
                property real lastY: -100

                onPointChanged: {
                    const x = point.position.x
                    const y = point.position.y
                    if (Math.abs(x - lastX) + Math.abs(y - lastY) > 4) {
                        lastX = x
                        lastY = y
                        surface.wake()
                    }
                }
            }

            Image {
                anchors.fill: parent
                visible: Theme.wallpaper !== ""
                source: visible ? "file://" + Theme.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                opacity: surface.intro
            }

            Rectangle {
                anchors.fill: parent
                opacity: surface.intro
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#b3000000" }
                    GradientStop { position: 0.5; color: "#99000000" }
                    GradientStop { position: 1.0; color: "#cc000000" }
                }
            }

            ParticleField {
                anchors.fill: parent
                opacity: surface.intro
                visible: Theme.lockScreenParticlesEnabled
                    && AnimationService.showDuration > 0
            }

            Row {
                id: lockLayout
                anchors.centerIn: parent
                width: Math.min(660, parent.width - 48)
                spacing: Math.min(16, width * 0.025)

                Item {
                    id: leftBlock
                    width: (lockLayout.width - lockLayout.spacing * 2
                        - separator.width) * 0.46
                    height: Math.max(
                        lockInfo.implicitHeight,
                        cardContent.implicitHeight
                    )
                    opacity: surface.introLeft
                    transform: Translate { x: (1 - surface.introLeft) * -24 }

                    Column {
                        id: lockInfo
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        spacing: -18

                        Item {
                            width: 100
                            height: 100
                            anchors.right: parent.right

                            Image {
                                id: logoMask
                                anchors.fill: parent
                                source: "../../src/svg/logo.svg"
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                visible: false
                            }

                            Rectangle {
                                id: logoTint
                                anchors.fill: logoMask
                                color: Theme.accent
                                visible: false
                            }

                            MultiEffect {
                                anchors.fill: logoMask
                                source: logoTint
                                maskEnabled: true
                                maskSource: logoMask
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: 4

                            Text {
                                width: parent.width
                                text: sessionLock.clockTime
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Math.min(84, lockInfo.width * 0.2)
                                font.bold: false
                                font.weight: Font.ExtraLight
                                horizontalAlignment: Text.AlignRight
                            }

                            Text {
                                width: parent.width
                                text: sessionLock.dateText
                                color: surface.textAlpha(0.78)
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                Item {
                    id: separator
                    width: 1
                    height: leftBlock.height
                    opacity: surface.introLeft

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: Math.min(140, parent.height * 0.75)
                        radius: width / 2
                        color: Qt.rgba(1, 1, 1, 0.35)
                    }
                }

                Item {
                    id: rightBlock
                    width: (lockLayout.width - lockLayout.spacing * 2
                        - separator.width) * 0.54
                    height: leftBlock.height
                    opacity: surface.introRight
                    transform: Translate { x: (1 - surface.introRight) * 24 }

                    Column {
                        id: cardContent
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        spacing: 14

                        Text {
                            width: parent.width
                            text: pam.active
                                ? I18n.t("Vérification…")
                                : I18n.t("Session verrouillée")
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                            horizontalAlignment: Text.AlignLeft
                        }

                        Rectangle {
                            width: parent.width
                            height: 48
                            radius: Theme.cornerRadius
                            opacity: surface.formOpacity
                            color: Theme.componentSurface
                            border.width: 1
                            border.color: password.activeFocus
                                ? Theme.accent
                                : passwordHover.hovered
                                    ? surface.textAlpha(0.4)
                                    : Theme.componentBorder

                            Behavior on border.color {
                                ColorAnimation { duration: AnimationService.duration(100) }
                            }

                            HoverHandler {
                                id: passwordHover
                                cursorShape: Qt.IBeamCursor
                            }

                            TextInput {
                                id: password
                                anchors.fill: parent
                                leftPadding: 10
                                rightPadding: 10
                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: Text.AlignLeft
                                color: Theme.text
                                selectionColor: Theme.accent
                                selectedTextColor: Theme.textOnAccent
                                font.family: Theme.monoFont
                                font.pixelSize: Theme.fontSize
                                echoMode: TextInput.Password
                                focus: true
                                clip: true
                                onAccepted: surface.authenticate()
                                onTextChanged: surface.wake()

                                Text {
                                    anchors.fill: parent
                                    leftPadding: 10
                                    verticalAlignment: Text.AlignVCenter
                                    horizontalAlignment: Text.AlignLeft
                                    text: I18n.t("Mot de passe")
                                    color: surface.textAlpha(0.42)
                                    font: password.font
                                    visible: password.text.length === 0
                                }
                            }
                        }

                        TextButton {
                            width: parent.width
                            contentHeight: 46
                            paddingH: 14
                            text: pam.active
                                ? I18n.t("Vérification…")
                                : I18n.t("Déverrouiller")
                            keycap: I18n.t("Entrée")
                            stretched: true
                            highlighted: true
                            tint: 1
                            opacity: surface.formOpacity
                            onClicked: surface.authenticate()
                        }

                        Text {
                            width: parent.width
                            text: surface.authMessage !== ""
                                ? "[" + surface.authMessageSource + "] "
                                    + surface.authMessage
                                : pam.message !== ""
                                    ? "[pam] " + pam.message
                                    : "standby"
                            color: surface.authMessage !== ""
                                || pam.messageIsError
                                ? Theme.danger
                                : surface.textAlpha(0.58)
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignLeft
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            PamContext {
                id: pam
                config: "login"

                onResponseRequiredChanged: {
                    if (responseRequired && active)
                        respond(password.text)
                }

                onError: error => {
                    console.warn("Lockscreen PAM error:", error)
                    surface.authMessageSource = "pam"
                    surface.authMessage =
                        I18n.t("Erreur PAM. Consultez les journaux Quickshell.")
                }

                onCompleted: result => {
                    surface.wake()

                    if (result === PamResult.Success) {
                        sessionLock.locked = false
                        return
                    }

                    surface.authMessageSource = "pam"
                    password.clear()
                    password.forceActiveFocus()

                    if (result === PamResult.Failed)
                        surface.authMessage = I18n.t("Mot de passe incorrect.")
                    else if (result === PamResult.MaxTries)
                        surface.authMessage =
                            I18n.t("Nombre maximal de tentatives atteint.")
                    else if (surface.authMessage === "")
                        surface.authMessage =
                            I18n.t("Échec de l'authentification PAM.")
                }
            }
        }
    }
}
