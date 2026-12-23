import QtQuick
import Ambrosia

// Stickies Export Format accessory (SNDocument-view-402x60, 402x64).
// Pixel-matched against macOS 27.3 Stickies.app (SNDocument.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 402
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int formatIndex: 0

    readonly property var formatOptions: ["Plain Text", "RTF", "RTFD"]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 87.5; y: 24
        text: "Format:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 142.5; y: 20; width: 172; height: 24; radius: 6
        color: root.popFill
        Text {
            x: 12; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: root.formatOptions[root.formatIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.popText
        }
        Canvas {
            id: fmtChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.formatIndex = (root.formatIndex + 1) % root.formatOptions.length
        }
    }
}
