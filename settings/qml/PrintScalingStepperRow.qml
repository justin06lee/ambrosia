// macOS 26 Print Panel Scaling stepper row (PMScaling-view-478x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30

    property bool isDark: Theme.dark
    property int scalePercent: 100
    property int minScale: 1
    property int maxScale: 1000
    signal scaleChangedByUser(int value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7.5
        text: "Scaling"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 381
        y: 2
        width: 62
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent + "%"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onEditingFinished: {
                var n = parseInt(text.replace("%", ""), 10)
                if (!isNaN(n)) {
                    root.scalePercent = Math.max(root.minScale, Math.min(root.maxScale, n))
                    root.scaleChangedByUser(root.scalePercent)
                }
            }
        }
    }

    Item {
        x: 446
        y: 3
        width: 20
        height: 24

        Canvas {
            id: scaleStepper
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 6, 6)
                ctx.fillStyle = darkMode ? "#303030" : "#e3e3e3"
                ctx.fill()

                ctx.fillStyle = darkMode ? "#505050" : "#c3c3c3"
                ctx.fillRect(3, 11.5, width - 6, 1)

                ctx.strokeStyle = darkMode ? "#cccccc" : "#3a3a3a"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.7)
                ctx.lineTo(13.5, 8.2)
                ctx.moveTo(6.5, 15.8)
                ctx.lineTo(10.0, 19.3)
                ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.scalePercent < root.maxScale) {
                    root.scalePercent++
                    root.scaleChangedByUser(root.scalePercent)
                }
            }
        }

        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.scalePercent > root.minScale) {
                    root.scalePercent--
                    root.scaleChangedByUser(root.scalePercent)
                }
            }
        }
    }
}
