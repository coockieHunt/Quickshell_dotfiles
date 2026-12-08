import QtQuick
import "."

Item {
    id: root

    required property var tabs
    property int selectedIndex: 0

    signal selected(int index)

    SegmentedControl {
        anchors.fill: parent
        height: parent.height
        options: root.tabs
        selectedIndex: root.selectedIndex
        onSelected: index => root.selected(index)
    }
}
