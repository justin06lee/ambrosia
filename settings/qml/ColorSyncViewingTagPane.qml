import QtQuick
import Ambrosia

// ColorSync Utility ICC Viewing Conditions Tag inspector pane (ViewTag.nib, 455x223).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 455
    implicitHeight: 223
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string illuminantX: "Label"
    property string illuminantY: "Label"
    property string illuminantZ: "Label"
    property string surroundX: "Label"
    property string surroundY: "Label"
    property string surroundZ: "Label"
    property string illuminantType: "Label"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textColor: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Repeater {
        model: [
            { text: "Illuminant:",      y: 20 },
            { text: "Surround:",        y: 100 },
            { text: "Illuminant type:", y: 180 }
        ]

        Text {
            x: 118
            y: modelData.y
            width: 95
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
            { axis: "X:", y: 20,  key: "illuminantX" },
            { axis: "Y:", y: 44,  key: "illuminantY" },
            { axis: "Z:", y: 68,  key: "illuminantZ" },
            { axis: "X:", y: 100, key: "surroundX" },
            { axis: "Y:", y: 124, key: "surroundY" },
            { axis: "Z:", y: 148, key: "surroundZ" }
        ]

        Item {
            Text {
                x: 219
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
                x: 242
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

    Text {
        x: 242
        y: 180
        width: 120
        height: 16
        text: root.illuminantType
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
