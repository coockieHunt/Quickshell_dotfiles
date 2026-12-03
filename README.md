# Quickshell Desktop Configuration

> **Note**
>
> These dotfiles were made for a **Lenovo ThinkPad T14 Gen 2**.
>
> They are provided as-is, with no guarantee that they will work correctly on
> other hardware. Differences in displays, GPUs, audio, networking, battery
> management, and power controls may require some adjustments.
>
> In short: it works on my machine. From there, Linux may have its own ideas.

## Table of contents

- [Install and run](#install-and-run)
- [Requirements](#requirements)
- [Features](#features)
    - [Top bar](#top-bar)
    - [Calendar](#calendar)
    - [Weather](#weather)
    - [Control panel](#control-panel)
    - [Wallpaper tools](#wallpaper-tools)
    - [Other panels](#other-panels)
    - [Application launcher](#application-launcher)
    - [Keyboard shortcuts](#keyboard-shortcuts)
    - [Super key highlight](#super-key-highlight)
    - [Power management](#power-management)
    - [Battery charge modes](#battery-charge-modes)
    - [Workspace indicators and floating windows](#workspace-indicators-and-floating-windows)
- [Screenshots](#screenshots)
- [Configuration](#configuration)
    - [Weather settings](#weather-settings)
    - [Appearance and window settings](#appearance-and-window-settings)
    - [Matugen setup](#matugen-setup)
    - [Custom More menu](#custom-more-menu)
- [TLP profiles, charge limits and Polkit](#tlp-profiles-charge-limits-and-polkit)
- [Hardware and portability](#hardware-and-portability)
- [Layout](#layout)
- [About the project](#about-the-project)

---

## Install and run

Place this directory at:

```text
~/.config/quickshell
```

Then run:

```sh
cd ~/.config/quickshell
cp config/config.example.jsonc config/config.jsonc
qs -p ~/.config/quickshell
```

The shell is designed to run inside a Hyprland session.

Some commands use Hyprland IPC and will therefore require adjustments when
used with another compositor.

To use the [Super key highlight](#super-key-highlight), also add the two
`hl.bind(...)` lines to your Hyprland keybinding file.

---

## Requirements

The setup requires:

- Linux with **Wayland**
- **Hyprland**
- **Quickshell**
- The Quickshell modules used by this configuration:
    - Wayland
    - Hyprland
    - UPower
    - MPRIS
    - PipeWire
    - Notifications

Common utilities:

- `bash`
- `curl`
- `cat`
- `ps`
- `nmcli`
- `bluetoothctl`
- `wpctl`
- `brightnessctl` (for mobile brightness controls)
- `notify-send`
- `systemctl`
- `hyprctl`
- `hyprlock`

For power management:

- **TLP**
- A running **Polkit authentication agent**

For wallpaper colors:

- **Matugen**

For the weather:

- Internet access (the forecast comes from Open-Meteo, no account or API key
  needed)
- The **Material Symbols** icon font, which also provides the weather icons

Optional integrations:

- `pavucontrol`
- `nm-connection-editor`
- `xdg-open`
- `hyprshutdown`
- `wev` (to find the keycode of your Super key)
- [Thyx](https://github.com/rccyx/thyx), an SDDM login theme (not a session lock screen)

A wallpaper collection is expected in:

```text
~/Pictures/wallpapers
```

Some system readings rely on Linux `/proc` and `/sys` interfaces being
available.

---

## Features

### Top bar

- Hyprland workspace controls
- Clock, with a calendar dropdown
- Weather (icon and temperature before the date), with a forecast dropdown
- Media controls
- Battery and system indicators
- Notifications
- Power menu
- Central island border highlighted while the Super key is held (optional)

Inactive workspace numbers can be shown permanently or only while hovering.
This behavior is controlled by `workspaceIndicator.showInactive` in the
configuration.

### Calendar

Click the date in the bar to open the calendar dropdown:

- Month grid starting on Monday, with the current day highlighted
- ISO week numbers
- Previous/next month with the arrows or the mouse wheel
- Click the month title to come back to the current month

The calendar is loaded on demand and only exists while it is open.

### Weather

The weather icon and the current temperature are shown right before the day
and the time in the bar. Click them to open the weather dropdown:

- Current conditions with a short description
- Today's minimum and maximum
- Feels-like temperature, humidity and wind
- Forecast for the next five days, with the chance of rain

Data comes from [Open-Meteo](https://open-meteo.com), which needs no API key.
The weather is hidden until the first successful update, and if the network is
unavailable the last known values stay on screen. See
[Weather settings](#weather-settings) in the configuration section to set your
location.

### Control panel

Quick access to:

- Wi-Fi
- Bluetooth
- Volume
- Airplane mode
- Brightness
- TLP power profiles
- Notification history
- System information
- Process and performance information

The panel is named **Control Center** in the interface. Its keyboard button
opens the shortcuts panel, which reads descriptions from `-- @desc:` comments
in the keybindings file (by default `~/.config/hypr/keybinding.lua`).

### Wallpaper tools

The wallpaper system includes:

- Wallpaper picker
- Memory-conscious loading of wallpaper previews
- Current and hovered wallpaper color palette previews
- Random wallpaper selection
- Confirmed wallpaper deletion from the picker
- Bar wallpaper button: left-click opens the picker, right-click selects a
  random wallpaper, and middle-click deletes the current wallpaper and applies
  a random one
- Matugen color generation
- Shared colors between the interface and Hyprland borders

Changing the wallpaper can therefore also change the overall color palette of
the desktop.

### Other panels

- Application launcher with application metadata
- Power/session menu
- Volume OSD
- Brightness OSD
- Floating/tiled window toggle with optional drag snapping and corner targets

### Workspace indicators and floating windows

The workspace indicator shows a dot for inactive workspaces by default. Set
`workspaceIndicator.showInactive` to `true` to show their numbers without
hovering, or `false` to show a number only for the active or hovered workspace.

The floating-window button in the bar can toggle all windows between floating
and tiled layouts. When enabled, dragging a window can show snap targets;
corner targets can be enabled separately. Configure these options under
`floatingWindows`:

```jsonc
"floatingWindows": {
    "toggleFloating": true,
    "snapOnDrag": true,
    "snapCorners": false
},
"workspaceIndicator": {
    "showInactive": true
},
```

### Application launcher

Configure the web search URL in `config/config.jsonc` under `launcher.searchUrl`.
Use `{query}` where the encoded search terms should appear; the default is
`https://duckduckgo.com/?q={query}`.
Press Enter to launch the selected application, or to search the web when no
application matches. The web-search icon also starts a search.

Open the information button next to the application count to show details for
the selected application, including its `.desktop` ID, `Exec` command,
categories, and keywords. The folder button opens the user applications
directory (`$XDG_DATA_HOME/applications`, or
`~/.local/share/applications`) in Dolphin. Add or edit `.desktop` files there
to customize launch commands, names, and icons.

### Keyboard shortcuts

The shortcuts panel reads the keybindings file set in `config/config.jsonc`:

```jsonc
"keybindings": {
    "file": "~/.config/hypr/keybinding.lua",
},
```

Annotate bindings with these comments:

- `-- @title: ...` adds a section heading above the following shortcuts.
- `-- @desc: ...` adds a description to the next `hl.bind(...)` line.
- `-- @ignore` hides the next binding from the panel (useful for media keys,
  volume, brightness, and other bindings that don't need to be displayed).

Changes to the file or to `config/config.jsonc` are picked up automatically; the
configuration reloads without restarting Quickshell.

### Super key highlight

While the **Super** key is held, the border of the central island in the bar
switches to the theme accent color. This is handled by a Hyprland global
shortcut that Quickshell listens to, so it works even though Quickshell does
not receive the key press directly.

It takes two parts, and the name used in both must be identical.

**1. Quickshell side** — in `config/config.jsonc`:

```jsonc
"superHighlight": {
    "enabled": true,
    "var": "superHeld",
},
```

- `enabled` — set to `false` to disable the highlight.
- `var` — name of the global shortcut Quickshell listens to (the shortcut is
  registered as `quickshell:<var>`).

**2. Hyprland side** — in `~/.config/hypr/keybinding.lua`:

```lua
-- Must be identical to "var" in config/config.jsonc
local superHighlightVar = "superHeld"

-- Press: highlight on
-- @ignore
hl.bind("SUPER + code:133", hl.dsp.global("quickshell:" .. superHighlightVar),
    { transparent = true })

-- Release: highlight off
-- @ignore
hl.bind("SUPER + code:133", hl.dsp.global("quickshell:" .. superHighlightVar),
    { transparent = true, release = true })
```

Notes:

- `code:133` is the keycode of the left Super key (`Super_L`) on most
  keyboards. Check yours with `wev` if nothing happens.
- `transparent = true` lets the key press continue to other bindings, so your
  regular `SUPER + <key>` shortcuts keep working.
- If you change `var` in `config/config.jsonc`, change `superHighlightVar` in the Lua
  file too, then reload Hyprland.

### Power management

Optional power-related features include:

- Low-battery profile fallback
- Eco mode
- Brightness adjustments
- TLP power profiles
- Battery charge thresholds

### Battery charge modes

Two charge modes are available:

- **Travel** — 0 / 95%
- **Safe** — 75 / 80%

These make it easy to switch between normal use and a more battery-friendly
charging range.

---

## Screenshots

![Color schemes and desktop overview](./screen/color.webp)

| Desktop overview                      | Control Center and performance                               |
| ------------------------------------- | ------------------------------------------------------------ |
| ![Desktop overview](./screen/ff.webp) | ![Performance panel and quick settings](./screen/panel.webp) |

| Application launcher                       | Wallpaper picker                      |
| ------------------------------------------ | ------------------------------------- |
| ![Application launcher](./screen/app.webp) | ![Wallpaper picker](./screen/wp.webp) |

More screenshots (calendar, weather, media controls, shortcuts, power menu) are available in the [`screen/`](./screen/) directory.

---

## Configuration

The main configuration is stored in `config/config.jsonc`, created from
[`config/config.example.jsonc`](./config/config.example.jsonc). It can be used to change:

- Colors
- Shared corner radius and accent borders (`ui`)
- Workspace number visibility (`workspaceIndicator.showInactive`)
- Floating/tiled toggle and drag/corner snapping (`floatingWindows`)
- Settings window display (`display.settingsScreen`)
- Font families, logo and sizes (`fonts`)
- Super key highlight (`superHighlight.enabled` and `superHighlight.var`)
- Refresh intervals
- Weather location, refresh interval and on/off switch
- Default control-panel view
- Wi-Fi, Bluetooth, file-manager, and fallback text-editor applications
- Wi-Fi and Bluetooth bar right-click actions
- Update manager command
- Power fallback settings
- Device mode (`device.mode`: `auto`, `desktop`, or `mobile`)
- Eco levels
- Wallpaper palette labels
- Watcher sound directory, extension and event sounds
- Keybindings file location (`keybindings.file`)

`config/config.jsonc` is your personal file and is ignored by Git, so your changes
are never overwritten when you update the repository. Copy
[`config/config.example.jsonc`](./config/config.example.jsonc) to `config/config.jsonc` on first
install. After an update, compare your file with `config/config.example.jsonc`, as new
options (such as `superHighlight`) must be added by hand to an existing
`config/config.jsonc`.

Set applications in the `apps` category: `wifi`, `bluetooth`, `fileManager`,
and `textEditor`. The settings button first opens `config/config.jsonc` with the
system's default application and falls back to `apps.textEditor` if that fails.
Set bar right-click actions in `panel.wifi.rightClick` and
`panel.bluetooth.rightClick` to `"toggle"` to enable/disable the connection, or
`"none"` to disable the action. Older configurations using `bar` with
`application` values are still supported.

The device mode is available in the settings panel under **Énergie & perf**.
`auto` detects the chassis and system batteries; choose `mobile` to force mobile
power and brightness controls if automatic detection is incorrect, or `desktop`
to hide them. The selected mode is saved as `device.mode`.

Dolphin is used by default to open the wallpaper folder and the launcher's
custom applications folder. Set `apps.fileManager` to change it. Configure the
wallpaper folder with `wallpaper.directory`; it accepts an absolute path or a
path starting with `~/`. The picker, bar actions, and wallpaper script all use
this directory.

By default, the wallpaper picker reads images from:

```text
~/Pictures/wallpapers
```

Selected wallpapers and generated theme colors are stored under:

```text
~/.cache
```

### Appearance and window settings

The **Style** section of the settings panel offers three shared corner-radius
sizes: **Petit** (`2`), **Moyen** (`4`) and **Grand** (`8`). The selected
number is stored in `ui.cornerRadius` and applied across the interface.
`ui.accentBorders` controls whether component borders use the theme accent.

The settings panel also exposes `display.settingsScreen`, which chooses the
screen for the settings and wallpaper-picker windows. Use `focused`, `primary`,
or a specific output name such as `DP-1`.

### Weather settings

The weather is configured in the `weather` section of `config/config.jsonc`:

```jsonc
"weather": {
    "enabled": true,
    "latitude": 48.8566,
    "longitude": 2.3522,
    "refreshMinutes": 30,
},
```

- `enabled` — set to `false` to hide the weather from the bar.
- `latitude` and `longitude` — your location, in decimal degrees. The default
  is Paris.
- `refreshMinutes` — how often the weather is updated, in minutes. The default
  is 30.

If the section is missing, the weather uses these defaults (Paris, every 30
minutes). Changing the coordinates in `config/config.jsonc` updates the weather
without restarting Quickshell.

Weather data is provided by [Open-Meteo](https://open-meteo.com). Their free
service is meant for non-commercial use and asks for attribution, which is why
the dropdown shows a small "Open-Meteo.com" credit.

### Matugen setup

Matugen extracts a color palette from your wallpaper. After installing Matugen
and confirming that the `matugen` command is available in your `PATH`, create
`~/.config/matugen/config.toml`:

```toml
[config]

[templates.quickshell]
input_path = '~/.config/matugen/templates/colors.json'
output_path = '~/.cache/quickshell-theme-colors.json'
```

Next, create `~/.config/matugen/templates/colors.json` with the colors expected
by Quickshell:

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

Run Matugen to generate colors from a wallpaper, for example:
`matugen image /path/to/wallpaper.jpg`. The theme is written to
`~/.cache/quickshell-theme-colors.json`. The wallpaper tools in this
configuration use Matugen to update the interface colors and Hyprland borders.

### Custom More menu

To customize the More menu, copy `config/CustomMoreMenu.exemple.qml` to
`config/CustomMoreMenu.qml` and edit the copied file. `config/CustomMoreMenu.qml`
is ignored by Git, so your personal customization stays local. If
`config/CustomMoreMenu.qml` does not exist, the custom section is simply
ignored.

---

## TLP profiles, charge limits and Polkit

The quick-settings panel provides three power profiles:

- **Eco**
- **Balanced**
- **Performance**

Selecting a profile closes the panel and runs the corresponding `/usr/bin/tlp`
command through `pkexec`.

A running Polkit authentication agent is therefore required.

Battery charge modes use the same mechanism through `tlp setcharge`.

The configured modes are:

- **Travel** — 0 / 95%
- **Safe** — 75 / 80%

These thresholds are temporary TLP settings and may be replaced when TLP
reapplies its configured battery thresholds.

No passwordless sudoers rule is required.

Make sure that:

- TLP is installed;
- a Polkit authentication agent is running;
- the system allows the authenticated user to run `/usr/bin/tlp`.

The scripts currently expect:

```text
/usr/bin/tlp
/usr/bin/tlp-stat
```

Adjust [`scripts/tlp-power-profile.sh`](./scripts/tlp-power-profile.sh) if they are
installed elsewhere.

The active TLP profile is read with `tlp-stat -s` without elevation.

Charge threshold information is read from the battery's sysfs interface.

If the battery hardware or driver does not support charge thresholds, these
controls will not be available.

---

## Hardware and portability

Some parts of the configuration depend on the hardware exposing specific Linux
interfaces.

### GPU

GPU usage is currently read from AMD-style paths:

```text
/sys/class/drm/card*/device/gpu_busy_percent
```

This may therefore be unavailable on other GPUs or kernels.

### System information

Temperature, battery, brightness, and power information depend on what the
hardware and kernel expose.
In automatic mode, known desktop chassis are detected through SMBIOS; other
machines fall back to battery detection. Desktop mode hides mobile controls.
Forcing mobile mode displays those controls and requires supported hardware and
`brightnessctl`.

### Adapting the configuration

When using this setup on another machine, check:

- `panels/notifications/Notifications.qml`
- `components/action/PowerSlider.qml`
- `scripts/`

Some paths and commands may need to be changed depending on the installation.

Power, logout, reboot, lock, network, Bluetooth, and brightness controls
perform real system actions.

So yes, the buttons actually do things.

---

## Layout

```text
shell.qml
```

Main application entry point.

```text
config/config.example.jsonc
```

Default configuration template. Copy it to `config/config.jsonc` (ignored by Git) to
create your personal configuration.

```text
panels/
```

Bar, launcher, control center, notifications, performance, wallpaper,
OSD, power, and keyboard-shortcut interfaces.

The files are grouped into `apps/`, `controls/`, `desktop/`, `notifications/`,
and `shell/`. The calendar (`Calendar.qml`) and weather dropdowns live in
`apps/`. `panels/apps/` and `panels/controls/` are imported as modules through
their `qmldir` files. The Super key highlight (global shortcut listener) lives
in `panels/shell/Bar.qml`.

```text
services/
```

Shared services used across the shell, such as `WeatherService.qml`,
`PowerService.qml`, `NetworkService.qml` and `PerformanceService.qml`. The
folder is a QML module with its own `qmldir`.

```text
components/
```

Reusable UI components.

The components are grouped into `action/`, `info/`, `notification/`, and
`tooltip/`.

```text
theme/Theme.qml
```

Loads the JSONC configuration and generated wallpaper colors.

```text
scripts/
```

Wallpaper, TLP power-profile, desktop-entry-folder helpers, and desktop-entry
and keyboard-binding parsers.

---

## About the project

This configuration started from a simple idea: bring the different parts of my
desktop together instead of maintaining a collection of separate tools and
scripts.

The goal is not to provide a universal Hyprland setup.

It is simply a desktop environment that I can understand, modify, and adapt
without relying on a large pre-made configuration.

I prefer knowing how things work rather than having something that simply
works.

🇫🇷 C'est une config perso, donc pas forcément la solution la plus élégante. Ça marche, je comprends comment, et je suis zen 🧘

🇬🇧 It's my own setup, so maybe not the most elegant solution. It works, I get how it works, and I'm zen 🧘
