import QtQuick
import Ambrosia

// Feedback Assistant File Attachment Row (FBAFilePromiseViewController.nib, 308x18).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 308
    implicitHeight: 18
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string filename: "filename <no loc>"
    property bool downloadable: true

    signal downloadClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color cloudInk: dk ? "#989797" : "#848484"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 16x16 folded document icon (0, 1, 16x16)
    Canvas {
        x: 0
        y: 1
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            // Stacked back sheet edge
            ctx.fillStyle = "#d9d9d9";
            ctx.beginPath();
            ctx.roundedRect(1.5, 1.5, 11.5, 13.5, 1.5, 1.5);
            ctx.fill();

            // Main white page with top-right dog-ear fold
            ctx.fillStyle = "#f4f4f4";
            ctx.beginPath();
            ctx.moveTo(3.0, 1.0);
            ctx.lineTo(10.5, 1.0);
            ctx.lineTo(14.2, 4.7);
            ctx.lineTo(14.2, 13.8);
            ctx.quadraticCurveTo(14.2, 14.8, 13.2, 14.8);
            ctx.lineTo(3.8, 14.8);
            ctx.quadraticCurveTo(2.8, 14.8, 2.8, 13.8);
            ctx.lineTo(2.8, 2.0);
            ctx.quadraticCurveTo(2.8, 1.0, 3.8, 1.0);
            ctx.closePath();
            ctx.fill();

            ctx.strokeStyle = "rgba(0, 0, 0, 0.22)";
            ctx.lineWidth = 0.7;
            ctx.stroke();

            // Dog-ear triangle
            ctx.fillStyle = "#dcdcdc";
            ctx.beginPath();
            ctx.moveTo(10.5, 1.0);
            ctx.lineTo(10.5, 4.7);
            ctx.lineTo(14.2, 4.7);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 20
        y: 1.5
        width: 105
        height: 15
        text: root.filename
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Original Ambrosia cloud-download button (125, 2.5, 15x14)
    Item {
        x: 125
        y: 2.5
        width: 15
        height: 14
        visible: root.downloadable

        Canvas {
            anchors.fill: parent
            property color ink: root.cloudInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";

                // Cloud silhouette outline
                ctx.beginPath();
                ctx.moveTo(5.0, 10.2);
                ctx.lineTo(3.5, 10.2);
                ctx.arc(3.5, 7.8, 2.4, Math.PI * 0.5, Math.PI * 1.48);
                ctx.arc(7.6, 5.1, 3.1, Math.PI * 1.05, Math.PI * 1.92);
                ctx.arc(11.3, 7.6, 2.5, Math.PI * 1.52, Math.PI * 0.5);
                ctx.lineTo(10.0, 10.2);
                ctx.stroke();

                // Downward arrow
                ctx.beginPath();
                ctx.moveTo(7.5, 6.8);
                ctx.lineTo(7.5, 12.6);
                ctx.moveTo(5.5, 10.7);
                ctx.lineTo(7.5, 12.8);
                ctx.lineTo(9.5, 10.7);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.downloadClicked()
        }
    }
}
