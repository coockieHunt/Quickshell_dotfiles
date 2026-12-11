import QtQuick

QtObject {
    id: applet

    property string prefix: ""
    property string query: ""

    property string label: ""
    property string badge: ""
    property string placeholder: ""
    property string footerHint: ""
    property bool monoInput: false
    property var shortcutKeys: []

    property string message: ""
    property string subMessage: ""
    property bool emphasized: false
    property bool monoMessage: false

    readonly property string trimmedQuery: query.trim()
    readonly property bool hasQuery: trimmedQuery.length > 0

    signal closeRequested()

    function submit() {}

    function handleShortcut(key) { return false }
    function handleNavigation(key, columns) { return false }
}
