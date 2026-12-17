import QtQuick
import Ambrosia

// Version coaching banner, pixel-matched to macOS 26 Preview's
// PVLatestCoachingBanner.nib (1029×31 pt) and
// PVOriginalVersionCoachingBanner.nib (1024×31 pt).
Rectangle {
    id: banner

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

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color detailInk: Theme.dark ? "#b4b4b4" : "#5c5c5c"
    readonly property color iconInk: Theme.dark ? "#989898" : "#6a6a6a"
    readonly property color closeInk: Theme.dark ? "#8a8a8a" : "#6e6e6e"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    width: newerVersion ? 1029 : 1024
    height: 31
    color: ground

    // History clock icon (10, 7.5, 16×16) shown for newerVersion
    Canvas {
        x: 10
        y: 7.5
        width: 16
        height: 16
        visible: banner.newerVersion
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.strokeStyle = banner.iconInk;
            c.lineWidth = 1.3;
            c.lineCap = "round";
            c.lineJoin = "round";
            // Outer circular arc with arrow at top-left
            c.beginPath();
            c.arc(8.2, 8.0, 5.8, -Math.PI * 0.78, Math.PI * 0.92, false);
            c.stroke();
            // Counter-clockwise arrowhead
            c.beginPath();
            c.moveTo(2.4, 5.2);
            c.lineTo(2.4, 8.2);
            c.lineTo(5.4, 8.2);
            c.stroke();
            // Clock hands
            c.beginPath();
            c.moveTo(8.2, 4.6);
            c.lineTo(8.2, 8.2);
            c.lineTo(10.6, 9.6);
            c.stroke();
        }
    }

    // Bold 13pt heading
    Text {
        x: banner.newerVersion ? 36 : 10
        y: 7.5
        height: 16
        text: banner.headingText
        color: banner.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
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
            text: "Open"
            color: banner.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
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
            property bool dark: Theme.dark
            onDarkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.strokeStyle = banner.closeInk;
                c.lineWidth = 1.3;
                c.lineCap = "round";
                c.beginPath();
                c.moveTo(2.5, 2.5);
                c.lineTo(11.5, 11.5);
                c.moveTo(11.5, 2.5);
                c.lineTo(2.5, 11.5);
                c.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: banner.dismissClicked()
        }
    }
}
