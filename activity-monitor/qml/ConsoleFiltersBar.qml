import QtQuick
import Ambrosia

// Console Filters Bar, pixel-matched to macOS 27.3
// Console.app FiltersBarViewController.nib (735×23 pt).
Rectangle {
    id: root

    implicitWidth: 735
    implicitHeight: 23
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal overflowClicked()
    signal saveClicked()

    // Left overflow circle-ellipsis icon (33×20 frame at 10,1.5)
    Item {
        x: 10; y: 1.5; width: 33; height: 20
        Canvas {
            id: overflowIcon
            anchors.fill: parent
            property color ink: root.dark ? "#9e9e9e" : "#7e7e7e"
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.1
                ctx.beginPath()
                ctx.arc(16.5, 10, 4.9, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = ink
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(16.5 + i * 2.4, 10, 0.75, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.overflowClicked() }
    }

    // Inline recessed "Save" button (687,5 40×13)
    Rectangle {
        x: 687; y: 5; width: 40; height: 13; radius: 3
        color: "transparent"
        border.width: 1
        border.color: root.dark ? "#343232" : "#f5f5f5"
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "Save"
            color: root.dark ? "#d0d0d0" : "#444444"
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked() }
    }
}
