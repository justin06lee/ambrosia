import QtQuick
import Ambrosia

// Finder Burn Disc "Insert a blank disc" sheet (464x124 pt, measured
// offscreen from macOS 27.3 Finder.app PBFNewMediaWindow.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: "To begin, insert a blank disc."
    property string folderName: "^0"
    property string requiredCapacity: "^1"

    signal cancelled()

    implicitWidth: 464
    implicitHeight: 124

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#484747" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 20; y: 20; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                var g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
                // Embossed burn emblem inside folder
                c.strokeStyle = "rgba(20, 105, 160, 0.35)"; c.lineWidth = 1.4;
                c.beginPath(); c.arc(32, 36.5, 11, 0, Math.PI * 2); c.stroke();
                c.fillStyle = "rgba(20, 105, 160, 0.30)";
                for (var i = 0; i < 3; i++) {
                    var a0 = -Math.PI / 2 - Math.PI / 6 + i * (2 * Math.PI / 3);
                    c.beginPath(); c.moveTo(32, 36.5); c.arc(32, 36.5, 10, a0, a0 + Math.PI / 3); c.closePath(); c.fill();
                }
            }
        }

        Text {
            x: 94; y: 20.5; width: 350
            text: root.headingText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Text {
            x: 94; y: 44.5; width: 350
            wrapMode: Text.WordWrap
            text: "This disc will be burned with the contents of \u201c" + root.folderName + "\u201d. You need a disc with a capacity of at least " + root.requiredCapacity + "."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 378; y: 80; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }
    }
}
