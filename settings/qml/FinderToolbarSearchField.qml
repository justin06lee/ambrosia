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
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: -1
        y: -2
        width: parent.width + 2
        height: 26
        radius: 13
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: glass
            x: 7.5
            y: 6.5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#9c9c9c" : "#808080"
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
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#adadad" : "#8a8a8a"
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.query = text
                root.queryEdited(text)
            }
        }
    }
}
