// macOS 27.3 Print Panel Paper Size picker row (PMPaperSizes-view-478x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var paperSizes: []
    property int currentIndex: -1
    signal paperSizeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 7.5
        text: "Paper Size"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 408.5
        y: 3
        width: 57.5
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            visible: root.currentIndex >= 0 && root.currentIndex < root.paperSizes.length
            x: 8
            width: parent.width - 24
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.paperSizes.length) ? root.paperSizes[root.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 18
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#262626"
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
                if (root.paperSizes.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.paperSizes.length
                    root.paperSizeSelected(root.currentIndex)
                }
            }
        }
    }
}
