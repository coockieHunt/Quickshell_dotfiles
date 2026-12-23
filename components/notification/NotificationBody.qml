import QtQuick
import "../../theme"

Item {
    id: root

    required property var notification
    property int maximumLineCount: 4
    property int textPixelSize: Theme.fontSize - 1
    property real textOpacity: 0.8

    readonly property string colorHex: {
        if (notification.appName !== I18n.t("Sélecteur de couleur"))
            return ""
        const body = String(notification.body || "").trim()
        return /^#[0-9a-f]{6}$/i.test(body) ? body.toUpperCase() : ""
    }

    implicitHeight: bodyContent.implicitHeight

    Column {
        id: bodyContent

        width: parent.width
        spacing: Theme.spacing / 2

        SafeMarkdownText {
            width: parent.width
            visible: root.colorHex === ""
            sourceText: String(root.notification.body || "")
            color: Theme.text
            opacity: root.textOpacity
            font.family: Theme.fontFamily
            font.pixelSize: root.textPixelSize
            wrapMode: Text.Wrap
            maximumLineCount: root.maximumLineCount
            elide: Text.ElideRight
        }

        Row {
            visible: root.colorHex !== ""
            spacing: Theme.spacing

            Rectangle {
                width: 30
                height: 26
                radius: Theme.cornerRadius
                color: root.colorHex
                border.width: 1
                border.color: Theme.componentBorder
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.colorHex
                color: Theme.text
                font.family: Theme.monoFont
                font.pixelSize: root.textPixelSize
            }
        }
    }
}
