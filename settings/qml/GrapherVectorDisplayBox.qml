import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 86
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool showVector: true

    onDarkChanged: vecCheck.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Group box card
    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 42
        radius: 11
        color: root.dark ? "#252525" : "#eeeeee"
    }

    Text {
        x: 31
        y: 8.5
        z: 2
        text: "Display"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Vector checkbox inside group box
    Item {
        x: 34
        y: 37
        width: 80
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.showVector
                   ? (root.dark ? "#434343" : "#cdcdcd")
                   : (root.dark ? "#3a3a3a" : "#d7d7d7")

            Canvas {
                id: vecCheck
                anchors.fill: parent
                visible: root.showVector
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#dedede" : "#242424"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Vector"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedede" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showVector = !root.showVector
                vecCheck.requestPaint()
            }
        }
    }
}
