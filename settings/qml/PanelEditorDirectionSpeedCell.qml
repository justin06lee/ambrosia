import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 117
    clip: true

    property bool dk: Theme.dark
    property string direction: ""
    property var directionOptions: ["", "Up", "Down", "Left", "Right"]
    property string speedText: ""
    property int speedValue: 0

    onDkChanged: {
        dirChev.requestPaint()
        stepCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 10
        text: "Direction:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // Direction popup
    Rectangle {
        x: 20
        y: 32
        width: 160
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.direction
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: dirChev
            x: 141.5
            y: 6
            width: 9
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#1e1e1e"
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
                var idx = root.directionOptions.indexOf(root.direction)
                root.direction = root.directionOptions[(idx + 1) % root.directionOptions.length]
            }
        }
    }

    Text {
        x: 20
        y: 70
        text: "Speed:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 69.5
        y: 65
        width: 70
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.speedText
            onTextChanged: root.speedText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.QtRendering
        }
    }

    // Native macOS 26 NSStepper (top active, bottom disabled at min=0)
    Item {
        x: 139.5
        y: 67
        width: 19.5
        height: 24

        Canvas {
            id: stepCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var r = 6
                // rounded clip path
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0)
                ctx.lineTo(width - r, 0)
                ctx.arcTo(width, 0, width, r, r)
                ctx.lineTo(width, height - r)
                ctx.arcTo(width, height, width - r, height, r)
                ctx.lineTo(r, height)
                ctx.arcTo(0, height, 0, height - r, r)
                ctx.lineTo(0, r)
                ctx.arcTo(0, 0, r, 0, r)
                ctx.closePath()
                ctx.clip()

                // top half
                ctx.fillStyle = root.dk ? "#303030" : "#e3e3e3"
                ctx.fillRect(0, 0, width, 11.5)
                // divider (2 half-pt lines matching macOS 26 NSStepper)
                ctx.fillStyle = root.dk ? "#505050" : "#c6c6c6"
                ctx.fillRect(0, 11.5, width, 0.5)
                ctx.fillStyle = root.dk ? "#464646" : "#cccccc"
                ctx.fillRect(0, 12.0, width, 0.5)
                // bottom half
                ctx.fillStyle = root.dk ? "#262626" : "#ececec"
                ctx.fillRect(0, 12.5, width, 11.5)

                // up chevron
                ctx.strokeStyle = root.dk ? "#b8b8b8" : "#646464"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.8, 7.8)
                ctx.lineTo(9.75, 4.0)
                ctx.lineTo(13.7, 7.8)
                ctx.stroke()

                // down chevron
                ctx.strokeStyle = root.dk ? "#9a9a9a" : "#767676"
                ctx.beginPath()
                ctx.moveTo(5.8, 16.5)
                ctx.lineTo(9.75, 20.3)
                ctx.lineTo(13.7, 16.5)
                ctx.stroke()

                ctx.restore()
            }
        }

        MouseArea {
            x: 0
            y: 0
            width: parent.width
            height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.speedValue += 1
                root.speedText = String(root.speedValue)
            }
        }

        MouseArea {
            x: 0
            y: 12
            width: parent.width
            height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.speedValue > 0) {
                    root.speedValue -= 1
                    root.speedText = String(root.speedValue)
                }
            }
        }
    }
}
