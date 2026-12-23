// macOS 27.3 Print Media & Quality Feed From row — pixel-matched to
// PrintingPrivate PMMediaQuality-view-478x30 in Dark & Light modes at 2x Retina.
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
    property alias dk: root.dark
    property string selectedTray: ""

    signal trayClicked()

    onDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 7
        text: "Feed From"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 442.5, 5)
    Item {
        x: 200
        y: 3
        width: 266
        height: 24

        Text {
            x: 0
            width: 230.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: root.selectedTray
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 242.5
            y: 2
            width: 20
            height: 20
            radius: 10
            color: popMa.pressed
                ? (root.dark ? "#444242" : "#dadada")
                : (root.dark ? "#353333" : "#ebebeb")

            Canvas {
                id: chevCanvas
                x: 4
                y: 3
                width: 12
                height: 14
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3, 5.2)
                    ctx.lineTo(6, 2.2)
                    ctx.lineTo(9, 5.2)
                    ctx.moveTo(3, 8.8)
                    ctx.lineTo(6, 11.8)
                    ctx.lineTo(9, 8.8)
                    ctx.stroke()
                }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.trayClicked()
        }
    }
}
