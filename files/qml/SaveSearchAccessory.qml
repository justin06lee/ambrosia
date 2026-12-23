import QtQuick
import Ambrosia

// Finder Save Smart Folder accessory view, pixel-matched to macOS 27.3
// Finder's NavSaveSearch.nib (135×32 pt).
Rectangle {
    id: root

    implicitWidth: 135
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool addToSidebar: true

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"

    Item {
        x: 10.5; y: 8; width: 118; height: 16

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
                    if (!ctx) return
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
