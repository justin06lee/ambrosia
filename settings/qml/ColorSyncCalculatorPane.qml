import QtQuick
import Ambrosia

// ColorSync Color Calculator pane, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility Calculator.nib (568×314 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 568
    implicitHeight: 314
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string leftSpace: "RGB"
    property string leftIntent: "Perceptual"
    property string leftProfile: "None"
    property string leftFormat: "8-bit"
    property string rightSpace: "RGB"
    property string rightIntent: "Perceptual"
    property string rightProfile: "None"
    property string rightFormat: "8-bit"
    property var leftValues: [0.830435, 0.5, 0.647826, 0.30]
    property var rightValues: [0.5, 0.5, 0.5, 0.665217]
    property color leftColor: dark ? "#223296" : "#8495f9"
    property color rightColor: dark ? "#223296" : "#8495f9"

    signal pickColorClicked()
    signal swapClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disInk: dark ? "#5a5959" : "#bdbdbd"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color chkBg: dark ? "#444242" : "#dadada"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color wellRing: dark ? "#2f2d2d" : "#f2f2f2"

    component SmallPopup: Rectangle {
        property string title: ""
        property bool enabledControl: true
        height: 20; radius: 5
        color: enabledControl ? root.popFill : root.popDisFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: parent.title; color: parent.enabledControl ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 11
        }
        Canvas {
            id: spChev
            x: parent.width - 15; y: 5; width: 10; height: 10
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = parent.enabledControl ? root.ctrlInk.toString() : root.disInk.toString()
                ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.5, 3.8); ctx.lineTo(5, 1.3); ctx.lineTo(7.5, 3.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.5, 6.2); ctx.lineTo(5, 8.7); ctx.lineTo(7.5, 6.2); ctx.stroke()
            }
        }
    }

    component CalcColumn: Item {
        property string spaceTitle: "RGB"
        property string intentTitle: "Perceptual"
        property string profileTitle: "None"
        property string formatTitle: "8-bit"
        property var sliderValues: [0.5, 0.5, 0.5, 0.5]
        property color swatchColor: root.leftColor

        width: 240; height: 294

        SmallPopup { x: 0; y: 0; width: 72; title: parent.spaceTitle; enabledControl: true }
        SmallPopup { x: 80; y: 0; width: 96; title: parent.intentTitle; enabledControl: true }
        SmallPopup { x: 0; y: 28; width: 240; title: parent.profileTitle; enabledControl: true }
        SmallPopup { x: 0; y: 56; width: 109.5; title: parent.formatTitle; enabledControl: true }

        // Extended Range checkbox (0,84 14×14)
        Rectangle { x: 0; y: 84; width: 14; height: 14; radius: 3.5; color: root.chkBg }
        Text { x: 18; y: 84; height: 14; text: "Extended Range"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

        // 4 channel rows (y = 120, 148, 176, 204)
        Repeater {
            model: 4
            delegate: Item {
                required property int index
                readonly property real rowVal: parent.sliderValues[index] !== undefined ? parent.sliderValues[index] : 0.5
                x: 0; y: 120 + index * 28; width: 240; height: 24

                Text {
                    x: 1.5; y: 4; width: 11.5; height: 14
                    text: "R"; color: root.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter
                }

                Rectangle {
                    x: 19; y: -1; width: 72; height: 24; radius: 5
                    color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
                }

                Item {
                    id: sld
                    x: 96; y: 3; width: 128; height: 16
                    readonly property real thumbX: Math.round((128 - 8) * Math.max(0, Math.min(1, rowVal)) * 2) / 2
                    Rectangle {
                        x: 0; y: 6; width: 128; height: 4; radius: 2
                        color: root.trackEmpty
                        Rectangle { x: 0; y: 0; width: Math.min(128, sld.thumbX + 4); height: 4; radius: 2; color: root.trackFill }
                    }
                    Rectangle { x: 3.25; y: 13.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
                    Rectangle { x: 63.25; y: 13.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
                    Rectangle { x: 123.25; y: 13.5; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
                    Rectangle { x: sld.thumbX; y: 0.5; width: 8; height: 15; radius: 4; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
                }
            }
        }

        // Color well (0,248 70×26, radius 13)
        Rectangle {
            x: 0; y: 248; width: 70; height: 26; radius: 13; color: root.wellRing
            Rectangle { x: 3; y: 3; width: 64; height: 20; radius: 10; color: parent.parent.swatchColor }
        }
    }

    CalcColumn { x: 20; y: 20; spaceTitle: root.leftSpace; intentTitle: root.leftIntent; profileTitle: root.leftProfile; formatTitle: root.leftFormat; sliderValues: root.leftValues; swatchColor: root.leftColor }
    CalcColumn { x: 308; y: 20; spaceTitle: root.rightSpace; intentTitle: root.rightIntent; profileTitle: root.rightProfile; formatTitle: root.rightFormat; sliderValues: root.rightValues; swatchColor: root.rightColor }

    // Center swap arrows (271,184 16×17)
    Canvas {
        id: swapCan
        x: 271; y: 184; width: 16; height: 17
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#a8a8a8" : "#666666"; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.moveTo(14, 5.5); ctx.lineTo(2, 5.5); ctx.moveTo(5.5, 2); ctx.lineTo(2, 5.5); ctx.lineTo(5.5, 9); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(2, 11.5); ctx.lineTo(14, 11.5); ctx.moveTo(10.5, 8); ctx.lineTo(14, 11.5); ctx.lineTo(10.5, 15); ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.swapClicked() }
    }

    // Magnifying glass eyedropper button (98,271 20×19)
    Canvas {
        id: magCan
        x: 98; y: 271; width: 20; height: 19
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#a8a8a8" : "#555555"; ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath(); ctx.arc(8.5, 8.0, 5.2, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(12.3, 11.8); ctx.lineTo(16.8, 16.3); ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pickColorClicked() }
    }
}
