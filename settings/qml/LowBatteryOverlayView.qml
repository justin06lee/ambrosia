import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Low Battery indicator overlay (BatteryViewController-view-420x372, 420x372pt).
// Measured against macOS 27.3 CoreServices BatteryViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 420
    implicitHeight: 372
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string message: ""
    property real level: 0.0

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: batteryCanvas
        anchors.fill: parent
        property real charge: root.level
        onChargeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = "#ffffff";
            ctx.lineWidth = 1.0;
            ctx.beginPath();
            ctx.roundedRect(127.5, 102.5, 163.0, 67.0, 6.5, 6.5);
            ctx.stroke();

            // Optional charge bar when level > 0
            if (charge > 0) {
                var w = Math.max(4, Math.min(155, 155 * charge));
                ctx.fillStyle = charge <= 0.15 ? "#ff453a" : "#ffffff";
                ctx.beginPath();
                ctx.roundedRect(131.5, 106.5, w, 59.0, 3.5, 3.5);
                ctx.fill();
            }

            // Right positive terminal cap
            ctx.fillStyle = "#ffffff";
            ctx.beginPath();
            ctx.moveTo(292.0, 124.5);
            ctx.lineTo(294.0, 124.5);
            ctx.arcTo(298.5, 124.5, 298.5, 129.0, 4.5);
            ctx.lineTo(298.5, 143.0);
            ctx.arcTo(298.5, 147.5, 294.0, 147.5, 4.5);
            ctx.lineTo(292.0, 147.5);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 20
        y: 190
        width: 380
        horizontalAlignment: Text.AlignHCenter
        visible: text.length > 0
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 16
        color: root.primaryText
    }
}
