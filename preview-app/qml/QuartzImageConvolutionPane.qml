import QtQuick
import Ambrosia

// Quartz Filter Image Convolution pane, pixel-matched to macOS 26
// QuartzFilters.framework ComponentImageConvolution.nib (541×36 pt).
Rectangle {
    id: root

    implicitWidth: 541
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string convolutionType: "None"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color trackEmpty: Theme.dark ? "#343434" : "#dedede"
    readonly property color tickInk: Theme.dark ? "#343434" : "#dedede"

    Text {
        x: 4; y: 10; width: 35.5; height: 16
        text: "Type:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 47.5; y: 6; width: 98.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.convolutionType; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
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
        x: 264; y: 10; width: 47; height: 16
        text: "Radius:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Item {
        x: 319; y: 10; width: 124; height: 16
        Rectangle { x: 0; y: 5; width: 124; height: 6; radius: 3; color: root.trackEmpty }
        Repeater {
            model: [35, 61, 87, 113]
            Rectangle { x: modelData; y: 14; width: 2; height: 2; radius: 1; color: root.tickInk }
        }
        Rectangle {
            x: 0; y: 1; width: 19; height: 14; radius: 7; color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
    }
}
