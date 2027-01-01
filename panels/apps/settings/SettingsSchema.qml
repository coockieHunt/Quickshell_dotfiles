import QtQuick
import "../../../theme"
import "../../../services"

QtObject {
    property var languageOptions: []
    property var tabStates: ({})

    function getTabState(key) {
        if (!tabStates[key])
            tabStates[key] = { selectedIndex: 0 }
        return tabStates[key]
    }

    function colorThemeOption(option) {
        const colors = Theme.colorPalettes[option.value]
        const values = {
            "theme.useWallpaperColors": false,
            "theme.reduceBackGroundAccent": false
        }
        for (const key of Object.keys(colors))
            values["theme." + key] = colors[key]
        return {
            label: option.label,
            colors: colors,
            values: values
        }
    }

    readonly property var colorThemeOptions: Theme.colorThemeOptions.map(
        option => colorThemeOption(option)
    )

    readonly property string selectedBarStyle: ConfigStore.val("ui.barStyle", "islands")
    readonly property string selectedBarLayout: ConfigStore.val("ui.barLayout", "expanded")

    function barSkeleton(style, layout) {
        const groups = layout === "compact"
            ? [{ x: 25, width: 30 }, { x: 62, width: 36 }, { x: 105, width: 30 }]
            : [{ x: 12, width: 30 }, { x: 62, width: 36 }, { x: 118, width: 30 }]
        const outline = Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.3)
        const shapes = [
            { x: 10, y: 6, width: 146, height: 54, radius: 5, color: "#000000", opacity: 0.18 },
            { x: 7, y: 3, width: 146, height: 54, radius: 5, color: Theme.bg,
              borderWidth: 1, borderColor: outline }
        ]
        if (style === "full") {
            shapes.push({ x: 10, y: 7, width: 140, height: 20, radius: 2,
                          color: Theme.componentSurface, borderWidth: 1, borderColor: outline })
        } else {
            for (const group of groups)
                shapes.push({ x: group.x, y: 7, width: group.width, height: 20,
                              radius: 3, color: Theme.componentSurface,
                              borderWidth: 1, borderColor: outline })
        }
        shapes.push(
            { x: groups[0].x + 5, y: 15, width: 8, height: 3, radius: 1, color: Theme.text, opacity: 0.7 },
            { x: groups[0].x + 17, y: 15, width: 8, height: 3, radius: 1, color: Theme.text, opacity: 0.7 },
            { x: groups[1].x + 5, y: 15, width: 26, height: 3, radius: 1, color: Theme.text, opacity: 0.7 },
            { x: groups[2].x + 5, y: 15, width: 8, height: 3, radius: 1, color: Theme.text, opacity: 0.7 },
            { x: groups[2].x + 17, y: 15, width: 8, height: 3, radius: 1, color: Theme.text, opacity: 0.7 }
        )
        return shapes
    }

    function snapIndicatorSkeleton(showIndicators) {
        const outline = Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.3)
        const shapes = [
            { x: 7, y: 3, width: 146, height: 54, radius: 5, color: Theme.bg,
              borderWidth: 1, borderColor: outline },
            { x: 12, y: 9, width: 65, height: 43, radius: 3,
              color: Qt.alpha(Theme.accent, 0.18), borderWidth: 1, borderColor: Theme.accent },
            { x: 80, y: 25, width: 55, height: 25, radius: 3,
              color: Theme.componentSurface, borderWidth: 1, borderColor: outline }
        ]
        if (showIndicators) {
            for (let i = 0; i < 3; i++) {
                const x = 56 + i * 17
                shapes.push(
                    { x: x, y: 7, width: 15, height: 11, radius: 2,
                      color: Theme.componentSurface, borderWidth: 1, borderColor: outline },
                    { x: x + 3, y: 10, width: 9, height: 5, radius: 1,
                      color: Theme.bg, borderWidth: 1, borderColor: outline },
                    { x: x + (i === 2 ? 8 : 4), y: 11, width: i === 1 ? 7 : 3,
                      height: 3, color: Theme.accent }
                )
            }
        }
        return shapes
    }

    readonly property string appVersion: "1.0.0"
    readonly property string repoUrl: "https://github.com/coockieHunt/Quickshell_dotfiles"
    readonly property string authorName: "Jonathan Gleyze (coockieHunt)"
    readonly property string hibernationWarning: I18n.t("L’hibernation nécessite un espace swap adapté à la mémoire utilisée et une configuration de reprise (resume). Vérifie les prérequis système avant de l’activer.")
    readonly property string hibernationDocsUrl: "https://wiki.archlinux.org/title/Power_management/Suspend_and_hibernate#Hibernation"

    // A field may declare reload: "hyprland" or "quickshell" after saving.
    readonly property var pages: [
        {
            key: "appearance",
            name: I18n.t("Apparence"),
            icon: "palette",
            sections: [
                {
                    title: I18n.t("Couleurs"),
                    tabLabel: I18n.t("Couleurs"),
                    description: I18n.t("Choisis une palette prête à l'emploi, les couleurs du fond d'écran ou le mode personnalisé pour régler chaque couleur. Le choix est enregistré dans la configuration."),
                    fields: [
                        {
                            type: "tabs",
                            label: "",
                            layout: "stacked",
                            tabState: getTabState("theme-colors"),
                            tabs: [
                                {
                                    label: I18n.t("Fond d'écran"),
                                    icon: "wallpaper",
                                    onSelect: ({
                                        "theme.useWallpaperColors": true
                                    }),
                                    elements: [
                                        {
                                            type: "wallpaperPalette",
                                            preview: false,
                                            labels: Theme.wallpaperPaletteLabels,
                                            colors: [
                                                { key: "background", themeProperty: "bg" },
                                                { key: "surface", themeProperty: "surface" },
                                                { key: "primary", themeProperty: "accent" },
                                                { key: "secondary", themeProperty: "buttonHover" },
                                                { key: "tertiary", themeProperty: "text" }
                                            ]
                                        },
                                        { type: "separator" },
                                        {
                                            path: "wallpaper.matugenScheme",
                                            label: I18n.t("Palette Matugen"),
                                            type: "select",
                                            defaultValue: "scheme-vibrant",
                                            options: [
                                                { label: I18n.t("Vibrante"), value: "scheme-vibrant" },
                                                { label: I18n.t("Expressive"), value: "scheme-expressive" },
                                                { label: I18n.t("Fidélité"), value: "scheme-fidelity" },
                                                { label: I18n.t("Contenu"), value: "scheme-content" },
                                                { label: I18n.t("Tonalité ciblée"), value: "scheme-tonal-spot" },
                                                { label: I18n.t("Salade de fruits"), value: "scheme-fruit-salad" },
                                                { label: I18n.t("Arc-en-ciel"), value: "scheme-rainbow" },
                                                { label: I18n.t("Neutre"), value: "scheme-neutral" },
                                                { label: I18n.t("Monochrome"), value: "scheme-monochrome" },
                                                { label: I18n.t("Intelligente"), value: "scheme-smart" }
                                            ]
                                        },
                                        {
                                            type: "bool",
                                            path: "theme.reduceBackGroundAccent",
                                            label: I18n.t("Réduire l'accent du fond")
                                        }
                                    ]
                                },
                                {
                                    label: I18n.t("Thèmes"),
                                    icon: "palette",
                                    onSelect: ({
                                        "theme.useWallpaperColors": false
                                    }),
                                    elements: [
                                        {
                                            type: "themeCards",
                                            options: colorThemeOptions
                                        }
                                    ]
                                },
                                {
                                    label: I18n.t("Personnalisé"),
                                    icon: "tune",
                                    onSelect: ({
                                        "theme.useWallpaperColors": false
                                    }),
                                    elements: [
                                        {
                                            type: "colorGrid",
                                            columns: 2,
                                            colors: [
                                                { path: "theme.bg", label: I18n.t("Fond") },
                                                { path: "theme.surface", label: I18n.t("Surface") },
                                                { path: "theme.text", label: I18n.t("Texte") },
                                                { path: "theme.accent", label: I18n.t("Accent") },
                                                { path: "theme.textOnAccent", label: I18n.t("Texte sur accent") },
                                                { path: "theme.buttonHover", label: I18n.t("Survol des boutons") }
                                            ]
                                        },
                                        {
                                            type: "button",
                                            alignRight: true,
                                            buttonLabel: I18n.t("Réinitialiser les couleurs"),
                                            buttonIcon: "restart_alt",
                                            action: "resetCustomThemeColors"
                                        }
                                    ]
                                }
                            ]
                        }
                    ]
                },
                {
                    title: I18n.t("Lumière bleue"),
                    tabLabel: I18n.t("Confort"),
                    description: I18n.t("Programme les heures d’activation et de désactivation du filtre anti-lumière bleue."),
                    fields: [
                        { path: "controlPanel.blueLightScheduleEnabled", label: I18n.t("Activation automatique"), type: "bool", defaultValue: false },
                        {
                            type: "timePair",
                            label: I18n.t("Horaires"),
                            layout: "stacked",
                            enabledWhen: "controlPanel.blueLightScheduleEnabled",
                            fields: [
                                { path: "controlPanel.blueLightActivationTime", label: I18n.t("Activation"), defaultValue: "20:00" },
                                { path: "controlPanel.blueLightDeactivationTime", label: I18n.t("Désactivation"), defaultValue: "08:00" }
                            ]
                        }
                    ]
                },
                {
                    title: I18n.t("Style"),
                    tabLabel: I18n.t("Style"),
                    description: I18n.t("Apparence générale des composants : courbure des angles, mise en valeur des contours via la couleur d'accent et paramètres d'animation."),
                    fields: [
                        { path: "ui.cornerRadius", label: I18n.t("Rayon des coins"), type: "select",
                          options: [
                              { label: I18n.t("Petit"), value: 2 },
                              { label: I18n.t("Moyen"), value: 4 },
                              { label: I18n.t("Grand"), value: 8 }
                          ] },
                        { path: "ui.accentBorders", label: I18n.t("Bordures d'accent"), type: "bool" },
                        { type: "separator" },
                        { path: "ui.animationMode", label: I18n.t("Mode d'animation"), type: "select",
                          options: [
                              { label: I18n.t("Désactivé"), value: "disabled" },
                              { label: I18n.t("Court"), value: "short" },
                              { label: I18n.t("Normal"), value: "normal" },
                              { label: I18n.t("Long"), value: "long" }
                          ] },
                        { path: "watchers.lockScreenParticlesEnabled", label: I18n.t("Particules de l'écran de verrouillage"), type: "bool", defaultValue: true }
                    ]
                },
                {
                    title: I18n.t("Écran des fenêtres"),
                    tabLabel: I18n.t("Écran"),
                    description: I18n.t("Écran sur lequel s'ouvrent les fenêtres de paramètres et du sélecteur de fond d'écran :\n- focused : l'écran actuellement actif dans Hyprland.\n- primary : le premier écran détecté.\n- Nom de sortie : un écran précis, par exemple DP-1 ou HDMI-A-1.\nPS : si le nom saisi est introuvable, le premier écran est utilisé."),
                    fields: [
                        { path: "display.settingsScreen", label: I18n.t("Écran (focused, primary ou nom)"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Surbrillance de la touche Super"),
                    tabLabel: I18n.t("Super"),
                    description: I18n.t("Met visuellement la barre en évidence tant que la touche Super reste maintenue."),
                    fields: [
                        { path: "superHighlight.enabled", label: I18n.t("Activée"), type: "bool" }
                    ]
                },
                {
                    title: I18n.t("Polices et tailles"),
                    tabLabel: I18n.t("Polices"),
                    description: I18n.t("Familles typographiques et dimensions appliquées à l'ensemble de l'interface (textes, blocs techniques et icônes)."),
                    fields: [
                        { path: "fonts.text", label: I18n.t("Texte"), type: "string" },
                        { path: "fonts.mono", label: I18n.t("Monospace"), type: "string" },
                        { path: "fonts.icons", label: I18n.t("Icônes"), type: "string" },
                        { path: "fonts.brand", label: I18n.t("Marque (Nerd Font)"), type: "string" },
                        { path: "fonts.logo", label: I18n.t("Logo (caractère)"), type: "string" },
                        { path: "fonts.textSize", label: I18n.t("Taille du texte"), type: "slider",
                          minimumValue: 8, maximumValue: 32, unit: " px" },
                        { path: "fonts.iconSize", label: I18n.t("Taille des icônes"), type: "slider",
                          minimumValue: 8, maximumValue: 48, unit: " px" }
                    ]
                }
            ]
        },
        {
            key: "bar",
            name: I18n.t("Barre"),
            icon: "menu",
            sections: [
                {
                    title: I18n.t("Style de la barre"),
                    description: I18n.t("Choisis une barre continue ou des îlots séparés, puis la disposition des blocs.\nAffichage : sélectionne sur quels écrans afficher la barre :\n- all : tous les écrans.\n- primary : le premier écran détecté.\n- Nom de sortie : un écran précis, par exemple DP-1 ou HDMI-A-1."),
                    fields: [
                        { path: "ui.barStyle", label: I18n.t("Style"), type: "skeletonChoice",
                          layout: "stacked",
                          defaultValue: "islands",
                          options: [
                              { label: I18n.t("Îlots"), value: "islands",
                                shapes: barSkeleton("islands", selectedBarLayout) },
                              { label: I18n.t("Barre pleine"), value: "full",
                                shapes: barSkeleton("full", selectedBarLayout) }
                          ] },
                        { path: "ui.barLayout", label: I18n.t("Disposition"), type: "skeletonChoice",
                          layout: "stacked",
                          defaultValue: "expanded",
                          options: [
                              { label: I18n.t("Étendue"), value: "expanded",
                                shapes: barSkeleton(selectedBarStyle, "expanded") },
                              { label: I18n.t("Compacte"), value: "compact",
                                shapes: barSkeleton(selectedBarStyle, "compact") }
                          ] },
                        { path: "ui.barScreens", label: I18n.t("Affichage"), type: "choice",
                          defaultValue: "all",
                          options: [
                              { label: I18n.t("Tous les écrans"), value: "all" },
                              { label: I18n.t("Écran primaire"), value: "primary" }
                          ],
                          showInput: true }
                    ]
                },
                {
                    title: I18n.t("Panneau de contrôle"),
                    description: I18n.t("Disposition affichée à l'ouverture du panneau :\n- Performances : suivi matériel en direct.\n- Contrôle : réglages rapides.\n- Les deux : affichage côte à côte."),
                    fields: [
                        { path: "controlPanel.defaultMode", label: I18n.t("Vue par défaut"), type: "select",
                          options: [
                              { label: I18n.t("Performances"), value: "performance" },
                              { label: I18n.t("Les deux"), value: "both" },
                              { label: I18n.t("Contrôle"), value: "control" }
                          ] }
                    ]
                },
                {
                    title: I18n.t("Taille de la barre"),
                    description: I18n.t("Reglage visuel de la barre"),
                    fields: [
                        { path: "ui.barHeight", label: I18n.t("Hauteur"), type: "int" },
                        { path: "ui.spacing", label: I18n.t("Espacement"), type: "int" }
                    ]
                },
                {
                    title: I18n.t("Clic droit dans la barre"),
                    description: I18n.t("Comportement du clic droit sur les indicateurs Wi-Fi, Bluetooth et son."),
                    fields: [
                        { path: "panel.wifi.rightClick", label: I18n.t("Wi-Fi"), type: "choice", options: ["toggle", "none"] },
                        { path: "panel.bluetooth.rightClick", label: I18n.t("Bluetooth"), type: "choice", options: ["toggle", "none"] },
                        { path: "panel.sound.rightClick", label: I18n.t("Son"), type: "choice",
                          options: ["toggle", "none"], defaultValue: "toggle" }
                    ]
                },
                {
                    title: I18n.t("Météo (Open-Meteo)"),
                    description: I18n.t("Relevés météo affichés dans la barre via Open-Meteo (sans clé API, uniquement à partir des coordonnées GPS)."),
                    fields: [
                        { path: "weather.enabled", label: I18n.t("Activée"), type: "bool" },
                        { type: "separator" },
                        { path: "weather.latitude", label: I18n.t("Latitude"), type: "real" },
                        { path: "weather.longitude", label: I18n.t("Longitude"), type: "real" },
                        { path: "weather.refreshMinutes", label: I18n.t("Rafraîchissement (min)"), type: "int" }
                    ]
                },
                {
                    title: I18n.t("Workspaces"),
                    description: I18n.t("Affichage des workspaces et des fenêtres cachées dans la barre."),
                    fields: [
                        { path: "workspaceIndicator.showInactive", label: I18n.t("Afficher les numéros inactifs"), type: "bool" },
                        { path: "workspaceIndicator.showHiddenCount", label: I18n.t("Afficher le nombre de fenêtres cachées"), type: "bool", defaultValue: true }
                    ]
                }
            ]
        },
        {
            key: "notifications",
            name: I18n.t("Notifications"),
            icon: "notifications",
            sections: [
                {
                    title: I18n.t("Position et espacement"),
                    description: I18n.t("Choisis la position des notifications sur l’écran et règle leur distance par rapport au bord."),
                    fields: [
                        { path: "notifications.position", label: I18n.t("Emplacement"), type: "notificationPosition", layout: "stacked" },
                        { path: "notifications.margin", label: I18n.t("Distance du bord"), type: "slider",
                          minimumValue: 0, maximumValue: 100, unit: " px" },
                        { path: "notifications.compact_notify", label: I18n.t("Notifications compactes"), type: "bool" },
                        { type: "button", label: I18n.t("Notification de test"), buttonLabel: I18n.t("Envoyer"),
                          action: "testNotification" }
                    ]
                }
            ]
        },
        {
            key: "applications",
            name: I18n.t("Applications"),
            icon: "apps",
            sections: [
                {
                    title: I18n.t("Applications"),
                    description: I18n.t("Applications utilisées pour gérer les réseaux, exécuter des commandes et ouvrir les fichiers."),
                    fields: [
                        { path: "apps.wifi", label: I18n.t("Gestionnaire réseau (Wi-Fi)"), type: "string", defaultValue: "nmtui" },
                        { path: "apps.bluetooth", label: I18n.t("Gestionnaire Bluetooth"), type: "string", defaultValue: "bluetuith" },
                        { path: "apps.sound", label: I18n.t("Gestionnaire audio"), type: "string", defaultValue: "wiremix" },
                        { path: "apps.terminal", label: I18n.t("Terminal"), type: "string" },
                        { path: "apps.fileManager", label: I18n.t("Gestionnaire de fichiers"), type: "string" },
                        { path: "apps.textEditor", label: I18n.t("Éditeur de texte"), type: "string" }
                    ]
                }
            ]
        },
        {
            key: "launcher",
            name: I18n.t("Lanceur"),
            icon: "search",
            sections: [
                {
                    title: I18n.t("Affichage"),
                    fields: [
                        { path: "launcher.detailsByDefault",
                          label: I18n.t("Ouvrir le panneau d’informations par défaut"),
                          type: "bool", defaultValue: false }
                    ]
                },
                {
                    title: I18n.t("Mode flottant"),
                    fields: [
                        { path: "launcher.floatingSizePercent",
                          label: I18n.t("Taille des fenêtres flottantes"),
                          type: "slider", minimumValue: 20, maximumValue: 100,
                          unit: "%", defaultValue: 80 }
                    ]
                },
                {
                    title: I18n.t("Recherche web"),
                    description: I18n.t("Moteur utilisé pour les recherches web depuis le lanceur (la balise {query} est remplacée par la saisie)."),
                    fields: [
                        { path: "launcher.searchUrl", label: I18n.t("URL de recherche ({query})"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Préfixes des modes"),
                    description: I18n.t("Choisis un caractère différent pour chaque mode du lanceur. Saisis le préfixe dans le lanceur pour activer le mode correspondant."),
                    fields: [
                        { path: "launcher.webPrefix", label: I18n.t("Recherche web"), type: "string",
                          defaultValue: Theme.launcherWebPrefix, maxLength: 1 },
                        { path: "launcher.termPrefix", label: I18n.t("Terminal"), type: "string",
                          defaultValue: Theme.launcherTermPrefix, maxLength: 1 },
                        { path: "launcher.calcPrefix", label: I18n.t("Calculatrice"), type: "string",
                          defaultValue: Theme.launcherCalcPrefix, maxLength: 1 },
                        { path: "launcher.emojiPrefix", label: I18n.t("Émoji"), type: "string",
                          defaultValue: Theme.launcherEmojiPrefix, maxLength: 1 }
                    ]
                }
            ]
        },
        {
            key: "power",
            name: I18n.t("Énergie & perf"),
            icon: "bolt",
            sections: [
                 {
                    title: I18n.t("Verrouillage automatique"),
                    description: I18n.t("Verrouiller l’écran après une période d’inactivité détectée par le système."),
                    fields: [
                        { path: "watchers.autoLockEnabled", label: I18n.t("Verrouiller après inactivité"), type: "bool", defaultValue: true },
                        { path: "watchers.autoLockTimeoutMinutes", label: I18n.t("Délai avant verrouillage (min)"), type: "int", defaultValue: 20 }
                    ]
                },
                {
                    title: I18n.t("Veille automatique"),
                    description: I18n.t("Après le verrouillage automatique, lance la mise en veille ou l’hibernation au terme du délai choisi. Si le verrouillage automatique est désactivé, le délai commence à la dernière activité."),
                    warning: hibernationWarning,
                    warningLink: hibernationDocsUrl,
                    fields: [
                        { path: "watchers.autoSleepEnabled", label: I18n.t("Activer la veille automatique"), type: "bool", defaultValue: false },
                        { path: "watchers.autoSleepTimeoutMinutes", label: I18n.t("Délai après verrouillage (min)"), type: "int", defaultValue: 10, enabledWhen: "watchers.autoSleepEnabled" },
                        { path: "watchers.autoSleepAction", label: I18n.t("Action"), type: "select", defaultValue: "suspend",
                          options: [
                              { label: I18n.t("Mise en veille"), value: "suspend" },
                              { label: I18n.t("Hibernation"), value: "hibernate" }
                          ],
                          enabledWhen: "watchers.autoSleepEnabled" }
                    ]
                },
                {
                    title: I18n.t("Batterie critique"),
                    visibleWhen: "@power.!hasDesktop",
                    description: I18n.t("Sur batterie, lance l’action choisie lorsque le niveau atteint le seuil. L’hibernation doit être configurée et prise en charge par le système."),
                    warning: hibernationWarning,
                    warningLink: hibernationDocsUrl,
                    fields: [
                        { path: "powerProfile.criticalBatteryActionEnabled", label: I18n.t("Action automatique activée"), type: "bool", defaultValue: true },
                        { path: "powerProfile.criticalBatteryThresholdPercent", label: I18n.t("Seuil critique (%)"), type: "slider",
                          minimumValue: 1, maximumValue: 100, unit: "%", defaultValue: 5,
                          enabledWhen: { path: "powerProfile.criticalBatteryActionEnabled", value: true, defaultValue: true } },
                        { path: "powerProfile.criticalBatteryAction", label: I18n.t("Action"), type: "select", defaultValue: "hibernate",
                          options: [
                              { label: I18n.t("Hibernation"), value: "hibernate" },
                              { label: I18n.t("Éteindre"), value: "poweroff" }
                          ],
                          enabledWhen: { path: "powerProfile.criticalBatteryActionEnabled", value: true, defaultValue: true } }
                    ]
                },
                {
                    title: I18n.t("Batterie faible"),
                    visibleWhen: "@power.!hasDesktop",
                    description: I18n.t("Bascule automatiquement vers un profil d'alimentation économe dès que la batterie franchit le seuil critique."),
                    fields: [
                        { path: "powerProfile.batteryFallbackEnabled", label: I18n.t("Profil de repli activé"), type: "bool" },
                        { path: "powerProfile.batteryFallbackThresholdPercent", label: I18n.t("Seuil (%)"), type: "slider",
                          minimumValue: 1, maximumValue: 100, unit: "%" },
                        { path: "powerProfile.batteryFallbackProfile", label: I18n.t("Profil de repli"), type: "choice",
                          options: ["balanced", "power-saver", "performance"] },
                        { path: "powerProfile.reduceBrightnessInEco", label: I18n.t("Baisser la luminosité en éco"), type: "bool" }
                    ]
                },
                {
                    title: I18n.t("Limites de charge TLP (%)"),
                    visibleWhen: "@power.!hasDesktop",
                    description: I18n.t("Bornes de déclenchement et d'arrêt de la charge batterie selon le profil sélectionné (Déplacement ou Safe)."),
                    fields: [
                        { path: "powerProfile.tlpChargeModes.deplacement.start", label: I18n.t("Déplacement : début"), type: "int" },
                        { path: "powerProfile.tlpChargeModes.deplacement.stop", label: I18n.t("Déplacement : fin"), type: "int" },
                        { path: "powerProfile.tlpChargeModes.safe.start", label: I18n.t("Safe : début"), type: "int" },
                        { path: "powerProfile.tlpChargeModes.safe.stop", label: I18n.t("Safe : fin"), type: "int" }
                    ]
                },
                {
                    title: I18n.t("Niveaux éco / normal (%)"),
                    visibleWhen: "@power.!hasDesktop",
                    description: I18n.t("Paliers de volume et de luminosité appliqués automatiquement lors du passage entre les modes Éco et Normal."),
                    fields: [
                        { path: "eco.ecoVolume", label: I18n.t("Volume éco"), type: "int" },
                        { path: "eco.ecoBrightness", label: I18n.t("Luminosité éco"), type: "int" },
                        { path: "eco.normalVolume", label: I18n.t("Volume normal"), type: "int" },
                        { path: "eco.normalBrightness", label: I18n.t("Luminosité normale"), type: "int" }
                    ]
                }
            ]
        },
        {
            key: "sound",
            name: I18n.t("Sons"),
            icon: "volume_up",
            sections: [
                {
                    title: I18n.t("Périphériques audio"),
                    description: I18n.t("Choisis les périphériques par défaut et règle leurs niveaux. Les changements sont appliqués immédiatement."),
                    fields: [
                        { label: I18n.t("Sortie par défaut"), type: "audioDevice", layout: "stacked" },
                        { label: I18n.t("Entrée par défaut"), type: "audioDevice", layout: "stacked", input: true }
                    ]
                },
                {
                    title: I18n.t("Dossier et format"),
                    description: I18n.t("Répertoire source et format des fichiers audio utilisés pour les alertes système."),
                    fields: [
                        { path: "watchers.soundDir", label: I18n.t("Dossier des sons"), type: "string" },
                        { path: "watchers.soundExt", label: I18n.t("Extension"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Sons par évènement"),
                    description: I18n.t("Fichier associé à chaque évènement système (nom sans extension ou chemin complet).\nPS : en cas de fichier introuvable, un bip système prend le relais."),
                    fields: [
                        { path: "watchers.sounds.plug", label: I18n.t("Secteur branché"), type: "sound", visibleWhen: "@power.!hasDesktop" },
                        { path: "watchers.sounds.unplug", label: I18n.t("Secteur débranché"), type: "sound", visibleWhen: "@power.!hasDesktop" },
                        { path: "watchers.sounds.batteryLow", label: I18n.t("Batterie faible"), type: "sound", visibleWhen: "@power.!hasDesktop" },
                        { path: "watchers.sounds.usbAdd", label: I18n.t("USB branché"), type: "sound" },
                        { path: "watchers.sounds.usbRemove", label: I18n.t("USB retiré"), type: "sound" }
                    ]
                }
            ]
        },
        {
            key: "wallpaper",
            name: I18n.t("Fond d'écran"),
            icon: "wallpaper",
            sections: [
                {
                    title: I18n.t("Fond actuel"),
                    fields: [
                        { type: "wallpaperPreview", layout: "stacked",
                          label: I18n.t("Sélecteur de fond d’écran"),
                          buttonLabel: I18n.t("Ouvrir le sélecteur"), buttonIcon: "wallpaper",
                          action: "openWallpaperPicker" }
                    ]
                },
                {
                    title: I18n.t("Dossier"),
                    description: I18n.t("Répertoire exploré par le sélecteur pour lister les fonds d'écran disponibles."),
                    fields: [
                        { path: "wallpaper.directory", label: I18n.t("Dossier des fonds"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Démarrage"),
                    description: I18n.t("Change le fond d’écran aléatoirement au lancement de Quickshell."),
                    fields: [
                        {
                            path: "wallpaper.randomOnStartup",
                            label: I18n.t("Fond aléatoire au démarrage"),
                            type: "bool",
                            defaultValue: true
                        }
                    ]
                }
            ]
        },
        {
            key: "floatingWindows",
            name: I18n.t("Fenêtres flottantes"),
            icon: "picture_in_picture_alt",
            sections: [
                {
                    title: I18n.t("Fenêtres flottantes"),
                    description: I18n.t("Affiche ou masque le bouton permettant de basculer toutes les fenêtres entre les modes flottant et mosaïque."),
                    fields: [
                        { path: "floatingWindows.toggleFloating", label: I18n.t("Bouton bascule flottant / mosaïque"), type: "bool" },
                        { path: "floatingWindows.snapOnDrag", label: I18n.t("Accrochage lors du déplacement"), type: "bool", enabledWhen: "floatingWindows.toggleFloating" },
                        { path: "floatingWindows.snapCorners", label: I18n.t("Accrochage aux coins"), type: "bool", enabledWhen: "floatingWindows.toggleFloating" },
                        { path: "floatingWindows.snapIndicators", label: I18n.t("Afficher les indicateurs de placement"), type: "skeletonChoice",
                          layout: "stacked", defaultValue: true, enabledWhen: "floatingWindows.toggleFloating",
                          options: [
                              { label: I18n.t("Activé"), value: true, shapes: snapIndicatorSkeleton(true) },
                              { label: I18n.t("Désactivé"), value: false, shapes: snapIndicatorSkeleton(false) }
                          ] }
                    ]
                }
            ]
        },
        {
            key: "capture",
            name: I18n.t("Capture"),
            icon: "photo_camera",
            sections: [
                {
                    title: I18n.t("Captures d’écran"),
                    description: I18n.t("Dossier des captures PNG. Laisse vide pour utiliser le dossier Images du système."),
                    fields: [
                        { path: "screenshot.directory", label: I18n.t("Dossier des captures"), type: "string", defaultValue: "" }
                    ]
                },
                {
                    title: I18n.t("Enregistrement vidéo"),
                    description: I18n.t("Enregistre l’écran sélectionné. Les sources audio sont désactivées par défaut."),
                    fields: [
                        { path: "recording.directory", label: I18n.t("Dossier des vidéos"), type: "string", defaultValue: "~/Videos/Recordings" },
                        { path: "recording.format", label: I18n.t("Format vidéo"), type: "select", defaultValue: "mp4",
                          options: [
                              { label: "MP4", value: "mp4" },
                              { label: "MKV", value: "mkv" },
                              { label: "WebM", value: "webm" }
                          ] },
                        { path: "recording.systemAudio", label: I18n.t("Son du système"), type: "bool", defaultValue: false },
                        { path: "recording.microphone", label: I18n.t("Microphone"), type: "bool", defaultValue: false }
                    ]
                }
            ]
        },
        {
            key: "keybindings",
            name: I18n.t("Gestion des touches"),
            icon: "keyboard",
            sections: [
                {
                    title: I18n.t("Raccourcis clavier"),
                    fields: [
                        { type: "keybindings", label: I18n.t("Raccourcis clavier"), layout: "stacked", reload: "hyprland" }
                    ]
                }
            ]
        },
        {
            key: "advanced",
            name: I18n.t("Avancé"),
            icon: "settings",
            warning: I18n.t("Ces réglages avancés peuvent modifier le comportement du système. Vérifie les valeurs avant de les enregistrer."),
            sections: [
                {
                    title: I18n.t("Mode de l’appareil"),
                    description: I18n.t("Automatique détecte le châssis et les batteries système. Desktop masque les contrôles mobiles ; Mobile les force si la détection automatique est incorrecte."),
                    fields: [
                        { path: "device.mode", label: I18n.t("Détection"), type: "select",
                          options: [
                              { label: I18n.t("Automatique"), value: "auto" },
                              { label: I18n.t("Desktop"), value: "desktop" },
                              { label: I18n.t("Mobile"), value: "mobile" }
                          ] }
                    ]
                },
                {
                    title: I18n.t("Rafraîchissement des stats (secondes)"),
                    description: I18n.t("Intervalle de relevé des métriques système. Une fréquence élevée affine le suivi mais sollicite davantage le processeur."),
                    fields: [
                        { path: "performance.statsRefreshSeconds", label: I18n.t("Statistiques"), type: "int" },
                        { path: "performance.processRefreshSeconds", label: I18n.t("Processus"), type: "int" },
                        { path: "performance.temperatureRefreshSeconds", label: I18n.t("Températures"), type: "int" }
                    ]
                },
                {
                    title: I18n.t("Noms des couleurs de la palette"),
                    description: I18n.t("Intitulés affichés dans l'interface pour identifier chaque nuance extraite du fond d'écran."),
                    fields: [
                        { path: "wallpaperPaletteLabels.background", label: I18n.t("Fond"), type: "string" },
                        { path: "wallpaperPaletteLabels.surface", label: I18n.t("Surface"), type: "string" },
                        { path: "wallpaperPaletteLabels.primary", label: I18n.t("Primaire"), type: "string" },
                        { path: "wallpaperPaletteLabels.secondary", label: I18n.t("Secondaire"), type: "string" },
                        { path: "wallpaperPaletteLabels.tertiary", label: I18n.t("Tertiaire"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Raccourcis clavier"),
                    description: I18n.t("Fichier Lua des raccourcis Hyprland, exécuté par Hyprland et lu par le panneau."),
                    fields: [
                        { path: "macros.file", label: I18n.t("Fichier des macros"), type: "string" }
                    ]
                },
                {
                    title: I18n.t("Super Highlight"),
                    description: I18n.t("Paramètres pour la mise en évidence avancée."),
                    fields: [
                        { path: "superHighlight.var", label: I18n.t("Variable"), type: "string" }
                    ]
                }
            ]
        },
        {
            key: "language",
            name: I18n.t("Langue"),
            icon: "language",
            sections: [
                {
                    title: I18n.t("Langue"),
                    description: I18n.t("Choisis la langue de l’interface. Le changement sera appliqué après le redémarrage de Quickshell."),
                    fields: [
                        { path: "ui.language", label: I18n.t("Langue"), type: "select",
                          defaultValue: "en", options: languageOptions }
                    ]
                }
            ]
        },
        {
            key: "about",
            name: I18n.t("À propos"),
            icon: "info",
            sections: []
        }
    ]
}
