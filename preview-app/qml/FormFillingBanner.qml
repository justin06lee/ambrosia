import QtQuick
import Ambrosia

// PDF Form Filling Coaching Banner, pixel-matched to macOS 26 Preview's
// PVFormFillingCoachingBanner.nib (width × 31 pt).
Rectangle {
    id: banner

    property bool activeControls: true
    signal autoFillRequested()
    signal dismissed()

    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"
    readonly property color closeInk: Theme.dark ? "#949494" : "#7a7a7a"

    width: 1024
    height: 31
    color: Theme.dark ? "#1e1e1e" : "#ececec"

    // Leading coaching prompt (NSTextField x=8 + 2pt = 10, y=8.5, h=14)
    Text {
        x: 10
        y: 8.5
        height: 14
        text: "AutoFill can assist with filling out this form."
        color: banner.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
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
            text: "AutoFill Form"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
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
            y: 1.5
            width: 10
            height: 10
            property color ink: banner.closeInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.25;
                c.lineCap = "round";
                c.beginPath();
                c.moveTo(0.8, 0.8);
                c.lineTo(9.2, 9.2);
                c.moveTo(9.2, 0.8);
                c.lineTo(0.8, 9.2);
                c.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: banner.dismissed()
        }
    }
}
