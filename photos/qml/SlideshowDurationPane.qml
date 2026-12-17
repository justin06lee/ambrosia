import QtQuick
import Ambrosia

// Photos Slideshow Duration inspector pane (195x159 pt, measured offscreen
// from macOS 26 Photos.app IPXSlideshowSettingsAdvancedViewController.nib).
Item {
    id: root

    property bool dark: false
    property bool fitToMusic: true
    property real customDuration: 0.5
    property bool activeControls: false

    implicitWidth: 195
    implicitHeight: 159

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color trackBg: dark ? "#343434" : "#d5d5d5"
    readonly property color ctrlOn: activeControls ? (dark ? "#067eff" : "#0078f9") : (dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color ctrlOff: dark ? "#343434" : "#d5d5d5"
    readonly property color ctrlDot: activeControls ? "#ffffff" : (dark ? "#e1e1e1" : "#1f1f1f")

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

        // Custom slider
        Rectangle {
            x: -38.5; y: 131; width: 107.5; height: 4; radius: 2
            color: root.trackBg
        }
        Rectangle {
            x: 6.5; y: 126; width: 18; height: 14; radius: 7
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#c4c4c4"
        }

        Text {
            x: 46; y: 141
            text: "Slow"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }
    }
}
