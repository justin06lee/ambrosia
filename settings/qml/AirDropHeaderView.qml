import QtQuick
import Ambrosia

// Finder AirDrop concentric waves header (AirDropInfoView-view-836x147, 836x147pt).
// Measured against macOS 27.3 Golden Gate Finder AirDropInfoView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 836
    implicitHeight: 147
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusLine: ""
    property string discoverableLabel: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color waveColor: dark ? "#419cff" : "#0168da"
    readonly property color primaryText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: airdropCanvas
        anchors.fill: parent
        property color col: root.waveColor
        onColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var cx = 418.0;
            var cy = 49.5;
            ctx.fillStyle = col;
            ctx.beginPath();
            ctx.arc(cx, cy, 4.0, 0, Math.PI * 2);
            ctx.fill();

            ctx.strokeStyle = col;
            ctx.lineWidth = 3.5;
            ctx.lineCap = "round";
            var radii = [11.0, 19.2, 27.3];
            var startA = 0.67 * Math.PI;
            var endA = 0.33 * Math.PI + Math.PI * 2;
            for (var i = 0; i < radii.length; i++) {
                ctx.beginPath();
                ctx.arc(cx, cy, radii[i], startA, endA, false);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 18
        y: 95
        width: 800
        horizontalAlignment: Text.AlignHCenter
        visible: text.length > 0
        text: root.statusLine
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
}
