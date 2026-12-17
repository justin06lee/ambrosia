import QtQuick
import Ambrosia

// Quartz Filter Image Compression pane, pixel-matched to macOS 26
// QuartzFilters.framework ComponentImageCompression.nib (554×36 pt).
Rectangle {
    id: root

    implicitWidth: 554
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string mode: "Automatic"
    property real quality: 0.5

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color trackEmpty: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackFill: Theme.dark ? "#434343" : "#cecece"
    readonly property color tickInk: Theme.dark ? "#565656" : "#b6b6b6"

    Text {
        x: 4; y: 10; width: 40; height: 16
        text: "Mode:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 52; y: 6; width: 139.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.mode; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text {
        x: 264; y: 10; width: 48.5; height: 16
        text: "Quality:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Regular ticked slider (320.5,10 124×16, 6pt track + 19×14 thumb)
    Item {
        x: 320.5; y: 10; width: 124; height: 16
        Rectangle { x: 0; y: 5; width: 124; height: 6; radius: 3; color: root.trackEmpty }
        Rectangle { x: 0; y: 5; width: 62; height: 6; radius: 3; color: root.trackFill }
        Rectangle { x: 9.5; y: 14.5; width: 1.5; height: 2; radius: 0.75; color: root.tickInk }
        Rectangle { x: 113; y: 14.5; width: 1.5; height: 2; radius: 0.75; color: root.tickInk }
        Rectangle {
            x: 52.5; y: 1; width: 19; height: 14; radius: 7; color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
    }
}
