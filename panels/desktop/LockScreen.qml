import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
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
        clockTime = now.toLocaleString(Qt.locale("fr_FR"), "hh:mm")
        
        const days = ["Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi"]
        const months = ["janvier", "février", "mars", "avril", "mai", "juin",
                        "juillet", "août", "septembre", "octobre", "novembre", "décembre"]
        const day = days[now.getDay()]
        const date = now.getDate()
        const month = months[now.getMonth()]
        dateText = day + ", " + date + " " + month
    }
    
    Component.onCompleted: {
        updateDateTime()
    }
    
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: updateDateTime()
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

            Image {
                anchors.fill: parent
                visible: Theme.wallpaper !== ""
                source: visible ? "file://" + Theme.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#b3000000" }
                    GradientStop { position: 0.5; color: "#99000000" }
                    GradientStop { position: 1.0; color: "#cc000000" }
                }
            }

            Timer {
                id: clock
                interval: 1000
                repeat: true
                running: true
                onTriggered: {
                    sessionLock.clockTime =
                        Qt.formatDateTime(new Date(), "HH:mm")
                    sessionLock.dateText =
                        Qt.formatDateTime(
                            new Date(),
                            "dddd, d MMMM",
                            Qt.locale(I18n.language)
                        )
                }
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
                                font.weight: Font.Light
                                horizontalAlignment: Text.AlignRight
                            }

                            Text {
                                width: parent.width
                                text: sessionLock.dateText
                                color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.78)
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
                            color: Theme.componentSurface
                            border.width: 1
                            border.color: password.activeFocus
                                ? Theme.accent
                                : passwordHover.hovered
                                    ? Qt.rgba(
                                        Theme.text.r,
                                        Theme.text.g,
                                        Theme.text.b,
                                        0.4
                                    )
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

                                Text {
                                    anchors.fill: parent
                                    leftPadding: 10
                                    verticalAlignment: Text.AlignVCenter
                                    horizontalAlignment: Text.AlignLeft
                                    text: I18n.t("Mot de passe")
                                    color: Qt.rgba(
                                        Theme.text.r,
                                        Theme.text.g,
                                        Theme.text.b,
                                        0.42
                                    )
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
                            onClicked: surface.authenticate()
                        }

                        Text {
                            width: parent.width
                            text: surface.authMessage !== ""
                                ? "[" + surface.authMessageSource + "] "
                                    + surface.authMessage
                                : pam.message !== ""
                                    ? "[pam] " + pam.message
                                    : I18n.t("Appuyez sur Entrée pour déverrouiller")
                            color: surface.authMessage !== ""
                                || pam.messageIsError
                                ? Theme.danger
                                : Qt.rgba(
                                    Theme.text.r,
                                    Theme.text.g,
                                    Theme.text.b,
                                    0.58
                                )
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
                    if (result === PamResult.Success)
                        sessionLock.locked = false
                    else {
                        surface.authMessageSource = "pam"
                        password.clear()
                        password.forceActiveFocus()

                        if (result === PamResult.Failed)
                            surface.authMessage =
                                I18n.t("Mot de passe incorrect.")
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
}
