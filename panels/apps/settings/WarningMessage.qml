import QtQuick
import "../../../theme"

Rectangle {
    id: root

    property string message: ""
    property string link: ""

    signal linkActivated(string link)

    height: warningColumn.height + 24
    radius: Theme.cornerRadius
    color: Qt.rgba(Theme.warning.r, Theme.warning.g, Theme.warning.b, 0.12)
    border.width: 1
    border.color: Theme.warning

    Column {
        id: warningColumn
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: 12
        }
        spacing: 4

        Text {
            width: parent.width
            text: root.message
            color: Theme.warning
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            wrapMode: Text.WordWrap
        }

        Text {
            visible: root.link !== ""
            width: parent.width
            text: "<a href=\"" + root.link + "\">"
                + I18n.t("Documentation sur l’hibernation") + "</a>"
            textFormat: Text.RichText
            color: Theme.warning
            linkColor: Theme.warning
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            wrapMode: Text.WordWrap
            onLinkActivated: link => root.linkActivated(link)
        }
    }
}
