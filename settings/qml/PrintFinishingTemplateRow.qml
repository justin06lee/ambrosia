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
        color: root.dark ? "#2a2828" : "#f8f8f8"
        border.width: 1
        border.color: root.dark ? "#302e2e" : "#f1f1f1"

        Text {
            x: 13
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#fbfbfb" : "#050505"
        }

        // macOS 27.3 borderless PMPopUpButton inside Print card (right-aligned value + 20x20 circular badge at 447.5, 7)
        Item {
            x: 200
            y: 5
            width: 271
            height: 24

            Text {
                x: 0
                width: 235.5
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                text: root.templates[root.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.dark ? "#e0e0e0" : "#242424"
            }

            Rectangle {
                x: 247.5
                y: 2
                width: 20
                height: 20
                radius: 10
                color: popArea.pressed
                    ? (root.dark ? "#484747" : "#d6d6d6")
                    : (root.dark ? "#3a3939" : "#e5e5e5")

                Canvas {
                    id: chevCanvas
                    x: 4
                    y: 4
                    width: 12
                    height: 12
                    property bool isDark: root.dark
                    onIsDarkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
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
