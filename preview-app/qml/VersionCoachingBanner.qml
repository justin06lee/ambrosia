import QtQuick
import Ambrosia

// Version coaching banner, pixel-matched to macOS 27.3 Preview's
// PVLatestCoachingBanner.nib (1029×31 pt) and
// PVOriginalVersionCoachingBanner.nib (1024×31 pt).
Rectangle {
    id: banner

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool newerVersion: true
    property string headingText: newerVersion
        ? "A newer version of this document is available."
        : "An older version of this document is available."
    property string detailText: newerVersion
        ? "Last modified %@ at %@"
        : "Received from %@, %@"
    signal openClicked()
    signal dismissClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color detailInk: dark ? "#dadada" : "#515151"
    readonly property color iconInk: dark ? "#a8a8a8" : "#919191"
    readonly property color closeInk: dark ? "#989797" : "#8c8c8c"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    width: newerVersion ? 1029 : 1024
    height: 31
    color: ground

    // History clock icon (9, 7, 17×17) shown for newerVersion
    Canvas {
        x: 9
        y: 7
        width: 17
        height: 17
        visible: banner.newerVersion
        property color ink: banner.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.strokeStyle = ink;
            c.fillStyle = ink;
            c.lineWidth = 1.3;
            c.lineCap = "round";
            c.lineJoin = "round";
            // Outer circular arc with gap at 9-10 o'clock
            c.beginPath();
            c.arc(9.0, 8.5, 5.9, -Math.PI * 0.88, Math.PI * 0.88, false);
            c.stroke();
            // Compact counter-clockwise arrowhead
            c.beginPath();
            c.moveTo(1.2, 6.8);
            c.lineTo(3.4, 9.2);
            c.lineTo(5.1, 6.8);
            c.closePath();
            c.fill();
            // Clock hands
            c.beginPath();
            c.moveTo(9.0, 4.9);
            c.lineTo(9.0, 8.7);
            c.lineTo(11.4, 10.1);
            c.stroke();
        }
    }

    // Bold 13pt heading
    Text {
        x: banner.newerVersion ? 35.5 : 10
        y: 8
        height: 16
        text: banner.headingText
        color: banner.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Secondary 11pt timestamp / sender text
    Text {
        x: banner.newerVersion ? 344 : 317
        y: 8.5
        height: 14
        text: banner.detailText
        color: banner.detailInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Small Open button (width - 82, 5.5, 48.5×20, r=5)
    Rectangle {
        x: banner.width - 82
        y: 5.5
        width: 48.5
        height: 20
        radius: 5
        color: openArea.pressed ? banner.ctrlPressed : banner.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Open"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: openArea
            anchors.fill: parent
            onClicked: banner.openClicked()
        }
    }

    // Close × button (width - 23.5, 8.5, 14×14)
    Item {
        x: banner.width - 23.5
        y: 8.5
        width: 14
        height: 14

        Canvas {
            anchors.fill: parent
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
                c.moveTo(2.4, 2.4);
                c.lineTo(11.1, 11.1);
                c.moveTo(11.1, 2.4);
                c.lineTo(2.4, 11.1);
                c.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: banner.dismissClicked()
        }
    }
}
