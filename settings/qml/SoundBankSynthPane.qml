// macOS 27.3 Apple Sound Bank Synthesizer (DLS) Audio Unit pane — pixel-matched to
// DLSUI (CoreAudioAUUI.bundle, 518x243) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 518
    implicitHeight: 243
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int bankIndex: 0
    property var soundBanks: ["QuickTime Music Synthesizer"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 8
        width: 180
        height: 14
        text: "Apple Sound Bank Synthesizer"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Bold
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: 30
        width: 108
        height: 14
        text: "Sound Bank:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Sound Bank popup
    Rectangle {
        x: 134
        y: 27
        width: 194
        height: 20
        radius: 5
        color: root.popupFill

        Text {
            x: 10
            y: 0
            width: 164
            height: 20
            text: root.soundBanks[root.bankIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: bankChevron
            x: 178
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(4.75, 1.75)
                ctx.lineTo(7.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(4.75, 10.25)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { bankChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.bankIndex = (root.bankIndex + 1) % root.soundBanks.length
        }
    }
}
