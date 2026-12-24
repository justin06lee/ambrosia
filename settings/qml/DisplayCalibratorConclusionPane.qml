import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string profileName: "Calibrated Profile"
    property string nativeGamma: "0.00"
    property string targetGamma: "0.00"
    property string redX: "0.000"
    property string redY: "0.000"
    property string greenX: "0.000"
    property string greenY: "0.000"
    property string blueX: "0.000"
    property string blueY: "0.000"
    property string nativeWpX: "0.000"
    property string nativeWpY: "0.000"
    property string nativeWpK: "0000"
    property string targetWpK: "0000"

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 21
        width: 380
        text: "A new calibrated display profile has been created and set to be the\ncurrent profile for this display."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 63
        width: 384
        text: "You can change the current profile for this display by using the Displays\npane of System Settings or the Devices pane of ColorSync Utility."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
    }

    Text {
        x: 24
        y: 125
        text: "Profile Summary:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Row 0: Name
    Text {
        x: 20; y: 148; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 148
        text: root.profileName
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Row 1: Native Gamma
    Text {
        x: 20; y: 164; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Native Gamma:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 164
        text: root.nativeGamma
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Row 2: Target Gamma
    Text {
        x: 20; y: 178; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Target Gamma:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 178
        text: root.targetGamma
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Row 3: Chromaticities / x / y
    Text {
        x: 20; y: 193; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Chromaticities"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 193; width: 30
        horizontalAlignment: Text.AlignHCenter
        text: "x"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 192; y: 193; width: 30
        horizontalAlignment: Text.AlignHCenter
        text: "y"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Row 4: Red Phosphor
    Text {
        x: 20; y: 210; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Red Phosphor:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 210; text: root.redX
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }
    Text {
        x: 192; y: 210; text: root.redY
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }

    // Row 5: Green Phosphor
    Text {
        x: 20; y: 224; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Green Phosphor:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 224; text: root.greenX
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }
    Text {
        x: 192; y: 224; text: root.greenY
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }

    // Row 6: Blue Phosphor
    Text {
        x: 20; y: 238; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Blue Phosphor:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 238; text: root.blueX
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }
    Text {
        x: 192; y: 238; text: root.blueY
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }

    // Row 7: Native White Point
    Text {
        x: 20; y: 252; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Native White Point:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 252; text: root.nativeWpX
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }
    Text {
        x: 192; y: 252; text: root.nativeWpY
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }
    Text {
        x: 231; y: 252; text: root.nativeWpK
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }

    // Row 8: Target White Point
    Text {
        x: 20; y: 268; width: 125
        horizontalAlignment: Text.AlignRight
        text: "Target White Point:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
    Text {
        x: 154; y: 268; text: root.targetWpK
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); font.features: ({ "tnum": 1 }); renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 300
        width: 380
        horizontalAlignment: Text.AlignRight
        text: "To quit the calibrator, click the Done button."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
}
