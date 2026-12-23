import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Finder AirDrop Turn On Wi-Fi pane (AirDropNotAvailableView.nib, 413x278).
Item {
    id: root
    implicitWidth: 413
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    signal turnOnWifiRequested()

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color emblemInk: dk ? "#5a5959" : "#bdbdbd"
    readonly property color titleInk: dk ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnInk: dk ? "#e5e5e5" : "#303030"

    onDkChanged: emblemCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Concentric AirDrop vector emblem (center 206.75, 87.25)
    Canvas {
        id: emblemCanvas
        x: 146
        y: 26
        width: 122
        height: 118
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 60.75
            var cy = 61.25

            ctx.fillStyle = root.emblemInk
            ctx.beginPath()
            ctx.arc(cx, cy, 7.25, 0, Math.PI * 2, false)
            ctx.fill()

            ctx.strokeStyle = root.emblemInk
            ctx.lineWidth = 6.5
            ctx.lineCap = "round"
            var radii = [20.5, 36.75, 53.0]
            var gaps = [29.0, 27.0, 25.5]
            for (var i = 0; i < 3; i++) {
                var a0 = (90 + gaps[i]) * Math.PI / 180
                var a1 = (450 - gaps[i]) * Math.PI / 180
                ctx.beginPath()
                ctx.arc(cx, cy, radii[i], a0, a1, false)
                ctx.stroke()
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 158
        text: "AirDrop"
        font.family: Theme.uiFont
        font.pixelSize: 20
        color: root.titleInk
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 188
        text: "AirDrop lets you send files wirelessly to people around you."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleInk
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 204
        text: "To use AirDrop, turn on Wi-Fi."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 153
        y: 234
        width: 108.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Turn On Wi-Fi"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.turnOnWifiRequested()
        }
    }
}
