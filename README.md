**English** | [Français](README.fr.md)

<p align="center">
  <img src="./src/svg/logo.svg" alt="Quickshell Desktop Configuration logo" width="96">
</p>

# Quickshell Desktop Configuration

Personal Hyprland setup originally built for my 14-inch Lenovo ThinkPad T14
Gen 2 laptop. Hardware-dependent features may need adjustment on other systems.

## Contents

- [Setup](#setup)
- [Configuration](#configuration)
- [Wallpaper colors](#wallpaper-colors)
- [Power management](#power-management)
- [Screenshots](#screenshots)
- [Hardware and layout](#hardware-and-layout)
- [About the project](#about-the-project)

## Setup

### Requirements

- Linux with Wayland
- Hyprland **0.55+**
- Quickshell with the Wayland, Hyprland, UPower, MPRIS, PipeWire,
  Notifications, SystemTray, and Widgets modules
- Material Symbols font for weather icons

Tools are needed only for the features that use them:

| Feature | Tools |
| --- | --- |
| Network / Bluetooth | `nmcli`, `bluetoothctl` |
| Audio | `wpctl` |
| Brightness | `brightnessctl` |
| Locking and idle handling | `hypridle`, `hyprctl`, `systemctl`, `systemd-inhibit` |
| Notifications and event sounds | `notify-send`, `udevadm`, `pw-play` |
| Performance details | `lspci`; `nvidia-smi` for NVIDIA |
| TLP profiles and charge limits | TLP, `pkexec`, a running Polkit agent |
| Wallpaper colors | Matugen |
| Clipboard history | `cliphist`, `wl-clipboard` |

The lock screen and PAM authentication remain provided by Quickshell.
`hypridle` handles inactivity and honors DBus/systemd inhibitors; `hyprlock` is
not required.

Screenshot shortcuts use `grim`, `slurp` (region selection), `satty`,
`wl-clipboard`, and `jq`. Other default shortcuts use `kitty`, `dolphin`,
`hyprpicker`, `playerctl`, and `amixer`. Install only what you need, or remove
the corresponding bindings from `integrations/hypr/keybinding.lua`.

Weather data comes from Open-Meteo through Quickshell. It needs internet access,
but no `curl`, account, or API key. Wallpapers are read from
`~/Pictures/wallpapers` by default.

### Install and run

From this directory:

```sh
cp -n config/config.example.jsonc config/config.jsonc
qs -p ~/.config/quickshell
```

### Hyprland shortcuts

The supplied bindings are written for Hyprland's Lua configuration. Copy the
file and scripts into your Hyprland config:

```sh
mkdir -p ~/.config/hypr/scripts
cp integrations/hypr/keybinding.lua ~/.config/hypr/
cp integrations/hypr/hypridle.conf ~/.config/hypr/
cp integrations/hypr/scripts/*.sh ~/.config/hypr/scripts/
```

Quickshell then updates Hypridle's timeout and enabled state from its settings
and restarts the service.

Load the bindings from `~/.config/hypr/hyprland.lua`:

```lua
require("keybinding")
```

Then run `hyprctl reload`. Back up existing files before replacing them.
`keybinding.lua` supplies both Hyprland bindings and the Quickshell shortcuts
panel; its location can be changed with `macros.file`.

To verify that the Lua file parses and Hyprland registered bindings:

```sh
luac -p ~/.config/hypr/keybinding.lua
hyprctl binds -j | jq length
```

When updating the repository, copy the updated keybinding file and scripts
again, merging any personal changes.

### Dolphin context menu

To apply an image as wallpaper from Dolphin, copy the service menu from this
directory:

```sh
mkdir -p ~/.local/share/kio/servicemenus
cp integrations/dolphin/matugen-wallpaper.desktop ~/.local/share/kio/servicemenus/
```

The shortcut assumes the project is located at `~/.config/quickshell`. Back up
any existing file before replacing it.

### Autostart

To start Quickshell, the Polkit agent, and `cliphist` history when Hyprland
starts, add this hook to your Lua autostart file, for example
`~/.config/hypr/autostart.lua`:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c 'rm -f ~/.cache/quickshell-theme-colors.json; ~/.config/quickshell/scripts/wallpaper-apply.sh random > /tmp/qs-boot.log 2>&1; exec quickshell'")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
```

Make sure your Hyprland Lua configuration loads this autostart file. The
clipboard watchers require `cliphist` and `wl-clipboard`.

## Configuration

Edit `config/config.jsonc`. It is created from
[`config/config.example.jsonc`](./config/config.example.jsonc) and ignored by
Git, so personal changes stay local. After updates, compare your file with the
example to pick up new options.

The settings panel can also edit most values. Under **Bar > Bar style**, choose
separate islands or a full-width bar. `ui.barStyle` accepts `islands` (default)
or `full`.
For either style, `ui.barLayout` accepts `expanded` (default, spread-out blocks)
or `compact` (three blocks grouped in the center on one background).

Under **Bar > Display**, choose which screens show the bar:
`ui.barScreens` accepts `all` (all screens, default), `primary` (main screen),
or a screen name like `DP-1`.

Set `wallpaper.directory` to an absolute path or one beginning with `~/`; the default is
`~/Pictures/wallpapers`. `device.mode` accepts `auto`, `desktop`, or `mobile`.

If the settings menu is difficult to open, launch it directly from a terminal
while Quickshell is running:

```sh
qs ipc call config toggle
```

## Wallpaper colors

Install Matugen and configure it to write
`~/.cache/quickshell-theme-colors.json`. The generated JSON should provide
`bg`, `surface`, `text`, `accent`, `textOnAccent`, and `buttonHover` colors.
Wallpaper changes use Matugen to update the shell palette and Hyprland borders.

For example, Matugen's template configuration can point to the output file:

```toml
[templates.quickshell]
input_path = '~/.config/matugen/templates/colors.json'
output_path = '~/.cache/quickshell-theme-colors.json'
```

Create the referenced JSON template with the color keys listed above, for
example:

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

Matugen is run by the wallpaper tools when a wallpaper is applied.

## Power management

TLP controls require TLP, `pkexec`, and a running Polkit authentication agent.
The profile and charge-limit actions use `/usr/bin/tlp`; adjust
[`scripts/tlp-power-profile.sh`](./scripts/tlp-power-profile.sh) if it is
installed elsewhere.

The available profiles are Eco, Balanced, and Performance. Charge modes set
temporary battery thresholds (Travel: 0/95%, Safe: 75/80%); TLP can replace
these when it reapplies its own settings. No passwordless sudo rule is needed.

Charge limits depend on battery hardware and driver support.

## Screenshots

![Desktop overview](./screen/color.webp)

| Control Center | Application launcher | Wallpaper picker |
| --- | --- | --- |
| ![Control Center](./screen/panel.webp) | ![Launcher](./screen/app.webp) | ![Wallpaper picker](./screen/wp.webp) |

More images are in [`screen/`](./screen/).

## Hardware and layout

Temperature, battery, brightness, and GPU readings depend on the interfaces
exposed by the hardware and kernel. GPU usage may be unavailable on some
devices. Power, lock, network, Bluetooth, and brightness controls perform real
system actions.

GPU usage currently reads AMD-style values from
`/sys/class/drm/card*/device/gpu_busy_percent`; NVIDIA readings use
`nvidia-smi`. Desktop/mobile controls also depend on battery and brightness
interfaces exposed by the device.

- `shell.qml` — application entry point
- `panels/` — bar, launcher, controls, desktop, and notifications
- `services/`, `components/`, `theme/` — shared logic, UI, and configuration
- `config/` — example and personal configuration
- `scripts/` — wallpaper and power helpers
- `integrations/` — Hyprland configuration and Dolphin context menu

## About the project

I built this configuration around my own needs, with a particular focus on
modularity.

This is above all a personal project, born from a desire to learn, experiment,
and build exactly the environment I want to use. I like understanding how
things work, taking them apart, modifying them, and sometimes starting over.
It is far from perfect, but that is part of the fun.

I share this work so everyone can use it however they like: use it as-is,
reuse components, modify it, or simply take inspiration from it. There is no
right way to use it and no configuration everyone needs to reproduce.

After all, if I can't find exactly what I want, I might as well build it myself.

---

🇫🇷 C'est une config perso, donc pas forcément la solution la plus élégante. Ça marche, je comprends comment, et je suis zen 🧘

🇬🇧 It's my own setup, so maybe not the most elegant solution. It works, I get how it works, and I'm zen 🧘
