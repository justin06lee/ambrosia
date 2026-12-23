// QuartzPhysicsInputsPane.qml — macOS 27.3 Quartz Physics Effect Inputs inspector pane
// Nib: QuartzComposer.framework/QCPhysicsEffectUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: root.dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int inputCount: 1
    property string inputText: "1"

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.dark ? "#b5b5b5" : "#5c5c5c"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: root.dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color stepFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color stepBotFill: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepDivTop: root.dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepDivBot: root.dark ? "#484646" : "#d5d5d5"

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

    Item {
        id: stepper
        x: 184; y: 20; width: 17; height: 20

        Canvas {
            id: stepChev
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                var w = width, h = height, r = 5
                ctx.reset()
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(w - r, 0); ctx.arcTo(w, 0, w, r, r)
                ctx.lineTo(w, h - r); ctx.arcTo(w, h, w - r, h, r)
                ctx.lineTo(r, h); ctx.arcTo(0, h, 0, h - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r)
                ctx.closePath(); ctx.clip()
                ctx.fillStyle = root.stepFill; ctx.fillRect(0, 0, w, 10)
                ctx.fillStyle = root.stepBotFill; ctx.fillRect(0, 10, w, 10)
                ctx.fillStyle = root.stepDivTop; ctx.fillRect(3.5, 9.5, 10, 0.5)
                ctx.fillStyle = root.stepDivBot; ctx.fillRect(3.5, 10.0, 10, 0.5)
                ctx.restore()
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.strokeStyle = root.ctrlInk
                ctx.beginPath()
                ctx.moveTo(5.6, 7.0); ctx.lineTo(8.5, 4.3); ctx.lineTo(11.4, 7.0)
                ctx.stroke()
                ctx.strokeStyle = root.dark ? "#808080" : "#b8b8b8"
                ctx.beginPath()
                ctx.moveTo(5.6, 13.0); ctx.lineTo(8.5, 15.7); ctx.lineTo(11.4, 13.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.y < height / 2) root.inputCount += 1
                else if (root.inputCount > 1) root.inputCount -= 1
                root.inputText = String(root.inputCount)
            }
        }
    }

    Rectangle {
        x: 17; y: 53; width: 266; height: 56; radius: 10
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
