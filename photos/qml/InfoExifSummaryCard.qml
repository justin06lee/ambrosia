import QtQuick
import Ambrosia

// Photos Inspector EXIF camera/lens/exposure summary card, pixel-matched to
// macOS 27.3 Photos' IPXInfoSummaryContainerView.nib (260×104 pt).
Rectangle {
    id: root

    implicitWidth: 260
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string cameraModel: "Canon EOS 5D Mark III"
    property string lensModel: "Canon EF 24-70mm f/2.8L"
    property string secondaryLens: "Secondary Lens Info"
    property string megapixels: "12 MP"
    property string dimensions: "3072 x 2048"
    property string fileSize: "9.4 MB"
    property string codec: "H.264"
    property string iso: "ISO 160000"
    property string focalLength: "2000mm"
    property string evBias: "+1 ev"
    property string aperture: "f999.9"
    property string shutter: "1/100000"

    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    // Rounded card (x=0, y=10, w=260, h=87, r=10)
    Rectangle {
        x: 0; y: 10; width: root.width; height: 87; radius: 10
        color: root.cardFill

        Text { x: 5; y: 7.5; width: 217; height: 15; text: root.cameraModel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering }
        Text { x: 5; y: 25; width: 250; height: 16; text: root.lensModel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering }
        Text { x: 5; y: 42; width: 250; height: 16; text: root.secondaryLens; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering }

        // Row 4: MP / Dimensions / FileSize / Codec (y=57.5 inside card = 67.5 root)
        Text { x: 5; y: 57.5; width: 42; height: 15; text: root.megapixels; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 60; y: 57.5; width: 80; height: 15; text: root.dimensions; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 152.5; y: 57.5; width: 48; height: 15; text: root.fileSize; textFormat: Text.PlainText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 213; y: 57.5; width: 42; height: 15; text: root.codec; textFormat: Text.PlainText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }

        // Row 5: ISO / Focal / EV / Aperture / Shutter (y=69.5 inside card = 79.5 root, 10pt)
        Text { x: 5; y: 69.5; width: 61; height: 14; text: root.iso; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 10 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 69.5; y: 69.5; width: 51.5; height: 14; text: root.focalLength; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 10 }); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 125.5; y: 69.5; width: 33.5; height: 14; text: root.evBias; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 10 }); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 163.5; y: 69.5; width: 40; height: 14; text: root.aperture; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 10 }); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Text { x: 208; y: 69.5; width: 47; height: 14; text: root.shutter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 10 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    }
}
