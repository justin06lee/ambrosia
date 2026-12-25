// macOS 27.3 Print Media & Quality Feed From row — pixel-matched to
// PrintingPrivate PMMediaQuality-view-478x30 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string selectedTray: ""

    signal trayClicked()

    onDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7
        text: "Feed From"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // macOS 27.3 rounded-rect popup pill (right-anchored at x+w=466; 57.5x24 when empty)
    Rectangle {
        id: popPill
        readonly property bool hasVal: root.selectedTray.length > 0
        readonly property real pillW: hasVal ? Math.min(266, Math.max(57.5, valueText.implicitWidth + 34)) : 57.5
        x: 466 - pillW
        y: 3
        width: pillW
        height: 24
        radius: 6
        color: popMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            id: valueText
            visible: popPill.hasVal
            x: 10
            width: Math.max(0, parent.width - 32)
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.selectedTray
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.trayClicked()
        }
    }
}
