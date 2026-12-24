import QtQuick
import Ambrosia

// Photos Smart Album Text condition row, pixel-matched to macOS 27.3
// Photos' IPXSmartAlbumConditionTextFieldView.nib (412×28 pt).
Rectangle {
    id: root

    implicitWidth: 412
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string operatorLabel: ""
    property string queryText: ""
    onQueryTextChanged: if (queryInput.text !== queryText) queryInput.text = queryText

    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Rectangle {
        x: 2; y: 2; width: 57.5; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            visible: root.operatorLabel.length > 0
            x: 10; y: 0; width: parent.width - 26; height: 24
            text: root.operatorLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    Rectangle {
        x: 68.5; y: 2; width: 342.5; height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: queryInput
            x: 8; y: 0; width: parent.width - 16; height: 24
            text: root.queryText
            onTextChanged: root.queryText = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
        }
    }
}
