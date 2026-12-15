pragma Singleton
import Quickshell
import QtQuick
import "../theme"

Singleton {
    id: root

    readonly property var catalog: [
        {
            id: "chargerDisconnected",
            appName: "Système",
            title: "Chargeur débranché",
            body: "Sur batterie",
            urgency: "normal"
        },
        {
            id: "chargerConnected",
            appName: "Système",
            title: "Chargeur branché",
            body: "Système d'alimentation",
            urgency: "normal"
        },
        {
            id: "batteryLow",
            appName: "Système",
            title: "Batterie faible",
            body: "{pct} % restant",
            urgency: "critical"
        },
        {
            id: "criticalBatteryActionFailed",
            appName: "Système",
            title: "Action batterie critique impossible",
            body: "L’action {action} a échoué. Branche le chargeur et vérifie la configuration du système.",
            urgency: "critical"
        },
        {
            id: "usbConnected",
            appName: "Système",
            title: "USB branché",
            body: "{device}",
            urgency: "normal"
        },
        {
            id: "usbDisconnected",
            appName: "Système",
            title: "USB débranché",
            body: "{device}",
            urgency: "normal"
        },
        {
            id: "powerProfileChanged",
            title: "Profil de batterie modifié",
            body: "Batterie à {percentage} % : profil {profile} activé.",
            urgency: "normal"
        },
        {
            id: "languageChanged",
            appName: "Quickshell",
            title: "Langue modifiée",
            body: "La langue a changé. L’interface va redémarrer.",
            urgency: "normal"
        },
        {
            id: "testNotification",
            appName: "Quickshell",
            title: "Notification de test",
            body: "Ceci est une notification de test pour vérifier son emplacement.",
            urgency: "normal"
        },
        {
            id: "colorCopied",
            appName: "Sélecteur de couleur",
            title: "Couleur copiée",
            body: "{color}",
            urgency: "normal"
        }
    ]

    function notify(id, params) {
        const entry = catalog.find(item => item.id === id)
        if (!entry) {
            console.warn("[NotificationService] Unknown notification:", id)
            return
        }

        const args = ["notify-send"]
        if (entry.appName)
            args.push("--app-name", I18n.t(entry.appName))
        args.push(
            "--urgency", entry.urgency,
            I18n.t(entry.title),
            I18n.t(entry.body, params || ({}))
        )
        Quickshell.execDetached(args)
    }

}
