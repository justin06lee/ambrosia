import QtQuick
import Ambrosia

// Finder Save Smart Folder accessory view, pixel-matched to macOS 27.3
// Finder's NavSaveSearch.nib (131×30 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 131
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool addToSidebar: true

    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? Theme.accent.bg : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Item {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 6; width: 118; height: 16

        Rectangle {
            anchors.left: parent.left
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
            anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
            text: qsTr("Add To Sidebar")
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addToSidebar = !root.addToSidebar }
    }
}
