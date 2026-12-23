// macOS 27.3 eGPU Force Disconnect apps alert sheet — pixel-matched to
// ForceQuitAppAlert-win-468x312 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 468
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var runningApps: []

    signal forceDisconnectClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chipStroke: dark ? "#9a9a9a" : "#7b7b7b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Vector eGPU chip glyph (37,25 15x15)
    Canvas {
        id: gpuChip
        x: 36
        y: 24
        width: 17
        height: 17
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.chipStroke
            ctx.fillStyle = root.chipStroke
            ctx.lineWidth = 1.15
            // outer die body
            ctx.beginPath()
            ctx.roundedRect(3.5, 3.5, 10, 10, 1.5, 1.5)
            ctx.stroke()
            // inner core
            ctx.beginPath()
            ctx.roundedRect(6.0, 6.0, 5, 5, 0.7, 0.7)
            ctx.stroke()
            // pins (3 per side)
            var offs = [5.5, 8.5, 11.5]
            for (var i = 0; i < offs.length; i++) {
                var p = offs[i]
                ctx.beginPath(); ctx.moveTo(p, 1.0); ctx.lineTo(p, 3.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(p, 13.5); ctx.lineTo(p, 16.0); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.0, p); ctx.lineTo(3.5, p); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(13.5, p); ctx.lineTo(16.0, p); ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { gpuChip.requestPaint() }
        }
    }

    // Header warning message
    Text {
        x: 87
        y: 13
        width: 354
        height: 44
        text: "The following apps are still using the eGPU.  They should be quit before the GPU can be safely disconnected."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelColor
        wrapMode: Text.WordWrap
    }

    // Bordered running apps list well (20,61 428x196)
    Rectangle {
        x: 20
        y: 61
        width: 428
        height: 196
        color: root.listBg
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.runningApps
            delegate: Item {
                required property string modelData
                width: ListView.view.width
                height: 22
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.labelColor
                }
            }
        }
    }

    // Force Disconnect button
    Rectangle {
        x: 317.5
        y: 268
        width: 130.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Force Disconnect"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.forceDisconnectClicked()
        }
    }
}
