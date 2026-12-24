import QtQuick
import Ambrosia

// QuickTime Player Share / Publish Header Bar (ShareYouTube.nib, 595x66).
// Pixel-matched against macOS 27.3 Golden Gate QuickTime Player.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 595
    implicitHeight: 66
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string titleText: "Publish your movie to YouTube"
    property string serviceWordmark: "Video"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia video-publish emblem (x=52, y=15, w=121, h=27)
    Item {
        x: 52
        y: 15
        width: 121
        height: 27

        Rectangle {
            x: 0
            y: 1
            width: 36
            height: 25
            radius: 7
            color: "#e62424"

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.fillStyle = "#ffffff"
                    ctx.beginPath()
                    ctx.moveTo(14.5, 7.5)
                    ctx.lineTo(24.5, 12.5)
                    ctx.lineTo(14.5, 17.5)
                    ctx.closePath()
                    ctx.fill()
                }
            }
        }

        Text {
            x: 42
            anchors.verticalCenter: parent.verticalCenter
            text: root.serviceWordmark
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 18 })
            color: root.textPrimary
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 201
        y: 19
        width: 374
        height: 18
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.variableAxes: ({ opsz: 14 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Bottom separator rule (x=20, y=49.5, w=555, h=1)
    Rectangle {
        x: 20
        y: 49.5
        width: 555
        height: 1
        color: root.ruleColor
    }
}
