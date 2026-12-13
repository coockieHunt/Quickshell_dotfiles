**English** | [Français](README.fr.md)

<p align="center">
  <img src="./src/svg/logo.svg" alt="Quickshell Desktop Configuration logo" width="96">
</p>

# Quickshell Desktop Configuration

Personal Hyprland setup originally built for my 14-inch Lenovo ThinkPad T14
Gen 2 laptop. Hardware-dependent features may need adjustment on other systems.

## Contents

- [Setup](#setup)
- [Features](#features)
- [Configuration](#configuration)
- [Keyboard shortcuts](#keyboard-shortcuts)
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

## Features

- **Bar:** workspaces, clock, calendar, weather, media, battery, notifications,
  and power controls.
- **Control Center:** Wi-Fi, Bluetooth, audio, brightness, notifications,
  system information, and performance.
- **Lock screen:** Quickshell lock screen with PAM authentication, opened by
  **Super+L**, with automatic locking after inactivity.
- **Launcher:** searches installed applications and optionally the web.
  **Super+Space** opens the Quickshell launcher. Open the emoji picker with
  **Ctrl+E** or the prefix set under **Settings → Launcher** (`:` by default);
  use the arrow keys to select an emoji and **Enter** to copy it.
- **Clipboard history:** **Super+Shift+V** opens `cliphist` history; select an
  entry to copy it.
- **Colors:** **Super+C** copies the selected color and shows its swatch and
  hex code in a notification.
- **Notifications:** bodies support basic Markdown (bold, italic, code,
  headings, and lists). HTML, images, and links are not interpreted.
- **Wallpapers:** picker, random selection, previews, deletion, and Matugen
  color palettes.
- **Windows:** floating/tiled toggle and optional drag snapping.
- **Other panels:** power menu, notification history, volume/brightness OSDs,
  and keyboard shortcuts.

The calendar and weather open from the bar. Weather shows current conditions
and a five-day forecast; when the network is unavailable, the last values remain
visible.

The calendar shows a Monday-first month grid and ISO week numbers. Use the
arrows or mouse wheel to change months.

The weather panel includes today's high and low, feels-like temperature,
humidity, wind, and rain chances for the forecast.

The wallpaper button opens the picker on left-click, selects a random wallpaper
on right-click, and deletes the current one before applying another on
middle-click.

The launcher can search the web when no application matches. Its search URL is
configurable; the application information button displays the selected
`.desktop` entry details. The emoji mode filters emojis by keyword and copies
the selected emoji to the clipboard.

Automatic locking is enabled by default after 10 minutes of inactivity.
Change the delay or disable it under **Settings → Sounds → Automatic lock**.
Caffeine mode also suspends automatic locking.

Inactive workspace numbers and floating-window behavior can be changed in
the configuration. Floating windows can show snap targets while dragging.

## Configuration

Edit `config/config.jsonc`. It is created from
[`config/config.example.jsonc`](./config/config.example.jsonc) and ignored by
Git, so personal changes stay local. After updates, compare your file with the
example to pick up new options.

The configuration includes colors, fonts, weather location, wallpaper folder,
application choices, refresh rates, workspace indicators, floating-window
behavior, device mode, power options, and the shortcuts file path.

The settings panel can also edit most of these values. `device.mode` accepts
`auto`, `desktop`, or `mobile`; choose a mode manually if automatic hardware
detection is not right for your machine.

If the settings menu is difficult to open, launch it directly from a terminal
while Quickshell is running:

```sh
qs ipc call config toggle
```

To open the Control Center and access its keyboard-shortcut panel:

```sh
qs ipc call control-panel toggle
```

Edit the Hyprland files directly with Vim:

```sh
vim ~/.config/hypr/keybinding.lua
vim ~/.config/hypr/hyprland.lua
```

### Weather

Set the location and refresh rate in the `weather` section:

```jsonc
"weather": {
    "enabled": true,
    "latitude": 48.8566,
    "longitude": 2.3522,
    "refreshMinutes": 30
}
```

The defaults are Paris and a 30-minute refresh. Open-Meteo attribution is shown
in the weather panel.

### Wallpaper folder and applications

Set `wallpaper.directory` to an absolute path or a path beginning with `~/`.
Set applications such as the file manager and text editor under `apps`.
The default wallpaper folder is `~/Pictures/wallpapers`.

## Keyboard shortcuts

`integrations/hypr/keybinding.lua` is the source of truth: Hyprland registers its bindings,
and Quickshell reads the same file for the shortcuts panel. Set `macros.file` in
`config/config.jsonc` if you keep the file somewhere else.

Each visible binding has a description and key combination. Bindings can run a
command (`exec`) or use built-in window/workspace actions. Entries with
`hidden = true` still register in Hyprland but do not appear in the panel.
Longer commands, such as screenshots and microphone toggle, live in
`integrations/hypr/scripts/`.

Bindings are grouped into sections. Common actions include `exec`, `close`,
`float`, `pseudo`, `focus`, `layout`, `ws_goto`, and `ws_move`. Mouse drag and
resize bindings use `drag` and `resize`; the `opts` field passes options to
Hyprland, such as `locked`, `repeating`, or `mouse`.

The `${terminal}`, `${fileManager}`, `${QS}`, and `${scripts}` variables are
expanded in `arg`. The included values are `kitty`, `dolphin`, `qs ipc call `,
and `~/.config/hypr/scripts/`, respectively.

Super+Q closes the focused window through Quickshell and is ignored while a
Quickshell modal is open.

Edit the bindings, copy updated files to `~/.config/hypr/`, then reload:

```sh
luac -p ~/.config/hypr/keybinding.lua
hyprctl reload
```

The panel reads the file when opened. If it cannot read the configured path,
it displays an error.

### Super-key highlight

The optional highlight changes the bar's central border while Super is held.
Enable it in `config/config.jsonc`:

```jsonc
"superHighlight": {
    "enabled": true,
    "var": "superHeld"
}
```

The same name must be used by `superHighlightVar` in `keybinding.lua`. The
included binding uses keycode `133` for the left Super key; use `wev` to find
the keycode on other keyboards.

### Clipboard history

Install `cliphist` and `wl-clipboard`, then press **Super+Shift+V** to open the
panel. Search or navigate with the arrow keys, then press Enter or click an
entry to copy it. Escape closes the panel.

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
