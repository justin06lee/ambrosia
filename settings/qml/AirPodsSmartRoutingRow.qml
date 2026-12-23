// macOS 27.3 Golden Gate AirPods Connect to This Mac smart routing row — pixel-matched to
// AudioOptionsViewSmartRouting-view-399x24 (399x24) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 399
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var modes: ["Automatically", "When Last Connected to This Mac"]
    property int currentIndex: 0
    readonly property string currentText: modes[currentIndex] || "Automatically"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupText: dark ? "#e5e5e5" : "#303030"
    readonly property color chevColor: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 5
        y: 4
        width: 132
        height: 16
        text: "Connect to This Mac:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 143
        y: 0
        width: 256
        height: 24
        radius: 7
        color: root.popupFill

        Text {
            x: 12
            y: 4
            width: parent.width - 28
            height: 16
            text: root.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: routeChev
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
            Connections { target: root; function onDarkChanged() { routeChev.requestPaint() } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentIndex = (root.currentIndex + 1) % root.modes.length
        }
    }
}
