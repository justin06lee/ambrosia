import QtQuick
import Ambrosia

// Quartz Composer Random Generator Inspector pane (QCRandomUI-view-300x400, 300x400).
// Pixel-matched against macOS 26 QuartzComposer.framework (QCRandomUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property real variability: 0.0
    property bool usePerlinNoise: false

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color trackFill: dark ? "#343434" : "#dedede"
    readonly property color activeTrack: dark ? "#515151" : "#bfbfbf"
    readonly property color chkOffFill: dark ? "#343434" : "#dedede"
    readonly property color chkOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: dark ? "#e1e1e1" : "#202020"

    Text { x: 19; y: 20; text: "Variability:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    // Small NSSlider (97, 21, 141x15)
    Item {
        x: 97; y: 21; width: 141; height: 15
        Rectangle {
            x: 0; y: 5.5; width: 141; height: 4; radius: 2
            color: root.trackFill
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round((141 - 18) * root.variability) + 9)
                height: 4; radius: 2
                color: root.variability > 0 ? root.activeTrack : "transparent"
            }
        }
        Rectangle {
            x: 0.5 + Math.round((141 - 18) * root.variability)
            y: 1; width: 17; height: 13; radius: 6.5
            color: "#ffffff"
        }
        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.variability = Math.max(0, Math.min(1, (m.x - 9) / (141 - 18))); }
            onPositionChanged: function(m) { if (pressed) root.variability = Math.max(0, Math.min(1, (m.x - 9) / (141 - 18))); }
        }
    }

    Rectangle {
        x: 17; y: 40; width: 266; height: 78; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 15; width: 248
            wrapMode: Text.WordWrap
            text: "If you set the variability to 0.0, the generator will produce discontinuous random values."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }

    Item {
        x: 17; y: 132; width: 150; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.usePerlinNoise ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: perlinChk
                anchors.fill: parent; visible: root.usePerlinNoise
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Use Perlin Noise"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.usePerlinNoise = !root.usePerlinNoise }
    }

    Rectangle {
        x: 17; y: 152; width: 266; height: 78; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 15; width: 240
            wrapMode: Text.WordWrap
            text: "If enabled and variability is non-zero, a\nhigher quality series of random numbers will\nbe produced based on Perlin noise."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
