// macOS 27.3 Golden Gate Automator Start Music Visuals full-screen checkbox row — pixel-matched to
// StartiTunesVisuals main-view-231x39 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 231
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool fullScreen: false

    signal fullScreenToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Item {
        x: 10
        y: 12
        width: 82
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.fullScreen
                ? (root.dk ? "#434141" : "#dbdbdb")
                : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: tick
                anchors.fill: parent
                visible: root.fullScreen
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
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
                    function onDkChanged() { tick.requestPaint() }
                    function onFullScreenChanged() { tick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Full screen"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.fullScreen = !root.fullScreen
                root.fullScreenToggled(root.fullScreen)
            }
        }
    }
}
