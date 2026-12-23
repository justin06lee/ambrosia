import QtQuick
import Ambrosia

// Photos Memories Library Scanning view (IPXMemoriesBrowserViews-view-600x189, 600x189pt).
// Measured against macOS 27.3 Golden Gate Photos IPXMemoriesBrowserViews in Dark and Light modes.
Item {
    id: root
    implicitWidth: 600
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string title: "Scanning…"
    property string subtitle: "It may take a while to scan your library for the first time."
    property real progress: 0.0

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color capFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 39.5
        width: root.width
        height: 33
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.Light
        color: root.textColor
    }

    // Horizontal progress track with 0.5pt outer rim and initial indicator cap
    Canvas {
        id: progressCanvas
        x: 100
        y: 98.5
        width: 400
        height: 8
        property color fillCol: root.trackFill
        property color borderCol: root.trackBorder
        property color barCol: root.capFill
        property real val: root.progress
        onFillColChanged: requestPaint()
        onBorderColChanged: requestPaint()
        onBarColChanged: requestPaint()
        onValChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var r = 4.0;
            // Outer border pill
            ctx.fillStyle = borderCol;
            ctx.beginPath();
            ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.fill();

            // Inner track fill (0.5pt inset)
            var ir = 3.5;
            ctx.fillStyle = fillCol;
            ctx.beginPath();
            ctx.arc(r, r, ir, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, ir, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.fill();

            // Progress fill clipped to outer pill
            ctx.save();
            ctx.beginPath();
            ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
            ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2);
            ctx.closePath();
            ctx.clip();

            var fillW = Math.max(4.0, Math.min(width, width * val));
            ctx.fillStyle = barCol;
            ctx.beginPath();
            if (fillW <= 4.5) {
                ctx.ellipse(0.0, 0.4, 4.0, 7.2);
            } else {
                ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5);
                ctx.arc(fillW - r, r, r, -Math.PI / 2, Math.PI / 2);
                ctx.closePath();
            }
            ctx.fill();
            ctx.restore();
        }
    }

    Text {
        x: 0
        y: 132.5
        width: root.width
        height: 17
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 14
        color: root.textColor
    }
}
