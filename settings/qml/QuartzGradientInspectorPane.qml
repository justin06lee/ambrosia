import QtQuick
import Ambrosia

// Quartz Composer Gradient Points Inspector pane (QCGradientUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCGradientUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string pointsText: "3"
    property bool clearDepthBuffer: false

    signal stepUp()
    signal stepDown()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color stepDisFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color stepDiv: dark ? "#5b5b5b" : "#d5d5d5"
    readonly property color glyphColor: dark ? "#b0b0b0" : "#898989"
    readonly property color glyphDisColor: dark ? "#b0b0b0" : "#898989"
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"

    Text { x: 19; y: 23; text: "Number of Gradient Points"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    Rectangle {
        x: 168; y: 20; width: 35; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.pointsText; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.pointsText = text
        }
    }

    Rectangle {
        x: 207; y: 21; width: 17; height: 20; radius: 5; color: root.stepFill; clip: true
        Rectangle { x: 0; y: 10; width: 17; height: 10; radius: 5; color: root.stepDisFill }
        Rectangle { x: 0; y: 10; width: 17; height: 5; color: root.stepDisFill }
        Rectangle { x: 2; y: 9.5; width: parent.width - 4; height: 1; color: root.stepDiv }
        Canvas {
            id: gradStepCv
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.strokeStyle = root.glyphColor.toString();
                ctx.beginPath(); ctx.moveTo(5.5, 7.0); ctx.lineTo(8.5, 4.0); ctx.lineTo(11.5, 7.0); ctx.stroke();
                ctx.strokeStyle = root.glyphDisColor.toString();
                ctx.beginPath(); ctx.moveTo(5.5, 13.0); ctx.lineTo(8.5, 16.0); ctx.lineTo(11.5, 13.0); ctx.stroke();
            }
        }
        MouseArea { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 10; onClicked: root.stepUp() }
        MouseArea { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 10; onClicked: root.stepDown() }
    }

    Rectangle {
        x: 17; y: 49; width: 265; height: 55; radius: 10; color: root.cardFill
        Text {
            x: 15; y: 11; width: 242
            wrapMode: Text.WordWrap
            text: "Use the up and down buttons to change the number of points in the gradient."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }

    Item {
        x: 17; y: 116; width: 184; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.clearDepthBuffer ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: depthChk
                anchors.fill: parent; visible: root.clearDepthBuffer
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
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "Clear Depth Buffer"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.clearDepthBuffer = !root.clearDepthBuffer }
    }

    Rectangle {
        x: 17; y: 145; width: 266; height: 77; radius: 10; color: root.cardFill
        Text {
            x: 14; y: 17; width: 228
            wrapMode: Text.WordWrap
            text: "If the composition does not render 3D objects, then clearing the depth buffer is not needed."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
