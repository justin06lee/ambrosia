import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Diagnostics sheet, pixel-matched to macOS 27.3 Golden Gate
// Ticket Viewer.app KTVDialogs.nib (877×499 pt).
Rectangle {
    id: root

    implicitWidth: 877
    implicitHeight: 499
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string diagnosticText: ""

    signal closeClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Key outline glyph (33.3×50 at 28,15.5)
    Canvas {
        id: diagKeyIcon
        x: 28; y: 15.5; width: 34; height: 50
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#98989d" : "#6e6e73"
            ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(16.5, 13.5, 11, 0, Math.PI * 2); ctx.stroke()
            ctx.fillStyle = root.dark ? "#98989d" : "#6e6e73"
            ctx.beginPath(); ctx.arc(16.5, 10.5, 2.2, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath()
            ctx.moveTo(13.5, 24.5); ctx.lineTo(13.5, 44.5); ctx.lineTo(16.5, 47.5); ctx.lineTo(22.5, 41.5)
            ctx.lineTo(19.5, 38.5); ctx.lineTo(22.5, 35.5); ctx.lineTo(19.5, 32.5); ctx.lineTo(19.5, 24.5)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { diagKeyIcon.requestPaint() } }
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
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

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
