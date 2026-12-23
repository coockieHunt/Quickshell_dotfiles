import QtQuick
import QtQuick.Controls
import "../../../components/action"
import "../../../services"
import "../../../theme"

Item {
    id: root

    required property var pages
    required property var itemVisible
    required property real maxContentWidth
    property alias text: searchInput.text
    property bool expanded: false
    readonly property real inputWidth: searchBox.width
        + (shortcutHint.visible ? shortcutHint.width + 8 : 0)
    readonly property bool searching: searchInput.text.trim().length > 0
    readonly property var results: findResults()

    signal resultSelected(var result)

    function clear() {
        searchInput.clear()
        searchInput.focus = false
        expanded = false
    }

    function focusInput() {
        expanded = true
        searchInput.forceActiveFocus()
    }

    function normalized(value) {
        return String(value || "").toLowerCase().normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
    }

    function findResults() {
        const words = normalized(searchInput.text).trim().split(/\s+/)
        if (!searching)
            return []

        const matches = []
        function add(page, section, sectionIndex, fieldIndex, tabIndex, label, path, tabLabel) {
            if (!label)
                return
            const breadcrumb = [page.data.name, section.title, tabLabel]
                .filter(part => !!part).join(" › ")
            const haystack = root.normalized([breadcrumb, label, path].join(" "))
            if (words.every(word => haystack.indexOf(word) !== -1)) {
                matches.push({
                    pageIndex: page.index,
                    sectionIndex: sectionIndex,
                    fieldIndex: fieldIndex,
                    tabIndex: tabIndex,
                    label: label,
                    breadcrumb: breadcrumb
                })
            }
        }

        for (const page of pages) {
            const sections = page.data.sections || []
            for (let s = 0; s < sections.length; s++) {
                const section = sections[s]
                if (!itemVisible(section))
                    continue
                const fields = section.fields || []
                for (let i = 0; i < fields.length; i++) {
                    const field = fields[i]
                    if (!itemVisible(field) || field.type === "separator")
                        continue
                    if (field.type === "timePair") {
                        for (const child of field.fields || [])
                            add(page, section, s, i, -1, child.label, child.path, "")
                    }
                    if (field.type !== "tabs") {
                        add(page, section, s, i, -1, field.label || field.buttonLabel,
                            field.path, "")
                        continue
                    }
                    for (let t = 0; t < (field.tabs || []).length; t++) {
                        const tab = field.tabs[t]
                        for (const element of tab.elements || []) {
                            if (!itemVisible(element))
                                continue
                            if (element.type === "colorGrid") {
                                for (const color of element.colors || [])
                                    add(page, section, s, i, t, color.label, color.path, tab.label)
                            } else if (element.type === "themeCards") {
                                for (const option of element.options || [])
                                    add(page, section, s, i, t, option.label, "", tab.label)
                            } else if (element.type !== "separator") {
                                add(page, section, s, i, t,
                                    element.label || element.buttonLabel
                                        || (element.type === "wallpaperPalette" ? tab.label : ""),
                                    element.path, tab.label)
                            }
                        }
                    }
                }
            }
        }
        return matches
    }

    function selectResult(result) {
        root.resultSelected(result)
        root.clear()
    }

    Row {
        id: shortcutHint

        visible: !root.expanded
        anchors.right: searchBox.left
        anchors.rightMargin: 8
        anchors.verticalCenter: searchBox.verticalCenter
        spacing: 4

        KeyCap { keyText: "Ctrl"; height: 22 }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "+"
            color: Theme.text
            opacity: 0.6
            font.family: Theme.monoFont
            font.pixelSize: Theme.fontSize - 2
        }

        KeyCap { keyText: "F"; height: 22 }
    }

    Rectangle {
        id: searchBox

        width: root.expanded ? Math.max(36, Math.min(280, root.width * 0.4)) : 36
        height: 36
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.top: parent.top
        anchors.topMargin: 10
        radius: Theme.cornerRadius
        color: Theme.componentSurface
        border.width: 1
        border.color: searchInput.activeFocus ? Theme.accent : Theme.componentBorder
        clip: true

        Behavior on width {
            NumberAnimation { duration: AnimationService.duration(150) }
        }

        Text {
            id: searchIcon
            anchors.left: parent.left
            anchors.leftMargin: root.expanded ? 10 : (parent.width - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            text: "search"
            color: Theme.text
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                onClicked: root.focusInput()
                ToolTip.visible: containsMouse && !root.expanded
                ToolTip.text: I18n.t("Rechercher dans les paramètres") + " (Ctrl+F)"
            }
        }

        TextInput {
            id: searchInput

            visible: root.expanded
            anchors.left: searchIcon.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8 + clearButton.width
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.textOnAccent
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            selectByMouse: true
            clip: true
            onActiveFocusChanged: if (!activeFocus && !root.searching) root.expanded = false
            onAccepted: if (root.results.length > 0) root.selectResult(root.results[0])

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: searchInput.text.length === 0
                text: I18n.t("Rechercher dans les paramètres")
                color: Theme.text
                opacity: 0.5
                font: searchInput.font
                elide: Text.ElideRight
            }
        }

        Item {
            id: clearButton
            width: searchInput.text.length > 0 ? 32 : 0
            height: parent.height
            anchors.right: parent.right

            Text {
                anchors.centerIn: parent
                visible: searchInput.text.length > 0
                text: "close"
                color: Theme.text
                font.family: Theme.iconFont
                font.pixelSize: Theme.iconSize
            }

            MouseArea {
                anchors.fill: parent
                enabled: searchInput.text.length > 0
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    searchInput.clear()
                    searchInput.forceActiveFocus()
                }
            }
        }
    }

    ListView {
        id: resultList
        visible: root.searching
        anchors.top: searchBox.bottom
        anchors.topMargin: 18
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, Math.min(parent.width - 48, root.maxContentWidth))
        clip: true
        spacing: 4
        boundsBehavior: Flickable.StopAtBounds
        model: root.results

        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        delegate: Rectangle {
            required property var modelData
            width: resultList.width
            height: 60
            radius: Theme.cornerRadius
            color: resultMouse.containsMouse ? Theme.buttonHover : Theme.componentSurface

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 12
                spacing: 3

                Text {
                    width: parent.width
                    text: modelData.label
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: modelData.breadcrumb
                    color: Theme.text
                    opacity: 0.6
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    elide: Text.ElideRight
                }
            }

            MouseArea {
                id: resultMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectResult(modelData)
            }
        }
    }

    Text {
        visible: root.searching && root.results.length === 0
        anchors.top: searchBox.bottom
        anchors.topMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        text: I18n.t("Aucun paramètre trouvé")
        color: Theme.text
        opacity: 0.6
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
