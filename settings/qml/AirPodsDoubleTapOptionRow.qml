// macOS 26 AirPods Double-Tap option selector row (AudioOptionsViewDoubleTap-view-207x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 207
    implicitHeight: 24

    property bool isDark: Theme.dark
    property var options: ["Siri", "Play/Pause", "Next Track", "Previous Track", "Off"]
    property int currentIndex: 0
    signal optionSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 4.5
        width: 85.5
        text: "Double-Tap:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 94
        y: 0
        width: 113
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.options.length) ? root.options[root.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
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
                if (root.options.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.options.length
                    root.optionSelected(root.currentIndex)
                }
            }
        }
    }
}
