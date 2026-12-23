import QtQuick
import Ambrosia

// Quartz Composer Audio Input Inspector pane (QCAudioInputUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework ExtraPatches (QCAudioInputUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool selectSpecificSource: false
    property string audioDevice: " "
    property string inputSource: " "
    property var deviceOptions: [" "]
    property var sourceOptions: [" "]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    component SmallPopUp: Rectangle {
        id: sp
        property string text: ""
        signal cycled()
        x: 102; width: 181; height: 20; radius: 5; color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: sp.text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: spChev
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(2.5, 7.5); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: sp.cycled() }
    }

    Item {
        x: 17; y: 17; width: 265; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.selectSpecificSource ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: audChk
                anchors.fill: parent; visible: root.selectSpecificSource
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
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Select a Specific Audio Source"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.selectSpecificSource = !root.selectSpecificSource }
    }

    Text { x: 19; y: 52; text: "Audio Device:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp {
        y: 50; text: root.audioDevice
        onCycled: {
            var idx = root.deviceOptions.indexOf(root.audioDevice);
            root.audioDevice = root.deviceOptions[(idx + 1) % root.deviceOptions.length];
        }
    }

    Text { x: 19; y: 77; text: "Input Source:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    SmallPopUp {
        y: 75; text: root.inputSource
        onCycled: {
            var idx = root.sourceOptions.indexOf(root.inputSource);
            root.inputSource = root.sourceOptions[(idx + 1) % root.sourceOptions.length];
        }
    }
}
