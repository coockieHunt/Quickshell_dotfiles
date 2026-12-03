import QtQuick

QtObject {
    readonly property string appVersion: "1.0.0"
    readonly property string repoUrl: "https://github.com/coockieHunt/quickshell-config"
    readonly property string authorName: "Jonathan Gleyze (coockieHunt)"

    readonly property var pages: [
        { name: "Thème", icon: "palette", sections: [
            { title: "Couleurs",
              description: "Gestion des couleurs :\n- Automatique : les couleurs du thème suivent le fond d'écran.\n- Manuel : les couleurs choisies ci-dessous sont appliquées.\nPS : si le fond d'écran n'apporte pas de couleur ou si la configuration générée est invalide, les couleurs définies manuellement prennent le relais.",
              fields: [
                { path: "theme.useWallpaperColors", label: "Couleurs automatiques (fond d'écran)", type: "bool" },
                { path: "theme.bg", label: "Fond", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.surface", label: "Surface", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.text", label: "Texte", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.accent", label: "Accent", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.textOnAccent", label: "Texte sur accent", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { path: "theme.buttonHover", label: "Survol des boutons", type: "color", disabledWhen: "theme.useWallpaperColors" },
                { type: "separator" },
                { path: "theme.reduceBackGroundAccent", label: "Réduire l'accent du fond", type: "bool", enabledWhen: "theme.useWallpaperColors" }
            ]},
            { title: "Style",
              description: "Apparence générale des composants : courbure des angles et mise en valeur des contours via la couleur d'accent.",
              fields: [
                { path: "ui.cornerRadius", label: "Rayon des coins", type: "choice",
                  options: [
                    { label: "Petit", value: 2 },
                    { label: "Moyen", value: 4 },
                    { label: "Grand", value: 8 }
                  ] },
                { path: "ui.accentBorders", label: "Bordures d'accent", type: "bool" }
            ]},
            { title: "Écran des fenêtres",
              description: "Écran sur lequel s'ouvrent les fenêtres de paramètres et du sélecteur de fond d'écran :\n- focused : l'écran actuellement actif dans Hyprland.\n- primary : le premier écran détecté.\n- Nom de sortie : un écran précis, par exemple DP-1 ou HDMI-A-1.\nPS : si le nom saisi est introuvable, le premier écran est utilisé.",
              fields: [
                { path: "display.settingsScreen", label: "Écran (focused, primary ou nom)", type: "string" }
            ]},
            { title: "Surbrillance de la touche Super",
              description: "Met visuellement la barre en évidence tant que la touche Super reste maintenue.",
              fields: [
                { path: "superHighlight.enabled", label: "Activée", type: "bool" },
                { path: "superHighlight.var", label: "Variable", type: "string" }
            ]},
            { title: "Polices et tailles",
              description: "Familles typographiques et dimensions appliquées à l'ensemble de l'interface (textes, blocs techniques et icônes).",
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
              description: "Disposition affichée à l'ouverture du panneau :\n- Performances : suivi matériel en direct.\n- Contrôle : réglages rapides.\n- Les deux : affichage côte à côte.",
              fields: [
                { path: "controlPanel.defaultMode", label: "Vue par défaut", type: "choice",
                  options: ["performance", "both", "control"] }
            ]},

            { title: "Lanceur",
              description: "Moteur utilisé pour les recherches web depuis le lanceur (la balise {query} est remplacée par la saisie).",
              fields: [
                { path: "launcher.searchUrl", label: "URL de recherche ({query})", type: "string" }
            ]},

            { title: "Clic droit dans la barre",
              description: "Comportement du clic droit sur les indicateurs de connexion (bascule rapide ou action désactivée).",
              fields: [
                { path: "panel.wifi.rightClick", label: "Wi-Fi", type: "choice", options: ["toggle", "none"] },
                { path: "panel.bluetooth.rightClick", label: "Bluetooth", type: "choice", options: ["toggle", "none"] },
                { type: "separator" },
                { path: "apps.wifi", label: "Wi-Fi", type: "string" },
                { path: "apps.bluetooth", label: "Bluetooth", type: "string" }
            ]},
            { title: "Applications",
              description: "Commandes ou applications lancées depuis les raccourcis de la barre et les actions sur les fichiers.",
              fields: [
                { path: "apps.fileManager", label: "Gestionnaire de fichiers", type: "string" },
                { path: "apps.textEditor", label: "Éditeur de texte", type: "string" }
            ]},
            { title: "Météo (Open-Meteo)",
              description: "Relevés météo affichés dans la barre via Open-Meteo (sans clé API, uniquement à partir des coordonnées GPS).",
              fields: [
                { path: "weather.enabled", label: "Activée", type: "bool" },
                { type: "separator" },
                { path: "weather.latitude", label: "Latitude", type: "real" },
                { path: "weather.longitude", label: "Longitude", type: "real" },
                { path: "weather.refreshMinutes", label: "Rafraîchissement (min)", type: "int" }
            ]},
            { title: "Raccourcis clavier",
              description: "Chemin du fichier de configuration Hyprland analysé pour alimenter l'aide des raccourcis.",
              fields: [
                { path: "keybindings.file", label: "Fichier Hyprland", type: "string" }
            ]},
            { title: "Workspaces",
              description: "Affichage des numéros des workspaces inactifs dans la barre.",
              fields: [
                { path: "workspaceIndicator.showInactive", label: "Afficher les numéros inactifs", type: "bool" }
            ]}
        ]},
        { name: "Énergie & perf", icon: "bolt", sections: [
            { title: "Mode de l’appareil",
              description: "Automatique détecte le châssis et les batteries système. Desktop masque les contrôles mobiles ; Mobile les force si la détection automatique est incorrecte.",
              fields: [
                { path: "device.mode", label: "Détection", type: "choice", showInput: false,
                  options: [
                    { label: "Automatique", value: "auto" },
                    { label: "Desktop", value: "desktop" },
                    { label: "Mobile", value: "mobile" }
                  ] }
            ]},
            { title: "Rafraîchissement des stats (secondes)",
              description: "Intervalle de relevé des métriques système. Une fréquence élevée affine le suivi mais sollicite davantage le processeur.",
              fields: [
                { path: "performance.statsRefreshSeconds", label: "Statistiques", type: "int" },
                { path: "performance.processRefreshSeconds", label: "Processus", type: "int" },
                { path: "performance.temperatureRefreshSeconds", label: "Températures", type: "int" }
            ]},
            { title: "Batterie faible",
              visibleWhen: "@power.!hasDesktop",
              description: "Bascule automatiquement vers un profil d'alimentation économe dès que la batterie franchit le seuil critique.",
              fields: [
                { path: "powerProfile.batteryFallbackEnabled", label: "Profil de repli activé", type: "bool" },
                { path: "powerProfile.batteryFallbackThresholdPercent", label: "Seuil (%)", type: "int" },
                { path: "powerProfile.batteryFallbackProfile", label: "Profil de repli", type: "choice",
                  options: ["balanced", "power-saver", "performance"] },
                { path: "powerProfile.reduceBrightnessInEco", label: "Baisser la luminosité en éco", type: "bool" }
            ]},
            { title: "Limites de charge TLP (%)",
              visibleWhen: "@power.!hasDesktop",
              description: "Bornes de déclenchement et d'arrêt de la charge batterie selon le profil sélectionné (Déplacement ou Safe).",
              fields: [
                { path: "powerProfile.tlpChargeModes.deplacement.start", label: "Déplacement : début", type: "int" },
                { path: "powerProfile.tlpChargeModes.deplacement.stop", label: "Déplacement : fin", type: "int" },
                { path: "powerProfile.tlpChargeModes.safe.start", label: "Safe : début", type: "int" },
                { path: "powerProfile.tlpChargeModes.safe.stop", label: "Safe : fin", type: "int" }
            ]},
            { title: "Niveaux éco / normal (%)",
              visibleWhen: "@power.!hasDesktop",
              description: "Paliers de volume et de luminosité appliqués automatiquement lors du passage entre les modes Éco et Normal.",
              fields: [
                { path: "eco.ecoVolume", label: "Volume éco", type: "int" },
                { path: "eco.ecoBrightness", label: "Luminosité éco", type: "int" },
                { path: "eco.normalVolume", label: "Volume normal", type: "int" },
                { path: "eco.normalBrightness", label: "Luminosité normale", type: "int" }
            ]}
        ]},
        { name: "Sons", icon: "volume_up", sections: [
            { title: "Dossier et format",
              description: "Répertoire source et format des fichiers audio utilisés pour les alertes système.",
              fields: [
                { path: "watchers.soundDir", label: "Dossier des sons", type: "string" },
                { path: "watchers.soundExt", label: "Extension", type: "string" }
            ]},
            { title: "Sons par évènement",
              description: "Fichier associé à chaque évènement système (nom sans extension ou chemin complet).\nPS : en cas de fichier introuvable, un bip système prend le relais.",
              fields: [
                { path: "watchers.sounds.plug", label: "Secteur branché", type: "string", visibleWhen: "@power.!hasDesktop" },
                { path: "watchers.sounds.unplug", label: "Secteur débranché", type: "string", visibleWhen: "@power.!hasDesktop" },
                { path: "watchers.sounds.batteryLow", label: "Batterie faible", type: "string", visibleWhen: "@power.!hasDesktop" },
                { path: "watchers.sounds.usbAdd", label: "USB branché", type: "string" },
                { path: "watchers.sounds.usbRemove", label: "USB retiré", type: "string" }
            ]}
        ]},
        { name: "Fond d'écran", icon: "wallpaper", sections: [
            { title: "Dossier",
              description: "Répertoire exploré par le sélecteur pour lister les fonds d'écran disponibles.",
              fields: [
                { path: "wallpaper.directory", label: "Dossier des fonds", type: "string" }
            ]},
            { title: "Noms des couleurs de la palette",
              description: "Intitulés affichés dans l'interface pour identifier chaque nuance extraite du fond d'écran.",
              fields: [
                { path: "wallpaperPaletteLabels.background", label: "Fond", type: "string" },
                { path: "wallpaperPaletteLabels.surface", label: "Surface", type: "string" },
                { path: "wallpaperPaletteLabels.primary", label: "Primaire", type: "string" },
                { path: "wallpaperPaletteLabels.secondary", label: "Secondaire", type: "string" },
                { path: "wallpaperPaletteLabels.tertiary", label: "Tertiaire", type: "string" }
            ]}
        ]},
        { name: "Fenêtres flottantes", icon: "wallpaper", sections: [
            { title: "Fenêtres flottantes",
              description: "Affiche ou masque le bouton permettant de basculer toutes les fenêtres entre les modes flottant et mosaïque.",
              fields: [
                { path: "floatingWindows.toggleFloating", label: "Bouton bascule flottant / mosaïque", type: "bool" },
                { path: "floatingWindows.snapOnDrag", label: "Accrochage lors du déplacement", type: "bool" },
                { path: "floatingWindows.snapCorners", label: "Accrochage aux coins", type: "bool" }
            ]}

        ]},
        {
            name: "À propos",
            icon: "info",
            sections: [
                {
                    title: "À propos de l'environnement",
                    description: "J'ai construit cette configuration autour de mes propres besoins, avec une attention particulière portée aux petits écrans et à la modularité.\n\nC'est avant tout un projet personnel, né d'une envie d'apprendre, d'expérimenter et de construire exactement l'environnement que je souhaite utiliser. J'aime comprendre comment les choses fonctionnent, les démonter, les modifier et parfois repartir de zéro. Tout n'est pas parfait, loin de là, mais c'est aussi ce qui fait partie du plaisir.\n\nJe partage ce travail pour que chacun puisse en faire ce qu'il veut : l'utiliser tel quel, récupérer certains composants, le modifier ou simplement s'en inspirer. Il n'y a pas de bonne manière de l'utiliser, ni de configuration à reproduire.\n\nAprès tout, si je ne trouve pas exactement ce que je veux, autant le construire moi-même.",
                    fields: []
                },
                {
                    title: "Shell & configuration",
                    description: "Environnement de bureau construit sur Quickshell (QML) et Hyprland, conçu pour les petits écrans, léger, modulaire et personnalisable.\n\nVersion : 1.0.0\nCréateur : Jonathan Gleyze (coockieHunt)\nDépôt Git : https://github.com/coockieHunt/Quickshell_dotfiles",
                    fields: []
                }
            ]
        }
    ]
}
