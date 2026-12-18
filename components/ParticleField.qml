pragma ComponentBehavior: Bound
import QtQuick
import "../services"
import "../theme"

Item {
    id: root

    property int particleCount: 24
    property color particleColor: Theme.accent
    readonly property int gridSize: 48

    Repeater {
        model: root.visible && AnimationService.showDuration > 0
            ? root.particleCount : 0

        Item {
            id: mote

            required property int index
            readonly property int kind: index % 3
            readonly property bool isStreak: kind === 2
            readonly property real baseX: Math.random()
            readonly property real startP: Math.random()
            readonly property real flickerRate: 40 + Math.random() * 60
            readonly property real maxOpacity:
                (isStreak ? 0.22 : 0.14) + Math.random() * 0.20
            readonly property real cycle: isStreak
                ? 12000 + Math.random() * 10000
                : 26000 + Math.random() * 22000
            readonly property color tint:
                kind === 1 ? "white" : root.particleColor

            property real p: startP

            width: kind === 1 ? 9 : isStreak ? 1 : 3
            height: kind === 1 ? 9 : isStreak ? 22 : 3
            x: Math.round(baseX * root.width / root.gridSize) * root.gridSize
            y: Math.round(root.height + height - p * (root.height + height * 2))
            opacity: maxOpacity * Math.sin(p * Math.PI)
                * (kind === 0 ? 0.65 + 0.35 * Math.sin(p * flickerRate) : 1)

            Rectangle {
                anchors.fill: parent
                visible: mote.kind === 0
                color: mote.tint
            }

            Rectangle {
                visible: mote.kind === 1
                anchors.centerIn: parent
                width: parent.width
                height: 1
                color: mote.tint
            }

            Rectangle {
                visible: mote.kind === 1
                anchors.centerIn: parent
                width: 1
                height: parent.height
                color: mote.tint
            }

            Rectangle {
                anchors.fill: parent
                visible: mote.isStreak
                gradient: Gradient {
                    GradientStop { position: 0.0; color: mote.tint }
                    GradientStop {
                        position: 1.0
                        color: Qt.rgba(mote.tint.r, mote.tint.g, mote.tint.b, 0)
                    }
                }
            }

            SequentialAnimation {
                running: root.visible

                NumberAnimation {
                    target: mote; property: "p"; to: 1
                    duration: AnimationService.duration(
                        mote.cycle * (1 - mote.startP)
                    )
                }

                SequentialAnimation {
                    loops: Animation.Infinite
                    NumberAnimation {
                        target: mote; property: "p"
                        from: 0; to: 1
                        duration: AnimationService.duration(mote.cycle)
                    }
                }
            }
        }
    }
}
