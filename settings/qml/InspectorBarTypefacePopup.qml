// macOS 27.3 AppKit Inspector Bar typeface popup (NSInspectorBarItems.nib, 98x22).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 98
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var typefaces: ["Typeface", "Helvetica", "Inter", "Georgia", "Menlo"]
    property int currentIndex: 0
    signal typefaceChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0
        y: 1
        width: parent.width
        height: parent.height - 2
        radius: 5
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            x: 10
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.typefaces[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17.5; y: 3; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#262626"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.5); ctx.lineTo(5.5, 3.2); ctx.lineTo(7.8, 5.5)
                ctx.moveTo(3.2, 8.5); ctx.lineTo(5.5, 10.8); ctx.lineTo(7.8, 8.5)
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
