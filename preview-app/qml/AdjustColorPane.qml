import QtQuick
import Ambrosia

// Preview Adjust Color panel (Exposure, Contrast, Saturation, Temperature, Tint, Sepia, Sharpness),
// pixel-matched to macOS 27.3 ImageKit.framework IKImageAdjustView.nib (318×346 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 318
    implicitHeight: 346
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property real exposure: 0.5
    property real contrast: 0.5
    property real saturation: 0.5
    property real temperature: 0.5
    property real tint: 0.5
    property real sepia: 0.5
    property real sharpness: 0.5

    signal resetAllClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackActive: dark ? "#616060" : "#d0d0d0"
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"

    component SliderRow: Item {
        id: row
        property string label: ""
        property real value: 0.5
        property bool horizontalThumb: false
        property string iconKind: "exposure"
        x: 0; width: 318; height: 18

        Text {
            x: 10; y: 2; width: 80; height: 14
            text: row.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        // Left icon
        Canvas {
            x: 98; y: 0.5; width: 17; height: 17
            property string kind: row.iconKind
            property bool dark: root.dark
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                var fg = dark ? "#e0e0e0" : "#222222"
                if (kind === "exposure") {
                    ctx.strokeStyle = fg; ctx.lineWidth = 1.1
                    for (var i = 0; i < 6; i++) {
                        var a = i * Math.PI / 3
                        ctx.beginPath()
                        ctx.moveTo(8.5 + Math.cos(a) * 1.8, 8.5 + Math.sin(a) * 1.8)
                        ctx.lineTo(8.5 + Math.cos(a + 0.5) * 4.5, 8.5 + Math.sin(a + 0.5) * 4.5)
                        ctx.stroke()
                    }
                } else if (kind === "contrast") {
                    ctx.fillStyle = "#111111"; ctx.strokeStyle = "#888888"; ctx.lineWidth = 1
                    ctx.beginPath(); ctx.arc(8.5, 8.5, 5, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (kind === "saturation") {
                    ctx.fillStyle = "#7a6868"; ctx.fillRect(4, 5, 3, 7)
                    ctx.fillStyle = "#6c7a6c"; ctx.fillRect(7, 5, 3, 7)
                    ctx.fillStyle = "#6c6c7a"; ctx.fillRect(10, 5, 3, 7)
                    ctx.strokeStyle = "#222222"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                } else if (kind === "temperature") {
                    ctx.fillStyle = "#3ba4eb"; ctx.beginPath(); ctx.arc(8.5, 8.5, 2.8, 0, Math.PI * 2); ctx.fill()
                    ctx.strokeStyle = "#999999"; ctx.lineWidth = 1
                    for (var j = 0; j < 8; j++) {
                        var ang = j * Math.PI / 4
                        ctx.beginPath(); ctx.moveTo(8.5 + Math.cos(ang) * 4.2, 8.5 + Math.sin(ang) * 4.2)
                        ctx.lineTo(8.5 + Math.cos(ang) * 6.0, 8.5 + Math.sin(ang) * 6.0); ctx.stroke()
                    }
                } else if (kind === "tint") {
                    ctx.fillStyle = "#b8459e"; ctx.strokeStyle = "#888888"; ctx.lineWidth = 1
                    ctx.beginPath(); ctx.arc(8.5, 8.5, 4.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (kind === "sepia") {
                    ctx.fillStyle = "#9e9e9e"; ctx.fillRect(4, 5, 3, 7)
                    ctx.fillStyle = "#c0c0c0"; ctx.fillRect(7, 5, 3, 7)
                    ctx.fillStyle = "#808080"; ctx.fillRect(10, 5, 3, 7)
                    ctx.strokeStyle = "#222222"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                } else {
                    var g = ctx.createLinearGradient(4, 0, 13, 0)
                    g.addColorStop(0, "#ffffff"); g.addColorStop(1, "#000000")
                    ctx.fillStyle = g; ctx.fillRect(4, 5, 9, 7)
                    ctx.strokeStyle = "#555555"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                }
            }
        }

        // Slider track + thumb
        Item {
            id: sl
            x: 121; y: 0; width: 158; height: 18
            readonly property real tw: row.horizontalThumb ? 18 : 10
            readonly property real th: row.horizontalThumb ? 14 : 18

            Rectangle {
                x: 0; y: 7; width: parent.width; height: 4; radius: 2
                color: root.trackFill
                Rectangle {
                    x: 0; y: 0
                    width: Math.max(4, Math.min(parent.width, row.value * (sl.width - sl.tw) + sl.tw / 2))
                    height: 4; radius: 2
                    color: root.trackActive
                }
            }

            Rectangle {
                x: row.value * (sl.width - sl.tw)
                y: (18 - sl.th) / 2
                width: sl.tw; height: sl.th; radius: Math.min(sl.tw, sl.th) / 2
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: root.dark ? "transparent" : "#f4f4f4"
            }

            MouseArea {
                anchors.fill: parent
                function setFromX(mx) {
                    row.value = Math.max(0, Math.min(1, (mx - sl.tw / 2) / (sl.width - sl.tw)))
                }
                onPressed: function(m) { setFromX(m.x) }
                onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
            }
        }

        // Right icon
        Canvas {
            x: 285; y: 0.5; width: 17; height: 17
            property string kind: row.iconKind
            property bool dark: root.dark
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                var fg = dark ? "#e0e0e0" : "#222222"
                if (kind === "exposure") {
                    ctx.fillStyle = fg
                    ctx.beginPath(); ctx.arc(8.5, 8.5, 4.2, 0, Math.PI * 2); ctx.fill()
                    ctx.fillStyle = dark ? "#242222" : "#ffffff"
                    ctx.beginPath(); ctx.arc(8.5, 8.5, 1.5, 0, Math.PI * 2); ctx.fill()
                } else if (kind === "contrast") {
                    ctx.fillStyle = "#111111"; ctx.beginPath(); ctx.arc(8.5, 8.5, 5, 0, Math.PI * 2); ctx.fill()
                    ctx.fillStyle = "#ffffff"; ctx.beginPath(); ctx.arc(8.5, 8.5, 5, -Math.PI / 2, Math.PI / 2); ctx.fill()
                    ctx.strokeStyle = "#888888"; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(8.5, 8.5, 5, 0, Math.PI * 2); ctx.stroke()
                } else if (kind === "saturation") {
                    ctx.fillStyle = "#ee2222"; ctx.fillRect(4, 5, 3, 7)
                    ctx.fillStyle = "#22cc33"; ctx.fillRect(7, 5, 3, 7)
                    ctx.fillStyle = "#2244ff"; ctx.fillRect(10, 5, 3, 7)
                    ctx.strokeStyle = "#222222"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                } else if (kind === "temperature") {
                    ctx.fillStyle = "#eb7a44"; ctx.beginPath(); ctx.arc(8.5, 8.5, 2.8, 0, Math.PI * 2); ctx.fill()
                    ctx.strokeStyle = "#999999"; ctx.lineWidth = 1
                    for (var j = 0; j < 8; j++) {
                        var ang = j * Math.PI / 4
                        ctx.beginPath(); ctx.moveTo(8.5 + Math.cos(ang) * 4.2, 8.5 + Math.sin(ang) * 4.2)
                        ctx.lineTo(8.5 + Math.cos(ang) * 6.0, 8.5 + Math.sin(ang) * 6.0); ctx.stroke()
                    }
                } else if (kind === "tint") {
                    ctx.fillStyle = "#2bbf6e"; ctx.strokeStyle = "#888888"; ctx.lineWidth = 1
                    ctx.beginPath(); ctx.arc(8.5, 8.5, 4.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke()
                } else if (kind === "sepia") {
                    ctx.fillStyle = "#9e7238"; ctx.fillRect(4, 5, 3, 7)
                    ctx.fillStyle = "#c89650"; ctx.fillRect(7, 5, 3, 7)
                    ctx.fillStyle = "#7a5424"; ctx.fillRect(10, 5, 3, 7)
                    ctx.strokeStyle = "#222222"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                } else {
                    ctx.fillStyle = "#ffffff"; ctx.fillRect(4, 5, 4.5, 7)
                    ctx.fillStyle = "#000000"; ctx.fillRect(8.5, 5, 4.5, 7)
                    ctx.strokeStyle = "#555555"; ctx.lineWidth = 0.8; ctx.strokeRect(4, 5, 9, 7)
                }
            }
        }
    }

    SliderRow { y: 19.5; label: "Exposure:"; iconKind: "exposure"; value: root.exposure; onValueChanged: root.exposure = value }
    SliderRow { y: 45.5; label: "Contrast:"; iconKind: "contrast"; value: root.contrast; onValueChanged: root.contrast = value }

    Rectangle { x: 16; y: 77; width: 286; height: 1; color: root.dividerColor }

    SliderRow { y: 92.5; label: "Saturation:"; iconKind: "saturation"; value: root.saturation; onValueChanged: root.saturation = value }
    SliderRow { y: 118.5; label: "Temperature:"; iconKind: "temperature"; value: root.temperature; onValueChanged: root.temperature = value }
    SliderRow { y: 144.5; label: "Tint:"; iconKind: "tint"; value: root.tint; onValueChanged: root.tint = value }
    SliderRow { y: 168.5; label: "Sepia:"; iconKind: "sepia"; horizontalThumb: true; value: root.sepia; onValueChanged: root.sepia = value }

    Rectangle { x: 16; y: 198; width: 286; height: 1; color: root.dividerColor }

    SliderRow { y: 211.5; label: "Sharpness:"; iconKind: "sharpness"; horizontalThumb: true; value: root.sharpness; onValueChanged: root.sharpness = value }

    Rectangle { x: 16; y: 245; width: 286; height: 1; color: root.dividerColor }
    Rectangle { x: 0; y: 345; width: 143; height: 1; color: root.dividerColor }

    Rectangle {
        x: 94; y: 261.5; width: 130; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Reset All"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.exposure = 0.5; root.contrast = 0.5; root.saturation = 0.5
                root.temperature = 0.5; root.tint = 0.5; root.sepia = 0.5; root.sharpness = 0.5
                root.resetAllClicked()
            }
        }
    }
}
