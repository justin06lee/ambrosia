import QtQuick
import Ambrosia

// Finder Open With ▸ Other… compact accessory view, pixel-matched to macOS 27.3
// Finder.app ChooseAppAccessoryView.nib (317×41 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 317
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool alwaysOpenWith: true
    property string noteText: "App Supports Doc"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    // Centered "Always Open With" checkbox (92.5,0 132×16)
    Item {
        x: 92.5; y: 0; width: 132; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.alwaysOpenWith ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: root.alwaysOpenWith
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Always Open With"
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysOpenWith = !root.alwaysOpenWith }
    }

    // Bottom compatibility note row: original Ambrosia warning glyph (98.5,25 16×16) + text (120.5,25)
    Canvas {
        x: 98.5; y: 25; width: 16; height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.beginPath()
            ctx.moveTo(8.0, 1.5); ctx.lineTo(14.5, 13.8); ctx.lineTo(1.5, 13.8); ctx.closePath()
            ctx.fillStyle = "#f4bd08"
            ctx.fill()
            ctx.lineWidth = 1.1; ctx.lineJoin = "round"
            ctx.strokeStyle = isDark ? "#fff4c2" : "#c79200"
            ctx.stroke()
            ctx.fillStyle = isDark ? "#ffffff" : "#242222"
            ctx.fillRect(7.35, 5.5, 1.3, 4.5)
            ctx.beginPath(); ctx.arc(8.0, 11.7, 0.85, 0, Math.PI * 2); ctx.fill()
        }
    }
    Text {
        x: 122.5; y: 25; width: 100.5; height: 16
        text: root.noteText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
}
