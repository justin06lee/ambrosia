import QtQuick
import Ambrosia

// Quartz Composer MIDI Clock Sources Inspector pane (QCMidiClockUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework ExtraPatches (QCMidiClockUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool allSources: false
    property string selectionLabel: "Custom Selection..."

    signal selectSourcesClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color popFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOnFill: dark ? "#4a4848" : "#d3d3d3"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Text { x: 26; y: 6; text: "Midi Sources"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 62; radius: 10; color: root.cardFill }

    Item {
        x: 30; y: 40; width: 40; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.allSources ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: clkAllChk
                anchors.fill: parent; visible: root.allSources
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
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "All"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.allSources = !root.allSources }
    }

    Rectangle {
        x: 77; y: 38; width: 185; height: 20; radius: 5; color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: root.selectionLabel; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: clkPullCv
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.2, 4.8); ctx.lineTo(5.0, 7.6); ctx.lineTo(7.8, 4.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectSourcesClicked() }
    }
}
