[English](README.md) | **Français**

<p align="center">
  <img src="./src/svg/logo.svg" alt="Logo" width="96">
</p>

# Quickshell + Hyprland

Environnement de bureau personnel avec Quickshell et Hyprland.

## Installation

**Prérequis:** Wayland, Hyprland 0.55+, Quickshell, Material Symbols font.

**Outils optionnels par fonctionnalité:**

- Réseau/Bluetooth: `nmcli`, `nmtui`, `bluetoothctl`, `bluetuith`
- Audio: `wpctl`, `wiremix`
- Luminosité: `brightnessctl`
- Veille: `hypridle`, `hyprctl`, `systemctl`
- Captures: `grim`, `slurp`, `jq`, `satty`, `wl-clipboard`
- Enregistrement vidéo : `wf-recorder`, `pactl` (paquet `libpulse` sur Arch pour l'audio)
- Couleurs: Matugen
- Filtre anti-lumière bleue: `hyprsunset`, Python 3 (Hyprland)
- Presse-papiers: `cliphist`, `wl-clipboard`
- Alimentation: TLP, `pkexec`, agent Polkit

**Arch Linux :** installe les paquets ci-dessous en une commande. `bluetuith` est dans l'AUR : l'assistant AUR `paru` est nécessaire.

```sh
sudo pacman -S --needed hyprland quickshell hyprsunset ttf-material-symbols-variable networkmanager bluez bluez-utils pipewire wireplumber wiremix libpulse brightnessctl hypridle grim slurp satty wf-recorder wl-clipboard matugen cliphist tlp polkit polkit-gnome kitty && paru -S --needed bluetuith
```

```sh
cp -n config/config.example.jsonc config/config.jsonc
qs -p ~/.config/quickshell
```

**Fonds d'écran:**

```sh
mkdir -p ~/Pictures/wallpapers
cp integrations/wallpaper/*.png ~/Pictures/wallpapers/
```

**Hyprland:**

```sh
mkdir -p ~/.config/hypr/scripts
cp integrations/hypr/*.lua ~/.config/hypr/
cp integrations/hypr/hypridle.conf ~/.config/hypr/
cp integrations/hypr/scripts/*.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/*.sh
```

Charge `hyprland.lua` depuis ton config Hyprland, puis `hyprctl reload`.

**Configuration Wiremix** (conserve une configuration existante) :

```sh
mkdir -p ~/.config/wiremix
cp -n integrations/wiremix/wiremix.toml ~/.config/wiremix/wiremix.toml
```

**Dolphin (menu contextuel wallpaper):**

```sh
mkdir -p ~/.local/share/kio/servicemenus
cp integrations/dolphin/matugen-wallpaper.desktop ~/.local/share/kio/servicemenus/
chmod 644 ~/.local/share/kio/servicemenus/matugen-wallpaper.desktop
```

## Configuration

Modifie `config/config.jsonc` ou utilise le panneau de réglages.


Clés principales:

- `ui.barStyle`: `islands` ou `full`
- `ui.barLayout`: `expanded` ou `compact`
- `ui.barScreens`: `all`, `primary`, ou nom d'écran (`DP-1`, etc.)
- `apps.wifi`: gestionnaire réseau lancé depuis le panneau réseau (défaut : `nmtui`, ouvert dans le terminal configuré)
- `apps.bluetooth`: gestionnaire Bluetooth lancé depuis la barre (défaut : `bluetuith`, ouvert dans le terminal configuré)
- `apps.sound`: gestionnaire audio lancé depuis le panneau Son (défaut : `wiremix`, ouvert dans le terminal configuré)
- `wallpaper.directory`: chemin dossier (défaut: `~/Pictures/wallpapers`)
- `device.mode`: `auto`, `desktop`, ou `mobile`
- `macros.file`: chemin du fichier keybinding.lua Hyprland
- `screenshot.directory` : dossier des captures PNG ; vide par défaut pour utiliser `Screenshots` dans le dossier Images du système
- `recording.directory` : dossier des vidéos (défaut : `~/Videos/Recordings`)
- `recording.format` : format vidéo `mp4` (défaut), `mkv` ou `webm` ; WebM nécessite l'encodeur FFmpeg `libvpx-vp9` et `libopus` si l'audio est activé
- `recording.systemAudio` et `recording.microphone` : sources audio indépendantes, désactivées par défaut
- `watchers.autoLockEnabled`: active verrouillage à l'inactivité
- `watchers.autoLockTimeoutMinutes`: délai avant verrouillage
- `watchers.autoSleepEnabled`: active la veille automatique après verrouillage
- `watchers.autoSleepTimeoutMinutes`: délai après verrouillage (minutes)
- `watchers.autoSleepAction`: `suspend` ou `hibernate`
- `powerProfile.criticalBatteryActionEnabled`: action automatique sur batterie critique (activée par défaut en mode mobile)
- `powerProfile.criticalBatteryThresholdPercent`: seuil de batterie en pourcentage (5 par défaut)
- `powerProfile.criticalBatteryAction`: `hibernate` (défaut) ou `poweroff` ; l'hibernation doit être configurée sur le système

```sh
qs ipc call config toggle  # ouvre le menu depuis terminal
```

## Thème et couleurs

Matugen génère automatiquement les couleurs au changement de fond d'écran. Configure Matugen pour écrire dans `~/.cache/quickshell-theme-colors.json`:

```toml
[templates.quickshell]
output_path = '~/.cache/quickshell-theme-colors.json'
```

Le JSON doit fournir: `bg`, `surface`, `text`, `accent`, `textOnAccent`, `buttonHover`.

## Alimentation

Profils: Eco, Balanced, Performance.
Modes de charge: Travel (0/95%), Safe (75/80%).

Nécessite: TLP, `pkexec`, agent Polkit.
Ajuste le chemin dans [`scripts/tlp-power-profile.sh`](./scripts/tlp-power-profile.sh) si TLP est ailleurs.

## Structure

- `shell.qml` — point d'entrée
- `panels/` — barre, lanceur, contrôles, bureau, notifications
- `services/` — logique système (audio, brightness, réseau, etc.)
- `components/` — UI générique
- `theme/` — configuration et validateur
- `config/` — config personnelle
- `integrations/` — Hyprland, Dolphin, scripts
- `screen/` — screenshots

## IPC commands

<details>
<summary>Commande Ipc</summary>

| Target           | Command                                           |
| ---------------- | ------------------------------------------------- |
| `osd`            | `qs ipc call osd brightness`                      |
| `launcher`       | `qs ipc call launcher toggle`                     |
| `launcher`       | `qs ipc call launcher openApplet emoji`            |
| `network`        | `qs ipc call network toggle`                      |
| `wallpaper`      | `qs ipc call wallpaper toggle`                    |
| `notifications`  | `qs ipc call notifications colorCopied "<color>"` |
| `control-panel`  | `qs ipc call control-panel toggle`                |
| `control-panel`  | `qs ipc call control-panel hide`                  |
| `control-panel`  | `qs ipc call control-panel show`                  |
| `config`         | `qs ipc call config toggle`                       |
| `clipboard`      | `qs ipc call clipboard toggle`                    |
| `screenshot`     | `qs ipc call screenshot toggle`                   |
| `screenshot`     | `qs ipc call screenshot region`                   |
| `screenshot`     | `qs ipc call screenshot window`                   |
| `screenshot`     | `qs ipc call screenshot screen`                   |
| `recording`      | `qs ipc call recording toggle`                    |
| `drift-backdrop` | `qs ipc call drift-backdrop hide`                 |
| `drift-backdrop` | `qs ipc call drift-backdrop show`                 |
| `power`          | `qs ipc call power toggle`                        |
| `floatingDrag`   | `qs ipc call floatingDrag start`                  |
| `floatingDrag`   | `qs ipc call floatingDrag end`                    |
| `bar`            | `qs ipc call bar toggle`                          |
| `bar`            | `qs ipc call bar hide`                            |
| `bar`            | `qs ipc call bar show`                            |
| `lockscreen`     | `qs ipc call lockscreen lock`                     |
| `macro`          | `qs ipc call macro toggle`                        |

Replace `<color>` with a color value, for example `"#ff0000"`.

`openApplet` accepte `web`, `term`, `calc` ou `emoji`. Le raccourci Hyprland
`Super + Maj + E` ouvre le sélecteur d'emojis.

</details>

## Captures

![Vue d'ensemble](./screen/color.webp)

| Centre de contrôle            | Lanceur                        | Wallpaper                      |
| ----------------------------- | ------------------------------ | ------------------------------ |
| ![Panel](./screen/panel.webp) | ![Launcher](./screen/app.webp) | ![Wallpaper](./screen/wp.webp) |

Plus d'images: [`screen/`](./screen/)

## Notes matériel

GPU AMD: lit `/sys/class/drm/card*/device/gpu_busy_percent`
GPU NVIDIA: utilise `nvidia-smi`

Les capteurs thermiques, batterie, luminosité dépendent du matériel exposé.

## Licence

[LICENSE](LICENSE)

---

C'est une config perso. Ça marche, je comprends comment, et c'est zen. 🧘
