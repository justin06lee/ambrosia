import QtQuick
import Ambrosia

// Feedback Assistant Loading Detail Spinner Pane (FBALoadingDetailViewController.nib, 588x386).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 588
    implicitHeight: 386
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool spinning: false

    readonly property color bgColor: dk ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 32x32 8-spoke macOS 27.3 spinner centered at (278, 177)
    Canvas {
        id: spinner
        x: 278
        y: 177
        width: 32
        height: 32
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var cx = 16, cy = 16;
            var rIn = 7.4, rOut = 14.8;
            // 8 spokes clockwise from top (12 o'clock)
            var alphas = [0.29, 0.25, 0.22, 0.18, 0.14, 0.11, 0.08, 0.34];
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 + i * (Math.PI / 4);
                ctx.strokeStyle = isDark
                    ? ("rgba(255,255,255," + alphas[i] + ")")
                    : ("rgba(0,0,0," + alphas[i] + ")");
                ctx.lineWidth = 3.2;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(cx + Math.cos(ang) * rIn, cy + Math.sin(ang) * rIn);
                ctx.lineTo(cx + Math.cos(ang) * rOut, cy + Math.sin(ang) * rOut);
                ctx.stroke();
            }
        }

        RotationAnimator on rotation {
            from: 0
            to: 360
            duration: 900
            loops: Animation.Infinite
            running: root.spinning && !Theme.reduceMotion
        }
    }
}
