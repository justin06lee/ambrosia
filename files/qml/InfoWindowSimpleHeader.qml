import QtQuick
import Ambrosia

// Finder Get Info Simple Header (InfoWindowSimpleHeaderView.nib, 265x52).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string itemName: "Name"
    property string sizeText: "--"
    property string modifiedLabel: "Modified:"
    property string modifiedValue: ""

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#d2d2d2" : "#404040"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 42x42 Files rounded blue app tile (6, 6, 42x42)
    Canvas {
        x: 6
        y: 6
        width: 42
        height: 42
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            var bgGrad = ctx.createLinearGradient(0, 4, 0, 38);
            bgGrad.addColorStop(0, "#3ac4ff");
            bgGrad.addColorStop(1, "#147efb");
            ctx.fillStyle = bgGrad;
            ctx.beginPath();
            ctx.roundedRect(4.5, 4.5, 33, 33, 8, 8);
            ctx.fill();

            // Original Ambrosia white split folder card emblem
            ctx.fillStyle = "rgba(255, 255, 255, 0.92)";
            ctx.beginPath();
            ctx.moveTo(11, 15.5);
            ctx.quadraticCurveTo(11, 13, 13.5, 13);
            ctx.lineTo(18.5, 13);
            ctx.lineTo(20.5, 15.2);
            ctx.lineTo(28.5, 15.2);
            ctx.quadraticCurveTo(31, 15.2, 31, 17.7);
            ctx.lineTo(31, 26.8);
            ctx.quadraticCurveTo(31, 29.2, 28.5, 29.2);
            ctx.lineTo(13.5, 29.2);
            ctx.quadraticCurveTo(11, 29.2, 11, 26.8);
            ctx.closePath();
            ctx.fill();

            ctx.strokeStyle = "rgba(20, 126, 251, 0.35)";
            ctx.lineWidth = 1.0;
            ctx.beginPath();
            ctx.moveTo(11.5, 18.2);
            ctx.lineTo(30.5, 18.2);
            ctx.stroke();
        }
    }

    Text {
        x: 49.5
        y: 9
        width: 190
        height: 16
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 230
        y: 9
        width: 26
        height: 16
        text: root.sizeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 49
        y: 28
        width: 51.5
        height: 14
        text: root.modifiedLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 102.5
        y: 28
        width: 155
        height: 14
        text: root.modifiedValue
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 0
        y: 50.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }
}
