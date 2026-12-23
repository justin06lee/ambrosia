import QtQuick
import Ambrosia

// Photos Slideshow Transition inspector pane (195x178 pt, measured offscreen
// from macOS 27.3 Photos.app IPXSlideshowSettingsAdvancedViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool transitionEnabled: true
    property string transitionName: "Item 1"
    property real speedValue: 0.14
    property int directionIndex: 1 // 0=U, 1=D, 2=L, 3=R
    property bool activeControls: true

    implicitWidth: 195
    implicitHeight: 178

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color segSelBg: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4f4d4d" : "#cdcdcd")
    readonly property color segSelInk: activeControls ? "#ffffff" : ink
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color trackBg: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: activeControls ? "#0d7eff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color tickBg: dark ? "#5a5959" : "#bdbdbd"
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Transition checkbox (0, 16)
        Rectangle {
            x: 0; y: 16; width: 16; height: 16; radius: 4
            color: root.transitionEnabled ? root.chkOn : root.chkOff
            Canvas {
                visible: root.transitionEnabled; anchors.fill: parent
                property color g: root.chkGlyph; onGChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                }
            }
            MouseArea { anchors.fill: parent; onClicked: root.transitionEnabled = !root.transitionEnabled }
        }

        Text { x: 17.5; y: 17.5; width: 61.5; horizontalAlignment: Text.AlignRight; text: "Transition:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }

        // Transition popup (84, 14.5, 108x24, r=7)
        Rectangle {
            x: 84; y: 14.5; width: 108; height: 24; radius: 7; color: root.btnBg
            Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.transitionName; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            Canvas {
                x: parent.width - 17; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.4; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
        }

        Text { x: 37; y: 51.5; width: 42; horizontalAlignment: Text.AlignRight; text: "Speed:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }

        // Tick slider (84, 57, 108x3.5, r=1.75)
        Item {
            x: 84; y: 49; width: 108; height: 20
            Rectangle {
                x: 0; y: 8; width: 108; height: 4; radius: 2
                color: root.trackBg
                Rectangle {
                    x: 0; y: 0; width: Math.round(root.speedValue * 98) + 4; height: 4; radius: 2
                    color: root.trackFill
                }
            }
            Repeater {
                model: 5
                delegate: Rectangle {
                    required property int index
                    x: 4 + index * 24.5; y: 14.5
                    width: 2; height: 2; radius: 1
                    color: root.tickBg
                }
            }
            Rectangle {
                x: Math.round(root.speedValue * 98) - 2; y: 1
                width: 10; height: 17.5; radius: 5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#d4d4d4"
            }
        }

        Text { x: 84; y: 68.5; text: "Fast"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; renderType: Text.NativeRendering }
        Text { x: 161; y: 68.5; text: "Slow"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; renderType: Text.NativeRendering }

        Text { x: 22; y: 87.5; width: 57; horizontalAlignment: Text.AlignRight; text: "Direction:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }

        // U | D | L | R segmented control (102, 85.5, 85x20, r=5)
        Rectangle {
            x: 102; y: 85.5; width: 85; height: 20; radius: 5
            color: root.btnBg
            readonly property var dirs: ["U", "D", "L", "R"]
            Row {
                anchors.fill: parent
                Repeater {
                    model: 4
                    delegate: Rectangle {
                        required property int index
                        width: 21.25; height: 20; radius: 5
                        color: index === root.directionIndex ? root.segSelBg : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: ["U", "D", "L", "R"][index]
                            color: index === root.directionIndex ? root.segSelInk : root.ink
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            renderType: Text.NativeRendering
                        }
                        Rectangle {
                            visible: index > 0 && index !== root.directionIndex && (index - 1) !== root.directionIndex
                            x: 0; y: 4; width: 1; height: 12
                            color: root.segDiv
                        }
                        MouseArea { anchors.fill: parent; onClicked: root.directionIndex = index }
                    }
                }
            }
        }

        Text { x: 29; y: 112.5; width: 50; horizontalAlignment: Text.AlignRight; text: "Preview:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
    }
}
