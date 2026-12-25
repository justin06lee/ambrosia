// macOS 27.3 Finder Toolbar compact search field — pixel-matched to
// Finder.app/Toolbar.nib (112×22) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 112
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string query: ""

    signal queryEdited(string text)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: -1
        y: -2
        width: parent.width + 2
        height: 26
        radius: 13
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Canvas {
            id: glass
            x: 7.5
            y: 6.0
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#9e9e9e" : "#767676"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.6, 5.6, 4.4, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.0, 9.0)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { glass.requestPaint() }
            }
        }

        Text {
            visible: root.query.length === 0
            x: 24.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#9e9e9e" : "#767676"
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 24.5
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.query = text
                root.queryEdited(text)
            }
        }
    }
}
