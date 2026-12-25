import QtQuick
import Ambrosia

// Feedback Assistant Sign-In Window (FBALoginWindowController.nib, 646x546).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 646
    implicitHeight: 546
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string appTitle: "Feedback Assistant"
    property string subtitleText: "Sign in with your Apple Account."
    property string environmentBadge: "Staging"
    property bool showEnvironmentBadge: true

    signal helpClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Environment badge top-left (Staging)
    Text {
        visible: root.showEnvironmentBadge
        x: 21.5
        y: 38.5
        width: 48.5
        height: 14
        text: root.environmentBadge
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: "#050505"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Original Ambrosia 96x96 sky-blue folder + curved alias badge emblem (275, 56)
    Canvas {
        x: 275
        y: 56
        width: 96
        height: 96
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            var backGrad = ctx.createLinearGradient(0, 12, 0, 42);
            backGrad.addColorStop(0, "#6cc8f6");
            backGrad.addColorStop(1, "#4aaee6");
            ctx.fillStyle = backGrad;
            ctx.beginPath();
            ctx.moveTo(8.5, 21);
            ctx.quadraticCurveTo(8.5, 13, 16.5, 13);
            ctx.lineTo(33, 13);
            ctx.quadraticCurveTo(38.5, 13, 42, 18);
            ctx.lineTo(45, 21);
            ctx.lineTo(83, 21);
            ctx.quadraticCurveTo(89, 21, 89, 27);
            ctx.lineTo(89, 44);
            ctx.lineTo(8.5, 44);
            ctx.closePath();
            ctx.fill();

            var bodyGrad = ctx.createLinearGradient(0, 26, 0, 83);
            bodyGrad.addColorStop(0, "#7dd4ff");
            bodyGrad.addColorStop(0.55, "#59bef2");
            bodyGrad.addColorStop(1, "#44a6df");
            ctx.fillStyle = bodyGrad;
            ctx.beginPath();
            ctx.roundedRect(7, 26, 82, 57, 8.5, 8.5);
            ctx.fill();

            ctx.strokeStyle = "rgba(255, 255, 255, 0.36)";
            ctx.lineWidth = 1.2;
            ctx.beginPath();
            ctx.moveTo(15, 26.8);
            ctx.lineTo(81, 26.8);
            ctx.stroke();

            ctx.fillStyle = "#ececec";
            ctx.beginPath();
            ctx.arc(20, 78, 13, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "rgba(0, 0, 0, 0.16)";
            ctx.lineWidth = 1.0;
            ctx.stroke();

            ctx.strokeStyle = "#1c1c1c";
            ctx.lineWidth = 2.9;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(15.5, 83.5);
            ctx.quadraticCurveTo(16.2, 75.0, 24.5, 74.6);
            ctx.stroke();
            ctx.fillStyle = "#1c1c1c";
            ctx.beginPath();
            ctx.moveTo(27.0, 74.5);
            ctx.lineTo(20.0, 70.3);
            ctx.lineTo(21.0, 78.4);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 150
        y: 160
        width: 346
        height: 38
        text: root.appTitle
        font.family: Theme.uiFont
        font.pixelSize: 32
        font.weight: Font.DemiBold
        font.variableAxes: ({ opsz: 32 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: 206
        width: 610
        height: 16
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Bottom-left circular ? help button (20, 510, 24x24)
    Rectangle {
        x: 20
        y: 510
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 14 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
