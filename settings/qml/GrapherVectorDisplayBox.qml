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
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Group box card
    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 42
        radius: 11
        color: root.dark ? "#2d2c2c" : "#f9f9f9"
    }

    Text {
        x: 31
        y: 10
        text: "Display"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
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
                   ? (root.dark ? "#525151" : "#dddddd")
                   : (root.dark ? "#484747" : "#e5e5e5")

            Canvas {
                id: vecCheck
                anchors.fill: parent
                visible: root.showVector
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#e7e7e7" : "#2c2c2c"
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
            color: root.dark ? "#e7e7e7" : "#2c2c2c"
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
