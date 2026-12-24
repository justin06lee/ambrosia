// macOS 27.3 Golden Gate System Settings ▸ Bluetooth ▸ AirPods / Headphones ▸ Listening Mode pane.
// Pixel-matched against macOS 27.3 AudioOptionsViewListeningMode-view-291x128 (291×128 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 291
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property int listeningMode: 0 // 0 = Normal, 1 = Noise Cancellation

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color activeBlue: "#0078ff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20.5
        y: 0
        text: "Listening Mode"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    component ModeButton: Item {
        id: btnItem
        property bool active: false
        property bool anc: false
        signal chosen()
        width: 54
        height: 54

        Canvas {
            id: modeCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = 27, cy = 27, r = 26.5
                ctx.fillStyle = btnItem.active ? "#0078ff" : "#ffffff"
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.fill()
                if (!btnItem.active && !root.dark) {
                    ctx.strokeStyle = "#e2e2e2"
                    ctx.lineWidth = 1.0
                    ctx.stroke()
                }

                var ink = btnItem.active ? "#ffffff" : "#868686"
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                // Headband arc
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(cx, cy - 0.5, 12.2, Math.PI * 0.92, Math.PI * 2.08)
                ctx.stroke()

                // Left earcup (tilted slightly inward)
                ctx.save()
                ctx.translate(cx - 8.2, cy + 6.8)
                ctx.rotate(-0.42)
                ctx.beginPath()
                ctx.roundedRect(-3.0, -7.2, 5.2, 14.4, 2.2, 2.2)
                ctx.fill()
                ctx.restore()

                // Right earcup
                ctx.save()
                ctx.translate(cx + 8.2, cy + 6.8)
                ctx.rotate(0.42)
                ctx.beginPath()
                ctx.roundedRect(-2.2, -7.2, 5.2, 14.4, 2.2, 2.2)
                ctx.fill()
                ctx.restore()

                // Noise cancellation outer zig-zag waves
                if (btnItem.anc) {
                    ctx.lineWidth = 1.4
                    ctx.beginPath()
                    // Left wave
                    ctx.moveTo(cx - 16.5, cy + 2.0)
                    ctx.lineTo(cx - 14.0, cy + 4.5)
                    ctx.lineTo(cx - 15.8, cy + 7.2)
                    ctx.lineTo(cx - 13.0, cy + 9.8)
                    ctx.lineTo(cx - 14.6, cy + 12.5)
                    ctx.lineTo(cx - 11.8, cy + 14.5)
                    // Right wave
                    ctx.moveTo(cx + 16.5, cy + 2.0)
                    ctx.lineTo(cx + 14.0, cy + 4.5)
                    ctx.lineTo(cx + 15.8, cy + 7.2)
                    ctx.lineTo(cx + 13.0, cy + 9.8)
                    ctx.lineTo(cx + 14.6, cy + 12.5)
                    ctx.lineTo(cx + 11.8, cy + 14.5)
                    ctx.stroke()
                }
            }
            Connections {
                target: btnItem
                function onActiveChanged() { modeCanvas.requestPaint() }
            }
            Connections {
                target: root
                function onDarkChanged() { modeCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: btnItem.chosen()
        }
    }

    ModeButton {
        x: 58.75
        y: 25.5
        active: root.listeningMode === 0
        anc: false
        onChosen: root.listeningMode = 0
    }

    ModeButton {
        x: 177.75
        y: 25.5
        active: root.listeningMode === 1
        anc: true
        onChosen: root.listeningMode = 1
    }

    Text {
        x: 64.5
        y: 90.5
        text: "Normal"
        color: root.listeningMode === 0 ? root.activeBlue : root.mutedTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 149.5
        y: 90.5
        text: "Noise Cancellation"
        color: root.listeningMode === 1 ? root.activeBlue : root.mutedTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.listeningMode === 1
        anchors.horizontalCenter: parent.horizontalCenter
        y: 114.5
        text: "Noise Cancellation reduces outside noise."
        color: root.mutedTextColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        renderType: Text.NativeRendering
    }
}
