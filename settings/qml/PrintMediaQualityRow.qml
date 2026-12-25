// macOS 27.3 Print Panel Media Type picker row (PMMediaQuality-view-478x30-2).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var mediaTypes: []
    property int currentIndex: -1
    signal mediaTypeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7
        text: "Media Type"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // macOS 27.3 rounded-rect popup pill (right-anchored at x+w=466; 57.5x24 when empty)
    Rectangle {
        id: popPill
        readonly property bool hasVal: root.currentIndex >= 0 && root.currentIndex < root.mediaTypes.length
        readonly property real pillW: hasVal ? Math.min(266, Math.max(57.5, valueText.implicitWidth + 34)) : 57.5
        x: 466 - pillW
        y: 3
        width: pillW
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            id: valueText
            visible: popPill.hasVal
            x: 10
            width: Math.max(0, parent.width - 32)
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: popPill.hasVal ? root.mediaTypes[root.currentIndex] : ""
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
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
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
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.mediaTypes.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.mediaTypes.length
                    root.mediaTypeSelected(root.currentIndex)
                }
            }
        }
    }
}
