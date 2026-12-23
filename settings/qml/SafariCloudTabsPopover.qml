import QtQuick
import Ambrosia

// Safari iCloud Tabs popover (CloudTabsPopoverView-view-319x239, 319x239pt).
// Measured against macOS 27.3 Safari CloudTabsPopoverView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 319
    implicitHeight: 239
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var deviceTabs: []

    signal tabActivated(string url)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#dad9d9" : "#515151"
    readonly property color cloudStroke: dark ? "#5a5959" : "#bdbdbd"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 6
        width: root.width
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "iCloud Tabs"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Empty-state iCloud outline vector
    Canvas {
        id: cloudCanvas
        visible: root.deviceTabs.length === 0
        anchors.fill: parent
        property color strokeColor: root.cloudStroke
        onStrokeColorChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = strokeColor;
            ctx.lineWidth = 4.0;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            // Bottom flat segment from right lobe tangent to left lobe tangent
            ctx.moveTo(198.5, 127.25);
            ctx.lineTo(120.5, 127.25);
            // Left lobe clockwise to upper-left bump intersection
            ctx.arc(120.5, 106.25, 21.0, Math.PI / 2, -1.5366, false);
            // Upper-left bump clockwise to main dome intersection
            ctx.arc(135.2, 79.3, 15.2, 2.7385, -1.0408, false);
            // Main dome clockwise to right lobe intersection
            ctx.arc(170.8, 79.2, 30.8, -2.7053, 0.2025, false);
            // Right lobe clockwise back to bottom tangent
            ctx.arc(198.5, 106.25, 21.0, -1.4529, Math.PI / 2, false);
            ctx.closePath();
            ctx.stroke();
        }
    }

    Text {
        visible: root.deviceTabs.length === 0
        x: 0
        y: 140
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: "iCloud automatically shows all the\nopen tabs on your other devices."
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.textColor
    }
}
