// macOS 27.3 Music Export Format picker row — pixel-matched to
// Music FormatPopup-view-250x30 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 250
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var formats: []
    property int currentIndex: -1

    signal formatSelected(int index, string format)

    onDarkChanged: chev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 21
        y: 6.5
        text: "Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 73
        y: 2.5
        width: 156
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            width: parent.width - 32
            anchors.verticalCenter: parent.verticalCenter
            text: (root.currentIndex >= 0 && root.currentIndex < root.formats.length)
                ? String(root.formats[root.currentIndex])
                : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2)
                ctx.lineTo(5.5, 1.1)
                ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8)
                ctx.lineTo(5.5, 9.9)
                ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                if (root.formats.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.formats.length
                    root.formatSelected(root.currentIndex, String(root.formats[root.currentIndex]))
                }
            }
        }
    }
}
