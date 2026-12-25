// macOS 27.3 Golden Gate Automator Speak Text voice picker row — pixel-matched to
// SpeakText main-view-191x39 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 191
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var voices: ["Samantha", "Alex", "Daniel"]
    property int currentIndex: -1

    signal voiceSelected(int index, string voice)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 12
        text: "Voice:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 50.5
        y: 9
        width: 130.5
        height: 20
        radius: 5
        color: ma.pressed
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: (root.currentIndex >= 0 && root.currentIndex < root.voices.length)
                ? String(root.voices[root.currentIndex])
                : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.voices.length
                root.voiceSelected(root.currentIndex, root.voices[root.currentIndex])
            }
        }
    }
}
