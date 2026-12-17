import QtQuick
import Ambrosia

// Quartz Composer Gradient Points Inspector pane (QCGradientUI-view-300x400, 300x400).
// Pixel-matched against macOS 26 QuartzComposer.framework (QCGradientUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string pointsText: ""
    property bool clearDepthBuffer: false

    signal stepUp()
    signal stepDown()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color stepFill: dark ? "#303030" : "#e3e3e3"
    readonly property color stepDisFill: dark ? "#262626" : "#ececec"
    readonly property color stepDiv: dark ? "#464646" : "#cccccc"
    readonly property color glyphColor: dark ? "#dfdfdf" : "#232323"
    readonly property color glyphDisColor: dark ? "#5c5c5c" : "#afafaf"
    readonly property color chkOffFill: dark ? "#343434" : "#dedede"
    readonly property color chkOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: dark ? "#e1e1e1" : "#202020"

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
