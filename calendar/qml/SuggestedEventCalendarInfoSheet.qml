import QtQuick
import Ambrosia

// Suggested Events ("Siri Suggestions") Calendar Get Info sheet (525x145 pt,
// measured offscreen from macOS 26 Calendar.app
// SuggestedEventCalendarInspector.nib).
Item {
    id: root

    property bool dark: false
    property string headingText: "“Siri Suggestions” Info"
    property string subtitleText: "This calendar automatically displays Siri suggestions."
    property bool ignoreAlerts: true
    property bool activeControls: false

    signal accepted(bool ignoreAlerts)

    implicitWidth: 525
    implicitHeight: 145

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: dark ? "#ffffff" : "#000000"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"
    readonly property color chkOn: activeControls ? (dark ? "#067eff" : "#0078f9") : (dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOff: dark ? "#343434" : "#d5d5d5"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e1e1e1" : "#1f1f1f")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 20; y: 18; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                var g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        Text {
            x: 91; y: 18; text: root.headingText; color: root.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; renderType: Text.NativeRendering
        }

        Text {
            x: 104; y: 42; width: 405
            text: root.subtitleText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }

        Item {
            x: 104; y: 62; width: 180; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.ignoreAlerts ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.ignoreAlerts; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0; text: "Ignore alerts"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.ignoreAlerts = !root.ignoreAlerts }
        }

        Rectangle {
            x: 433; y: 101; width: 72; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.ignoreAlerts) }
        }
    }
}
