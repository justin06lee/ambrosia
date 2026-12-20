import QtQuick
import Ambrosia

// Shared macOS Customize Toolbar sheet, pixel-matched to macOS 27.3 Golden Gate
// AppKit.framework NSToolbarConfigPanel (615×350 pt default, responsive width/height).
Rectangle {
    id: root

    implicitWidth: 615
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    radius: 16
    color: Theme.dark ? "#2b2b2b" : "#f7f7f7"
    border.width: 1
    border.color: Theme.dark ? "#4a4a4a" : "#dedede"

    property string palettePrompt: "Drag your favorite items into the toolbar..."
    property string defaultSetPrompt: "... or drag the default set into the toolbar."
    property string displayMode: "Icon Only"
    property bool smallSize: false
    property bool showSmallSizeOption: false

    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#f0efef" : "#1c1c1c"
    readonly property color ctrlFill: Theme.dark ? "#3e3d3d" : "#eaeaea"
    readonly property color ctrlPressed: Theme.dark ? "#4c4b4b" : "#dcdcdc"
    readonly property color ctrlInk: Theme.dark ? "#ecebeb" : "#1c1c1c"
    readonly property color boxFill: Theme.dark ? "#333333" : "#f3f3f3"
    readonly property color boxBorder: Theme.dark ? "#3d3c3c" : "#e3e3e3"
    readonly property color dividerColor: Theme.dark ? "#494949" : "#dfdfdf"
    readonly property color checkOffFill: Theme.dark ? "#434242" : "#e9e9e9"
    readonly property color checkOnFill: Theme.dark ? "#127eff" : "#0078fa"
    readonly property color checkOnTick: "#ffffff"

    Text {
        x: 28; y: 17; width: root.width - 56; height: 16
        text: root.palettePrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 28; y: root.height - 187; width: root.width - 56; height: 16
        text: root.defaultSetPrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Default toolbar set well (28 pt inset, 78 pt tall, 17 pt above divider)
    Rectangle {
        x: 28; y: root.height - 156; width: root.width - 56; height: 78; radius: 10
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    // Divider (17 pt above bottom controls)
    Rectangle {
        x: 28; y: root.height - 61.5; width: root.width - 56; height: 1
        color: root.dividerColor
    }

    Text {
        x: 28; y: root.height - 40; width: 37.5; height: 16
        text: "Show"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 69.5; y: root.height - 44; width: 128.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.displayMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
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
        visible: root.showSmallSizeOption
        x: 206; y: root.height - 40; width: 120; height: 16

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
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.smallSize = !root.smallSize }
    }

    // Primary blue Done button (72×24, 28 pt from right, 20 pt from bottom)
    Rectangle {
        x: root.width - 100; y: root.height - 44; width: 72; height: 24; radius: 6
        color: doneMa.pressed ? "#0064d2" : "#007aff"
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: "#ffffff"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
        }
        MouseArea { id: doneMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
