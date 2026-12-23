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
            id: "recordingSaved",
            appName: "Quickshell",
            title: "Enregistrement terminé",
            body: "Vidéo enregistrée : {path}",
            urgency: "normal"
        },
        {
            id: "recordingFailed",
            appName: "Quickshell",
            title: "Échec de l’enregistrement",
            body: "Vérifie wf-recorder, les sources audio et les journaux de Quickshell.",
            urgency: "critical"
        },
        {
            id: "screenshotSaved",
            appName: "Quickshell",
            title: "Capture enregistrée",
            body: "{path}",
            urgency: "normal"
        },
        {
            id: "screenshotDirectoryFailed",
            appName: "Quickshell",
            title: "Capture impossible",
            body: "Impossible de lire le dossier de capture. Redémarre Quickshell.",
            urgency: "critical"
        },
        {
            id: "colorCopied",
            appName: "Sélecteur de couleur",
            title: "Couleur copiée",
            body: "{color}",
            urgency: "normal"
        }
    ]

    function notify(id, params, icon) {
        const entry = catalog.find(item => item.id === id)
        if (!entry) {
            console.warn("[NotificationService] Unknown notification:", id)
            return
        }

        const args = ["notify-send"]
        if (entry.appName)
            args.push("--app-name", I18n.t(entry.appName))
        if (icon)
            args.push("--icon", icon)
        args.push(
            "--urgency", entry.urgency,
            I18n.t(entry.title),
            I18n.t(entry.body, params || ({}))
        )
        Quickshell.execDetached(args)
    }

}
