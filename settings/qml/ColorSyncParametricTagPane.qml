import QtQuick
import Ambrosia

// ColorSync Utility ICC Parametric Curve Tag inspector pane (ParaTag.nib, 508x340).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 508
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string typeLabel: "Parametric Type: %d"
    property string formulaLine1: "%@"
    property string formulaLine2: "%@"
    property string formulaLine3: "%@"
    property string gammaValue: ""
    property string paramA: ""
    property string paramB: ""
    property string paramC: ""
    property string paramD: ""
    property string paramE: ""
    property string paramF: ""

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textColor: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left 300x300 parametric tone-curve plot host (matches nib NSView at 22.5, 20)
    Item {
        id: curveHost
        x: 22.5
        y: 20
        width: 300
        height: 300
    }

    Text {
        x: 351
        y: 20
        width: 119.5
        height: 15
        text: root.typeLabel
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 353
        y: 43
        width: 137
        height: 15
        text: root.formulaLine1
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 353
        y: 50
        width: 137
        height: 15
        text: root.formulaLine2
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 353
        y: 57
        width: 137
        height: 15
        text: root.formulaLine3
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { label: "Gamma:", lx: 351.0, lw: 49.0, y: 102, key: "gammaValue" },
            { label: "a:",     lx: 387.5, lw: 12.5, y: 125, key: "paramA" },
            { label: "b:",     lx: 387.0, lw: 13.0, y: 148, key: "paramB" },
            { label: "c:",     lx: 387.5, lw: 12.5, y: 171, key: "paramC" },
            { label: "d:",     lx: 387.0, lw: 13.0, y: 194, key: "paramD" },
            { label: "e:",     lx: 387.5, lw: 12.5, y: 217, key: "paramE" },
            { label: "f:",     lx: 390.0, lw: 10.0, y: 240, key: "paramF" }
        ]

        Item {
            Text {
                x: modelData.lx
                y: modelData.y
                width: modelData.lw
                height: 15
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                color: root.textColor
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            TextInput {
                x: 406
                y: modelData.y
                width: 84
                height: 15
                text: root[modelData.key]
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                color: root.textColor
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
                onTextEdited: root[modelData.key] = text
            }
        }
    }
}
