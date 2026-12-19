import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 77
    clip: true

    property bool dk: Theme.dark
    property string selectedAction: ""
    property var actions: ["", "Press Key", "Open Application", "Run Shortcut", "System Action"]

    onDkChanged: actionChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 9
        text: "Action:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 33
        width: 250
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedAction
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: actionChev
            x: 231.5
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
                var idx = root.actions.indexOf(root.selectedAction)
                root.selectedAction = root.actions[(idx + 1) % root.actions.length]
            }
        }
    }
}
