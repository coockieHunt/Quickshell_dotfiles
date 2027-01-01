**English** | [Français](README.fr.md)

<p align="center">
  <img src="./src/svg/logo.svg" alt="Logo" width="96">
</p>

# Quickshell + Hyprland

Personal desktop environment with Quickshell and Hyprland.

## Setup

**Requirements:** Wayland, Hyprland 0.55+, Quickshell, Material Symbols font.

**Optional tools by feature:**

- Network/Bluetooth: `nmcli`, `nmtui`, `bluetoothctl`, `bluetuith`
- Audio: `wpctl`, `wiremix`
- Brightness: `brightnessctl`
- Idle lock: `hypridle`, `hyprctl`, `systemctl`
- Screenshots: `grim`, `slurp`, `jq`, `satty`, `wl-clipboard`
- Screen recording: `wf-recorder`, `pactl` (Arch's `libpulse` package for audio)
- Colors: Matugen
- Blue-light filter: `hyprsunset`, Python 3 (Hyprland)
- Clipboard: `cliphist`, `wl-clipboard`
- Power: TLP, `pkexec`, Polkit agent

**Arch Linux:** Install the packages below in one command. `bluetuith` is in the AUR, so this requires the `paru` AUR helper.

```sh
sudo pacman -S --needed hyprland quickshell hyprsunset ttf-material-symbols-variable networkmanager bluez bluez-utils pipewire wireplumber wiremix libpulse brightnessctl hypridle grim slurp satty wf-recorder wl-clipboard matugen cliphist tlp polkit polkit-gnome kitty && paru -S --needed bluetuith
```

```sh
cp -n config/config.example.jsonc config/config.jsonc
qs -p ~/.config/quickshell
```

**Wallpapers:**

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

Load `hyprland.lua` from your Hyprland config, then `hyprctl reload`.

**Wiremix configuration** (preserves an existing configuration):

```sh
mkdir -p ~/.config/wiremix
cp -n integrations/wiremix/wiremix.toml ~/.config/wiremix/wiremix.toml
```

**Dolphin (wallpaper context menu):**

```sh
mkdir -p ~/.local/share/kio/servicemenus
cp integrations/dolphin/matugen-wallpaper.desktop ~/.local/share/kio/servicemenus/
chmod 644 ~/.local/share/kio/servicemenus/matugen-wallpaper.desktop
```

## Configuration

Edit `config/config.jsonc` or use the settings panel.

Main options:

- `ui.barStyle`: `islands` or `full`
- `ui.barLayout`: `expanded` or `compact`
- `ui.barScreens`: `all`, `primary`, or screen name (`DP-1`, etc.)
- `workspaceIndicator.showHiddenCount`: show the hidden-window count in the bar only when nonzero (enabled by default).
- `apps.wifi`: network manager launched from the network panel (default: `nmtui`, opened in the configured terminal)
- `apps.bluetooth`: Bluetooth manager launched from the bar (default: `bluetuith`, opened in the configured terminal)
- `apps.sound`: audio manager launched from the sound popup (default: `wiremix`, opened in the configured terminal)
- `wallpaper.directory`: wallpaper folder path (default: `~/Pictures/wallpapers`)
- `device.mode`: `auto`, `desktop`, or `mobile`
- `macros.file`: path to Hyprland keybinding.lua
- `screenshot.directory`: PNG screenshot directory; empty by default to use `Screenshots` inside the system Pictures folder
- `recording.directory`: video directory (default: `~/Videos/Recordings`)
- `recording.format`: video format `mp4` (default), `mkv`, or `webm`; WebM requires FFmpeg's `libvpx-vp9` encoder and `libopus` when audio is enabled
- `recording.systemAudio` and `recording.microphone`: independent audio sources, disabled by default
- `watchers.autoLockEnabled`: enable idle lock
- `watchers.autoLockTimeoutMinutes`: idle lock delay (minutes)
- `watchers.autoSleepEnabled`: enable automatic sleep after locking
- `watchers.autoSleepTimeoutMinutes`: delay after locking (minutes)
- `watchers.autoSleepAction`: `suspend` or `hibernate`
- `powerProfile.criticalBatteryActionEnabled`: enable critical-battery action (enabled by default in mobile mode)
- `powerProfile.criticalBatteryThresholdPercent`: battery threshold in percent (default: 5)
- `powerProfile.criticalBatteryAction`: `hibernate` (default) or `poweroff`; hibernation must be configured on the system

```sh
qs ipc call config toggle   # open settings from terminal
```

## Theme and colors

The included Matugen templates cover Quickshell, Kitty, GTK, Qt, KDE, Pywalfox, VS Code and Zsh (tested with Matugen 4.2). Install them without overwriting an existing configuration:

```sh
mkdir -p ~/.config/matugen/templates
cp -n integrations/matugen/config.toml ~/.config/matugen/config.toml
cp -n integrations/matugen/templates/* ~/.config/matugen/templates/
cp -n integrations/matugen/reload-*.sh ~/.config/matugen/
```

If Matugen is already configured, manually merge the desired sections from `integrations/matugen/config.toml`. Each generation overwrites the declared output files: remove sections for applications you do not use. Pywalfox, `gsettings` and `pgrep` are required for their respective hooks.

Applications also need to be configured to use the generated colors: import `colors.css` from their `gtk.css` files, include `colors.conf` in Kitty, select the Matugen scheme in qt5ct/qt6ct, and use a VS Code extension compatible with the generated files. Pywalfox requires its Firefox extension. The KDE color scheme is generated separately; writing the entire `kdeglobals` and the Starship template are disabled by default because they replace those configurations.

Limitation: the Pywalfox and VS Code JSON templates do not escape quotes, backslashes or control characters in image paths.

Quickshell reads `~/.cache/quickshell-theme-colors.json`, which must contain `bg`, `surface`, `text`, `accent`, `textOnAccent` and `buttonHover`. Themes apply when saved; for a manual theme, Matugen generates an approximate palette from its accent color.

## Power management

Profiles: Eco, Balanced, Performance.
Charge modes: Travel (0/95%), Safe (75/80%).

Requires: TLP, `pkexec`, Polkit agent.
Adjust path in [`scripts/tlp-power-profile.sh`](./scripts/tlp-power-profile.sh) if TLP is elsewhere.

## Structure

- `shell.qml` — entry point
- `panels/` — bar, launcher, controls, desktop, notifications
- `services/` — system logic (audio, brightness, network, etc.)
- `components/` — generic UI
- `theme/` — configuration and validator
- `config/` — personal config
- `integrations/` — Hyprland, Dolphin, scripts
- `screen/` — screenshots

## IPC commands

<details>
<summary>Show available IPC commands</summary>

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

`openApplet` accepts `web`, `term`, `calc`, or `emoji`. The Hyprland shortcut
`Super + Shift + E` opens the emoji picker.

</details>

## Screenshots

![Desktop overview](./screen/color.webp)

| Control Center                | Launcher                       | Wallpaper                      |
| ----------------------------- | ------------------------------ | ------------------------------ |
| ![Panel](./screen/panel.webp) | ![Launcher](./screen/app.webp) | ![Wallpaper](./screen/wp.webp) |

More images: [`screen/`](./screen/)

## Hardware notes

GPU AMD: reads `/sys/class/drm/card*/device/gpu_busy_percent`
GPU NVIDIA: uses `nvidia-smi`

Thermal, battery, and brightness sensors depend on hardware exposure.

## License

[LICENSE](LICENSE)

---

It's a personal setup. It works, I understand how it works, and I'm zen. 🧘
