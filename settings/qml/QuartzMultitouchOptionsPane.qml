// QuartzMultitouchOptionsPane.qml — macOS 27.3 Quartz Mouse Interaction Multitouch inspector pane
// Nib: QuartzComposer.framework/QCMouseInteractionUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: root.dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool exposeMultitouch: true

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color chkGlyph: root.dark ? "#e3e2e2" : "#212121"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"

    Rectangle {
        x: 17; y: 20; width: 14; height: 14; radius: 4
        color: root.exposeMultitouch ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: mtCheck
            anchors.fill: parent
            visible: root.exposeMultitouch
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chkGlyph
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 10.0); ctx.lineTo(10.5, 4.2)
                ctx.stroke()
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
        x: 17; y: 39; width: 254; height: 62; radius: 10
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
