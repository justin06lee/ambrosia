import QtQuick
import Ambrosia

// Quartz Composer Noise Dimensions Inspector pane (QCNoiseUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCNoiseUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string dimensions: "2"
    property var dimensionOptions: ["1", "2", "3"]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"

    Text { x: 19; y: 22; text: "Noise Dimensions:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    Rectangle {
        x: 125; y: 20; width: 56; height: 20; radius: 5; color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: root.dimensions; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText
        }
        Canvas {
            id: noiseChev
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(2.5, 7.5); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.5); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = root.dimensionOptions.indexOf(root.dimensions);
                root.dimensions = root.dimensionOptions[(idx + 1) % root.dimensionOptions.length];
            }
        }
    }

    Rectangle {
        x: 17; y: 50; width: 266; height: 104; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 15; width: 238
            wrapMode: Text.WordWrap
            text: "The number of dimensions determines how\nmany numbers influence the generated\nnoise value.\nThese numbers have no range and can\nrepresent anything, even time."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
