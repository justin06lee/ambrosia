import QtQuick
import Ambrosia

// Quartz Composer Math Operations Inspector pane (QCMathUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework (QCMathUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string operationsText: "1"

    signal stepUp()
    signal stepDown()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color stepDisFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color stepDivTop: dark ? "#5b5b5b" : "#d5d5d5"
    readonly property color stepDivBot: dark ? "#525151" : "#dddddd"
    readonly property color glyphColor: dark ? "#b0b0b0" : "#898989"
    readonly property color glyphDisColor: dark ? "#adacac" : "#8e8e8e"

    Text {
        x: 19; y: 22
        text: "Number of Operations"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }

    Rectangle {
        x: 145; y: 19; width: 35; height: 21; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.operationsText
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.operationsText = text
        }
    }

    Rectangle {
        x: 184; y: 20; width: 17; height: 20; radius: 5; color: root.stepFill; clip: true
        Rectangle { x: 0; y: 10; width: 17; height: 10; radius: 5; color: root.stepDisFill }
        Rectangle { x: 0; y: 10; width: 17; height: 5; color: root.stepDisFill }
        Rectangle { x: 2; y: 9.5; width: parent.width - 4; height: 0.5; color: root.stepDivTop }
        Rectangle { x: 2; y: 10.0; width: parent.width - 4; height: 0.5; color: root.stepDivBot }
        Canvas {
            id: mathStepCv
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
        x: 17; y: 53; width: 266; height: 68; radius: 10; color: root.cardFill
        Text {
            x: 15; y: 11; width: 222
            wrapMode: Text.WordWrap
            text: "Use the up and down buttons to change the number of operations to apply to the initial value."
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
    }
}
