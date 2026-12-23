import QtQuick
import Ambrosia

// Finder AirDrop / Transfer progress row, pixel-matched to macOS 27.3
// Finder.app AirDropProgressView.nib (356×65 pt).
Rectangle {
    id: root

    implicitWidth: 356
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string titleText: "Copying \"something\" to \"some place\""
    property string detailText: "64.0 MB of 1.33 GB - Estimating time remaining..."
    property real progress: 0.0

    signal cancelClicked()

    readonly property color titleInk: dark ? "#e0e0e0" : "#242424"
    readonly property color detailInk: dark ? "#c6c5c5" : "#404040"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color stopBg: dark ? "#5e5d5d" : "#c3c3c3"
    readonly property color stopCross: dark ? "#242222" : "#ffffff"

    Text {
        x: 62; y: 8; width: 265; height: 14
        text: root.titleText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 62; y: 26; width: 261; height: 8; radius: 4
        color: root.trackBorder
        clip: true

        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1
            radius: 3.5; color: root.trackFill
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: 8; radius: 4
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
        }
    }

    Rectangle {
        x: 332; y: 23.5; width: 11; height: 11; radius: 5.5
        color: root.stopBg
        Canvas {
            anchors.fill: parent
            property color ink: root.stopCross
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 3.4); ctx.lineTo(7.6, 7.6)
                ctx.moveTo(7.6, 3.4); ctx.lineTo(3.4, 7.6)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Text {
        x: 62; y: 39; width: 272; height: 14
        text: root.detailText
        color: root.detailInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
