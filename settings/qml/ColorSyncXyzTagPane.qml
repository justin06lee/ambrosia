import QtQuick
import Ambrosia

// ColorSync Utility ICC XYZ Tristimulus Tag inspector pane (XYZTag.nib, 455x290).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 455
    implicitHeight: 290
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string redX: "Label"
    property string redY: "Label"
    property string redZ: "Label"
    property string greenX: "Label"
    property string greenY: "Label"
    property string greenZ: "Label"
    property string blueX: "Label"
    property string blueY: "Label"
    property string blueZ: "Label"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textColor: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left 250x250 CIE chromaticity plot host (matches nib NSView at 25.5, 20)
    Item {
        id: gamutHost
        x: 25.5
        y: 20
        width: 250
        height: 250
    }

    Repeater {
        model: [
            { text: "Red",   y: 20 },
            { text: "Green", y: 100 },
            { text: "Blue",  y: 180 }
        ]

        Text {
            x: 307
            y: modelData.y
            width: 39
            height: 16
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    Repeater {
        model: [
            { axis: "X:", y: 20,  key: "redX" },
            { axis: "Y:", y: 44,  key: "redY" },
            { axis: "Z:", y: 68,  key: "redZ" },
            { axis: "X:", y: 100, key: "greenX" },
            { axis: "Y:", y: 124, key: "greenY" },
            { axis: "Z:", y: 148, key: "greenZ" },
            { axis: "X:", y: 180, key: "blueX" },
            { axis: "Y:", y: 204, key: "blueY" },
            { axis: "Z:", y: 228, key: "blueZ" }
        ]

        Item {
            Text {
                x: 352
                y: modelData.y
                width: 15
                height: 16
                text: modelData.axis
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textColor
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Text {
                x: 375
                y: modelData.y
                width: 64
                height: 16
                text: root[modelData.key]
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textColor
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }
}
