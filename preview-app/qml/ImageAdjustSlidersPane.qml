import QtQuick
import Ambrosia

// ImageKit Adjust Sliders panel, pixel-matched to macOS 27.3
// ImageKit.framework IKImageAdjustView.nib (318×346 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool showLabels: true
    implicitWidth: 318
    implicitHeight: 346
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    signal resetAllClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color trackEmpty: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackFill: dark ? "#616060" : "#d0d0d0"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    // First 5 sliders (18pt vertical pill thumbs)
    Repeater {
        model: [
            { label: "Exposure:", ly: 21.5, sy: 19.5, kind: 0 },
            { label: "Contrast:", ly: 47.5, sy: 45.5, kind: 1 },
            { label: "Saturation:", ly: 94.5, sy: 92.5, kind: 2 },
            { label: "Temperature:", ly: 120.5, sy: 118.5, kind: 3 },
            { label: "Tint:", ly: 146.5, sy: 144.5, kind: 4 }
        ]
        Item {
            Text {
                visible: root.showLabels
                x: 16; y: modelData.ly; width: 74; height: 14
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            // Left cap glyph (98, sy+0.5 17×17)
            Canvas {
                x: 98; y: modelData.sy + 0.5; width: 17; height: 17
                property bool d: root.dark
                onDChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    var k = modelData.kind
                    if (k === 1) {
                        ctx.fillStyle = "#080808"; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.8, 0, Math.PI * 2); ctx.fill()
                        ctx.strokeStyle = d ? "#b0b0b0" : "#181818"; ctx.lineWidth = 1.0; ctx.stroke()
                    } else if (k === 2) {
                        ctx.fillStyle = "#8a7878"; ctx.fillRect(3.5, 4.5, 3.3, 8)
                        ctx.fillStyle = "#788a78"; ctx.fillRect(6.8, 4.5, 3.4, 8)
                        ctx.fillStyle = "#78788a"; ctx.fillRect(10.2, 4.5, 3.3, 8)
                        ctx.strokeStyle = d ? "#080808" : "#101010"; ctx.lineWidth = 1.15
                        ctx.beginPath(); ctx.roundedRect(3.5, 4.5, 10, 8, 1.2, 1.2); ctx.stroke()
                    } else if (k === 3) {
                        ctx.strokeStyle = d ? "#a8a8a8" : "#808080"; ctx.lineWidth = 1.1; ctx.lineCap = "round"
                        for (var a = 0; a < 8; a++) {
                            var ang = a * Math.PI / 4
                            ctx.beginPath()
                            ctx.moveTo(8.5 + Math.cos(ang) * 4.0, 8.5 + Math.sin(ang) * 4.0)
                            ctx.lineTo(8.5 + Math.cos(ang) * 6.0, 8.5 + Math.sin(ang) * 6.0)
                            ctx.stroke()
                        }
                        ctx.fillStyle = "#3ba4e8"; ctx.beginPath(); ctx.arc(8.5, 8.5, 2.5, 0, Math.PI * 2); ctx.fill()
                    } else if (k === 4) {
                        ctx.fillStyle = "#c848a0"; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.6, 0, Math.PI * 2); ctx.fill()
                        ctx.strokeStyle = d ? "#d0d0d0" : "#101010"; ctx.lineWidth = 1.15; ctx.stroke()
                    } else {
                        var fg = d ? "#e6e6e6" : "#101010"
                        var bg = d ? "#101010" : "#ffffff"
                        ctx.fillStyle = fg; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.6, 0, Math.PI * 2); ctx.fill()
                        ctx.strokeStyle = bg; ctx.lineWidth = 0.85
                        for (var b = 0; b < 6; b++) {
                            var t = b * Math.PI / 3
                            ctx.beginPath()
                            ctx.moveTo(8.5 + Math.cos(t) * 1.4, 8.5 + Math.sin(t) * 1.4)
                            ctx.lineTo(8.5 + Math.cos(t + 0.65) * 4.5, 8.5 + Math.sin(t + 0.65) * 4.5)
                            ctx.stroke()
                        }
                        ctx.fillStyle = bg; ctx.beginPath(); ctx.arc(8.5, 8.5, 1.3, 0, Math.PI * 2); ctx.fill()
                    }
                }
            }
            // Small slider track + 10×18 pill thumb
            Item {
                x: 121; y: modelData.sy; width: 158; height: 18
                Rectangle { x: 0; y: 7; width: 158; height: 4; radius: 2; color: root.trackEmpty }
                Rectangle { x: 0; y: 7; width: 79; height: 4; radius: 2; color: root.trackFill }
                Rectangle {
                    x: 74; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
                    border.width: root.dark ? 0 : 0.5; border.color: "#ebebeb"
                }
            }
            // Right cap glyph (285, sy+0.5 17×17)
            Canvas {
                x: 285; y: modelData.sy + 0.5; width: 17; height: 17
                property bool d: root.dark
                onDChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    var k = modelData.kind
                    if (k === 1) {
                        ctx.fillStyle = "#080808"; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.8, 0, Math.PI * 2); ctx.fill()
                        ctx.fillStyle = "#f4f4f4"; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.8, -Math.PI / 2, Math.PI / 2); ctx.fill()
                        ctx.strokeStyle = d ? "#b0b0b0" : "#181818"; ctx.lineWidth = 1.0; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.8, 0, Math.PI * 2); ctx.stroke()
                    } else if (k === 2) {
                        ctx.fillStyle = "#e02020"; ctx.fillRect(3.5, 4.5, 3.3, 8)
                        ctx.fillStyle = "#20c020"; ctx.fillRect(6.8, 4.5, 3.4, 8)
                        ctx.fillStyle = "#2050f0"; ctx.fillRect(10.2, 4.5, 3.3, 8)
                        ctx.strokeStyle = d ? "#080808" : "#101010"; ctx.lineWidth = 1.15
                        ctx.beginPath(); ctx.roundedRect(3.5, 4.5, 10, 8, 1.2, 1.2); ctx.stroke()
                    } else if (k === 3) {
                        ctx.strokeStyle = d ? "#a8a8a8" : "#808080"; ctx.lineWidth = 1.1; ctx.lineCap = "round"
                        for (var a = 0; a < 8; a++) {
                            var ang = a * Math.PI / 4
                            ctx.beginPath()
                            ctx.moveTo(8.5 + Math.cos(ang) * 4.0, 8.5 + Math.sin(ang) * 4.0)
                            ctx.lineTo(8.5 + Math.cos(ang) * 6.0, 8.5 + Math.sin(ang) * 6.0)
                            ctx.stroke()
                        }
                        ctx.fillStyle = "#e87840"; ctx.beginPath(); ctx.arc(8.5, 8.5, 2.5, 0, Math.PI * 2); ctx.fill()
                    } else if (k === 4) {
                        ctx.fillStyle = "#28b860"; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.6, 0, Math.PI * 2); ctx.fill()
                        ctx.strokeStyle = d ? "#d0d0d0" : "#101010"; ctx.lineWidth = 1.15; ctx.stroke()
                    } else {
                        var fg = d ? "#e6e6e6" : "#101010"
                        var bg = d ? "#242222" : "#ffffff"
                        ctx.fillStyle = fg; ctx.beginPath(); ctx.arc(8.5, 8.5, 4.6, 0, Math.PI * 2); ctx.fill()
                        ctx.fillStyle = bg; ctx.beginPath(); ctx.arc(8.5, 8.5, 2.5, 0, Math.PI * 2); ctx.fill()
                        ctx.strokeStyle = bg; ctx.lineWidth = 0.85
                        for (var b = 0; b < 6; b++) {
                            var t = b * Math.PI / 3
                            ctx.beginPath()
                            ctx.moveTo(8.5 + Math.cos(t) * 2.2, 8.5 + Math.sin(t) * 2.2)
                            ctx.lineTo(8.5 + Math.cos(t + 0.55) * 4.6, 8.5 + Math.sin(t + 0.55) * 4.6)
                            ctx.stroke()
                        }
                    }
                }
            }
        }
    }

    // Last 2 sliders (Sepia & Sharpness: 14pt horizontal mini thumbs)
    Repeater {
        model: [
            { label: "Sepia:", ly: 170.5, sy: 170.5, kind: 5 },
            { label: "Sharpness:", ly: 213.5, sy: 213.5, kind: 6 }
        ]
        Item {
            Text {
                visible: root.showLabels
                x: 16; y: modelData.ly; width: 74; height: 14
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Canvas {
                x: 98; y: modelData.sy - 1.5; width: 17; height: 17
                property bool d: root.dark
                onDChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    if (modelData.kind === 5) {
                        ctx.fillStyle = "#b8b8b8"; ctx.fillRect(3.5, 4.5, 5, 8)
                        ctx.fillStyle = "#8c8c8c"; ctx.fillRect(8.5, 4.5, 5, 8)
                    } else {
                        var g = ctx.createLinearGradient(3.5, 0, 13.5, 0)
                        g.addColorStop(0, "#ffffff"); g.addColorStop(1, "#000000")
                        ctx.fillStyle = g; ctx.fillRect(3.5, 4.5, 10, 8)
                    }
                    ctx.strokeStyle = d ? "#080808" : "#101010"; ctx.lineWidth = 1.15
                    ctx.beginPath(); ctx.roundedRect(3.5, 4.5, 10, 8, 1.0, 1.0); ctx.stroke()
                }
            }
            Item {
                x: 121; y: modelData.sy; width: 158; height: 14
                Rectangle { x: 0; y: 5; width: 158; height: 4; radius: 2; color: root.trackEmpty }
                Rectangle { x: 0; y: 5; width: 79; height: 4; radius: 2; color: root.trackFill }
                Rectangle {
                    x: 70; y: 0; width: 18; height: 14; radius: 7; color: "#ffffff"
                    border.width: root.dark ? 0 : 0.5; border.color: "#ebebeb"
                }
            }
            Canvas {
                x: 285; y: modelData.sy - 1.5; width: 17; height: 17
                property bool d: root.dark
                onDChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    if (modelData.kind === 5) {
                        ctx.fillStyle = "#b8823c"; ctx.fillRect(3.5, 4.5, 5, 8)
                        ctx.fillStyle = "#84541c"; ctx.fillRect(8.5, 4.5, 5, 8)
                    } else {
                        ctx.fillStyle = "#ffffff"; ctx.fillRect(3.5, 4.5, 5, 8)
                        ctx.fillStyle = "#000000"; ctx.fillRect(8.5, 4.5, 5, 8)
                    }
                    ctx.strokeStyle = d ? "#080808" : "#101010"; ctx.lineWidth = 1.15
                    ctx.beginPath(); ctx.roundedRect(3.5, 4.5, 10, 8, 1.0, 1.0); ctx.stroke()
                }
            }
        }
    }

    // 3 section separators + bottom hairline
    Rectangle { x: 16; y: 77; width: 286; height: 1; color: root.sepColor }
    Rectangle { x: 16; y: 198; width: 286; height: 1; color: root.sepColor }
    Rectangle { x: 16; y: 245; width: 286; height: 1; color: root.sepColor }
    Rectangle { x: 0; y: 345; width: 143; height: 1; color: root.sepColor }

    // Reset All button (94,261.5 130×24)
    Rectangle {
        x: 94; y: 261.5; width: 130; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Reset All"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetAllClicked() }
    }
}
