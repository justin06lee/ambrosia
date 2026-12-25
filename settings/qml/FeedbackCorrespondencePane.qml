import QtQuick
import Ambrosia

// Feedback Assistant Correspondence Thread Pane (FBACorrespondenceViewController.nib, 1020x651).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 1020
    implicitHeight: 651
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool unread: true
    property string senderName: "<no loc> Sender Name"
    property string timestampText: "<no loc> Timestamp"
    property string optionalSubtitle: "<no loc> Optional Subtitle"
    property string statusText: "<no loc> Feedback Status"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#d2d2d2" : "#404040"
    readonly property color ruleColor: dk ? "#393838" : "#e6e6e6"
    readonly property color unreadBlue: "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Unread indicator dot (8, 32.5, 10x10 -> 8x8 visual dot centered)
    Rectangle {
        visible: root.unread
        x: 9
        y: 33.5
        width: 8
        height: 8
        radius: 4
        color: root.unreadBlue
    }

    // Original Ambrosia 36x36 sender emblem card (24, 20, 36x36)
    Rectangle {
        x: 24
        y: 20
        width: 36
        height: 36
        color: "#585858"

        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Original Ambrosia white botanical teardrop / seed emblem
                ctx.fillStyle = "#ffffff";
                ctx.beginPath();
                ctx.moveTo(18, 8.5);
                ctx.bezierCurveTo(24.5, 13.5, 25.5, 21.5, 22.0, 26.2);
                ctx.quadraticCurveTo(18.0, 29.0, 14.0, 26.2);
                ctx.bezierCurveTo(10.5, 21.5, 11.5, 13.5, 18, 8.5);
                ctx.closePath();
                ctx.fill();

                ctx.strokeStyle = "#585858";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(18, 13.5);
                ctx.lineTo(18, 25.5);
                ctx.stroke();
            }
        }
    }

    // Sender Name (16pt DemiBold)
    Text {
        x: 70
        y: 20
        width: 240
        height: 19
        text: root.senderName
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.DemiBold
        font.variableAxes: ({ opsz: 16 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Timestamp & Optional Subtitle (13pt)
    Text {
        x: 70
        y: 42
        width: 126
        height: 16
        text: root.timestampText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 198
        y: 42
        width: 220
        height: 16
        text: root.optionalSubtitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Feedback Status line (y=59)
    Text {
        x: 24
        y: 60
        width: 400
        height: 17
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Horizontal rule (24, 120, 996x1)
    Rectangle {
        x: 24
        y: 120
        width: 996
        height: 1
        color: root.ruleColor
    }
}
