import QtQuick
import Ambrosia

// Photos Slideshow Duration inspector pane (195x159 pt, measured offscreen
// from macOS 27.3 Photos.app IPXSlideshowSettingsAdvancedViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool fitToMusic: true
    property real customDuration: 0.5
    property bool activeControls: true

    implicitWidth: 195
    implicitHeight: 159

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color trackBg: dark ? "#403f3f" : "#ffffff"
    readonly property color trackFill: "#0d7eff"
    readonly property color ctrlOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color ctrlOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color ctrlDot: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#303030")

    Rectangle {
        anchors.fill: parent
        color: root.ground
        clip: true

        Text {
            x: 2; y: 2
            text: "DURATION"
            color: "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }

        // Fit to Music radio
        Item {
            x: 2; y: 36; width: 160; height: 16
            Rectangle {
                width: 16; height: 16; radius: 8
                color: root.fitToMusic ? root.ctrlOn : root.ctrlOff
                Rectangle {
                    visible: root.fitToMusic
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.ctrlDot
                }
            }
            Text { x: 22; y: 0; text: "Fit to Music"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.fitToMusic = true }
        }

        Text {
            x: 21; y: 58; width: 172
            wrapMode: Text.WordWrap
            text: "Slideshow will play for as long as the music plays."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Custom radio
        Item {
            x: 2; y: 104; width: 120; height: 16
            Rectangle {
                width: 16; height: 16; radius: 8
                color: !root.fitToMusic ? root.ctrlOn : root.ctrlOff
                Rectangle {
                    visible: !root.fitToMusic
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.ctrlDot
                }
            }
            Text { x: 22; y: 0; text: "Custom"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.fitToMusic = false }
        }

        // Custom slider (macOS 27.3 layout: x=80.5..188, w=107.5, blue left fill + pill thumb)
        Rectangle {
            x: 80.5; y: 131; width: 107.5; height: 4; radius: 2
            color: root.trackBg
            Rectangle {
                x: 0; y: 0; width: Math.round(root.customDuration * 89.5) + 9; height: 4; radius: 2
                color: root.activeControls ? root.trackFill : root.trackBg
            }
        }
        Rectangle {
            x: Math.round(80.5 + root.customDuration * 89.5); y: 126; width: 18; height: 14; radius: 7
            color: "#ffffff"
        }

        Text {
            x: 80.5; y: 141
            text: "Fast"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }

        Text {
            x: 165; y: 141
            text: "Slow"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }
    }
}
