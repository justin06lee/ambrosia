// macOS 27.3 Print Panel Preview Footer bar (PMPrintPreviewFooter-view-163x48).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 163
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string selectedView: "Page View"
    signal viewClicked()

    // Popup pill: x=24..139.5 (w=115.5), y=12..36 (h=24), r=6
    Rectangle {
        x: 24
        y: 12
        width: 115.5
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedView
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: 97
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.6)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.viewClicked()
        }
    }
}
