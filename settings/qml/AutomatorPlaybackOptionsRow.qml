// macOS 26 Automator Play Music Playlist Repeat & Shuffle row — pixel-matched to
// PlayiTunesPlaylist main-view-139x34 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 139
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property bool repeatEnabled: false
    property bool shuffleEnabled: false

    signal repeatToggled(bool enabled)
    signal shuffleToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 10
        y: 11
        width: 58
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.repeatEnabled
                ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: repTick
                anchors.fill: parent
                visible: root.repeatEnabled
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
                    function onDkChanged() { repTick.requestPaint() }
                    function onRepeatEnabledChanged() { repTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Repeat"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.repeatEnabled = !root.repeatEnabled
                root.repeatToggled(root.repeatEnabled)
            }
        }
    }

    Item {
        x: 73
        y: 11
        width: 58
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.shuffleEnabled
                ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: shufTick
                anchors.fill: parent
                visible: root.shuffleEnabled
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
                    function onDkChanged() { shufTick.requestPaint() }
                    function onShuffleEnabledChanged() { shufTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Shuffle"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.shuffleEnabled = !root.shuffleEnabled
                root.shuffleToggled(root.shuffleEnabled)
            }
        }
    }
}
