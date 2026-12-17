import QtQuick
import Ambrosia

// Shared macOS Customize Toolbar sheet, pixel-matched to macOS 26
// AppKit.framework NSToolbarConfigPanel.nib (615×350 pt).
Rectangle {
    id: root

    implicitWidth: 615
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string palettePrompt: "Drag your favorite items into the toolbar…"
    property string defaultSetPrompt: "… or drag the default set into the toolbar."
    property string displayMode: "Icon and Text"
    property bool smallSize: false

    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color dividerColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    Text {
        x: 28; y: 17; width: 559; height: 16
        text: root.palettePrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 28; y: 163; width: 559; height: 16
        text: root.defaultSetPrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Default toolbar set well
    Rectangle {
        x: 28; y: 195; width: 559; height: 78; radius: 10
        color: root.boxFill
    }

    Rectangle { x: 28; y: 288.5; width: 559; height: 1; color: root.dividerColor }

    Text {
        x: 28; y: 310; width: 37.5; height: 16
        text: "Show"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 69.5; y: 306; width: 128.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.displayMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    Item {
        x: 206; y: 310; width: 120; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.smallSize ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.smallSize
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
            text: "Use small size"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.smallSize = !root.smallSize }
    }

    Rectangle {
        x: 515; y: 306; width: 72; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
