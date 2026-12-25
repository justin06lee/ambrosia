import QtQuick
import Ambrosia 1.0

// Cloud file retrieval progress sheet matched to macOS 27.3
// iCloud.app/RetrievingDialog.nib (340x88).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusText: "Retrieving…"
    property real progress: 0.0

    signal cancelled()

    implicitWidth: 340
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: matchNib ? "#aaaaaa" : (dark ? "#0a84ff" : "#007aff")
    readonly property color stopBg: dark ? "#121111" : "#7f7f7f"
    readonly property color stopBgHover: dark ? "#1c1a1a" : "#6b6b6b"
    readonly property color stopInk: dark ? "#383636" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 rounded squircle cloud sync emblem
    Canvas {
        x: 12
        y: 12
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Rounded tile backdrop
            var r = 11.5
            var x0 = 6.5, y0 = 6.5, w = 51, h = 51
            var bgGrad = ctx.createLinearGradient(0, y0, 0, y0 + h)
            bgGrad.addColorStop(0, "#ffffff")
            bgGrad.addColorStop(1, "#f1f1f2")
            ctx.fillStyle = bgGrad
            ctx.beginPath()
            ctx.moveTo(x0 + r, y0)
            ctx.lineTo(x0 + w - r, y0)
            ctx.quadraticCurveTo(x0 + w, y0, x0 + w, y0 + r)
            ctx.lineTo(x0 + w, y0 + h - r)
            ctx.quadraticCurveTo(x0 + w, y0 + h, x0 + w - r, y0 + h)
            ctx.lineTo(x0 + r, y0 + h)
            ctx.quadraticCurveTo(x0, y0 + h, x0, y0 + h - r)
            ctx.lineTo(x0, y0 + r)
            ctx.quadraticCurveTo(x0, y0, x0 + r, y0)
            ctx.closePath()
            ctx.fill()

            if (!isDark) {
                ctx.strokeStyle = "#dcdcdc"
                ctx.lineWidth = 0.8
                ctx.stroke()
            }

            // Layered original cloud silhouette
            var cloudGrad = ctx.createLinearGradient(14, 20, 50, 46)
            cloudGrad.addColorStop(0, "#87dafc")
            cloudGrad.addColorStop(0.55, "#3bb0f9")
            cloudGrad.addColorStop(1, "#357bf0")
            ctx.fillStyle = cloudGrad
            ctx.beginPath()
            ctx.arc(21.5, 36.5, 9.5, Math.PI * 0.5, Math.PI * 1.55)
            ctx.arc(34.0, 29.0, 12.2, Math.PI * 1.05, Math.PI * 1.98)
            ctx.arc(44.5, 37.5, 8.5, Math.PI * 1.48, Math.PI * 0.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 88
        y: 23.5
        width: 220
        height: 18
        text: root.matchNib ? "[Retrieving…]" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: -0.25
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        font.weight: Font.Medium
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // 204x8 pill progress bar with 0.5pt outer rim
    Rectangle {
        x: 88
        y: 50
        width: 204
        height: 8
        radius: 4
        color: root.trackRim

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: root.matchNib
                    ? 3.5
                    : Math.max(0, Math.min(parent.width, parent.width * root.progress))
                height: parent.height
                radius: 3.5
                color: root.barFill
                visible: width > 0
            }
        }
    }

    // Circular stop/cancel button (14x14 at 309,47)
    Rectangle {
        x: 309
        y: 47
        width: 14
        height: 14
        radius: 7
        color: stopMa.containsMouse ? root.stopBgHover : root.stopBg

        Canvas {
            anchors.fill: parent
            property color ink: root.stopInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.3, 4.3)
                ctx.lineTo(9.7, 9.7)
                ctx.moveTo(9.7, 4.3)
                ctx.lineTo(4.3, 9.7)
                ctx.stroke()
            }
        }

        MouseArea {
            id: stopMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
