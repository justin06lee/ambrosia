import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AppKit.framework NSTextTouchBarItems.nib (297x24).
// Four-segment paragraph alignment bar (left, center, right, justified) with 72pt segments.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property int selectedAlignment: -1

    implicitWidth: 297
    implicitHeight: 24

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color segSelected: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 4.5
        y: 0
        width: 288
        height: 24
        radius: 6
        color: root.ctrlBg

        Rectangle {
            visible: root.selectedAlignment >= 0 && root.selectedAlignment < 4
            x: Math.max(0, root.selectedAlignment) * 72
            y: 0
            width: 72
            height: 24
            radius: 6
            color: root.segSelected
        }

        Repeater {
            model: [1, 2, 3]
            Rectangle {
                visible: root.selectedAlignment !== modelData && root.selectedAlignment !== (modelData - 1)
                x: modelData * 72
                y: 5.5
                width: 1
                height: 13
                color: root.segDivider
            }
        }

        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = ink
                var widths = [
                    [13, 8, 13, 8],
                    [13, 8, 13, 8],
                    [13, 8, 13, 8],
                    [13, 13, 13, 13]
                ]
                var ys = [6.4, 9.7, 13.0, 16.3]
                for (var s = 0; s < 4; s++) {
                    var cx = s * 72 + 36
                    for (var l = 0; l < 4; l++) {
                        var lw = widths[s][l]
                        var lx = cx - 6.5
                        if (s === 1) lx = cx - lw / 2.0
                        else if (s === 2) lx = cx + 6.5 - lw
                        ctx.fillRect(lx, ys[l], lw, 1.1)
                    }
                }
            }
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 4
                Item {
                    width: 72
                    height: 24
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedAlignment = index
                    }
                }
            }
        }
    }
}
