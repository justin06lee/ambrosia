import QtQuick
import Ambrosia

// ColorSync Color Calculator pane, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility Calculator.nib (568×302 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 568
    implicitHeight: 302
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string leftSpace: ""
    property string leftIntent: "Perceptual"
    property string rightSpace: ""
    property string rightIntent: "Perceptual"
    property real leftValue: 0.0
    property real rightValue: 0.0
    property color leftColor: "#000000"
    property color rightColor: "#000000"

    signal pickColorClicked()
    signal swapClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disInk: dark ? "#6f6f6f" : "#a6a6a6"
    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popDisFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disChkBg: dark ? "#343232" : "#f5f5f5"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color trackEmpty: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackFill: dark ? "#525151" : "#dddddd"
    readonly property color tickColor: dark ? "#666666" : "#c9c9c9"
    readonly property color wellRing: dark ? "#403f3f" : "#ebebeb"

    component SmallPopup: Rectangle {
        property string title: ""
        property bool enabledControl: true
        height: 20; radius: 5
        color: enabledControl ? root.popFill : root.popDisFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: parent.title; color: parent.enabledControl ? root.labelInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 11
        }
        Canvas {
            id: spChev
            x: parent.width - 15; y: 5; width: 10; height: 10
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = parent.enabledControl ? root.labelInk.toString() : root.disInk.toString()
                ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.5, 3.8); ctx.lineTo(5, 1.3); ctx.lineTo(7.5, 3.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.5, 6.2); ctx.lineTo(5, 8.7); ctx.lineTo(7.5, 6.2); ctx.stroke()
            }
        }
    }

    component CalcColumn: Item {
        property string spaceTitle: ""
        property string intentTitle: "Perceptual"
        property real sliderValue: 0.0
        property color swatchColor: "#000000"

        width: 240; height: 294

        SmallPopup { x: 0; y: 0; width: 72; title: parent.spaceTitle; enabledControl: true }
        SmallPopup { x: 80; y: 0; width: 96; title: parent.intentTitle; enabledControl: true }
        SmallPopup { x: 0; y: 22; width: 240; title: ""; enabledControl: false }
        SmallPopup { x: 0; y: 50; width: 109.5; title: ""; enabledControl: false }

        // Extended Range disabled checkbox (0,78 14×14)
        Rectangle { x: 0; y: 78; width: 14; height: 14; radius: 3.5; color: root.disChkBg }
        Text { x: 18; y: 78; height: 14; text: "Extended Range"; color: root.disInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

        // Numeric field (19,113 72×24 outer border around 20,114 70×22)
        Rectangle {
            x: 19; y: 113; width: 72; height: 24; radius: 5
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        }

        // Small slider (96,117 128×16; track 4pt at y=6, thumb 8×15 at x=0)
        Item {
            id: sld
            x: 96; y: 117; width: 128; height: 16
            readonly property real thumbX: Math.round((128 - 8) * Math.max(0, Math.min(1, parent.sliderValue)) * 2) / 2
            Rectangle {
                x: 0; y: 6; width: 128; height: 4; radius: 2
                color: root.trackEmpty
                Rectangle { x: 0; y: 0; width: Math.min(128, sld.thumbX + 4); height: 4; radius: 2; color: root.trackFill }
            }
            Rectangle { x: 63.25; y: 13.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: 123.25; y: 13.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: sld.thumbX; y: 0.5; width: 8; height: 15; radius: 4; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
        }

        // Color well (0,242 70×26, radius 13)
        Rectangle {
            x: 0; y: 242; width: 70; height: 26; radius: 13; color: root.wellRing
            Rectangle { x: 3; y: 3; width: 64; height: 20; radius: 10; color: parent.parent.swatchColor }
        }
    }

    CalcColumn { x: 20; y: 14; spaceTitle: root.leftSpace; intentTitle: root.leftIntent; sliderValue: root.leftValue; swatchColor: root.leftColor }
    CalcColumn { x: 308; y: 14; spaceTitle: root.rightSpace; intentTitle: root.rightIntent; sliderValue: root.rightValue; swatchColor: root.rightColor }

    // Center swap arrows (271,130 16×17)
    Canvas {
        id: swapCan
        x: 271; y: 130; width: 16; height: 17
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = root.dark ? "#a8a8a8" : "#666666"; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            // Top arrow pointing left
            ctx.beginPath(); ctx.moveTo(14, 5.5); ctx.lineTo(2, 5.5); ctx.moveTo(5.5, 2); ctx.lineTo(2, 5.5); ctx.lineTo(5.5, 9); ctx.stroke()
            // Bottom arrow pointing right
            ctx.beginPath(); ctx.moveTo(2, 11.5); ctx.lineTo(14, 11.5); ctx.moveTo(10.5, 8); ctx.lineTo(14, 11.5); ctx.lineTo(10.5, 15); ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.swapClicked() }
    }

    // Magnifying glass eyedropper button (98,259 20×19)
    Canvas {
        id: magCan
        x: 98; y: 259; width: 20; height: 19
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = root.dark ? "#a8a8a8" : "#555555"; ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath(); ctx.arc(8.5, 8.0, 5.2, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(12.3, 11.8); ctx.lineTo(16.8, 16.3); ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pickColorClicked() }
    }
}
