import QtQuick
import Ambrosia

// Quartz Composer Smooth Animation Inspector pane (QCSmoothUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCSmoothUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool enforceContinuousSpeed: false

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"

    Item {
        x: 17; y: 19; width: 235; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.enforceContinuousSpeed ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: smoothChk
                anchors.fill: parent; visible: root.enforceContinuousSpeed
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
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Enforce Continuous Speed"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.enforceContinuousSpeed = !root.enforceContinuousSpeed }
    }

    Rectangle {
        x: 17; y: 38; width: 266; height: 78; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 17; width: 228
            wrapMode: Text.WordWrap
            text: "If enabled, the speed at which the value changes will not change abruptly, making the animation smoother."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
