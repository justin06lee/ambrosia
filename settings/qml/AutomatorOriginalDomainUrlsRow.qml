import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 367
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string label: "Only return URLs in the same domain as the original webpage"
    property bool checked: true
    signal toggled(bool value)

    onDkChanged: tickCanvas.requestPaint()
    onCheckedChanged: tickCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 10
        y: 11
        width: 348
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checked
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    if (!root.checked) return
                    ctx.strokeStyle = root.dk ? "#e1e1e1" : "#202020"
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
            text: root.label
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
