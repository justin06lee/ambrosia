import QtQuick
import Ambrosia

// macOS 27.3 Print Finishing Template Row — pixel-matched to PMFinishingOptions-view-484x34 (484x34pt)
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
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: root.dark ? "#2c2b2b" : "#f9f9f9"
        border.width: 1
        border.color: root.dark ? "#353434" : "#f4f4f4"

        Text {
            x: 13
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#ffffff" : "#000000"
        }

        Rectangle {
            x: 413.5
            y: 5
            width: 57.5
            height: 24
            radius: 6
            color: popArea.pressed
                ? (root.dark ? "#4d4c4c" : "#dcdcdc")
                : (root.dark ? "#414040" : "#eaeaea")

            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.templates[root.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#e5e5e5" : "#2c2c2c"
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
                    ctx.strokeStyle = isDark ? "#e5e5e5" : "#2c2c2c"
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
