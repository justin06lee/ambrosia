import QtQuick
import Ambrosia

// macOS 26 Print Finishing Template Row — pixel-matched to PMFinishingOptions-view-484x34 (484x34pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Finishing Template"
    property var templates: ["", "Staple", "Punch", "Fold"]
    property int currentIndex: 0
    signal templateChanged(int index, string name)

    width: 484
    height: 34
    implicitWidth: 484
    implicitHeight: 34
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.dark ? "#242424" : "#efefef"
        border.width: 1
        border.color: root.dark ? "#2a2a2a" : "#e8e8e8"

        Text {
            x: 13.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.dark ? "#ffffff" : "#000000"
        }

        Rectangle {
            x: 413.5
            y: 5
            width: 57.5
            height: 24
            radius: 6
            color: popArea.pressed
                ? (root.dark ? "#424242" : "#d0d0d0")
                : (root.dark ? "#353535" : "#dddddd")

            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.templates[root.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#e0e0e0" : "#222222"
            }

            Canvas {
                id: chevCanvas
                x: 39.5
                y: 6
                width: 12
                height: 12
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e0e0e0" : "#222222"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.5, 4.5)
                    ctx.lineTo(5.5, 1.5)
                    ctx.lineTo(8.5, 4.5)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(2.5, 7.5)
                    ctx.lineTo(5.5, 10.5)
                    ctx.lineTo(8.5, 7.5)
                    ctx.stroke()
                }
            }

            MouseArea {
                id: popArea
                anchors.fill: parent
                onClicked: {
                    root.currentIndex = (root.currentIndex + 1) % root.templates.length
                    root.templateChanged(root.currentIndex, root.templates[root.currentIndex])
                }
            }
        }
    }
}
