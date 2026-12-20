import QtQuick
import Ambrosia

// System Password Assistant pane, pixel-matched to macOS 27.3 Golden Gate
// SecurityInterface.framework SFPasswordAsstView.nib (348×227 pt).
Rectangle {
    id: root

    implicitWidth: 348
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    onDarkChanged: {
        popChev.requestPaint()
        comboChev.requestPaint()
        entropyBar.requestPaint()
    }

    property string passwordType: "Manual"
    property string suggestion: ""
    property int passwordLength: 12
    property var tips: ["Small System Font Text", "Small System Font Text", "Small System Font Text"]

    readonly property color labelInk: root.dark ? "#ffffff" : "#000000"
    readonly property color ctrlFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboBtnFill: root.dark ? "#343434" : "#ededed"
    readonly property color comboGlyph: root.dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color trackEmpty: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color trackFill: root.dark ? "#626161" : "#d0d0d0"
    readonly property color tickInk: root.dark ? "#605f5f" : "#d0d0d0"
    readonly property color sepColor: root.dark ? "#474646" : "#eaeaea"
    readonly property color tipsBg: root.dark ? "#636363" : "#ffffff"
    readonly property color tipsBorder: root.dark ? "#3e3e3e" : "#eaeaea"

    // Type row
    Text {
        x: 10; y: 15; width: 64.5; height: 14
        text: "Type:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 80.5; y: 12; width: 255.5; height: 20; radius: 5; color: root.ctrlFill
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.passwordType; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        Canvas {
            id: popChev
            x: parent.width - 17; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 4.5); ctx.lineTo(6, 2.0); ctx.lineTo(8.5, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 7.5); ctx.lineTo(6, 10.0); ctx.lineTo(8.5, 7.5); ctx.stroke()
            }
        }
    }

    // Suggestion row (NSComboBox outer border 79.5,39 257.5×22 radius 5)
    Text {
        x: 10; y: 43; width: 64.5; height: 14
        text: "Suggestion:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 79.5; y: 39; width: 257.5; height: 22; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 30; height: parent.height
            text: root.suggestion; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.suggestion = text
        }
        Rectangle {
            x: parent.width - 23; y: 3; width: 19; height: 16; radius: 4; color: root.comboBtnFill
            Canvas {
                id: comboChev
                anchors.centerIn: parent; width: 12; height: 12
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.comboGlyph; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(2.5, 4.2); ctx.lineTo(6, 7.8); ctx.lineTo(9.5, 4.2); ctx.stroke()
                }
            }
        }
    }

    // Length row (small ticked slider 80.5,72 233.5×18 + "12")
    Text {
        x: 10; y: 74; width: 64.5; height: 14
        text: "Length:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Item {
        x: 80.5; y: 72; width: 233.5; height: 18
        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: 44; height: 4; radius: 2; color: root.trackFill }
        Repeater {
            model: 24
            Rectangle {
                x: 4.5 + index * (223.5 / 23.0)
                y: 14.5; width: 1.5; height: 2.5; radius: 0.75; color: root.tickInk
            }
        }
        Rectangle {
            x: 39; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#e2e2e2"
        }
    }
    Text {
        x: 320; y: 74.5; width: 18; height: 13
        text: String(root.passwordLength); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Quality row + SFEntropyBarView (81, 98.5, 254×21)
    Text {
        x: 10; y: 102; width: 64.5; height: 14
        text: "Quality:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Canvas {
        id: entropyBar
        x: 81; y: 98.5; width: 254; height: 21
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 3.5

            function rrect(x0, y0, rw, rh, rad) {
                ctx.beginPath()
                ctx.moveTo(x0 + rad, y0)
                ctx.lineTo(x0 + rw - rad, y0)
                ctx.arcTo(x0 + rw, y0, x0 + rw, y0 + rad, rad)
                ctx.lineTo(x0 + rw, y0 + rh - rad)
                ctx.arcTo(x0 + rw, y0 + rh, x0 + rw - rad, y0 + rh, rad)
                ctx.lineTo(x0 + rad, y0 + rh)
                ctx.arcTo(x0, y0 + rh, x0, y0 + rh - rad, rad)
                ctx.lineTo(x0, y0 + rad)
                ctx.arcTo(x0, y0, x0 + rad, y0, rad)
                ctx.closePath()
            }

            // Outer bevel frame
            ctx.save()
            rrect(0.5, 0.5, w - 1, h - 1, r)
            ctx.clip()

            // Top glossy half (y: 1.5..10.5) — slight diagonal tilt matching SFEntropyBarView
            var gTop = ctx.createLinearGradient(0, 1.5, w, 19.5)
            gTop.addColorStop(0.0, "#eb837f")
            gTop.addColorStop(0.25, "#fb9f8f")
            gTop.addColorStop(0.50, "#ffd29a")
            gTop.addColorStop(0.72, "#fffb9f")
            gTop.addColorStop(0.84, "#d3fc97")
            gTop.addColorStop(0.92, "#92fb93")
            gTop.addColorStop(1.0, "#88fb8f")
            ctx.fillStyle = gTop
            ctx.fillRect(0, 1.5, w, 9.0)

            // Bottom saturated half (y: 10.5..19.5) — slight diagonal tilt matching SFEntropyBarView
            var gBot = ctx.createLinearGradient(0, 1.5, w, 19.5)
            gBot.addColorStop(0.0, "#e2280b")
            gBot.addColorStop(0.25, "#fc6238")
            gBot.addColorStop(0.50, "#ffcb4d")
            gBot.addColorStop(0.68, "#fefc53")
            gBot.addColorStop(0.80, "#9afa42")
            gBot.addColorStop(0.89, "#02f934")
            gBot.addColorStop(1.0, "#00f731")
            ctx.fillStyle = gBot
            ctx.fillRect(0, 10.5, w, 9.0)

            // Top bevel highlight + bottom black shadow inside clip
            ctx.fillStyle = "#5d5d5d"
            ctx.fillRect(0, 0.5, w, 0.5)
            ctx.fillStyle = "#797979"
            ctx.fillRect(0, 1.0, w, 0.5)
            ctx.fillStyle = "#000000"
            ctx.fillRect(0, h - 1.5, w, 1.5)
            ctx.restore()

            // Side + outer dark rim
            rrect(0.5, 0.5, w - 1, h - 1, r)
            ctx.strokeStyle = root.dark ? "#1a1818" : "#5d5d5d"
            ctx.lineWidth = 1
            ctx.stroke()
        }
    }

    // Separator (0,127.5 348×1)
    Rectangle { x: 0; y: 127.5; width: 348; height: 1; color: root.sepColor }

    // Tips section
    Text {
        x: 8; y: 137; width: 28; height: 13
        text: "Tips:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 10; y: 155; width: 326; height: 60
        color: root.tipsBg; border.width: 1; border.color: root.tipsBorder
        clip: true
        Column {
            x: 3; y: 2; spacing: 7
            Repeater {
                model: root.tips
                Text { text: modelData; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; height: 14; verticalAlignment: Text.AlignVCenter }
            }
        }
    }
}
