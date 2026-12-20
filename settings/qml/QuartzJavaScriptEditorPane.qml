// QuartzJavaScriptEditorPane.qml — macOS 27.3 Quartz JavaScript Patch Editor pane
// Nib: Quartz.framework/QCJavaScriptUI-view-400x300 (400x300)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string inputsText: "2"
    property string outputsText: "1"
    property string sourceCode: ""

    readonly property color labelInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlInk: root.dark ? "#b0b0b0" : "#898989"
    readonly property color fieldFill: root.dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color stepLine: root.dark ? "#5b5b5b" : "#d5d5d5"
    readonly property color editorFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color editorBorder: root.dark ? "#414040" : "#eaeaea"

    component SmallStepper: Rectangle {
        signal stepUp()
        signal stepDown()
        width: 17; height: 20; radius: 5
        color: root.stepFill
        clip: true

        Rectangle {
            x: 2; y: 9.5; width: 13; height: 1
            color: root.stepLine
        }

        Canvas {
            id: chev
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.strokeStyle = root.ctrlInk
                ctx.beginPath()
                ctx.moveTo(5.5, 6.8); ctx.lineTo(8.5, 3.8); ctx.lineTo(11.5, 6.8)
                ctx.stroke()
                ctx.strokeStyle = root.ctrlInk
                ctx.beginPath()
                ctx.moveTo(5.5, 13.2); ctx.lineTo(8.5, 16.2); ctx.lineTo(11.5, 13.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.y < height / 2) parent.stepUp()
                else parent.stepDown()
            }
        }
    }

    // Top control strip clipped to (10,10,380x20) like NSView inside NSBox
    Item {
        x: 10; y: 10; width: 380; height: 20
        clip: true

        Rectangle {
            x: 4; y: 0; width: 35; height: 21; radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                text: root.inputsText
                onTextChanged: root.inputsText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        SmallStepper {
            x: 43; y: 1
            onStepUp: root.inputsText = String((parseInt(root.inputsText || "0") || 0) + 1)
            onStepDown: root.inputsText = String(Math.max(0, (parseInt(root.inputsText || "0") || 0) - 1))
        }

        Text {
            x: 64; y: 4; width: 55; height: 14
            text: "Inputs"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 121; y: 0; width: 35; height: 21; radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                text: root.outputsText
                onTextChanged: root.outputsText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        SmallStepper {
            x: 160; y: 1
            onStepUp: root.outputsText = String((parseInt(root.outputsText || "0") || 0) + 1)
            onStepDown: root.outputsText = String(Math.max(0, (parseInt(root.outputsText || "0") || 0) - 1))
        }

        Text {
            x: 181; y: 4; width: 55; height: 14
            text: "Outputs"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Framed script editor well (0,40,400x240)
    Rectangle {
        x: 0; y: 40; width: 400; height: 240
        color: root.editorFill
        border.width: 1
        border.color: root.editorBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.sourceCode
            onTextChanged: root.sourceCode = text
            font.family: Theme.monoFont
            font.pixelSize: 11
            color: root.labelInk
            wrapMode: TextEdit.Wrap
        }
    }
}
