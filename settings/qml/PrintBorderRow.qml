// macOS 27.3 Print Dialog Border row — pixel-matched to PMLayout-view-478x30-3
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var borders: ["None", "Single Hairline", "Single Thin Line", "Double Hairline", "Double Thin Line"]
    property int currentIndex: 0
    readonly property string currentText: borders[currentIndex] || "None"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 100
        height: 16
        text: "Border"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 316.5
        y: 3
        width: 149.5
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 12
            y: 4
            width: parent.width - 28
            height: 16
            text: root.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: borderChev
            x: parent.width - 17
            y: 4
            width: 12
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 6.2)
                ctx.lineTo(6.0, 3.2)
                ctx.lineTo(9.0, 6.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.8)
                ctx.lineTo(6.0, 12.8)
                ctx.lineTo(9.0, 9.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { borderChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentIndex = (root.currentIndex + 1) % root.borders.length
        }
    }
}
