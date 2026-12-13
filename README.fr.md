[English](README.md) | **Français**

<p align="center">
  <img src="./src/svg/logo.svg" alt="Logo de Quickshell Desktop Configuration" width="96">
</p>

# Configuration de bureau Quickshell

Configuration Hyprland personnelle, conçue à l'origine pour mon ordinateur
portable Lenovo ThinkPad T14 Gen 2 de 14 pouces. Certaines fonctions liées au
matériel peuvent nécessiter des ajustements sur d'autres machines.

## Sommaire

- [Installation](#installation)
- [Fonctionnalités](#fonctionnalités)
- [Configuration](#configuration)
- [Raccourcis clavier](#raccourcis-clavier)
- [Couleurs du fond d'écran](#couleurs-du-fond-décran)
- [Gestion de l'alimentation](#gestion-de-lalimentation)
- [Captures d'écran](#captures-décran)
- [Matériel et organisation](#matériel-et-organisation)
- [À propos du projet](#à-propos-du-projet)

## Installation

### Prérequis

- Linux avec Wayland
- Hyprland **0.55 ou plus récent**
- Quickshell avec les modules Wayland, Hyprland, UPower, MPRIS, PipeWire,
  Notifications, SystemTray et Widgets
- La police Material Symbols pour les icônes météo

Les outils ci-dessous ne sont nécessaires que pour les fonctions correspondantes :

| Fonction | Outils |
| --- | --- |
| Réseau / Bluetooth | `nmcli`, `bluetoothctl` |
| Audio | `wpctl` |
| Luminosité | `brightnessctl` |
| Verrouillage et veille | `hypridle`, `hyprctl`, `systemctl`, `systemd-inhibit` |
| Notifications et sons système | `notify-send`, `udevadm`, `pw-play` |
| Informations GPU | `lspci` ; `nvidia-smi` pour NVIDIA |
| Profils TLP et limites de charge | TLP, `pkexec`, un agent Polkit actif |
| Couleurs du fond d'écran | Matugen |
| Historique du presse-papiers | `cliphist`, `wl-clipboard` |

`hypridle` gère l'inactivité et respecte les inhibiteurs DBus/systemd ; quickshell ne fait que activé et change la config

Les raccourcis de capture utilisent `grim`, `slurp` (sélection de zone),
`satty`, `wl-clipboard` et `jq`. Les autres raccourcis par défaut utilisent
`kitty`, `dolphin`, `hyprpicker`, `playerctl` et `amixer`. Installe uniquement
ce dont tu as besoin, ou retire les raccourcis correspondants de
`integrations/hypr/keybinding.lua`.

La météo vient d'Open-Meteo via Quickshell : une connexion Internet est
nécessaire, mais pas de `curl`, de compte ni de clé API. Par défaut, les fonds
d'écran sont lus dans `~/Pictures/wallpapers`.

### Installation et lancement

Depuis ce répertoire :

```sh
cp -n config/config.example.jsonc config/config.jsonc
qs -p ~/.config/quickshell
```

### Raccourcis Hyprland

Les raccourcis fournis utilisent la configuration Lua d'Hyprland. Copie le
fichier et les scripts dans ta configuration Hyprland :

```sh
mkdir -p ~/.config/hypr/scripts
cp integrations/hypr/keybinding.lua ~/.config/hypr/
cp integrations/hypr/hypridle.conf ~/.config/hypr/
cp integrations/hypr/scripts/*.sh ~/.config/hypr/scripts/
```

Charge les raccourcis depuis `~/.config/hypr/hyprland.lua` :

```lua
require("keybinding")
```

Puis exécute `hyprctl reload`. Sauvegarde les fichiers existants avant de les
remplacer. `keybinding.lua` sert à la fois à Hyprland et au panneau des
raccourcis Quickshell ; son emplacement se règle avec `macros.file`.

Pour vérifier la syntaxe Lua et le chargement des raccourcis :

```sh
luac -p ~/.config/hypr/keybinding.lua
hyprctl binds -j | jq length
```

Après une mise à jour du dépôt, recopie le fichier de raccourcis et les scripts
en fusionnant tes éventuelles modifications personnelles.

### Menu contextuel Dolphin

Pour appliquer une image comme fond d'écran depuis Dolphin, copie le menu de
service depuis ce répertoire :

```sh
mkdir -p ~/.local/share/kio/servicemenus
cp integrations/dolphin/matugen-wallpaper.desktop ~/.local/share/kio/servicemenus/
```

Le raccourci suppose que le projet se trouve dans `~/.config/quickshell`.
Sauvegarde tout fichier existant avant de le remplacer.

### Démarrage automatique

Pour lancer Quickshell, l'agent Polkit et l'historique `cliphist` au démarrage
de Hyprland, ajoute ce hook dans ton fichier Lua d'autostart, par exemple
`~/.config/hypr/autostart.lua` :

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c 'rm -f ~/.cache/quickshell-theme-colors.json; ~/.config/quickshell/scripts/wallpaper-apply.sh random > /tmp/qs-boot.log 2>&1; exec quickshell'")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
```

Vérifie que ce fichier d'autostart est chargé par ta configuration Lua
d'Hyprland. Les watchers du presse-papiers nécessitent `cliphist` et
`wl-clipboard`.

## Fonctionnalités

- **Barre :** espaces de travail, horloge, calendrier, météo, médias, batterie,
  notifications et commandes d'alimentation.
- **Centre de contrôle :** Wi-Fi, Bluetooth, audio, luminosité, notifications,
  informations système et performances.
- **Écran de verrouillage :** lockscreen Quickshell avec authentification PAM,
  accessible par **Super+L** ; verrouillage automatique après inactivité.
- **Lanceur :** recherche d'applications et, en option, sur le Web.
  **Super+Espace** ouvre le lanceur Quickshell. Le mode emoji s'active avec
  **Ctrl+E** ou le préfixe défini dans **Réglages → Lanceur** (`:` par défaut) ;
  les flèches permettent de choisir un emoji et **Entrée** le copie.
- **Presse-papiers :** **Super+Maj+V** ouvre l'historique `cliphist` ; choisis
  un élément pour le recopier.
- **Couleurs :** **Super+C** copie la couleur choisie et affiche son aperçu
  ainsi que son code hexadécimal dans une notification.
- **Notifications :** les corps prennent en charge le Markdown simple (gras,
  italique, code, titres et listes). Le HTML, les images et les liens ne sont
  pas interprétés.
- **Fonds d'écran :** sélecteur, choix aléatoire, aperçus, suppression et
  palettes Matugen.
- **Fenêtres :** bascule flottant/mosaïque et aimantation optionnelle pendant
  le déplacement.
- **Autres panneaux :** alimentation, historique des notifications, OSD du
  volume et de la luminosité, et raccourcis clavier.

Le calendrier et la météo s'ouvrent depuis la barre. La météo affiche les
conditions actuelles et les prévisions sur cinq jours ; les dernières valeurs
restent visibles en cas de coupure réseau.

Le calendrier affiche le mois du lundi au dimanche avec les numéros de semaine
ISO. Utilise les flèches ou la molette pour changer de mois.

Le panneau météo affiche aussi les températures minimales et maximales du jour,
la température ressentie, l'humidité, le vent et les risques de pluie.

Un clic gauche sur le bouton de fond d'écran ouvre le sélecteur ; un clic droit
choisit une image au hasard ; le clic du milieu supprime l'image actuelle puis
en applique une autre.

Le lanceur peut rechercher sur le Web si aucune application ne correspond.
L'URL de recherche est configurable ; le bouton d'informations affiche les
détails de l'entrée `.desktop` sélectionnée. Le mode emoji filtre les emojis
par mot-clé et copie l'emoji choisi dans le presse-papiers.

Le verrouillage automatique est activé par défaut après 10 minutes
d'inactivité. Modifie ou désactive le délai dans **Réglages → Sons →
Verrouillage automatique**. Le mode **Caféine** suspend aussi ce verrouillage.

L'affichage des numéros d'espaces de travail inactifs et le comportement des
fenêtres flottantes se règlent dans la configuration. Les fenêtres peuvent
afficher des zones d'aimantation pendant leur déplacement.

## Configuration

Modifie `config/config.jsonc`. Ce fichier personnel, ignoré par Git, est créé
à partir de [`config/config.example.jsonc`](./config/config.example.jsonc).
Après une mise à jour, compare-le au fichier d'exemple pour récupérer les
nouvelles options.

La configuration regroupe les couleurs, polices, coordonnées météo, dossier
des fonds d'écran, applications, fréquences d'actualisation, affichage des
espaces de travail, comportement des fenêtres, mode matériel, options
d'alimentation et chemin du fichier de raccourcis.

Le panneau de réglages permet aussi de modifier la plupart de ces valeurs.
`device.mode` accepte `auto`, `desktop` ou `mobile` ; choisis un mode
manuellement si la détection du matériel ne convient pas.

Si le menu des réglages est difficile à ouvrir, lance-le depuis un terminal
pendant que Quickshell fonctionne :

```sh
qs ipc call config toggle
```

Pour ouvrir le Centre de contrôle et accéder à son panneau de raccourcis :

```sh
qs ipc call control-panel toggle
```

Modifie directement les fichiers Hyprland avec Vim :

```sh
vim ~/.config/hypr/keybinding.lua
vim ~/.config/hypr/hyprland.lua
```

### Météo

Règle les coordonnées et la fréquence dans la section `weather` :

```jsonc
"weather": {
    "enabled": true,
    "latitude": 48.8566,
    "longitude": 2.3522,
    "refreshMinutes": 30
}
```

Par défaut, la position est Paris et l'actualisation a lieu toutes les
30 minutes. Le panneau affiche l'attribution à Open-Meteo.

### Dossier de fonds d'écran et applications

`wallpaper.directory` accepte un chemin absolu ou un chemin commençant par
`~/`. Configure les applications, comme le gestionnaire de fichiers et
l'éditeur de texte, dans `apps`. Le dossier d'images par défaut est
`~/Pictures/wallpapers`.

## Raccourcis clavier

`integrations/hypr/keybinding.lua` est la source de référence : Hyprland enregistre ses
raccourcis et Quickshell lit ce même fichier pour afficher le panneau.
Configure `macros.file` dans `config/config.jsonc` si le fichier se trouve
ailleurs.

Chaque raccourci visible a une description et une combinaison de touches. Les
raccourcis peuvent lancer une commande (`exec`) ou utiliser les actions
intégrées pour les fenêtres et espaces de travail. Ceux marqués
`hidden = true` sont enregistrés par Hyprland mais masqués dans le panneau.
Les commandes longues, comme les captures et la coupure du micro, sont dans
`integrations/hypr/scripts/`.

Les raccourcis sont regroupés par sections. Les actions courantes comprennent
`exec`, `close`, `float`, `pseudo`, `focus`, `layout`, `ws_goto` et `ws_move`.
Les actions souris utilisent `drag` et `resize` ; le champ `opts` transmet des
options à Hyprland, comme `locked`, `repeating` ou `mouse`.

Les variables `${terminal}`, `${fileManager}`, `${QS}` et `${scripts}` sont
remplacées dans `arg`. Par défaut, elles valent `kitty`, `dolphin`,
`qs ipc call ` et `~/.config/hypr/scripts/`.

Super+Q ferme la fenêtre active via Quickshell et ne fait rien lorsqu'une
fenêtre modale Quickshell est ouverte.

Après modification, copie les fichiers à jour dans `~/.config/hypr/`, puis
recharge Hyprland :

```sh
luac -p ~/.config/hypr/keybinding.lua
hyprctl reload
```

Le panneau relit le fichier à son ouverture et affiche une erreur si le chemin
configuré est inaccessible.

### Mise en évidence de la touche Super

Cette option colore la bordure centrale de la barre tant que Super est
maintenue. Active-la dans `config/config.jsonc` :

```jsonc
"superHighlight": {
    "enabled": true,
    "var": "superHeld"
}
```

Le nom doit correspondre à `superHighlightVar` dans `keybinding.lua`. Le
raccourci fourni utilise le keycode `133` pour la touche Super gauche ; utilise
`wev` pour trouver le code d'autres claviers.

### Historique du presse-papiers

Installe `cliphist` et `wl-clipboard`, puis utilise **Super+Maj+V** pour ouvrir
le panneau. Recherche ou sélectionne un élément avec les flèches, puis appuie
sur Entrée ou clique dessus pour le copier. Échap ferme le panneau.

## Couleurs du fond d'écran

Installe Matugen et configure-le pour écrire
`~/.cache/quickshell-theme-colors.json`. Le JSON généré doit fournir les
couleurs `bg`, `surface`, `text`, `accent`, `textOnAccent` et `buttonHover`.
L'application d'un fond d'écran met à jour la palette du shell et les bordures
Hyprland.

Exemple de configuration Matugen :

```toml
[templates.quickshell]
input_path = '~/.config/matugen/templates/colors.json'
output_path = '~/.cache/quickshell-theme-colors.json'
```

Crée le modèle JSON référencé avec les clés de couleur ci-dessus, par exemple :

```json
{
  "bg": "{{colors.surface.default.hex}}",
  "surface": "{{colors.surface_container.default.hex}}",
  "text": "{{colors.on_surface.default.hex}}",
  "accent": "{{colors.primary.default.hex}}",
  "textOnAccent": "{{colors.on_primary.default.hex}}",
  "buttonHover": "{{colors.surface_container_high.default.hex}}"
}
```

Les scripts de fond d'écran lancent Matugen lors de l'application d'une image.

## Gestion de l'alimentation

Les commandes TLP nécessitent TLP, `pkexec` et un agent d'authentification
Polkit actif. Les profils et limites utilisent `/usr/bin/tlp`. Si TLP est
installé ailleurs, adapte [`scripts/tlp-power-profile.sh`](./scripts/tlp-power-profile.sh).

Les profils disponibles sont Eco, Balanced et Performance. Les modes de charge
définissent temporairement les seuils de batterie (Travel : 0/95 %, Safe :
75/80 %) ; TLP peut les remplacer lorsqu'il réapplique sa configuration.
Aucune règle sudo sans mot de passe n'est nécessaire.

Les limites de charge dépendent de la batterie et du pilote.

## Captures d'écran

![Vue d'ensemble du bureau](./screen/color.webp)

| Centre de contrôle | Lanceur d'applications | Sélecteur de fond d'écran |
| --- | --- | --- |
| ![Centre de contrôle](./screen/panel.webp) | ![Lanceur](./screen/app.webp) | ![Sélecteur de fond d'écran](./screen/wp.webp) |

D'autres images sont disponibles dans [`screen/`](./screen/).

## Matériel et organisation

Les relevés de température, batterie, luminosité et GPU dépendent des
interfaces exposées par le matériel et le noyau. Les relevés GPU peuvent être
indisponibles sur certains appareils. Les commandes d'alimentation,
verrouillage, réseau, Bluetooth et luminosité agissent réellement sur le
système.

L'utilisation GPU lit actuellement les valeurs AMD dans
`/sys/class/drm/card*/device/gpu_busy_percent` ; les cartes NVIDIA utilisent
`nvidia-smi`. Les contrôles mobile/bureau dépendent aussi des interfaces de
batterie et de luminosité disponibles.

- `shell.qml` — point d'entrée
- `panels/` — barre, lanceur, contrôles, bureau et notifications
- `services/`, `components/`, `theme/` — logique, composants et configuration
- `config/` — modèles et configuration personnelle
- `scripts/` — outils pour les fonds d'écran et l'alimentation
- `integrations/` — configurations Hyprland et menu contextuel Dolphin

## À propos du projet

J'ai construit cette configuration autour de mes propres besoins, avec une
attention particulière portée à la modularité.

C'est avant tout un projet personnel, né d'une envie d'apprendre, d'expérimenter
et de construire exactement l'environnement que je souhaite utiliser. J'aime
comprendre comment les choses fonctionnent, les démonter, les modifier et
parfois repartir de zéro. Tout n'est pas parfait, loin de là, mais c'est aussi
ce qui fait partie du plaisir.

Je partage ce travail pour que chacun puisse en faire ce qu'il veut : l'utiliser
tel quel, récupérer certains composants, le modifier ou simplement s'en
inspirer. Il n'y a pas de bonne manière de l'utiliser, ni de configuration à
reproduire.

Après tout, si je ne trouve pas exactement ce que je veux, autant le construire
moi-même.

---

🇫🇷 C'est une config perso, donc pas forcément la solution la plus élégante. Ça marche, je comprends comment, et je suis zen 🧘

🇬🇧 It's my own setup, so maybe not the most elegant solution. It works, I get how it works, and I'm zen 🧘
