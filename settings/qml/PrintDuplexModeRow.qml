// macOS 27.3 Print Panel Double-sided popup row (PMDuplex-view-478x30).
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
    property var modes: ["Off", "On", "On (Short Edge)"]
    property int currentIndex: 0
    signal modeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 7
        text: "Double-sided"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 442.5, 5)
    Item {
        x: 310
        y: 3
        width: 156
        height: 24

        Text {
            x: 0
            width: 120.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: root.modes[root.currentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 132.5
            y: 2
            width: 20
            height: 20
            radius: 10
            color: root.dark ? "#353333" : "#ebebeb"

            Canvas {
                id: duplexChev
                x: 3
                y: 2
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
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.modes.length
                root.modeSelected(root.currentIndex)
            }
        }
    }
}
