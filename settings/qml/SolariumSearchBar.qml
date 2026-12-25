// macOS 27.3 Solarium pill Search bar — pixel-matched to Shortcut.framework/SearchManagerSolarium (360x40)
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color inputText: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderColor: dark ? "#adadad" : "#8a8a8a"
    readonly property color iconColor: dark ? "#a8a8a8" : "#808080"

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
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.iconColor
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
            font.variableAxes: ({ opsz: 13 })
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: root.query = text
        }
    }
}
