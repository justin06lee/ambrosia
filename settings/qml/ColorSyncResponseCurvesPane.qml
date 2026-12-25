// macOS 27.3 Golden Gate ColorSync Utility NDIN Tag Response Curves tab pane (NdinTag-ResponseCurves_t0i1-510x340).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 510
    implicitHeight: 340

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var channels: ["Red", "Green", "Blue"]
    property int channelIndex: 0
    property string minimumValue: ""
    property string maximumValue: ""
    property string gammaValue: ""

    signal channelChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 405.5
        y: 20
        width: 84.5
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.channels[root.channelIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chanChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e4e4e4" : "#303030"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.channelIndex = (root.channelIndex + 1) % root.channels.length
                root.channelChanged(root.channelIndex)
            }
        }
    }

    Text {
        x: 340
        y: 52.5
        width: 77
        horizontalAlignment: Text.AlignRight
        text: "Minimum:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    Text {
        x: 423
        y: 52.5
        width: 67
        text: root.minimumValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 340
        y: 76.5
        width: 77
        horizontalAlignment: Text.AlignRight
        text: "Maximum:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    Text {
        x: 423
        y: 76.5
        width: 67
        text: root.maximumValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 340
        y: 100.5
        width: 77
        horizontalAlignment: Text.AlignRight
        text: "Gamma:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    Text {
        x: 423
        y: 100.5
        width: 67
        text: root.gammaValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
