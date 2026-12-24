import QtQuick
import Ambrosia

// Finder AirDrop Peer / Device Tile (AirDropIconView.nib, 122x119).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 122
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string titleText: "title"
    property string subtitleText: "subtitle"

    signal clicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#a8a8a8" : "#a8a8a8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 sky-blue folder + alias badge emblem (29, 13)
    Canvas {
        x: 29
        y: 13
        width: 64
        height: 64
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            var backGrad = ctx.createLinearGradient(0, 8, 0, 28);
            backGrad.addColorStop(0, "#6cc8f6");
            backGrad.addColorStop(1, "#4aaee6");
            ctx.fillStyle = backGrad;
            ctx.beginPath();
            ctx.moveTo(5.5, 14);
            ctx.quadraticCurveTo(5.5, 8.5, 11, 8.5);
            ctx.lineTo(22, 8.5);
            ctx.quadraticCurveTo(25.5, 8.5, 28, 12);
            ctx.lineTo(30, 14);
            ctx.lineTo(55.5, 14);
            ctx.quadraticCurveTo(59.5, 14, 59.5, 18);
            ctx.lineTo(59.5, 29);
            ctx.lineTo(5.5, 29);
            ctx.closePath();
            ctx.fill();

            var bodyGrad = ctx.createLinearGradient(0, 17.5, 0, 55.5);
            bodyGrad.addColorStop(0, "#7dd4ff");
            bodyGrad.addColorStop(0.55, "#59bef2");
            bodyGrad.addColorStop(1, "#44a6df");
            ctx.fillStyle = bodyGrad;
            ctx.beginPath();
            ctx.roundedRect(4.5, 17.5, 55, 38, 5.5, 5.5);
            ctx.fill();

            ctx.strokeStyle = "rgba(255, 255, 255, 0.36)";
            ctx.lineWidth = 0.9;
            ctx.beginPath();
            ctx.moveTo(10, 18);
            ctx.lineTo(54, 18);
            ctx.stroke();

            ctx.fillStyle = "#ececec";
            ctx.beginPath();
            ctx.arc(13.2, 52, 8.8, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = "rgba(0, 0, 0, 0.16)";
            ctx.lineWidth = 0.8;
            ctx.stroke();

            ctx.strokeStyle = "#1c1c1c";
            ctx.lineWidth = 2.0;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(10.2, 55.8);
            ctx.quadraticCurveTo(10.7, 50.0, 16.2, 49.7);
            ctx.stroke();
            ctx.fillStyle = "#1c1c1c";
            ctx.beginPath();
            ctx.moveTo(17.9, 49.6);
            ctx.lineTo(13.2, 46.9);
            ctx.lineTo(13.9, 52.3);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 0
        y: 81
        width: parent.width
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 97
        width: parent.width
        height: 14
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 11 })
        color: root.textSecondary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
