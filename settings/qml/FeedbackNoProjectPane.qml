import QtQuick
import Ambrosia

// Feedback Assistant No Project / Beta Enrollment Empty Pane (FBANoProjectViewController.nib, 766x500).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 766
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string messageText: "You are not currently a member of any beta programs.\n\nPlease visit the Apple Beta Software Program page for more information on Apple beta programs and how to join them."

    readonly property color bgColor: dk ? "#1e1e1e" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 128x128 sky-blue folder + alias badge emblem (319, 150)
    Canvas {
        x: 319
        y: 150
        width: 128
        height: 128
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            // Back folder plate with top-left tab
            var backGrad = ctx.createLinearGradient(0, 16, 0, 56);
            backGrad.addColorStop(0, "#6cc8f6");
            backGrad.addColorStop(1, "#4aaee6");
            ctx.fillStyle = backGrad;
            ctx.beginPath();
            ctx.moveTo(11, 28);
            ctx.quadraticCurveTo(11, 17, 22, 17);
            ctx.lineTo(44, 17);
            ctx.quadraticCurveTo(51, 17, 56, 24);
            ctx.lineTo(60, 28);
            ctx.lineTo(111, 28);
            ctx.quadraticCurveTo(119, 28, 119, 36);
            ctx.lineTo(119, 58);
            ctx.lineTo(11, 58);
            ctx.closePath();
            ctx.fill();

            // Front rounded folder body
            var bodyGrad = ctx.createLinearGradient(0, 35, 0, 111);
            bodyGrad.addColorStop(0, "#7dd4ff");
            bodyGrad.addColorStop(0.55, "#59bef2");
            bodyGrad.addColorStop(1, "#44a6df");
            ctx.fillStyle = bodyGrad;
            ctx.beginPath();
            ctx.roundedRect(9, 35, 110, 76, 11, 11);
            ctx.fill();

            // Specular highlight across top edge
            ctx.strokeStyle = "rgba(255, 255, 255, 0.36)";
            ctx.lineWidth = 1.5;
            ctx.beginPath();
            ctx.moveTo(20, 36);
            ctx.lineTo(108, 36);
            ctx.stroke();

            // Circular alias arrow badge bottom-left
            ctx.fillStyle = "#ececec";
            ctx.beginPath();
            ctx.arc(26.5, 104, 17.5, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "rgba(0, 0, 0, 0.16)";
            ctx.lineWidth = 1.2;
            ctx.stroke();

            // Curved black alias arrow inside badge
            ctx.strokeStyle = "#1c1c1c";
            ctx.lineWidth = 3.8;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(20.5, 111.5);
            ctx.quadraticCurveTo(21.5, 100.0, 32.5, 99.5);
            ctx.stroke();
            ctx.fillStyle = "#1c1c1c";
            ctx.beginPath();
            ctx.moveTo(35.8, 99.3);
            ctx.lineTo(26.5, 93.8);
            ctx.lineTo(27.8, 104.5);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 124.5
        y: 286
        width: 517
        height: 64
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        lineHeight: 1.04
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }
}
