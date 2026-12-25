import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 650
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool transparentBackground: false
    signal transparentBackgroundToggled(bool enabled)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dddddd" : "#262626"
    readonly property color cbOff: dark ? "#343434" : "#dedede"
    readonly property color cbOn: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTick: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Item {
        x: 20
        y: 20
        width: 300
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.transparentBackground ? root.cbOn : root.cbOff

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: root.transparentBackground
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 23
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Use Transparent Background when Exporting"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.transparentBackground = !root.transparentBackground
                tickCanvas.requestPaint()
                root.transparentBackgroundToggled(root.transparentBackground)
            }
        }
    }

    onDkChanged: tickCanvas.requestPaint()
}
