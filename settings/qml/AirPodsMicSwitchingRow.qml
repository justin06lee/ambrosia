// macOS 27.3 Golden Gate AirPods Microphone switching row — pixel-matched to
// AudioOptionsViewMicSwitching-view-316x24 (316x24) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 316
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var modes: ["Automatically Switch", "Always Left AirPod", "Always Right AirPod"]
    property int currentIndex: 0
    readonly property string currentText: modes[currentIndex] || "Automatically Switch"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popupFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popupText: dark ? "#e5e5e5" : "#262626"
    readonly property color chevColor: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 58.5
        y: 4.5
        width: 78
        height: 16
        text: "Microphone:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 142
        y: 0
        width: 174
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 12
            y: 4.5
            width: parent.width - 28
            height: 16
            text: root.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: micChev
            x: parent.width - 17
            y: 4
            width: 12
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevColor
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { micChev.requestPaint() } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentIndex = (root.currentIndex + 1) % root.modes.length
        }
    }
}
