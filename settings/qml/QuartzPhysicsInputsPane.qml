// QuartzPhysicsInputsPane.qml — macOS 26 Quartz Physics Effect Inputs inspector pane
// Nib: Quartz.framework/QCPhysicsEffectUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property int inputCount: 0
    property string inputText: ""

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color stepFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color stepLine: Theme.dark ? "#474747" : "#cccccc"

    Text {
        x: 19; y: 22; width: 124; height: 17
        text: "Number of Inputs"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 145; y: 19; width: 35; height: 21; radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 5; y: 0; width: parent.width - 10; height: parent.height
            text: root.inputText
            onTextChanged: root.inputText = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Rectangle {
        id: stepper
        x: 184; y: 20; width: 17; height: 20; radius: 5
        color: root.stepFill
        clip: true

        Rectangle {
            x: 0; y: 10; width: 17; height: 10; radius: 5
            color: Theme.dark ? "#262626" : "#ececec"
            Rectangle {
                x: 0; y: 0; width: 17; height: 5
                color: parent.color
            }
        }

        Canvas {
            id: stepChev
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
                ctx.strokeStyle = Theme.dark ? "#808080" : "#8e8e8e"
                ctx.beginPath()
                ctx.moveTo(5.5, 13.2); ctx.lineTo(8.5, 16.2); ctx.lineTo(11.5, 13.2)
                ctx.stroke()
            }
            Connections {
                target: Theme
                function onDarkChanged() { stepChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.y < height / 2) root.inputCount += 1
                else if (root.inputCount > 0) root.inputCount -= 1
                root.inputText = String(root.inputCount)
            }
        }
    }

    Rectangle {
        x: 17; y: 53; width: 266; height: 56; radius: 12
        color: root.boxFill

        Text {
            x: 32 - 17; y: 64 - 53; width: 226; height: 34
            text: "Use the up and down buttons to change the number of values to simulate."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignTop
        }
    }
}
