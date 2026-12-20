import QtQuick
import Ambrosia

// Mail Spotlight-style Open Mailbox Quickly search bar, pixel-matched to
// macOS 27.3 Mail's OpenQuicklyWindowController.nib (480×42 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#282828" : "#f0f0f0"

    property string queryText: ""
    property string placeholderText: "Open Mailbox Quickly"

    signal accepted(string query)

    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#424242" : "#d2d2d2"
    readonly property color ink: Theme.dark ? "#fafafa" : "#060606"
    readonly property color phInk: Theme.dark ? "#9e9e9e" : "#757575"

    Rectangle {
        x: 6; y: 6; width: root.width - 12; height: 30; radius: 15
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        // Magnifying glass glyph
        Canvas {
            x: 9; y: 7; width: 16; height: 16
            property color strokeCol: root.phInk
            onStrokeColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = strokeCol
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.6, 6.6, 4.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(10.0, 10.0)
                ctx.lineTo(13.6, 13.6)
                ctx.stroke()
            }
        }

        TextInput {
            x: 30; y: 0; width: parent.width - 44; height: parent.height
            text: root.queryText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 18
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.queryText = text
            onAccepted: root.accepted(text)
        }

        Text {
            visible: root.queryText.length === 0
            x: 30; y: 0; width: parent.width - 44; height: parent.height
            text: root.placeholderText
            color: root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 18
            verticalAlignment: Text.AlignVCenter
        }
    }
}
