import QtQuick
import Ambrosia 1.0

// Activity Monitor live 3-column LED CPU Usage dock meter matched to macOS 27.3
// Activity Monitor.app/SMCPUUsageDockWindow.nib (128x128).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    // Normalized 0..1 usage per CPU meter bar (3 columns, 10 LED segments each)
    property var levels: [1.0, 1.0, 1.0]

    implicitWidth: 128
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#090909" : "#404040"
    readonly property color wellBorder: dark ? "#0c0b0b" : "#393939"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Repeater {
        model: 3
        delegate: Rectangle {
            required property int index
            x: 20 + index * 30
            y: 16
            width: 28
            height: 96
            radius: 5
            color: root.wellFill
            border.width: 1
            border.color: root.wellBorder

            readonly property real barLevel: root.matchNib
                ? 1.0
                : (index < root.levels.length ? root.levels[index] : 0.0)

            Repeater {
                model: 10
                delegate: Rectangle {
                    required property int index
                    readonly property int fromBottom: 9 - index
                    readonly property bool lit: root.matchNib || (barLevel * 10 > fromBottom)

                    x: 4
                    y: 5 + index * 9
                    width: 20
                    height: 5
                    radius: 2.2
                    visible: lit
                    gradient: Gradient {
                        GradientStop { position: 0.0;  color: "#bce7ff" }
                        GradientStop { position: 0.25; color: "#7fcffb" }
                        GradientStop { position: 0.65; color: "#5eb9f5" }
                        GradientStop { position: 1.0;  color: "#5cb6f4" }
                    }
                }
            }
        }
    }
}
