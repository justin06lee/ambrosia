import QtQuick
import Ambrosia

// Suggested Events ("Siri Suggestions") Calendar Get Info sheet (525x147 pt,
// measured offscreen from macOS 27.3 Calendar.app
// SuggestedEventCalendarInspector.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: "“Siri Suggestions” Info"
    property string subtitleText: "This calendar automatically displays Siri suggestions."
    property bool ignoreAlerts: true
    property bool activeControls: false

    signal accepted(bool ignoreAlerts)

    implicitWidth: 525
    implicitHeight: 147

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color defaultBg: activeControls ? "#017aff" : btnBg
    readonly property color defaultPressed: activeControls ? "#0066d6" : btnPressed
    readonly property color defaultInk: activeControls ? "#ffffff" : ink
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#424141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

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
            }
        }

        Text {
            x: 91; y: 20; text: root.headingText; color: root.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; renderType: Text.NativeRendering
        }

        Text {
            x: 104; y: 44; width: 405
            text: root.subtitleText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }

        Item {
            x: 104; y: 64; width: 180; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.ignoreAlerts ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.ignoreAlerts; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0; text: "Ignore alerts"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.ignoreAlerts = !root.ignoreAlerts }
        }

        Rectangle {
            x: 433; y: 103; width: 72; height: 24; radius: 7
            color: okMa.pressed ? root.defaultPressed : root.defaultBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.defaultInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.activeControls ? 500 : 400; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.ignoreAlerts) }
        }
    }
}
