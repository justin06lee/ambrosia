// macOS 26 Solarium pill Search bar — pixel-matched to SearchManagerSolarium-view-360x40
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 360
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string query: ""

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color inputText: dark ? "#fafafa" : "#060606"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Pill search field (10,10 340x24 -> outer 1pt border 9,9 342x26, r: 13)
    Rectangle {
        x: 9
        y: 9
        width: 342
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: solGlass
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.placeholderColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.8, 8.8)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { solGlass.requestPaint() }
            }
        }

        Text {
            x: 25
            y: 5
            width: 306
            height: 16
            text: "Search"
            visible: solInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: solInput
            x: 25
            y: 5
            width: 306
            height: 16
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.query = text
        }
    }
}
