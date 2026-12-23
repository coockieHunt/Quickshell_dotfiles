import QtQuick
import "../../../components/action"
import "../../../components/tooltip"
import "../../../theme"

Item {
    id: root

    property string icon: ""
    property string title: ""
    property bool stateKnown: false
    property bool stateEnabled: false
    property bool networkConnected: false
    property bool networkStateKnown: false
    property string detail: ""
    property string emptyDetail: ""
    property bool showWiredStatus: false
    property bool wiredStateKnown: false
    property bool wiredConnected: false
    property int signalPercent: -1
    property int dbm: 0
    property var devices: []

    property var networkWindow: null

    signal clicked()
    signal rightClicked()

    width: Theme.buttonSize
    height: Theme.buttonSize

    BarButton {
        id: button
        anchors.fill: parent
        label: root.icon
        onClicked: {
            if (root.networkWindow && typeof root.networkWindow.toggle === "function") {
                root.networkWindow.toggle()
            } else {
                root.clicked()
            }
        }
        onRightClicked: root.rightClicked()
    }

    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        width: 7
        height: 7
        radius: width / 2
        color: Theme.accent
        visible: root.networkConnected
        border.width: 1
        border.color: Theme.componentBackground
        z: 1
    }

    ConnectivityTooltip {
        anchorItem: button
        shown: button.hovered
        title: root.title
        icon: root.icon
        status: root.showWiredStatus
            ? (!root.networkStateKnown
                ? I18n.t("Lecture…")
                : root.networkConnected ? I18n.t("Connecté") : I18n.t("Non connecté"))
            : (!root.stateKnown ? I18n.t("Lecture…") : root.stateEnabled ? I18n.t("Activé") : I18n.t("Désactivé"))
        detail: !root.showWiredStatus && (!root.stateKnown || !root.stateEnabled)
            ? ""
            : root.detail || root.emptyDetail
        showWiredStatus: root.showWiredStatus
        wiredStateKnown: root.wiredStateKnown
        wiredConnected: root.wiredConnected
        signalPercent: root.showWiredStatus || (root.stateKnown && root.stateEnabled)
            ? root.signalPercent : -1
        dbm: root.dbm
        devices: root.stateKnown && root.stateEnabled ? root.devices : []
    }
}