import QtQuick
import Ambrosia

// Bluetooth File Exchange remote device browser pane, pixel-matched to macOS 26
// Bluetooth File Exchange.app FileTransferClientWindow.nib (405×365 pt).
Rectangle {
    id: root

    implicitWidth: 405
    implicitHeight: 365
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var entries: []
    property bool busy: true

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color hdrBg: Theme.dark ? "#1a1a1a" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#252525" : "#f4f5f5"
    readonly property color hdrLine1: Theme.dark ? "#343434" : "#cbcbcb"
    readonly property color hdrLine2: Theme.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color colSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color botLine: Theme.dark ? "#353535" : "#e5e5e5"

    // Header
    Rectangle {
        x: 0; y: 0; width: 405; height: 28
        color: root.hdrBg
        Text { x: 10; y: 7; height: 14; text: "Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 307; y: 6; width: 1; height: 16; color: root.colSep }
        Text { x: 313; y: 7; height: 14; text: "Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 374; y: 6; width: 1; height: 16; color: root.colSep }
        Rectangle { x: 0; y: 27; width: 405; height: 1; color: root.hdrLine1 }
    }

    // Alternating rows body
    Item {
        x: 0; y: 28; width: 405; height: 310
        clip: true
        Repeater {
            model: 18
            Rectangle {
                x: 0; y: index * 18; width: 405; height: 18
                color: index % 2 === 0 ? root.rowEven : root.rowOdd
            }
        }
        Rectangle { x: 0; y: 0; width: 405; height: 0.5; color: root.hdrLine2 }
    }

    Rectangle { x: 0; y: 338; width: 405; height: 1; color: root.botLine }

    // Bottom activity indicator
    Canvas {
        visible: root.busy
        x: 384; y: 344; width: 16; height: 16
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.translate(8, 8)
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                var a = 0.25 + 0.55 * (i / 7)
                ctx.fillStyle = dark ? ("rgba(160,160,160," + a + ")") : ("rgba(90,90,90," + a + ")")
                ctx.beginPath()
                ctx.roundedRect(-0.85, -7.0, 1.7, 4.2, 0.85, 0.85)
                ctx.fill()
                ctx.restore()
            }
        }
    }
}
