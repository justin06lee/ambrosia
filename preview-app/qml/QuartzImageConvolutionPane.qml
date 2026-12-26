import QtQuick
import Ambrosia

// Quartz Filter Image Convolution pane, pixel-matched to macOS 27.3
// QuartzFilters.framework ComponentImageConvolution.nib (541×36 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 541
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string convolutionType: "None"

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color trackEmpty: dark ? "#403f3f" : "#ebebeb"
    readonly property color tickInk: dark ? "#403f3f" : "#ebebeb"

    Text {
        x: 4; y: 10.5; width: 35.5; height: 16
        text: "Type:"; color: root.primaryInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 47.5; y: 6; width: 98.5; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.convolutionType; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.labelInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text {
        x: 264; y: 10.5; width: 47; height: 16
        text: "Radius:"; color: root.primaryInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Item {
        x: 319; y: 10; width: 124; height: 16
        Rectangle { x: 0; y: 5; width: 124; height: 6; radius: 3; color: root.trackEmpty }
        Repeater {
            model: [35.5, 61.5, 87.5, 113.5]
            Rectangle { x: modelData; y: 14; width: 2; height: 2; radius: 1; color: root.tickInk }
        }
        Rectangle {
            x: 0; y: 0; width: 20; height: 16; radius: 8; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#f0f0f0"
        }
    }
}
