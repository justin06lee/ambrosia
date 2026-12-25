import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 298
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string target: "Root"
    property var targets: ["Root", "Local Extremum", "Inflection Point"]

    onDarkChanged: findChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 24
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 56
        y: 20
        width: 222
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.target
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: findChev
            x: 203.5
            y: 6
            width: 9
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7.5)
                ctx.lineTo(4.5, 10.5)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.targets.indexOf(root.target)
                root.target = root.targets[(idx + 1) % root.targets.length]
            }
        }
    }
}
