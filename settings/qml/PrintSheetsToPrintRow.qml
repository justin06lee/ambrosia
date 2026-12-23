// macOS 27.3 Print Dialog Sheets to Print row — pixel-matched to PMPaperHandling-view-478x30-4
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
    property var options: ["All Sheets", "Odd Only", "Even Only"]
    property int currentIndex: 0
    readonly property string currentText: options[currentIndex] || "All Sheets"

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
        width: 140
        height: 16
        text: "Sheets to Print"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 442.5, 5)
    Item {
        x: 310
        y: 3
        width: 156
        height: 24

        Text {
            x: 0
            y: 4
            width: 120.5
            height: 16
            text: root.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Rectangle {
            x: 132.5
            y: 2
            width: 20
            height: 20
            radius: 10
            color: root.popupFill

            Canvas {
                id: sheetsChev
                x: 4
                y: 2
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
                    function onDarkChanged() { sheetsChev.requestPaint() }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentIndex = (root.currentIndex + 1) % root.options.length
        }
    }
}
