// QuartzDepthBufferPane.qml — macOS 26 Quartz Depth Buffer inspector pane
// Nib: Quartz.framework/QCPsychedelicUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool clearDepthBuffer: false

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"

    Rectangle {
        x: 17; y: 19; width: 14; height: 14; radius: 3.5
        color: root.clearDepthBuffer ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: dbCheck
            anchors.fill: parent
            visible: root.clearDepthBuffer
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 10.0); ctx.lineTo(10.5, 4.2)
                ctx.stroke()
            }
            Connections {
                target: Theme
                function onDarkChanged() { dbCheck.requestPaint() }
            }
        }
    }

    Text {
        x: 36; y: 19; width: 165; height: 14
        text: "Clear Depth Buffer"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        x: 15; y: 16; width: 185; height: 20
        onClicked: {
            root.clearDepthBuffer = !root.clearDepthBuffer
            dbCheck.requestPaint()
        }
    }

    Rectangle {
        x: 17; y: 48; width: 266; height: 77; radius: 12
        color: root.boxFill

        Text {
            x: 31 - 17; y: 65 - 48; width: 232; height: 48
            text: "If the composition does not render 3D objects, then clearing the depth buffer is not needed."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignTop
        }
    }
}
