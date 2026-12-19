// macOS 26 Automator Import Audio Files encoder row — pixel-matched to
// ImportAudioFiles main-view-410x39 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 410
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var encoders: ["AAC Encoder", "AIFF Encoder", "Apple Lossless Encoder", "MP3 Encoder", "WAV Encoder"]
    property int encoderIndex: 0
    property bool deleteSourceFiles: false

    signal encoderSelected(int index, string encoder)
    signal deleteSourceToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10.5
        y: 13.5
        text: "Using:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 51.5
        y: 10
        width: 143
        height: 20
        radius: 5
        color: encMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: root.encoders[root.encoderIndex] || "AAC Encoder"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Canvas {
            id: encChev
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
                function onDkChanged() { encChev.requestPaint() }
            }
        }

        MouseArea {
            id: encMa
            anchors.fill: parent
            onClicked: {
                root.encoderIndex = (root.encoderIndex + 1) % root.encoders.length
                root.encoderSelected(root.encoderIndex, root.encoders[root.encoderIndex])
            }
        }
    }

    Item {
        x: 202.5
        y: 13
        width: 200
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.deleteSourceFiles
                ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: delTick
                anchors.fill: parent
                visible: root.deleteSourceFiles
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { delTick.requestPaint() }
                    function onDeleteSourceFilesChanged() { delTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Delete source files after encoding"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.deleteSourceFiles = !root.deleteSourceFiles
                root.deleteSourceToggled(root.deleteSourceFiles)
            }
        }
    }
}
