import QtQuick

QtObject {
    id: validator

    function isNonEmptyString(value) {
        return typeof value === "string" && value.trim() !== ""
    }

    function isHexColor(value) {
        return typeof value === "string"
            && /^#?[0-9a-fA-F]{6}$/.test(value)
    }

    function intInRange(value, min, max) {
        return Number.isInteger(value) && value >= min && value <= max
    }

    function pathOk(value) {
        return isNonEmptyString(value)
            && (value.startsWith("/") || value.startsWith("~/"))
    }

    function validateUi(ui) {
        return ui
            && intInRange(ui.cornerRadius, 0, 8)
            && typeof ui.accentBorders === "boolean"
            && (ui.barStyle === undefined
                || ["islands", "full"].includes(ui.barStyle))
            && (ui.barLayout === undefined
                || ["expanded", "compact"].includes(ui.barLayout))
            && (ui.barScreens === undefined
                || (typeof ui.barScreens === "string"
                    && (ui.barScreens === "primary" || ui.barScreens === "all"
                        || /^[A-Za-z0-9\-_.]+$/.test(ui.barScreens))))
    }

    function validateDisplay(display) {
        return !display
            || display.settingsScreen === undefined
            || isNonEmptyString(display.settingsScreen)
    }

    function validateControlPanel(controlPanel) {
        return !controlPanel
            || (typeof controlPanel === "object"
                && !Array.isArray(controlPanel)
                && (controlPanel.defaultMode === undefined
                    || ["performance", "both", "control", "notifications"]
                        .includes(controlPanel.defaultMode))
                && (controlPanel.blueLightScheduleEnabled === undefined
                    || typeof controlPanel.blueLightScheduleEnabled === "boolean")
                && (controlPanel.blueLightActivationTime === undefined
                    || (typeof controlPanel.blueLightActivationTime === "string"
                        && /^([01]\d|2[0-3]):([0-5]\d)$/
                            .test(controlPanel.blueLightActivationTime)))
                && (controlPanel.blueLightDeactivationTime === undefined
                    || (typeof controlPanel.blueLightDeactivationTime === "string"
                        && /^([01]\d|2[0-3]):([0-5]\d)$/
                            .test(controlPanel.blueLightDeactivationTime))))
    }

    function validateDevice(device) {
        return !device
            || (typeof device === "object"
                && (device.mode === undefined
                    || ["auto", "desktop", "mobile"].includes(device.mode)))
    }

    function validateHiddenWindows(hiddenWindows) {
        return hiddenWindows === undefined
            || (hiddenWindows !== null
                && typeof hiddenWindows === "object"
                && !Array.isArray(hiddenWindows)
                && (hiddenWindows.workspaceId === undefined
                    || intInRange(hiddenWindows.workspaceId, 1, 2147483647)))
    }

    function validateLauncher(launcher) {
        const validPrefix = prefix =>
            prefix === undefined
                || (typeof prefix === "string"
                    && prefix.length === 1
                    && !/\s/.test(prefix))
        const prefixes = [
            launcher?.webPrefix ?? "?",
            launcher?.termPrefix ?? ">",
            launcher?.calcPrefix ?? "="
        ]
        if (launcher?.emojiPrefix !== undefined)
            prefixes.push(launcher.emojiPrefix)

        return !launcher
            || (isNonEmptyString(launcher.searchUrl)
                && /^https?:\/\/\S*\{query\}\S*$/i.test(launcher.searchUrl)
                && validPrefix(launcher.webPrefix)
                && validPrefix(launcher.termPrefix)
                && validPrefix(launcher.calcPrefix)
                && validPrefix(launcher.emojiPrefix)
                && (launcher.detailsByDefault === undefined
                    || typeof launcher.detailsByDefault === "boolean")
                && (launcher.floatingSizePercent === undefined
                    || intInRange(launcher.floatingSizePercent, 20, 100))
                && new Set(prefixes).size === prefixes.length)
    }

    function validateWeather(weather) {
        return !weather
            || (typeof weather.enabled === "boolean"
                && Number.isFinite(weather.latitude)
                && weather.latitude >= -90
                && weather.latitude <= 90
                && Number.isFinite(weather.longitude)
                && weather.longitude >= -180
                && weather.longitude <= 180
                && intInRange(weather.refreshMinutes, 1, 1440))
    }

    function validateWatchers(watchers) {
        return !watchers
            || (typeof watchers === "object"
                && watchers !== null
                && !Array.isArray(watchers)
                && isNonEmptyString(watchers.soundDir)
                && isNonEmptyString(watchers.soundExt)
                && watchers.sounds
                && typeof watchers.sounds === "object"
                && Object.keys(watchers.sounds).every(
                    key => typeof watchers.sounds[key] === "string"
                )
                && (watchers.autoLockEnabled === undefined
                    || typeof watchers.autoLockEnabled === "boolean")
                && (watchers.autoLockTimeoutMinutes === undefined
                    || intInRange(
                        watchers.autoLockTimeoutMinutes,
                        1,
                        2147483647
                    ))
                && (watchers.lockScreenParticlesEnabled === undefined
                    || typeof watchers.lockScreenParticlesEnabled === "boolean")
                && (watchers.autoSleepEnabled === undefined
                    || typeof watchers.autoSleepEnabled === "boolean")
                && (watchers.autoSleepTimeoutMinutes === undefined
                    || intInRange(
                        watchers.autoSleepTimeoutMinutes,
                        1,
                        2147483647
                    ))
                && (watchers.autoSleepAction === undefined
                    || ["suspend", "hibernate"].includes(watchers.autoSleepAction)))
    }

    function validatePanel(panel) {
        return !panel
            || (panel.wifi
                && panel.bluetooth
                && (panel.wifi.rightClick === undefined
                    || ["toggle", "none"].includes(panel.wifi.rightClick))
                && (panel.bluetooth.rightClick === undefined
                    || ["toggle", "none"].includes(panel.bluetooth.rightClick))
                && (panel.sound === undefined
                    || (panel.sound !== null
                        && typeof panel.sound === "object"
                        && !Array.isArray(panel.sound)
                        && (panel.sound.rightClick === undefined
                            || ["toggle", "none"].includes(panel.sound.rightClick)))))
    }

    function validateNotifications(notifications) {
        return !notifications
            || (typeof notifications === "object"
                && !Array.isArray(notifications)
                && (notifications.position === undefined
                    || [
                        "top-left", "center", "top-right",
                        "bottom-left", "bottom-right"
                    ].includes(notifications.position))
                && (notifications.margin === undefined
                    || intInRange(notifications.margin, 0, 100))
                && (notifications.compact_notify === undefined
                    || typeof notifications.compact_notify === "boolean"))
    }

    function validateApps(apps) {
        return !apps
            || ["wifi", "bluetooth", "fileManager"].every(
                key => isNonEmptyString(apps[key])
            )
            && (apps.sound === undefined || typeof apps.sound === "string")
            && (apps.terminal === undefined
                || isNonEmptyString(apps.terminal))
    }

    function validateWallpaper(wallpaper) {
        return !wallpaper
            || (pathOk(wallpaper.directory)
                && (wallpaper.randomOnStartup === undefined
                    || typeof wallpaper.randomOnStartup === "boolean")
                && (wallpaper.matugenScheme === undefined
                    || [
                        "scheme-vibrant",
                        "scheme-expressive",
                        "scheme-fidelity",
                        "scheme-content",
                        "scheme-tonal-spot",
                        "scheme-fruit-salad",
                        "scheme-rainbow",
                        "scheme-neutral",
                        "scheme-monochrome",
                        "scheme-smart"
                    ].includes(wallpaper.matugenScheme)))
    }

    function validateKeybindings(keybindings) {
        return !keybindings || pathOk(keybindings.file)
    }

    function validateChargeModes(modes) {
        if (!modes)
            return false

        return ["deplacement", "safe"].every(mode => {
            const limits = modes[mode]
            return limits
                && intInRange(limits.start, 0, 100)
                && intInRange(limits.stop, 0, 100)
                && limits.start < limits.stop
        })
    }

    function validatePowerProfile(pp, defaultModes) {
        const modes = pp?.tlpChargeModes || defaultModes

        return pp
            && typeof pp.batteryFallbackEnabled === "boolean"
            && intInRange(pp.batteryFallbackThresholdPercent, 1, 100)
            && ["eco", "balanced"].includes(pp.batteryFallbackProfile)
            && (pp.criticalBatteryActionEnabled === undefined
                || typeof pp.criticalBatteryActionEnabled === "boolean")
            && (pp.criticalBatteryThresholdPercent === undefined
                || intInRange(pp.criticalBatteryThresholdPercent, 1, 100))
            && (pp.criticalBatteryAction === undefined
                || ["hibernate", "poweroff"].includes(pp.criticalBatteryAction))
            && typeof pp.reduceBrightnessInEco === "boolean"
            && validateChargeModes(modes)
    }

    function validatePerformance(performance) {
        return performance
            && intInRange(performance.statsRefreshSeconds, 1, 60)
            && intInRange(performance.processRefreshSeconds, 5, 300)
            && intInRange(performance.temperatureRefreshSeconds, 5, 300)
    }

    function validateEco(eco) {
        const keys = [
            "ecoVolume", "ecoBrightness",
            "normalVolume", "normalBrightness"
        ]

        return eco
            && keys.every(key =>
                Number.isFinite(eco[key])
                && eco[key] >= 0
                && eco[key] <= 100
            )
    }

    function validateFonts(fonts) {
        const keys = ["text", "mono", "icons", "brand", "logo"]

        return !fonts
            || (keys.every(key =>
                    fonts[key] === undefined || isNonEmptyString(fonts[key])
                )
                && (fonts.textSize === undefined
                    || intInRange(fonts.textSize, 8, 32))
                && (fonts.iconSize === undefined
                    || intInRange(fonts.iconSize, 8, 48)))
    }

    function validateLabels(labels) {
        const keys = [
            "background", "surface",
            "primary", "secondary", "tertiary"
        ]

        return labels
            && keys.every(key => isNonEmptyString(labels[key]))
    }

    function validateMacros(macros) {
        return !macros || pathOk(macros.file)
    }

    function validateRecording(recording) {
        return recording === undefined
            || (recording !== null && typeof recording === "object"
                && !Array.isArray(recording)
                && (recording.directory === undefined || pathOk(recording.directory))
                && (recording.format === undefined || ["mp4", "mkv", "webm"].includes(recording.format))
                && (recording.systemAudio === undefined || typeof recording.systemAudio === "boolean")
                && (recording.microphone === undefined || typeof recording.microphone === "boolean"))
    }

    function validateScreenshot(screenshot) {
        return screenshot === undefined
            || (screenshot !== null && typeof screenshot === "object"
                && !Array.isArray(screenshot)
                && (screenshot.directory === undefined || screenshot.directory === ""
                    || pathOk(screenshot.directory)))
    }

    function validate(config, defaults) {
        return validateUi(config.ui)
            && validateDisplay(config.display)
            && validateControlPanel(config.controlPanel)
            && validateDevice(config.device)
            && validateHiddenWindows(config.hiddenWindows)
            && validateLauncher(config.launcher)
            && validateWeather(config.weather)
            && validateWatchers(config.watchers)
            && validatePanel(config.panel || config.bar)
            && validateNotifications(config.notifications)
            && validateApps(config.apps)
            && validateWallpaper(config.wallpaper)
            && validateKeybindings(config.keybindings)
            && validateMacros(config.macros)
            && validateScreenshot(config.screenshot)
            && validateRecording(config.recording)
            && validatePowerProfile(config.powerProfile, defaults.tlpChargeModes)
            && validatePerformance(config.performance)
            && validateEco(config.eco)
            && validateFonts(config.fonts)
            && validateLabels(config.wallpaperPaletteLabels)
    }
}
