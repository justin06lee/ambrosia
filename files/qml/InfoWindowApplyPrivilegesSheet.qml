import QtQuick
import Ambrosia

// Finder Apply Privileges Progress Sheet (Finder.app/InfoWindowApplyToWindow.nib, 424x60).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 424
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string statusText: qsTr("Applying privileges to “^0”")
    property real progress: 0.0
    signal cancelClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelClicked()
    }

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color barRim: dk ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dk ? "#353333" : "#f0f0f0"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 32x32 brushed-steel gear emblem (11, 14, 32x32)
    Canvas {
        anchors.left: parent.left
        anchors.leftMargin: 11
        y: 14
        width: 32
        height: 32
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 16, cy = 16
            var g = ctx.createLinearGradient(0, 2, 0, 30)
            g.addColorStop(0.0, "#dcdcdc")
            g.addColorStop(1.0, "#8f8f8f")
            ctx.fillStyle = g

            // 10 gear teeth
            ctx.save()
            ctx.translate(cx, cy)
            for (var i = 0; i < 10; i++) {
                ctx.rotate(Math.PI * 2 / 10)
                ctx.fillRect(-2.0, -14.2, 4.0, 4.2)
            }
            ctx.restore()

            ctx.beginPath()
            ctx.arc(cx, cy, 11.2, 0, Math.PI * 2)
            ctx.fill()

            ctx.fillStyle = isDark ? "#242222" : "#ffffff"
            ctx.beginPath()
            ctx.arc(cx, cy, 6.2, 0, Math.PI * 2)
            ctx.fill()

            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.arc(cx, cy, 6.2, 0, Math.PI * 2)
            ctx.stroke()
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 57
        y: 6
        width: 350
        height: 14
        text: root.statusText
        textFormat: Text.PlainText
        elide: Text.ElideMiddle
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: Theme.axesFor(11, root.dk)
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Nested-rim progress bar (57, 33, 348x6)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 57
        y: 33
        width: 348
        height: 6
        radius: 3
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.barTrack
            clip: true

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: Math.max(3, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 2.5
                color: "#aaaaaa"
            }
        }
    }

    FocusTrap {
        active: root.visible
        target: root
    }
}
