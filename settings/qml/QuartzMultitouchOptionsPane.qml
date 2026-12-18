// QuartzMultitouchOptionsPane.qml — macOS 26 Quartz Mouse Interaction Multitouch inspector pane
// Nib: Quartz.framework/QCMouseInteractionUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool exposeMultitouch: false

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"

    Rectangle {
        x: 17; y: 20; width: 14; height: 14; radius: 3.5
        color: root.exposeMultitouch ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: mtCheck
            anchors.fill: parent
            visible: root.exposeMultitouch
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
                function onDarkChanged() { mtCheck.requestPaint() }
            }
        }
    }

    Text {
        x: 36; y: 20; width: 160; height: 14
        text: "Expose Multitouch Gestures"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        x: 15; y: 17; width: 180; height: 20
        onClicked: {
            root.exposeMultitouch = !root.exposeMultitouch
            mtCheck.requestPaint()
        }
    }

    Rectangle {
        x: 17; y: 39; width: 254; height: 62; radius: 12
        color: root.boxFill

        Text {
            x: 32 - 17; y: 50 - 39; width: 223; height: 34
            text: "Multitouch gestures are only available on supported hardware."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            wrapMode: Text.WordWrap
            verticalAlignment: Text.AlignTop
        }
    }
}
