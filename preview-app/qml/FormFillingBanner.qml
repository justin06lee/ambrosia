import QtQuick
import Ambrosia

// PDF Form Filling Coaching Banner, pixel-matched to macOS 27.3 Preview's
// PVFormFillingCoachingBanner.nib (width × 31 pt).
Rectangle {
    id: banner

    property bool dark: Theme.dark
    property bool activeControls: true
    signal autoFillRequested()
    signal dismissed()

    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color labelInk: dark ? "#dadada" : "#515151"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color closeInk: dark ? "#989797" : "#8c8c8c"

    width: 1024
    height: 31
    color: dark ? "#242222" : "#ffffff"

    // Leading coaching prompt (NSTextField x=8 + 2pt = 10, y=8.5, h=14)
    Text {
        x: 10
        y: 8.5
        height: 14
        text: "AutoFill can assist with filling out this form."
        color: banner.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Small "AutoFill Form" button (x = width - 123, y = 5.5, w = 89.5, h = 20, radius = 5)
    Rectangle {
        x: banner.width - 123
        y: 5.5
        width: 89.5
        height: 20
        radius: 5
        color: fillArea.pressed ? banner.ctrlPressed : banner.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -0.5
            anchors.verticalCenterOffset: 0.5
            text: "AutoFill Form"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: fillArea
            anchors.fill: parent
            onClicked: banner.autoFillRequested()
        }
    }

    // Dismiss (×) button (x = width - 22, y = 10, 10×10 glyph)
    Item {
        x: banner.width - 23.5
        y: 8.5
        width: 14
        height: 13

        Canvas {
            x: 1.5
            y: 2.0
            width: 10
            height: 10
            property color ink: banner.closeInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.15;
                c.lineCap = "round";
                c.beginPath();
                c.moveTo(0.9, 0.9);
                c.lineTo(9.1, 9.1);
                c.moveTo(9.1, 0.9);
                c.lineTo(0.9, 9.1);
                c.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: banner.dismissed()
        }
    }
}
