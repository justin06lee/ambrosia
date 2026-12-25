import QtQuick
import Ambrosia

// Finder Choose Application Open-panel accessory view, pixel-matched to macOS 27.3
// Finder's NavChooseApp.nib (321×89 pt).
Rectangle {
    id: root

    implicitWidth: 321
    implicitHeight: 89
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string filterLabel: "Recommended Applications"
    property bool showAlwaysOpenWith: true
    property bool alwaysOpenWith: true
    property string noteText: ""

    signal filterClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? Theme.accent.bg : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    Text {
        x: 20; y: 9.5; width: 50; height: 16
        text: "Enable:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 78.5; y: 9; width: 217; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: root.filterLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d")
                if (!c) return
                c.clearRect(0, 0, width, height)
                c.strokeStyle = ink
                c.lineWidth = 1.45
                c.lineCap = "round"
                c.lineJoin = "round"
                c.beginPath()
                c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0)
                c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4)
                c.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.filterClicked() }
    }

    Item {
        visible: root.showAlwaysOpenWith
        x: 94.5; y: 41; width: 140; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.alwaysOpenWith ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.alwaysOpenWith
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
            x: 22; y: 0.5; height: 16
            text: "Always Open With"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysOpenWith = !root.alwaysOpenWith }
    }

    Text {
        visible: root.noteText.length > 0
        x: 98; y: 67; width: 200; height: 14
        text: root.noteText
        color: root.dark ? "#9c9c9c" : "#6c6c6c"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
}
