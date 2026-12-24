import QtQuick
import Ambrosia

// AppKit Export as PDF Paper Size & Orientation Accessory (AppKit.framework/NSPDFPanelAccessoryViewController.nib, 178x81).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 178
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property var paperSizes: ["US Letter", "US Legal", "A4", "Tabloid"]
    property int paperSizeIndex: 0
    property int orientation: 1 // 0 = Portrait, 1 = Landscape

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#e3e3e3" : "#343434"
    readonly property color textControl: dk ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color segSelected: dk ? "#4f4d4d" : "#cdcdcd"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Paper Size:
    Text {
        x: 0
        y: 15
        width: 70
        height: 16
        text: "Paper Size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 76
        y: 11
        width: 102
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 11
            y: 0
            width: parent.width - 30
            height: parent.height
            text: root.paperSizes[root.paperSizeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.paperSizeIndex = (root.paperSizeIndex + 1) % root.paperSizes.length
        }
    }

    // Orientation:
    Text {
        x: 0
        y: 48.5
        width: 70
        height: 16
        text: "Orientation:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // 2-segment orientation control (76, 44.5, 64x24, r=6)
    Rectangle {
        x: 76
        y: 44.5
        width: 64
        height: 24
        radius: 6
        color: root.ctrlFill

        // Selected segment highlight pill
        Rectangle {
            x: root.orientation === 0 ? 0 : 32
            y: 0
            width: 32
            height: 24
            radius: 6
            color: root.segSelected
        }

        // Portrait icon (left segment, 0..32)
        Canvas {
            x: 0
            y: 0
            width: 32
            height: 24
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.fillStyle = ink;
                ctx.lineWidth = 1.2;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";

                // Up arrow on left
                ctx.beginPath();
                ctx.moveTo(10.2, 14.5);
                ctx.lineTo(10.2, 9.2);
                ctx.moveTo(8.3, 11.0);
                ctx.lineTo(10.2, 9.0);
                ctx.lineTo(12.1, 11.0);
                ctx.stroke();

                // Portrait page outline
                ctx.beginPath();
                ctx.roundedRect(14.5, 5.5, 9.5, 13.0, 1.5, 1.5);
                ctx.stroke();

                // Upright person silhouette inside page
                ctx.beginPath();
                ctx.arc(19.25, 10.2, 1.6, 0, Math.PI * 2);
                ctx.fill();
                ctx.beginPath();
                ctx.arc(19.25, 16.0, 3.2, Math.PI, 0);
                ctx.fill();
            }
        }

        // Landscape icon (right segment, 32..64)
        Canvas {
            x: 32
            y: 0
            width: 32
            height: 24
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.fillStyle = ink;
                ctx.lineWidth = 1.2;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";

                // Up arrow on left
                ctx.beginPath();
                ctx.moveTo(10.2, 14.5);
                ctx.lineTo(10.2, 9.2);
                ctx.moveTo(8.3, 11.0);
                ctx.lineTo(10.2, 9.0);
                ctx.lineTo(12.1, 11.0);
                ctx.stroke();

                // Page outline
                ctx.beginPath();
                ctx.roundedRect(14.5, 5.5, 9.5, 13.0, 1.5, 1.5);
                ctx.stroke();

                // Rotated person silhouette (facing left)
                ctx.beginPath();
                ctx.arc(17.6, 12.0, 1.6, 0, Math.PI * 2);
                ctx.fill();
                ctx.beginPath();
                ctx.arc(23.0, 12.0, 3.2, Math.PI * 0.5, Math.PI * 1.5);
                ctx.fill();
            }
        }

        MouseArea {
            x: 0; y: 0; width: 32; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.orientation = 0
        }

        MouseArea {
            x: 32; y: 0; width: 32; height: 24
            cursorShape: Qt.PointingHandCursor
            onClicked: root.orientation = 1
        }
    }
}
