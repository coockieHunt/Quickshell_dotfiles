import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Qt.labs.folderlistmodel
import "../../components"
import "../../components/action"
import "../../components/tooltip"
import "../../services"
import "../../theme"
import "settings"

PanelWindow {
    id: win

    visible: false

    property real reveal: 0
    readonly property real cardAlpha: 1.0
    readonly property bool navRight: false
    property bool navCollapsed: false

    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 24

    readonly property real screenWidthRatio: 0.78
    readonly property real screenHeightRatio: 0.82
    readonly property int minCardWidth: 600
    readonly property int minCardHeight: 420

    property var controller: null
    required property var wallpaperPicker
    property bool suspendedForWallpaper: false

    property int page: 0
    property int themeSectionIndex: 0
    readonly property var visibleSections: {
        const desktop = hasDesktop
        return visibleSectionsFor(schema.pages[page], desktop)
    }
    readonly property var displayedSections: page === 0 && visibleSections.length > 0
        ? [visibleSections[Math.min(themeSectionIndex, visibleSections.length - 1)]]
        : visibleSections
    readonly property var visiblePages: {
        const desktop = hasDesktop
        const pages = []
        for (let i = 0; i < aboutPageIndex; i++) {
            if (visibleSectionsFor(schema.pages[i], desktop).length > 0)
                pages.push({ index: i, data: schema.pages[i] })
        }
        return pages
    }
    readonly property int aboutPageIndex: schema.pages.length - 1

    property string pendingAction: ""
    property string pendingExternalLink: ""
    readonly property bool confirming: pendingAction !== ""
    readonly property bool dirty: ConfigStore.dirty || keybindings.dirty
    property bool saving: false
    property bool savedKeybindings: false
    property string saveError: ""
    property var pendingReloads: []

    readonly property bool hasDesktop: controller ? !!controller.hasDesktop : false

    onVisibleChanged: {
        revealAnimation.stop()
        reveal = 0
        if (visible)
            revealAnimation.start()
        else
            search.clear()
    }

    NumberAnimation {
        id: revealAnimation
        target: win
        property: "reveal"
        from: 0
        to: 1
        duration: AnimationService.showDuration
        easing.type: Easing.OutCubic
    }

    onVisiblePagesChanged: {
        if (page !== aboutPageIndex && !visiblePages.some(entry => entry.index === page))
            page = visiblePages.length > 0 ? visiblePages[0].index : aboutPageIndex
    }

    ScreenService {
        id: screenService
    }

    function toggle() {
        if (suspendedForWallpaper) {
            wallpaperPicker.visible = false
            return
        }
        if (visible) {
            requestClose()
            return
        }

        Hyprland.refreshMonitors()
        screen = screenService.pickScreen()
        visible = true
    }

    function openWallpaperPicker() {
        suspendedForWallpaper = true
        visible = false
        if (!wallpaperPicker.visible)
            wallpaperPicker.toggle()
    }

    function openPage(pageKey, sourceWindow) {
        const pageIndex = schema.pages.findIndex(entry => entry.key === pageKey)
        if (pageIndex < 0 || (pageIndex !== aboutPageIndex
                && !visiblePages.some(entry => entry.index === pageIndex))) {
            console.warn("Settings page not found or unavailable:", pageKey)
            return false
        }

        if (sourceWindow) {
            if (sourceWindow === wallpaperPicker)
                suspendedForWallpaper = false
            screen = sourceWindow.screen
            sourceWindow.visible = false
        } else if (!visible) {
            Hyprland.refreshMonitors()
            screen = screenService.pickScreen()
        }

        page = pageIndex
        search.clear()
        flick.contentY = 0
        visible = true
        return true
    }

    Connections {
        target: win.wallpaperPicker
        function onSettingsRequested(pageKey) {
            win.openPage(pageKey, win.wallpaperPicker)
        }

        function onVisibleChanged() {
            if (win.suspendedForWallpaper && !win.wallpaperPicker.visible) {
                win.suspendedForWallpaper = false
                win.visible = true
            }
        }
    }

    function requestSave() {
        if (dirty && !saving)
            pendingAction = "save"
    }

    function requestReload() {
        if (saving)
            return
        if (dirty)
            pendingAction = "reload"
        else {
            saveError = ""
            ConfigStore.reload()
            keybindings.reload()
        }
    }

    function requestClose() {
        if (saving)
            return
        if (dirty)
            pendingAction = "close"
        else
            visible = false
    }

    function openExternalLink(link) {
        if (!Qt.openUrlExternally(link))
            console.warn("Opening hibernation documentation failed:", link)
    }

    function requestOpenLink(link) {
        pendingExternalLink = link
        requestClose()
        if (!confirming) {
            pendingExternalLink = ""
            openExternalLink(link)
        }
    }

    function translatedStatus() {
        const status = ConfigStore.status
        const errorPrefix = "Erreur de lecture : "
        return status.startsWith(errorPrefix)
            ? I18n.t("Erreur de lecture : {error}", {
                error: status.slice(errorPrefix.length)
            })
            : I18n.t(status)
    }

    function isVisible(item, desktopAvailable) {
        const cond = item ? item.visibleWhen : undefined
        if (!cond)
            return true

        if (typeof cond === "object" && cond.path)
            return ConfigStore.val(cond.path, undefined) === cond.value
        if (typeof cond !== "string")
            return true

        if (cond.startsWith("@power.")) {
            const propertyName = cond.slice(7)
            const isNegated = propertyName.startsWith("!")
            const key = isNegated ? propertyName.slice(1) : propertyName

            let value
            switch (key) {
            case "hasDesktop":
                value = desktopAvailable === undefined ? win.hasDesktop : desktopAvailable
                break
            default:
                if (!controller) return true
                value = !!controller[key]
            }
            return isNegated ? !value : value
        }

        return true
    }

    function visibleSectionsFor(pageData, desktopAvailable) {
        return (pageData.sections || []).filter(section =>
            isVisible(section, desktopAvailable)
                && (section.fields || []).some(field => isVisible(field, desktopAvailable))
        )
    }

    function pathsInField(field) {
        const paths = []
        if (!field)
            return paths
        if (field.path)
            paths.push(field.path)
        for (const child of field.fields || [])
            paths.push(...pathsInField(child))
        for (const tab of field.tabs || []) {
            for (const path of Object.keys(tab.onSelect || {}))
                paths.push(path)
            for (const element of tab.elements || [])
                paths.push(...pathsInField(element))
        }
        for (const color of field.colors || []) {
            if (color.path)
                paths.push(color.path)
        }
        for (const option of field.options || []) {
            for (const path of Object.keys(option.values || {}))
                paths.push(path)
        }
        return paths
    }

    function reloadsForChanges() {
        const targets = []
        function visit(field) {
            if (field.reload) {
                const modified = field.type === "keybindings" ? keybindings.dirty
                    : pathsInField(field).some(path => ConfigStore.isModified(path))
                if (modified && !targets.includes(field.reload))
                    targets.push(field.reload)
            }
            for (const child of field.fields || [])
                visit(child)
            for (const tab of field.tabs || []) {
                for (const child of tab.elements || [])
                    visit(child)
            }
        }
        for (const pageData of schema.pages) {
            for (const section of pageData.sections || []) {
                for (const field of section.fields || [])
                    visit(field)
            }
        }
        return targets
    }

    function saveChanges() {
        saveError = ""
        if (keybindings.dirty && ConfigStore.isModified("macros.file")) {
            saveError = I18n.t("Enregistre le chemin du fichier avant de modifier ses raccourcis.")
            return
        }
        if (keybindings.invalid) {
            saveError = I18n.t("Un raccourci est vide ou contient des caractères interdits.")
            return
        }
        pendingReloads = reloadsForChanges()
        for (const target of pendingReloads) {
            if (target !== "hyprland" && target !== "quickshell") {
                saveError = I18n.t("Rechargement inconnu : {target}", { target: target })
                console.warn(saveError)
                return
            }
        }
        saving = true
        savedKeybindings = false
        if (keybindings.dirty)
            keybindings.save()
        else if (ConfigStore.dirty)
            ConfigStore.save()
        else
            finishSaving()
    }

    function finishSaving() {
        if (pendingReloads.includes("hyprland")) {
            hyprReload.startPending = true
            hyprReload.running = true
        } else {
            finishReloads()
        }
    }

    function finishReloads() {
        saving = false
        if (pendingReloads.includes("quickshell"))
            Quickshell.reload(true)
        pendingReloads = []
    }

    SettingsKeybindingStore {
        id: keybindings
        onSaveSucceeded: {
            win.savedKeybindings = true
            if (ConfigStore.dirty)
                ConfigStore.save()
            else
                win.finishSaving()
        }
        onSaveError: error => {
            win.saving = false
            win.saveError = error
        }
    }

    Connections {
        target: ConfigStore
        function onSaveSucceeded() {
            if (win.saving)
                win.finishSaving()
        }
        function onSaveError(error) {
            if (win.saving) {
                win.saving = false
                win.saveError = I18n.t("Impossible d'enregistrer la configuration : {error}", { error: error })
                if (win.savedKeybindings)
                    win.saveError += " " + I18n.t("Les raccourcis ont été enregistrés ; recharge Hyprland manuellement.")
            }
        }
    }

    Process {
        id: hyprReload
        property bool startPending: false
        command: ["hyprctl", "reload"]
        stdout: StdioCollector { id: hyprReloadOutput }
        stderr: StdioCollector { id: hyprReloadError }
        onStarted: startPending = false
        onRunningChanged: {
            if (!running && startPending) {
                startPending = false
                win.saving = false
                win.saveError = I18n.t("Impossible de recharger Hyprland.")
                console.warn("Unable to start hyprctl reload")
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 || exitStatus !== 0 || hyprReloadOutput.text.trim() !== "ok") {
                win.saving = false
                win.saveError = I18n.t("Impossible de recharger Hyprland.")
                console.warn("hyprctl reload failed:", exitCode, exitStatus,
                             hyprReloadOutput.text, hyprReloadError.text)
            } else {
                win.finishReloads()
            }
        }
    }

    function pageModified(pageData) {
        if (pageData.key === "keybindings" && keybindings.dirty)
            return true
        for (const section of (pageData.sections || [])) {
            for (const field of (section.fields || [])) {
                for (const path of pathsInField(field)) {
                    if (ConfigStore.isModified(path))
                        return true
                }
            }
        }
        return false
    }

    function sectionModified(section) {
        for (const field of (section.fields || [])) {
            if (field.type === "keybindings" && keybindings.dirty)
                return true
            for (const path of pathsInField(field)) {
                if (ConfigStore.isModified(path))
                    return true
            }
        }
        return false
    }

    function openSearchResult(result) {
        const pageData = schema.pages[result.pageIndex]
        const sections = visibleSectionsFor(pageData, hasDesktop)
        const sectionIndex = sections.indexOf(pageData.sections[result.sectionIndex])
        if (sectionIndex < 0) {
            console.warn("Search result section is no longer visible:", result.label)
            return
        }

        if (result.pageIndex === 0)
            themeSectionIndex = sectionIndex
        page = result.pageIndex
        Qt.callLater(() => {
            const sectionItem = sectionsRepeater.itemAt(result.pageIndex === 0 ? 0 : sectionIndex)
            const fieldItem = sectionItem ? sectionItem.fieldAt(result.fieldIndex) : null
            if (!fieldItem) {
                console.warn("Unable to locate search result:", result.label)
                return
            }
            if (result.tabIndex >= 0)
                fieldItem.revealTab(result.tabIndex)
            for (let i = 0; i < sectionsRepeater.count; i++) {
                const item = sectionsRepeater.itemAt(i)
                if (item)
                    item.layoutFields()
            }
            content.forceLayout()
            const y = fieldItem.mapToItem(content, 0, 0).y
            flick.contentY = Math.max(0, Math.min(y - win.s4,
                flick.contentHeight - flick.height))
        })
    }


    screen: Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-config"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    FolderListModel {
        id: languageFiles
        folder: Qt.resolvedUrl("../../lang/")
        nameFilters: ["*.json"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    SettingsSchema {
        id: schema
        languageOptions: {
            const options = []
            for (let i = 0; i < languageFiles.count; i++) {
                const fileName = languageFiles.get(i, "fileName")
                options.push({
                    label: fileName.slice(0, -".json".length),
                    value: fileName.slice(0, -".json".length)
                })
            }
            return options.sort((a, b) => a.value.localeCompare(b.value))
        }
    }

    IpcHandler {
        target: "config"

        function toggle(): void {
            win.toggle()
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: search.expanded ? search.clear() : win.requestClose()
    }

    Shortcut {
        sequence: "Ctrl+F"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: search.focusInput()
    }

    Shortcut {
        sequences: ["Ctrl+Return", "Ctrl+Enter"]
        enabled: win.visible && win.dirty && !win.confirming && !win.saving
        onActivated: win.requestSave()
    }

    Shortcut {
        sequence: "Ctrl+R"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: win.requestReload()
    }

    Shortcut {
        sequence: "Ctrl+B"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: win.navCollapsed = !win.navCollapsed
    }

    Shortcut {
        sequence: "Ctrl+PgDown"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: win.page = Math.min(win.page + 1, schema.pages.length - 1)
    }

    Shortcut {
        sequence: "Ctrl+PgUp"
        enabled: win.visible && !win.confirming && !win.saving
        onActivated: win.page = Math.max(win.page - 1, 0)
    }

    onPageChanged: {
        flick.contentY = 0
        search.clear()
    }

    ModalBackdrop {
        anchors.fill: parent
        shown: win.visible
        showHint: false
        onDismissed: if (!win.confirming && !win.saving) win.requestClose()
    }

    Rectangle {
        id: card
        enabled: !win.saving

        anchors.centerIn: parent
        width: Math.min(
            win.width - win.s5 * 2,
            Math.max(win.minCardWidth, win.width * win.screenWidthRatio)
        )
        height: Math.min(
            win.height - win.s5 * 2,
            Math.max(win.minCardHeight, win.height * win.screenHeightRatio)
        )

        radius: Theme.cornerRadius
        color: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, win.cardAlpha)
        clip: true
        transform: Translate {
            y: -(1 - win.reveal) * (win.height + card.height) / 2
        }

        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: sidebar

            readonly property int expandedContentWidth: {
                let maxRowWidth = 140
                for (let i = 0; i < topNavRepeater.count; i++) {
                    const item = topNavRepeater.itemAt(i)
                    if (item && item.preferredWidth > maxRowWidth)
                        maxRowWidth = item.preferredWidth
                }
                const headerWidth = !win.navCollapsed
                    ? win.s4 + navLogo.width + win.s2 + navTitleText.implicitWidth + win.s3
                    : 0
                const aboutWidth = !win.navCollapsed
                    ? win.s3 + Theme.iconSize + win.s3 + aboutTitleText.implicitWidth + win.s2 + aboutVersionText.implicitWidth + win.s3
                    : 0
                return Math.max(200, maxRowWidth + win.s2 * 2, headerWidth, aboutWidth + win.s2 * 2)
            }

            x: win.navRight ? card.width - width : 0
            y: 0
            width: win.navCollapsed ? 56 : expandedContentWidth
            height: card.height
            color: Theme.componentSurface

            Behavior on width {
                NumberAnimation {
                    duration: AnimationService.duration(150)
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                anchors {
                    top: parent.top
                    bottom: parent.bottom
                    right: win.navRight ? undefined : parent.right
                    left: win.navRight ? parent.left : undefined
                }

                width: 1
                color: Theme.componentBorder
                opacity: 0.15
            }

            Item {
                id: navHeader

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

                height: 56

                Image {
                    id: navLogo
                    visible: false

                    anchors {
                        left: win.navCollapsed ? undefined : parent.left
                        leftMargin: win.navCollapsed ? 0 : win.s4
                        horizontalCenter: win.navCollapsed ? parent.horizontalCenter : undefined
                        verticalCenter: parent.verticalCenter
                    }

                    width: 32
                    height: 32
                    source: "../../src/svg/logo.svg"
                    fillMode: Image.PreserveAspectFit
                }

                Rectangle {
                    id: navLogoColor
                    anchors.fill: navLogo
                    color: Theme.accent
                    visible: false
                }

                MultiEffect {
                    anchors.fill: navLogo
                    source: navLogoColor
                    maskEnabled: true
                    maskSource: navLogo
                }

                Text {
                    id: navTitleText
                    visible: !win.navCollapsed

                    anchors {
                        left: navLogo.right
                        leftMargin: win.s2
                        verticalCenter: parent.verticalCenter
                    }

                    text: I18n.t("Paramètres")
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 4
                    font.bold: true
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }

                    height: 1
                    color: Theme.componentBorder
                    opacity: 0.15
                }
            }

            Column {
                id: topNav

                anchors {
                    top: navHeader.bottom
                    left: parent.left
                    right: parent.right
                    topMargin: win.s2
                    leftMargin: win.s2
                    rightMargin: win.s2
                }

                spacing: win.s1

                Repeater {
                    id: topNavRepeater
                    model: win.visiblePages

                    delegate: Item {
                        id: navCell

                        required property var modelData

                        readonly property int pageIndex: modelData.index
                        readonly property var pageData: modelData.data
                        readonly property bool selected: win.page === pageIndex
                        readonly property bool modified: win.pageModified(pageData)
                        readonly property real preferredWidth: win.s3 + Theme.iconSize + win.s3
                            + navLabelText.implicitWidth + win.s3
                            + (modified ? 8 + win.s3 : 0)

                        width: topNav.width
                        height: 36

                        Rectangle {
                            id: navItem

                            anchors.fill: parent
                            radius: Theme.cornerRadius

                            color: navCell.selected
                                   ? Theme.accent
                                   : (navMouse.containsMouse
                                      ? Theme.buttonHover
                                      : "transparent")

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                width: implicitWidth
                                x: win.navCollapsed ? (parent.width - width) / 2
                                    : win.s3 + (navCell.modified ? 8 + win.s3 : 0)
                                spacing: win.s3

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: navCell.pageData.icon || "tune"
                                    color: navCell.selected
                                           ? Theme.textOnAccent
                                           : Theme.text
                                    font.family: Theme.iconFont
                                    font.pixelSize: Theme.iconSize
                                }

                                Text {
                                    id: navLabelText
                                    visible: !win.navCollapsed
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: navCell.pageData.name
                                    color: navCell.selected
                                           ? Theme.textOnAccent
                                           : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize
                                    font.bold: navCell.selected
                                }
                            }

                            Rectangle {
                                visible: navCell.modified
                                width: 8
                                height: 8
                                radius: 4
                                color: navCell.selected
                                       ? Theme.textOnAccent
                                       : Theme.accent
                                x: win.navCollapsed ? parent.width - width - 3 : win.s3
                                y: win.navCollapsed ? 3 : (parent.height - height) / 2
                            }

                            PopupTooltip {
                                anchorItem: navItem
                                title: navCell.pageData.name
                                icon: navCell.pageData.icon || "tune"
                                shown: win.navCollapsed && navMouse.containsMouse
                            }

                            MouseArea {
                                id: navMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    search.clear()
                                    win.page = navCell.pageIndex
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: aboutCell.top
                    leftMargin: win.s4
                    rightMargin: win.s4
                    bottomMargin: win.s2
                }

                height: 1
                color: Theme.componentBorder
                opacity: 0.3
            }

            Item {
                id: aboutCell

                anchors {
                    bottom: parent.bottom
                    left: parent.left
                    right: parent.right
                    bottomMargin: win.s2
                    leftMargin: win.s2
                    rightMargin: win.s2
                }

                height: 36
                readonly property bool selected: win.page === win.aboutPageIndex

                Rectangle {
                    id: aboutNav

                    anchors.fill: parent
                    radius: Theme.cornerRadius

                    color: aboutCell.selected
                           ? Theme.accent
                           : (aboutMouse.containsMouse
                              ? Theme.buttonHover
                              : "transparent")

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        width: implicitWidth
                        x: win.navCollapsed ? (parent.width - width) / 2 : win.s3
                        spacing: win.s3

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: schema.pages[win.aboutPageIndex].icon || "info"
                            color: aboutCell.selected
                                   ? Theme.textOnAccent
                                   : Theme.text
                            font.family: Theme.iconFont
                            font.pixelSize: Theme.iconSize
                        }

                        Text {
                            id: aboutTitleText
                            visible: !win.navCollapsed
                            anchors.verticalCenter: parent.verticalCenter
                            text: schema.pages[win.aboutPageIndex].name
                            color: aboutCell.selected
                                   ? Theme.textOnAccent
                                   : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: aboutCell.selected
                        }

                        Text {
                            id: aboutVersionText
                            visible: !win.navCollapsed
                            anchors.verticalCenter: parent.verticalCenter
                            text: "v" + (schema.appVersion || "")
                            color: aboutCell.selected
                                   ? Theme.textOnAccent
                                   : Theme.text
                            opacity: 0.5
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                        }
                    }

                    PopupTooltip {
                        anchorItem: aboutNav
                        title: schema.pages[win.aboutPageIndex].name
                        icon: schema.pages[win.aboutPageIndex].icon || "info"
                        shown: win.navCollapsed && aboutMouse.containsMouse
                    }

                    MouseArea {
                        id: aboutMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            search.clear()
                            win.page = win.aboutPageIndex
                        }
                    }
                }
            }
        }

        Item {
            id: header

            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                top: parent.top
            }

            height: 56

            Text {
                readonly property real leftLimit: collapseBtn.x + collapseBtn.width + win.s2
                readonly property real rightLimit: header.width - search.inputWidth - win.s4 - win.s2
                width: Math.max(0, Math.min(implicitWidth, rightLimit - leftLimit))
                x: Math.max(leftLimit, Math.min((header.width - width) / 2, rightLimit - width))
                anchors.verticalCenter: parent.verticalCenter

                text: schema.pages[win.page].name
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 6
                font.bold: true
            }

            Rectangle {
                id: collapseBtn

                width: 32
                height: 32
                radius: Theme.cornerRadius
                color: collapseMouse.containsMouse
                       ? Theme.buttonHover
                       : "transparent"

                anchors {
                    left: parent.left
                    leftMargin: win.s2
                    verticalCenter: parent.verticalCenter
                }

                Text {
                    anchors.centerIn: parent
                    text: win.navCollapsed
                          ? (win.navRight ? "chevron_left" : "chevron_right")
                          : (win.navRight ? "chevron_right" : "chevron_left")
                    color: Theme.text
                    font.family: Theme.iconFont
                    font.pixelSize: Theme.iconSize
                }

                PopupTooltip {
                    anchorItem: collapseBtn
                    text: win.navCollapsed
                          ? I18n.t("Déplier (Ctrl+B)")
                          : I18n.t("Replier (Ctrl+B)")
                    shown: collapseMouse.containsMouse
                }

                MouseArea {
                    id: collapseMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.navCollapsed = !win.navCollapsed
                }
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                height: 1
                color: Theme.componentBorder
                opacity: 0.15
            }
        }

        SettingsSearch {
            id: search

            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                top: header.top
            }
            height: searching ? Math.max(header.height, footer.y - y) : header.height
            pages: win.visiblePages
            itemVisible: item => win.isVisible(item)
            maxContentWidth: win.width * 0.6
            onResultSelected: result => win.openSearchResult(result)
        }

        Item {
            id: themeTabsContainer

            visible: !search.searching && win.page === 0 && win.visibleSections.length > 1
            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                top: header.bottom
            }
            height: visible ? 52 : 0

            TabBar {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
                width: Math.min(
                    themeTabsContainer.width - win.s5 * 2,
                    win.width * 0.6
                )
                height: 40
                tabs: win.visibleSections.length > 0
                    ? win.visibleSections.map(section => ({
                        label: section.tabLabel || section.title,
                        modified: win.sectionModified(section)
                    }))
                    : [{ label: "" }]
                selectedIndex: win.visibleSections.length > 0
                    ? Math.min(
                        win.themeSectionIndex,
                        win.visibleSections.length - 1
                    )
                    : 0
                onSelected: index => win.themeSectionIndex = index
            }
        }

        Flickable {
            id: flick

            visible: !search.searching
            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                top: themeTabsContainer.visible
                     ? themeTabsContainer.bottom : header.bottom
                bottom: footer.top
            }

            contentWidth: width
            contentHeight: content.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            Column {
                id: content

                width: Math.min(
                    flick.width - win.s5 * 2,
                    win.width * 0.6
                )

                x: (flick.width - width) / 2

                topPadding: win.s4
                bottomPadding: win.s5
                spacing: win.s4

                WarningMessage {
                    width: parent.width
                    visible: !!schema.pages[win.page].warning
                    message: schema.pages[win.page].warning || ""
                }

                Repeater {
                    id: sectionsRepeater
                    model: win.displayedSections

                    delegate: Rectangle {
                        id: sec

                        required property var modelData

                        function fieldAt(index) {
                            return fieldsRepeater.itemAt(index)
                        }

                        function layoutFields() {
                            secColumn.forceLayout()
                        }

                        width: content.width
                        height: secColumn.height + win.s4 * 2
                        radius: Theme.cornerRadius

                        color: Qt.rgba(
                            Theme.componentSurface.r,
                            Theme.componentSurface.g,
                            Theme.componentSurface.b,
                            0.5
                        )

                        border.width: 1
                        border.color: Qt.rgba(
                            Theme.componentBorder.r,
                            Theme.componentBorder.g,
                            Theme.componentBorder.b,
                            0.25
                        )

                        Column {
                            id: secColumn

                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: win.s4
                            }

                            spacing: win.s3

                            Column {
                                width: parent.width
                                spacing: win.s1

                                Text {
                                    text: sec.modelData.title
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize + 1
                                    font.bold: true
                                }

                                Text {
                                    visible: !!sec.modelData.description
                                    width: parent.width
                                    text: sec.modelData.description || ""
                                    wrapMode: Text.WordWrap
                                    lineHeight: 1.3
                                    color: Theme.text
                                    opacity: 0.6
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 1
                                }
                            }

                            WarningMessage {
                                width: parent.width
                                visible: !!sec.modelData.warning
                                message: sec.modelData.warning || ""
                                link: sec.modelData.warningLink || ""
                                onLinkActivated: link => win.requestOpenLink(link)
                            }

                            Repeater {
                                id: fieldsRepeater
                                model: sec.modelData.fields

                                delegate: SettingsField {
                                    required property var modelData

                                    visible: win.isVisible(modelData)

                                    width: secColumn.width
                                    field: modelData
                                    audioService: win.controller ? win.controller.audioService : null
                                    keybindingStore: keybindings
                                    onActionTriggered: action => {
                                        if (action === "testNotification") {
                                            NotificationService.notify("testNotification")
                                        } else if (action === "resetCustomThemeColors") {
                                            ConfigStore.resetCustomThemeColors()
                                        } else if (action === "openWallpaperPicker") {
                                            win.openWallpaperPicker()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Loader {
                    width: content.width
                    active: win.page === win.aboutPageIndex
                    sourceComponent: aboutPageComponent
                }
            }
        }

        Component {
            id: aboutPageComponent
            AboutPage {
                width: content.width
                appVersion: schema.appVersion
                repoUrl: schema.repoUrl
                authorName: schema.authorName
            }
        }

        Rectangle {
            id: footer

            anchors {
                left: win.navRight ? parent.left : sidebar.right
                right: win.navRight ? sidebar.left : parent.right
                bottom: parent.bottom
            }

            height: 56
            color: Qt.rgba(
                Theme.componentSurface.r,
                Theme.componentSurface.g,
                Theme.componentSurface.b,
                0.45
            )

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }

                height: 1
                color: Theme.componentBorder
                opacity: 0.15
            }

            Text {
                id: closeHint

                anchors {
                    left: parent.left
                    leftMargin: win.s4
                    verticalCenter: parent.verticalCenter
                }

                text: I18n.t("Échap · Fermer")
                color: Theme.text
                opacity: 0.5
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
            }

            Text {
                anchors {
                    left: closeHint.right
                    leftMargin: win.s5
                    right: buttonsRow.left
                    rightMargin: win.s4
                    verticalCenter: parent.verticalCenter
                }

                text: win.saveError !== "" ? win.saveError
                      : win.dirty ? "●  " + (keybindings.dirty && !ConfigStore.dirty
                          ? I18n.t("Modifications non enregistrées") : win.translatedStatus())
                      : win.translatedStatus()
                elide: Text.ElideRight
                color: win.dirty || win.saveError !== "" ? Theme.accent : Theme.text
                opacity: win.dirty || win.saveError !== "" ? 1 : 0.7
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            Row {
                id: buttonsRow

                anchors {
                    right: parent.right
                    rightMargin: win.s4
                    verticalCenter: parent.verticalCenter
                }

                spacing: Theme.spacing

                TextButton {
                    text: I18n.t("Recharger")
                    keycap: "Ctrl+R"
                    paddingH: Theme.margin * 0.8
                    paddingV: 4
                    contentHeight: 30
                    onClicked: win.requestReload()
                }

                TextButton {
                    text: I18n.t("Enregistrer")
                    keycap: I18n.t("Ctrl+Entrée")
                    highlighted: true
                    enabled: win.dirty
                    paddingH: Theme.margin * 0.8
                    paddingV: 4
                    contentHeight: 30
                    onClicked: win.requestSave()
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            z: 10
            radius: card.radius
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(
                Theme.componentBorder.r,
                Theme.componentBorder.g,
                Theme.componentBorder.b,
                0.6
            )
        }

        ConfirmDialog {
            id: confirmDialog

            opened: win.confirming
            destructive: win.pendingAction !== "save"

            title: win.pendingAction === "save"
                   ? I18n.t("Enregistrer la configuration ?")
                   : win.pendingAction === "close"
                     ? "Quitter sans enregistrer ?"
                     : I18n.t("Recharger la configuration ?")

            message: win.pendingAction === "save"
                     ? I18n.t("Les modifications seront écrites dans le fichier et appliquées en direct.")
                     : I18n.t("Les modifications non enregistrées seront perdues.")

            warningMessage: {
                if (win.pendingAction !== "save")
                    return ""
                const reloads = win.reloadsForChanges()
                const warnings = []
                if (reloads.includes("hyprland"))
                    warnings.push(I18n.t("Hyprland sera rechargé."))
                if (reloads.includes("quickshell"))
                    warnings.push(I18n.t("Quickshell sera rechargé."))
                return warnings.join("\n")
            }

            cancelText: I18n.t("Annuler")

            confirmText: win.pendingAction === "save"
                         ? I18n.t("Enregistrer")
                         : win.pendingAction === "close"
                           ? "Quitter"
                           : I18n.t("Recharger")

            onConfirmed: {
                const action = win.pendingAction
                win.pendingAction = ""

                if (action === "save") {
                    win.saveChanges()
                } else if (action === "reload") {
                    win.saveError = ""
                    ConfigStore.reload()
                    keybindings.reload()
                } else if (action === "close") {
                    win.saveError = ""
                    ConfigStore.reload()
                    keybindings.reload()
                    win.visible = false
                    if (win.pendingExternalLink !== "") {
                        const link = win.pendingExternalLink
                        win.pendingExternalLink = ""
                        win.openExternalLink(link)
                    }
                }
            }

            onCancelled: {
                win.pendingAction = ""
                win.pendingExternalLink = ""
            }
        }
    }
}
