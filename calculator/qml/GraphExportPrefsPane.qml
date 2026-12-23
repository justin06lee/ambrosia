import QtQuick
import Ambrosia

// Grapher Export preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (650×56 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 650
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool transparentBackground: false

    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        x: 20; y: 20; width: 16; height: 16; radius: 4
        color: root.transparentBackground ? root.chkOn : root.chkOff
        Canvas {
            anchors.fill: parent; visible: root.transparentBackground
            property color ink: root.chkMark
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.transparentBackground = !root.transparentBackground }
    }
    Text {
        x: 42; y: 20; height: 16
        text: "Use Transparent Background when Exporting"
        color: root.ctrlInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
}
