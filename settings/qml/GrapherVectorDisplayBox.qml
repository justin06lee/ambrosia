import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 86
    clip: true

    property bool dk: Theme.dark
    property bool showVector: true

    onDkChanged: vecCheck.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Group box card
    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 42
        radius: 11
        color: root.dk ? "#252525" : "#eeeeee"
    }

    Text {
        x: 31
        y: 10
        text: "Display"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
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
                   ? (root.dk ? "#434343" : "#cdcdcd")
                   : (root.dk ? "#393939" : "#d6d6d6")

            Canvas {
                id: vecCheck
                anchors.fill: parent
                visible: root.showVector
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e2e2e2" : "#1f1f1f"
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
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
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
