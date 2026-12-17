import QtQuick
import Ambrosia

// Finder Save Smart Folder accessory view, pixel-matched to macOS 26
// Finder's NavSaveSearch.nib (131×30 pt).
Rectangle {
    id: root

    implicitWidth: 131
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool addToSidebar: false

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    Item {
        x: 10; y: 6; width: 118; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.addToSidebar ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: root.addToSidebar
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: "Add To Sidebar"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addToSidebar = !root.addToSidebar }
    }
}
