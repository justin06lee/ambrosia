import QtQuick
import Ambrosia

// Disc Burn Progress sheet, pixel-matched to macOS 27.3
// DiscRecordingUI.framework SimpleBurnProgress.nib (428×139 pt).
Rectangle {
    id: root

    implicitWidth: 428
    implicitHeight: 139
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string descriptionText: "Burn Description - do not localize"
    property string statusText: "Status Text - do not localize"
    property real progress: 0.0

    signal stopClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    // Hand-drawn optical burn emblem (56×56 at 23.5, 19)
    Canvas {
        x: 23.5; y: 19; width: 56; height: 56
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var cx = 28, cy = 28, r = 27
            ctx.save()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.clip()
            var bg = ctx.createRadialGradient(cx, cy - 10, 4, cx, cy, r)
            bg.addColorStop(0, "#464646"); bg.addColorStop(1, "#141414")
            ctx.fillStyle = bg; ctx.fillRect(0, 0, 56, 56)
            var wg = ctx.createLinearGradient(0, 2, 0, 54)
            wg.addColorStop(0, "#ffd85a"); wg.addColorStop(0.55, "#fff466"); wg.addColorStop(1, "#e8d238")
            ctx.fillStyle = wg
            for (var i = 0; i < 3; i++) {
                var a0 = -Math.PI / 2 - Math.PI / 6 + i * (2 * Math.PI / 3)
                ctx.beginPath(); ctx.moveTo(cx, cy); ctx.arc(cx, cy, r, a0, a0 + Math.PI / 3); ctx.closePath(); ctx.fill()
            }
            var gloss = ctx.createLinearGradient(0, 1, 0, 26)
            gloss.addColorStop(0, "rgba(255,255,255,0.52)"); gloss.addColorStop(1, "rgba(255,255,255,0.0)")
            ctx.fillStyle = gloss; ctx.beginPath(); ctx.ellipse(cx - 20, 3, 40, 20); ctx.fill()
            ctx.restore()
        }
    }

    Text {
        x: 101; y: 15.5; width: 308; height: 16
        text: root.descriptionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 100; y: 64; width: 308; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1
            radius: 3.5; color: root.trackFill
        }
        Item {
            x: 0; y: 0
            width: Math.max(4, Math.min(308, Math.round(308 * root.progress)))
            height: 8; clip: true
            Rectangle { width: Math.max(8, parent.width); height: 8; radius: 4; color: "#aaaaaa" }
        }
    }

    Text {
        x: 101; y: 101; width: 230; height: 14
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 338; y: 95; width: 70; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Stop"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stopClicked() }
    }
}
