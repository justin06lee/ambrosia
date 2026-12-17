import QtQuick
import Ambrosia

// Console Filters Bar, pixel-matched to macOS 26
// Console.app FiltersBarViewController.nib (735×23 pt).
Rectangle {
    id: root

    implicitWidth: 735
    implicitHeight: 23
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal overflowClicked()
    signal saveClicked()

    // Left overflow circle-ellipsis icon (33×20 frame at 10,1.5)
    Item {
        x: 10; y: 1.5; width: 33; height: 20
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                var ink = Theme.dark ? "#9e9e9e" : "#666666"
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.arc(16.5, 10, 6.2, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = ink
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(16.5 + i * 3.0, 10, 0.9, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.overflowClicked() }
    }

    // Inline recessed "Save" button (688,4 38×16; subtle border at y=5.5..17)
    Rectangle {
        x: 687; y: 5; width: 40; height: 13; radius: 3
        color: "transparent"
        border.width: 1
        border.color: Theme.dark ? "#282828" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1
            text: "Save"
            color: Theme.dark ? "#d8d8d8" : "#222222"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked() }
    }
}
