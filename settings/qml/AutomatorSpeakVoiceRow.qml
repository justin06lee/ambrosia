// macOS 26 Automator Speak Text voice picker row — pixel-matched to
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

    property bool dk: Theme.dark
    property var voices: ["loading...", "Samantha", "Alex", "Daniel"]
    property int currentIndex: 0

    signal voiceSelected(int index, string voice)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 12.5
        text: "Voice:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 50.5
        y: 9
        width: 130
        height: 20
        radius: 5
        color: ma.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: root.voices[root.currentIndex] || "loading..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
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
