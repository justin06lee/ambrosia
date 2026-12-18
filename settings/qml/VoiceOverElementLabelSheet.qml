// VoiceOverElementLabelSheet.qml — macOS 26 VoiceOver Custom Element Label sheet
// Nib: ScreenReader.framework/SCRUIElementDictionary-win-498x136 (498x136)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 498
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string elementLabel: ""
    signal cancelClicked()
    signal saveClicked(string label)

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    // Left element thumbnail bezel (top & bottom rounded caps matching macOS 26 NSImageView)
    Canvas {
        id: thumbBezel
        x: 18; y: 18; width: 100; height: 100
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var rim = Theme.dark ? "#666666" : "#ffffff"
            var capFill = Theme.dark ? "#272727" : "#ececec"

            // Top cap fill (y: 2..8.5)
            ctx.fillStyle = capFill
            ctx.beginPath()
            ctx.moveTo(2, 8.5); ctx.lineTo(2, 5); ctx.quadraticCurveTo(2, 2, 5, 2)
            ctx.lineTo(95, 2); ctx.quadraticCurveTo(98, 2, 98, 5); ctx.lineTo(98, 8.5)
            ctx.closePath(); ctx.fill()

            // Bottom cap fill (y: 91.5..98)
            ctx.beginPath()
            ctx.moveTo(2, 91.5); ctx.lineTo(2, 95); ctx.quadraticCurveTo(2, 98, 5, 98)
            ctx.lineTo(95, 98); ctx.quadraticCurveTo(98, 98, 98, 95); ctx.lineTo(98, 91.5)
            ctx.closePath(); ctx.fill()

            // Top & bottom 2pt rounded bracket rims
            ctx.strokeStyle = rim
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(1, 7.5); ctx.lineTo(1, 5.5); ctx.quadraticCurveTo(1, 1, 5.5, 1)
            ctx.lineTo(94.5, 1); ctx.quadraticCurveTo(99, 1, 99, 5.5); ctx.lineTo(99, 7.5)
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(1, 92.5); ctx.lineTo(1, 94.5); ctx.quadraticCurveTo(1, 99, 5.5, 99)
            ctx.lineTo(94.5, 99); ctx.quadraticCurveTo(99, 99, 99, 94.5); ctx.lineTo(99, 92.5)
            ctx.stroke()
        }
        Connections { target: Theme; function onDarkChanged() { thumbBezel.requestPaint() } }
    }

    Text {
        x: 128; y: 20; width: 350; height: 16
        text: "Enter a label for the current item:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 128; y: 39; width: 351; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.elementLabel
            onTextChanged: root.elementLabel = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Rectangle {
        x: 334; y: 93; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 412; y: 93; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked(root.elementLabel) }
    }
}
