import QtQuick
import Ambrosia

// Quartz Composer OpenAL Loop Sound Inspector pane (QCOpenALUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework ExtraPatches (QCOpenALUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool loopSound: true

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Item {
        x: 17; y: 20; width: 95; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.loopSound ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: oalChk
                anchors.fill: parent; visible: root.loopSound
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Loop sound"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.loopSound = !root.loopSound }
    }

    Rectangle {
        x: 17; y: 40; width: 266; height: 60; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 15; width: 238
            text: "Loop the sound as long as patch is enabled."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
