import QtQuick
import Ambrosia

// Quartz Filter Image Compression pane, pixel-matched to macOS 27.3
// QuartzFilters.framework ComponentImageCompression.nib (554×36 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 554
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string mode: "Automatic"
    property real quality: 0.5

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color tickInk: dark ? "#5a5959" : "#bdbdbd"

    Text {
        x: 4; y: 10; width: 40; height: 16
        text: "Mode:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 52; y: 6; width: 139.5; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.mode; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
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
        x: 264; y: 10; width: 48.5; height: 16
        text: "Quality:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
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
            border.width: root.dark ? 0 : 0.5; border.color: "#ebebeb"
        }
    }
}
