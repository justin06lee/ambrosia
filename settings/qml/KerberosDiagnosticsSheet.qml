import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Diagnostics sheet, pixel-matched to macOS 26
// Ticket Viewer.app KTVDialogs.nib (877×499 pt).
Rectangle {
    id: root

    implicitWidth: 877
    implicitHeight: 499
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string diagnosticText: ""

    signal closeClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    // Key outline glyph (33.3×50 at 28,15.5)
    Canvas {
        x: 28; y: 15.5; width: 34; height: 50
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = Theme.dark ? "#8e8e93" : "#6e6e73"
            ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(16.5, 13.5, 11, 0, Math.PI * 2); ctx.stroke()
            ctx.fillStyle = Theme.dark ? "#8e8e93" : "#6e6e73"
            ctx.beginPath(); ctx.arc(16.5, 10.5, 2.2, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath()
            ctx.moveTo(13.5, 24.5); ctx.lineTo(13.5, 44.5); ctx.lineTo(16.5, 47.5); ctx.lineTo(22.5, 41.5)
            ctx.lineTo(19.5, 38.5); ctx.lineTo(22.5, 35.5); ctx.lineTo(19.5, 32.5); ctx.lineTo(19.5, 24.5)
            ctx.stroke()
        }
    }

    Text {
        x: 101; y: 29; width: 756; height: 16
        text: "Diagnostic information"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Diagnostic log view (20,89 837×347)
    Rectangle {
        x: 20; y: 89; width: 837; height: 347
        color: Theme.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#353535" : "#e5e5e5"

        Text {
            x: 8; y: 8; width: 821; height: 331
            text: root.diagnosticText
            color: root.labelInk; font.family: Theme.monoFont; font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        x: 798.5; y: 456; width: 58.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Close"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.closeClicked() }
    }
}
