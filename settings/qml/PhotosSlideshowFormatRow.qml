import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string label: "Format:"
    property var formats: [
        "Standard Definition (480p)",
        "High Definition (720p)",
        "High Definition (1080p)",
        "4K (2160p)"
    ]
    property int currentIndex: 0
    property bool menuOpen: false
    signal formatSelected(int index, string formatName)

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 78
        y: 24
        text: root.label
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: popupBtn
        x: 130
        y: 20
        width: 252
        height: 24
        radius: 6
        color: popupArea.pressed
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 34
            elide: Text.ElideRight
            text: root.formats[root.currentIndex] || ""
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 19
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.3)
                ctx.lineTo(5.5, 1.4)
                ctx.lineTo(8.5, 4.3)
                ctx.moveTo(2.5, 7.7)
                ctx.lineTo(5.5, 10.6)
                ctx.lineTo(8.5, 7.7)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.formats.length
                root.formatSelected(root.currentIndex, root.formats[root.currentIndex])
            }
        }
    }
}
