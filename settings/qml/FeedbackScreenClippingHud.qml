import QtQuick
import Ambrosia

// Feedback Assistant Screen Clipping Instruction HUD (FBAScreenClippingHUD.nib, 480x92).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string headingText: "Take a Screenshot"
    property string instructionsText: "Click and drag to select the area of the screen to capture in your screenshot. Press the Esc key to cancel.\nPress Command-Tab to switch applications."

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + curved alias badge emblem (20, 30.5, 51x51)
    Canvas {
        x: 20
        y: 30.5
        width: 51
        height: 51
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            // Back folder plate with top-left tab
            var backGrad = ctx.createLinearGradient(0, 6, 0, 22);
            backGrad.addColorStop(0, "#6dc8f5");
            backGrad.addColorStop(1, "#4aaee6");
            ctx.fillStyle = backGrad;
            ctx.beginPath();
            ctx.moveTo(4.5, 11);
            ctx.quadraticCurveTo(4.5, 7, 8.5, 7);
            ctx.lineTo(17.5, 7);
            ctx.quadraticCurveTo(20.5, 7, 22.5, 10);
            ctx.lineTo(24.0, 11.5);
            ctx.lineTo(44.5, 11.5);
            ctx.quadraticCurveTo(47.5, 11.5, 47.5, 14.5);
            ctx.lineTo(47.5, 22);
            ctx.lineTo(4.5, 22);
            ctx.closePath();
            ctx.fill();

            // Front rounded folder body
            var bodyGrad = ctx.createLinearGradient(0, 14, 0, 44);
            bodyGrad.addColorStop(0, "#7dd4ff");
            bodyGrad.addColorStop(0.55, "#59bef2");
            bodyGrad.addColorStop(1, "#44a6df");
            ctx.fillStyle = bodyGrad;
            ctx.beginPath();
            ctx.roundedRect(3.5, 14, 44, 30, 4.5, 4.5);
            ctx.fill();

            // Top specular highlight edge
            ctx.strokeStyle = "rgba(255, 255, 255, 0.38)";
            ctx.lineWidth = 0.8;
            ctx.beginPath();
            ctx.moveTo(8, 14.5);
            ctx.lineTo(43, 14.5);
            ctx.stroke();

            // Circular alias arrow badge bottom-left
            ctx.fillStyle = "#ececec";
            ctx.beginPath();
            ctx.arc(10.5, 41.5, 7.2, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "rgba(0, 0, 0, 0.16)";
            ctx.lineWidth = 0.7;
            ctx.stroke();

            // Curved black alias arrow inside badge
            ctx.strokeStyle = "#1c1c1c";
            ctx.lineWidth = 1.7;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(8.2, 44.5);
            ctx.quadraticCurveTo(8.5, 39.8, 13.0, 39.6);
            ctx.stroke();
            ctx.fillStyle = "#1c1c1c";
            ctx.beginPath();
            ctx.moveTo(14.3, 39.5);
            ctx.lineTo(10.6, 37.3);
            ctx.lineTo(11.1, 41.6);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 179
        y: 8
        width: 122.5
        height: 16
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 91
        y: 32
        width: 371
        height: 48
        text: root.instructionsText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        lineHeight: 1.04
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }
}
