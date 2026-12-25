// macOS 27.3 Golden Gate Automator Get Link URLs from Articles row — pixel-matched to
// Get Link URLs from Articles main.nib (367x36) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 367
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property string label: "Only return URLs in the same domain as the original webpage"
    property bool checked: true
    signal toggled(bool value)

    onDkChanged: tickCanvas.requestPaint()
    onCheckedChanged: tickCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Item {
        x: 10
        y: 11
        width: 348
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checked
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    if (!root.checked) return
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.4)
                    ctx.lineTo(5.9, 10.0)
                    ctx.lineTo(10.6, 3.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.label
            color: root.dk ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}
