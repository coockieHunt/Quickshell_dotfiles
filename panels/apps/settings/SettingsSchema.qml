import QtQuick

QtObject {
    readonly property var pages: [
        { name: "Thème", icon: "palette", sections: [
            { title: "Couleurs",
              description: "Activé, la palette du fond d'écran remplace les couleurs ci-dessous (elles servent de repli). Désactivé, ces couleurs sont utilisées telles quelles.",
              fields: [
                { path: "theme.useWallpaperColors", label: "Couleurs du fond d'écran", type: "bool" },
                { path: "theme.bg", label: "Fond", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.surface", label: "Surface", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.text", label: "Texte", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.accent", label: "Accent", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.textOnAccent", label: "Texte sur accent", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.buttonHover", label: "Survol des boutons", type: "color", disabledWhen: "theme.useWallpaperColors" }
            ]},
            { title: "Style",
              description: "Forme des éléments : arrondi des coins et bordures colorées avec l'accent.",
              fields: [
                { path: "ui.cornerRadius", label: "Rayon des coins", type: "int" },
                { path: "ui.accentBorders", label: "Bordures d'accent", type: "bool" }
            ]},
            { title: "Surbrillance de la touche Super",
              description: "Met la barre en évidence tant que la touche Super est maintenue enfoncée.",
              fields: [
                { path: "superHighlight.enabled", label: "Activée", type: "bool" },
                { path: "superHighlight.var", label: "Variable", type: "string" }
            ]}
        ]},
        { name: "Polices", icon: "text_fields", sections: [
            { title: "Polices et tailles",
              description: "Polices utilisées dans toute l'interface, ainsi que la taille du texte et des icônes.",
              fields: [
                { path: "fonts.text", label: "Texte", type: "string" },
                { path: "fonts.mono", label: "Monospace", type: "string" },
                { path: "fonts.icons", label: "Icônes", type: "string" },
                { path: "fonts.brand", label: "Marque (Nerd Font)", type: "string" },
                { path: "fonts.logo", label: "Logo (caractère)", type: "string" },
                { path: "fonts.textSize", label: "Taille du texte", type: "int" },
                { path: "fonts.iconSize", label: "Taille des icônes", type: "int" }
            ]}
        ]},
        { name: "Barre & applis", icon: "apps", sections: [
            { title: "Panneau de contrôle",
              description: "Vue affichée à l'ouverture du panneau : Performances, Contrôle, ou les deux côte à côte.",
              fields: [
                { path: "controlPanel.defaultMode", label: "Vue par défaut", type: "choice",
                  options: ["performance", "both", "control"] }
            ]},
            { title: "Lanceur",
              description: "Adresse de recherche web. {query} est remplacé par le texte saisi.",
              fields: [
                { path: "launcher.searchUrl", label: "URL de recherche ({query})", type: "string" }
            ]},
            { title: "Applications",
              description: "Programmes ouverts depuis la barre et les actions de fichiers.",
              fields: [
                { path: "apps.wifi", label: "Wi-Fi", type: "string" },
                { path: "apps.bluetooth", label: "Bluetooth", type: "string" },
                { path: "apps.fileManager", label: "Gestionnaire de fichiers", type: "string" },
                { path: "apps.textEditor", label: "Éditeur de texte", type: "string" }
            ]},
            { title: "Clic droit dans la barre",
              description: "Action du clic droit sur les icônes de la barre : activer/désactiver, ou rien.",
              fields: [
                { path: "panel.wifi.rightClick", label: "Wi-Fi", type: "choice", options: ["toggle", "none"] },
                { path: "panel.bluetooth.rightClick", label: "Bluetooth", type: "choice", options: ["toggle", "none"] }
            ]},
            { title: "Météo (Open-Meteo)",
              description: "Météo affichée dans la barre. Aucune clé d'API n'est nécessaire, seulement tes coordonnées.",
              fields: [
                { path: "weather.enabled", label: "Activée", type: "bool" },
                { path: "weather.latitude", label: "Latitude", type: "real" },
                { path: "weather.longitude", label: "Longitude", type: "real" },
                { path: "weather.refreshMinutes", label: "Rafraîchissement (min)", type: "int" }
            ]},
            { title: "Raccourcis clavier",
              description: "Fichier de raccourcis Hyprland lu pour remplir le panneau des macros.",
              fields: [
                { path: "keybindings.file", label: "Fichier Hyprland", type: "string" }
            ]}
        ]},
        { name: "Énergie & perf", icon: "bolt", sections: [
            { title: "Rafraîchissement des stats (secondes)",
              description: "Fréquence de mise à jour du panneau Performances. Des valeurs plus basses sont plus précises mais consomment plus.",
              fields: [
                { path: "performance.statsRefreshSeconds", label: "Statistiques", type: "int" },
                { path: "performance.processRefreshSeconds", label: "Processus", type: "int" },
                { path: "performance.temperatureRefreshSeconds", label: "Températures", type: "int" }
            ]},
            { title: "Batterie faible",
              description: "Bascule automatiquement vers un profil économe quand la batterie passe sous le seuil.",
              fields: [
                { path: "powerProfile.batteryFallbackEnabled", label: "Profil de repli activé", type: "bool" },
                { path: "powerProfile.batteryFallbackThresholdPercent", label: "Seuil (%)", type: "int" },
                { path: "powerProfile.batteryFallbackProfile", label: "Profil de repli", type: "choice",
                  options: ["balanced", "power-saver", "performance"] },
                { path: "powerProfile.reduceBrightnessInEco", label: "Baisser la luminosité en éco", type: "bool" }
            ]},
            { title: "Limites de charge TLP (%)",
              description: "Seuils de début et de fin de charge de la batterie pour les modes Déplacement et Safe.",
              fields: [
                { path: "powerProfile.tlpChargeModes.deplacement.start", label: "Déplacement : début", type: "int" },
                { path: "powerProfile.tlpChargeModes.deplacement.stop", label: "Déplacement : fin", type: "int" },
                { path: "powerProfile.tlpChargeModes.safe.start", label: "Safe : début", type: "int" },
                { path: "powerProfile.tlpChargeModes.safe.stop", label: "Safe : fin", type: "int" }
            ]},
            { title: "Niveaux éco / normal (%)",
              description: "Volume et luminosité appliqués à l'entrée et à la sortie du mode éco.",
              fields: [
                { path: "eco.ecoVolume", label: "Volume éco", type: "int" },
                { path: "eco.ecoBrightness", label: "Luminosité éco", type: "int" },
                { path: "eco.normalVolume", label: "Volume normal", type: "int" },
                { path: "eco.normalBrightness", label: "Luminosité normale", type: "int" }
            ]}
        ]},
        { name: "Sons", icon: "volume_up", sections: [
            { title: "Dossier et format",
              description: "Emplacement et extension des fichiers audio utilisés pour les notifications sonores.",
              fields: [
                { path: "watchers.soundDir", label: "Dossier des sons", type: "string" },
                { path: "watchers.soundExt", label: "Extension", type: "string" }
            ]},
            { title: "Sons par évènement",
              description: "Nom du fichier joué pour chaque évènement (sans l'extension), ou un chemin complet. Si le fichier est absent, un bip de secours est joué.",
              fields: [
                { path: "watchers.sounds.plug", label: "Secteur branché", type: "string" },
                { path: "watchers.sounds.unplug", label: "Secteur débranché", type: "string" },
                { path: "watchers.sounds.batteryLow", label: "Batterie faible", type: "string" },
                { path: "watchers.sounds.usbAdd", label: "USB branché", type: "string" },
                { path: "watchers.sounds.usbRemove", label: "USB retiré", type: "string" }
            ]}
        ]},
        { name: "Fond d'écran", icon: "wallpaper", sections: [
            { title: "Dossier",
              description: "Dossier d'images proposé par le sélecteur de fond d'écran.",
              fields: [
                { path: "wallpaper.directory", label: "Dossier des fonds", type: "string" }
            ]},
            { title: "Noms des couleurs de la palette",
              description: "Libellés affichés pour chaque couleur de la palette extraite du fond d'écran.",
              fields: [
                { path: "wallpaperPaletteLabels.background", label: "Fond", type: "string" },
                { path: "wallpaperPaletteLabels.surface", label: "Surface", type: "string" },
                { path: "wallpaperPaletteLabels.primary", label: "Primaire", type: "string" },
                { path: "wallpaperPaletteLabels.secondary", label: "Secondaire", type: "string" },
                { path: "wallpaperPaletteLabels.tertiary", label: "Tertiaire", type: "string" }
            ]}
        ]}
    ]
}