import QtQuick
import Ambrosia

// Grapher Equations preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (738×240 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 738
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property real symbolScale: 0.2
    property real fractionScale: 0.6
    property real exponentScale: 0.6
    property real limitScale: 0.2
    property bool variablesInItalic: false

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color slLeft: dark ? "#5a5959" : "#c0c0c0"
    readonly property color slRight: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color slTick: dark ? "#5f5e5e" : "#b7b7b7"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    component TickSlider: Item {
        property real fraction: 0.5
        property int tickCount: 6
        width: 130; height: 18

        readonly property real knobX: Math.round((width - 10) * fraction * 2) / 2

        // Track (y=7, h=4, r=2)
        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.slRight
            Rectangle {
                x: 0; y: 0; width: Math.min(parent.width, knobX + 5); height: 4; radius: 2
                color: root.slLeft
            }
        }
        // Ticks below track
        Repeater {
            model: parent.tickCount
            Rectangle {
                x: 4.5 + index * ((130 - 10) / (parent.tickCount - 1))
                y: 14.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.slTick
            }
        }
        // Vertical pill knob (10×18, r=5)
        Rectangle {
            x: parent.knobX; y: 0; width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }
    }

    // Default Font & Size box (20,22 457×120)
    Text { x: 31.5; y: 8; height: 16; text: "Default Font & Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 20; y: 22; width: 457; height: 120; radius: 10; color: root.boxBg }

    // Relative Sizes box (489,22 229×120)
    Text { x: 500.5; y: 8; height: 16; text: "Relative Sizes"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 489; y: 22; width: 229; height: 120; radius: 10; color: root.boxBg

        Text { x: 36; y: 7; width: 41; height: 13; horizontalAlignment: Text.AlignRight; text: "Symbol:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
        TickSlider { x: 85; y: 4.5; fraction: root.symbolScale }

        Text { x: 32; y: 38; width: 45; height: 13; horizontalAlignment: Text.AlignRight; text: "Fraction:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
        TickSlider { x: 85; y: 35.5; fraction: root.fractionScale }

        Text { x: 26.5; y: 69; width: 50.5; height: 13; horizontalAlignment: Text.AlignRight; text: "Exponent:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
        TickSlider { x: 85; y: 66.5; fraction: root.exponentScale }

        Text { x: 48; y: 100; width: 29; height: 13; horizontalAlignment: Text.AlignRight; text: "Limit:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
        TickSlider { x: 85; y: 97.5; fraction: root.limitScale }
    }

    // Miscellaneous box (20,164 698×56)
    Text { x: 31.5; y: 150; height: 16; text: "Miscellaneous"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 164; width: 698; height: 56; radius: 10; color: root.boxBg

        Rectangle {
            x: 14; y: 20; width: 16; height: 16; radius: 4
            color: root.variablesInItalic ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: root.variablesInItalic
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.variablesInItalic = !root.variablesInItalic }
        }
        Text {
            x: 36; y: 20; height: 16
            text: "Variables in Italic"
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }
}
