import QtQuick
import Ambrosia

// Preview Adjust Color 9-slider panel with optical indicator icons (macOS 27.3 PVAdjustColor, 328x521).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property real exposure: 0.5
    property real contrast: 0.5
    property real highlights: 0.0
    property real shadows: 0.0
    property real saturation: 0.5
    property real temperature: 0.5
    property real tint: 0.5
    property real sepia: 0.0
    property real sharpness: 0.5

    signal autoLevelsClicked()
    signal eyedropperClicked()
    signal resetAllClicked()

    implicitWidth: 328
    implicitHeight: 521
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color trackFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color trackBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: root.dark ? "#666666" : "#c9c9c9"
    readonly property color iconStroke: root.dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color knobRim: root.dark ? "transparent" : "#d4d4d4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Auto Levels button (x=99, y=156, w=130, h=24)
    Rectangle {
        x: 99
        y: 156
        width: 130
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Auto Levels"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: 400
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.autoLevelsClicked()
        }
    }

    // Section dividers
    Rectangle { x: 16; y: 194.5; width: 296; height: 1; color: root.ruleColor }
    Rectangle { x: 16; y: 304.5; width: 296; height: 1; color: root.ruleColor }
    Rectangle { x: 16; y: 416.5; width: 296; height: 1; color: root.ruleColor }
    Rectangle { x: 16; y: 465.5; width: 296; height: 1; color: root.ruleColor }

    // Reusable slider row component
    component AdjustRow: Item {
        id: rowItem
        property string labelText: ""
        property real value: 0.5
        property string kind: "exposure"
        property bool wideIcons: false

        x: 0
        width: 328
        height: 20

        Text {
            x: 16
            y: 2
            width: 80
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: rowItem.labelText
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        // Left indicator icon
        Canvas {
            x: rowItem.wideIcons ? 105 : 106
            y: rowItem.wideIcons ? 1 : 1.5
            width: rowItem.wideIcons ? 19 : 17
            height: rowItem.wideIcons ? 18 : 17
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = width / 2, cy = height / 2
                var k = rowItem.kind
                if (k === "exposure") {
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.beginPath(); ctx.arc(cx, cy, 5.8, 0, Math.PI * 2); ctx.stroke()
                    for (var i = 0; i < 6; i++) {
                        var a = i * Math.PI / 3
                        ctx.beginPath()
                        ctx.moveTo(cx + Math.cos(a) * 1.6, cy + Math.sin(a) * 1.6)
                        ctx.lineTo(cx + Math.cos(a + 0.55) * 5.6, cy + Math.sin(a + 0.55) * 5.6)
                        ctx.stroke()
                    }
                } else if (k === "contrast") {
                    ctx.fillStyle = "#080808"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.8, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (k === "highlights") {
                    ctx.fillStyle = "#efe024"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (k === "shadows") {
                    ctx.fillStyle = "#0a0a0a"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                    ctx.fillStyle = root.iconStroke
                    ctx.beginPath(); ctx.arc(cx, cy, 1.5, 0, Math.PI * 2); ctx.fill()
                } else if (k === "saturation") {
                    ctx.fillStyle = "#5c4c4c"; ctx.fillRect(3.5, 4, 4, 10)
                    ctx.fillStyle = "#526252"; ctx.fillRect(7.5, 4, 4, 10)
                    ctx.fillStyle = "#4c5064"; ctx.fillRect(11.5, 4, 4, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                } else if (k === "temperature") {
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.1
                    for (var j = 0; j < 8; j++) {
                        var ang = j * Math.PI / 4
                        ctx.beginPath()
                        ctx.moveTo(cx + Math.cos(ang) * 3.4, cy + Math.sin(ang) * 3.4)
                        ctx.lineTo(cx + Math.cos(ang) * 6.2, cy + Math.sin(ang) * 6.2)
                        ctx.stroke()
                    }
                    ctx.fillStyle = "#2b9eff"
                    ctx.beginPath(); ctx.arc(cx, cy, 2.3, 0, Math.PI * 2); ctx.fill()
                } else if (k === "tint") {
                    ctx.fillStyle = "#24b855"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (k === "sepia") {
                    ctx.fillStyle = "#505050"; ctx.fillRect(3.5, 4, 4, 10)
                    ctx.fillStyle = "#888888"; ctx.fillRect(7.5, 4, 4, 10)
                    ctx.fillStyle = "#626262"; ctx.fillRect(11.5, 4, 4, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                } else if (k === "sharpness") {
                    var g = ctx.createLinearGradient(3.5, 0, 15.5, 0)
                    g.addColorStop(0.0, "#f0f0f0"); g.addColorStop(1.0, "#141414")
                    ctx.fillStyle = g; ctx.fillRect(3.5, 4, 12, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                }
            }
        }

        // Slider track + ticks + pill thumb (x=129, y=0, w=160, h=18)
        Item {
            id: sl
            x: 129
            y: 0
            width: 160
            height: 18

            // Track background
            Rectangle {
                x: 0
                y: 7
                width: 160
                height: 4
                radius: 2
                color: root.trackBg
            }

            // Active left fill
            Rectangle {
                x: 0
                y: 7
                width: Math.max(0, Math.min(160, rowItem.value * 150 + 5))
                height: 4
                radius: 2
                color: root.trackFill
                visible: rowItem.value > 0.01
            }

            // Three tick dots
            Rectangle { x: 4.5;   y: 15; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: 79.25; y: 15; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }
            Rectangle { x: 154.0; y: 15; width: 1.5; height: 1.5; radius: 0.75; color: root.tickColor }

            // Pill thumb (w=10, h=18, r=5)
            Rectangle {
                x: rowItem.value * 150
                y: 0
                width: 10
                height: 18
                radius: 5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: root.knobRim
            }

            MouseArea {
                anchors.fill: parent
                onPressed: function(m) { rowItem.value = Math.max(0, Math.min(1, (m.x - 5) / 150)) }
                onPositionChanged: function(m) { if (pressed) rowItem.value = Math.max(0, Math.min(1, (m.x - 5) / 150)) }
            }
        }

        // Right indicator icon
        Canvas {
            x: rowItem.wideIcons ? 294 : 295
            y: rowItem.wideIcons ? 1 : 1.5
            width: rowItem.wideIcons ? 19 : 17
            height: rowItem.wideIcons ? 18 : 17
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = width / 2, cy = height / 2
                var k = rowItem.kind
                if (k === "exposure") {
                    ctx.fillStyle = root.iconStroke
                    ctx.beginPath(); ctx.arc(cx, cy, 6.0, 0, Math.PI * 2); ctx.fill()
                    ctx.fillStyle = root.bgColor
                    ctx.beginPath(); ctx.arc(cx, cy, 2.8, 0, Math.PI * 2); ctx.fill()
                    ctx.strokeStyle = root.bgColor; ctx.lineWidth = 1.0
                    for (var i = 0; i < 6; i++) {
                        var a = i * Math.PI / 3
                        ctx.beginPath()
                        ctx.moveTo(cx + Math.cos(a) * 2.4, cy + Math.sin(a) * 2.4)
                        ctx.lineTo(cx + Math.cos(a + 0.65) * 6.0, cy + Math.sin(a + 0.65) * 6.0)
                        ctx.stroke()
                    }
                } else if (k === "contrast") {
                    ctx.fillStyle = "#080808"
                    ctx.beginPath(); ctx.arc(cx, cy, 5.8, Math.PI * 0.5, Math.PI * 1.5); ctx.fill()
                    ctx.fillStyle = root.iconStroke
                    ctx.beginPath(); ctx.arc(cx, cy, 5.8, -Math.PI * 0.5, Math.PI * 0.5); ctx.fill()
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.8, 0, Math.PI * 2); ctx.stroke()
                } else if (k === "highlights") {
                    ctx.fillStyle = "#948b1b"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (k === "shadows") {
                    ctx.fillStyle = root.iconStroke; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.arc(cx, cy, 3.8, 0, Math.PI * 2); ctx.fill()
                } else if (k === "saturation") {
                    ctx.fillStyle = "#eb2222"; ctx.fillRect(3.5, 4, 4, 10)
                    ctx.fillStyle = "#24d438"; ctx.fillRect(7.5, 4, 4, 10)
                    ctx.fillStyle = "#2250f5"; ctx.fillRect(11.5, 4, 4, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                } else if (k === "temperature") {
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.1
                    for (var j = 0; j < 8; j++) {
                        var ang = j * Math.PI / 4
                        ctx.beginPath()
                        ctx.moveTo(cx + Math.cos(ang) * 3.4, cy + Math.sin(ang) * 3.4)
                        ctx.lineTo(cx + Math.cos(ang) * 6.2, cy + Math.sin(ang) * 6.2)
                        ctx.stroke()
                    }
                    ctx.fillStyle = "#f27024"
                    ctx.beginPath(); ctx.arc(cx, cy, 2.3, 0, Math.PI * 2); ctx.fill()
                } else if (k === "tint") {
                    ctx.fillStyle = "#d155c7"; ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.2
                    ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (k === "sepia") {
                    ctx.fillStyle = "#8a5a26"; ctx.fillRect(3.5, 4, 4, 10)
                    ctx.fillStyle = "#c28e48"; ctx.fillRect(7.5, 4, 4, 10)
                    ctx.fillStyle = "#986a32"; ctx.fillRect(11.5, 4, 4, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                } else if (k === "sharpness") {
                    ctx.fillStyle = "#f0f0f0"; ctx.fillRect(3.5, 4, 6, 10)
                    ctx.fillStyle = "#141414"; ctx.fillRect(9.5, 4, 6, 10)
                    ctx.strokeStyle = root.iconStroke; ctx.lineWidth = 1.15
                    ctx.strokeRect(3.0, 3.5, 13.0, 11.0)
                }
            }
        }
    }

    // Group 1: Tone
    AdjustRow { y: 209; labelText: "Exposure:";   value: root.exposure;   kind: "exposure" }
    AdjustRow { y: 230; labelText: "Contrast:";   value: root.contrast;   kind: "contrast" }
    AdjustRow { y: 251; labelText: "Highlights:"; value: root.highlights; kind: "highlights" }
    AdjustRow { y: 272; labelText: "Shadows:";    value: root.shadows;    kind: "shadows" }

    // Group 2: Color
    AdjustRow { y: 321; labelText: "Saturation:";  value: root.saturation;  kind: "saturation";  wideIcons: true }
    AdjustRow { y: 342; labelText: "Temperature:"; value: root.temperature; kind: "temperature" }
    AdjustRow { y: 363; labelText: "Tint:";        value: root.tint;        kind: "tint" }
    AdjustRow { y: 384; labelText: "Sepia:";       value: root.sepia;       kind: "sepia";       wideIcons: true }

    // White balance eyedropper button (x=16, y=360, w=48, h=24)
    Rectangle {
        x: 16
        y: 360
        width: 48
        height: 24
        radius: 6
        color: root.btnBg

        Canvas {
            anchors.centerIn: parent
            width: 22
            height: 22
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.save()
                ctx.translate(11, 11)
                ctx.rotate(-Math.PI / 4)
                // Bulb
                ctx.fillStyle = root.dark ? "#9e9d9d" : "#707070"
                ctx.beginPath()
                ctx.roundedRect(3.0, -3.2, 6.2, 6.4, 3.0, 3.0)
                ctx.fill()
                // Collar
                ctx.fillStyle = root.dark ? "#d8d8d8" : "#444444"
                ctx.fillRect(1.5, -4.5, 2.0, 9.0)
                // Tube
                ctx.strokeStyle = root.dark ? "#e8e8e8" : "#303030"
                ctx.lineWidth = 1.4
                ctx.beginPath()
                ctx.moveTo(1.5, -2.1); ctx.lineTo(-6.5, -2.1); ctx.lineTo(-9.2, 0.0); ctx.lineTo(-6.5, 2.1); ctx.lineTo(1.5, 2.1)
                ctx.stroke()
                ctx.restore()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.eyedropperClicked()
        }
    }

    // Group 3: Detail
    AdjustRow { y: 433; labelText: "Sharpness:"; value: root.sharpness; kind: "sharpness"; wideIcons: true }

    // Reset All button (x=99, y=482, w=130, h=24)
    Rectangle {
        x: 99
        y: 482
        width: 130
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Reset All"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: 400
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetAllClicked()
        }
    }
}
