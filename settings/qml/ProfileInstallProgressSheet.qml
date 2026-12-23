import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ConfigurationProfilesUI.framework/CPUI_Progress.nib (480x148).
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "<Do not localize>"
    property string statusText: "<Do not localize>"
    property real progress: 0.0
    signal cancelRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color bezelBand: dark ? "#2c2a2a" : "#f1f1f1"
    readonly property color bezelStroke: dark ? "#6a6969" : "#b8b8b8"
    readonly property color pbRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color pbTrack: dark ? "#353333" : "#f0f0f0"

    onDarkChanged: bezelCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Open-side recessed _NSImageBezelView (x=17, y=17, 64x64)
    Canvas {
        id: bezelCanvas
        x: 17; y: 17; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var r = 6.5
            ctx.save()
            ctx.beginPath()
            ctx.rect(0, 0, 64, 9)
            ctx.clip()
            ctx.fillStyle = root.bezelBand
            ctx.beginPath()
            ctx.roundedRect(1.5, 1.5, 61, 61, r, r)
            ctx.fill()
            ctx.strokeStyle = root.bezelStroke
            ctx.lineWidth = 1.5
            ctx.beginPath()
            ctx.roundedRect(1.5, 1.5, 61, 61, r, r)
            ctx.stroke()
            ctx.restore()

            ctx.save()
            ctx.beginPath()
            ctx.rect(0, 55, 64, 9)
            ctx.clip()
            ctx.fillStyle = root.bezelBand
            ctx.beginPath()
            ctx.roundedRect(1.5, 1.5, 61, 61, r, r)
            ctx.fill()
            ctx.strokeStyle = root.bezelStroke
            ctx.lineWidth = 1.5
            ctx.beginPath()
            ctx.roundedRect(1.5, 1.5, 61, 61, r, r)
            ctx.stroke()
            ctx.restore()
        }
    }

    Text {
        x: 95; y: 20; width: 365; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 95; y: 44; width: 374; height: 14
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // Nested-rim 374x8 macOS 27.3 progress bar (x=95, y=71)
    Rectangle {
        x: 95; y: 71; width: 374; height: 8; radius: 4
        color: root.pbRim
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.pbTrack
            clip: true
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 3.5
                color: "#aaaaaa"
            }
        }
    }

    Rectangle {
        x: 394; y: 104; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
