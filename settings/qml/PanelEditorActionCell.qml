import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 77
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string selectedAction: ""
    property var actions: ["", "Press Key", "Open Application", "Run Shortcut", "System Action"]

    onDarkChanged: actionChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 9
        text: "Action:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 33
        width: 250
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedAction
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: actionChev
            x: 231.5
            y: 6
            width: 9
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
