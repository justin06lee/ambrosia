// macOS 26 AppKit Inspector Bar typeface popup (NSInspectorBarItems-view-98x20-1).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 98
    implicitHeight: 20

    property bool isDark: Theme.dark
    property var typefaces: ["Typeface", "Helvetica", "Inter", "Georgia", "Menlo"]
    property int currentIndex: 0
    signal typefaceChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        anchors.fill: parent
        radius: 5
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 10
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.typefaces[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17.5; y: 3; width: 12; height: 14
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2); ctx.lineTo(5.5, 2.7); ctx.lineTo(8.0, 5.2)
                ctx.moveTo(3.0, 8.8); ctx.lineTo(5.5, 11.3); ctx.lineTo(8.0, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.typefaces.length
                root.typefaceChanged(root.currentIndex)
            }
        }
    }
}
