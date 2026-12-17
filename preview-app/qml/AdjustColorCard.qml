import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Tools ▸ Adjust Color… (⌥⌘C), pixel-matched to macOS 26 Preview's
// PVAdjustColor.nib (328×521 pt content area under a 28 pt utility title bar):
// RGB histogram + levels bar, Auto Levels, Exposure, Contrast, Highlights,
// Shadows, Saturation, Temperature, Tint + white-balance eyedropper, Sepia,
// Sharpness, and Reset All.
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property bool showHistogram: true

    // Live adjustment parameters matching macOS 26 PVAdjustColor slider ranges
    property real exposure: 0.0        // -2.0 .. 2.0 (default 0.0)
    property real contrast: 0.0        // -1.0 .. 1.0 (default 0.0)
    property real highlights: -1.0     // -1.0 .. -0.3 (default -1.0)
    property real shadows: 0.0         // 0.0 .. 1.0 (default 0.0)
    property real saturation: 1.0      // 0.0 .. 2.0 (default 1.0)
    property real temperature: 5000.0  // 3500 .. 6500 (default 5000)
    property real tint: 0.0            // -150 .. 150 (default 0.0)
    property real sepia: 0.0           // 0.0 .. 1.0 (default 0.0)
    property real sharpness: 0.0       // -1.0 .. 1.0 (default 0.0)
    property real levelLow: 0.0
    property real levelMid: 0.5
    property real levelHigh: 1.0

    readonly property bool modified: Math.abs(exposure) > 0.001
        || Math.abs(contrast) > 0.001
        || Math.abs(highlights + 1.0) > 0.001
        || Math.abs(shadows) > 0.001
        || Math.abs(saturation - 1.0) > 0.001
        || Math.abs(temperature - 5000.0) > 1.0
        || Math.abs(tint) > 0.5
        || Math.abs(sepia) > 0.001
        || Math.abs(sharpness) > 0.001
        || Math.abs(levelLow) > 0.001
        || Math.abs(levelMid - 0.5) > 0.001
        || Math.abs(levelHigh - 1.0) > 0.001

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: Theme.dark ? "#424242" : "#eaeaea"
    readonly property color btnFace: Theme.dark ? "#363636" : "#efefef"
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2b2b2b" : "#f7f7f7"
    readonly property color trackFill: activeControls ? "#017aff" : (Theme.dark ? "#5d5d5d" : "#d0d0d0")
    readonly property color trackBg: Theme.dark ? "#3d3d3d" : "#ebebeb"
    readonly property color tickColor: Theme.dark ? "#5c5c5c" : "#d0d0d0"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: Theme.dark ? "#666666" : "#b8b8b8"

    function open() {
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    function autoLevels() {
        levelLow = 0.06;
        levelMid = 0.52;
        levelHigh = 0.94;
        contrast = 0.12;
        exposure = 0.08;
    }

    function resetAll() {
        exposure = 0.0;
        contrast = 0.0;
        highlights = -1.0;
        shadows = 0.0;
        saturation = 1.0;
        temperature = 5000.0;
        tint = 0.0;
        sepia = 0.0;
        sharpness = 0.0;
        levelLow = 0.0;
        levelMid = 0.5;
        levelHigh = 1.0;
    }

    visible: false

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component HSep: Rectangle {
        x: 16; width: 296; height: 1
        color: sheet.sepColor
    }

    component ColorSlider: Item {
        id: cs
        property real minVal: -1.0
        property real maxVal: 1.0
        property real value: 0.0
        signal moved(real v)
        width: 160; height: 18

        readonly property real ratio: Math.max(0, Math.min(1, (value - minVal) / Math.max(0.0001, maxVal - minVal)))
        readonly property real thumbW: 10
        readonly property real thumbH: 18
        readonly property real thumbX: ratio * (width - thumbW)

        // Track (y=7..11, h=4, radius=2)
        Rectangle {
            x: 0; y: 7; width: cs.width; height: 4; radius: 2
            color: sheet.trackBg

            Rectangle {
                x: 0; y: 0
                width: Math.max(4, cs.thumbX + cs.thumbW / 2)
                height: 4; radius: 2
                color: sheet.trackFill
            }
        }

        // 3 tick dots (left, center, right) at y=14
        Repeater {
            model: 3
            delegate: Rectangle {
                required property int index
                x: 4.5 + index * (cs.width - 10.5) / 2
                y: 14
                width: 1.5; height: 1.5; radius: 0.75
                color: sheet.tickColor
            }
        }

        // macOS 26 vertical capsule thumb
        Rectangle {
            x: Math.round(cs.thumbX * 2) / 2
            y: 0
            width: cs.thumbW; height: cs.thumbH; radius: cs.thumbW / 2
            color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5
            border.color: Theme.dark ? "transparent" : "#d8d8d8"
        }

        MouseArea {
            anchors.fill: parent
            function update(mx) {
                const r = Math.max(0, Math.min(1, (mx - cs.thumbW / 2) / (cs.width - cs.thumbW)));
                cs.moved(cs.minVal + r * (cs.maxVal - cs.minVal));
            }
            onPressed: (mouse) => update(mouse.x)
            onPositionChanged: (mouse) => { if (pressed) update(mouse.x); }
        }
    }

    component AdjIcon: Canvas {
        property string kind: ""
        property bool dark: Theme.dark
        width: 17; height: 17
        onDarkChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const fg = dark ? "#f0f0f0" : "#1c1c1c";
            const rim = dark ? "#e0e0e0" : "#222222";
            const cx = width / 2, cy = height / 2;

            if (kind === "expLow" || kind === "expHigh") {
                ctx.strokeStyle = fg; ctx.lineWidth = 1.25;
                ctx.beginPath(); ctx.arc(cx, cy, 5.5, 0, Math.PI * 2); ctx.stroke();
                const rIn = kind === "expLow" ? 1.8 : 3.2;
                for (let i = 0; i < 6; i++) {
                    const a = i * Math.PI / 3;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * rIn, cy + Math.sin(a) * rIn);
                    ctx.lineTo(cx + Math.cos(a + 0.7) * 5.2, cy + Math.sin(a + 0.7) * 5.2);
                    ctx.stroke();
                }
            } else if (kind === "conLow") {
                ctx.fillStyle = dark ? "#141414" : "#141414";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
            } else if (kind === "conHigh") {
                ctx.fillStyle = "#141414";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, Math.PI / 2, Math.PI * 1.5); ctx.fill();
                ctx.fillStyle = "#ffffff";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, -Math.PI / 2, Math.PI / 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2;
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "hiLow" || kind === "hiHigh") {
                ctx.fillStyle = kind === "hiLow" ? "#f5e628" : "#9d9a1c";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
            } else if (kind === "shLow") {
                ctx.fillStyle = "#141414";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
                ctx.fillStyle = "#ffffff";
                ctx.beginPath(); ctx.arc(cx, cy, 1.5, 0, Math.PI * 2); ctx.fill();
            } else if (kind === "shHigh") {
                ctx.fillStyle = "#141414";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
                ctx.fillStyle = "#ffffff";
                ctx.beginPath(); ctx.arc(cx, cy, 3.2, 0, Math.PI * 2); ctx.fill();
            } else if (kind === "satLow" || kind === "satHigh") {
                const cols = kind === "satLow" ? ["#8c7676", "#768c76", "#76768c"] : ["#ff261b", "#26d930", "#2260ff"];
                for (let i = 0; i < 3; i++) {
                    ctx.fillStyle = cols[i];
                    ctx.fillRect(3.2 + i * 3.5, 3.2, 3.6, 10.6);
                }
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2;
                ctx.strokeRect(2.6, 2.6, 11.8, 11.8);
            } else if (kind === "tempLow" || kind === "tempHigh") {
                const col = kind === "tempLow" ? "#35b4ff" : "#ff8838";
                ctx.strokeStyle = fg; ctx.lineWidth = 1.1;
                for (let i = 0; i < 8; i++) {
                    const a = i * Math.PI / 4;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4);
                    ctx.lineTo(cx + Math.cos(a) * 6.0, cy + Math.sin(a) * 6.0);
                    ctx.stroke();
                }
                ctx.fillStyle = col;
                ctx.beginPath(); ctx.arc(cx, cy, 2.2, 0, Math.PI * 2); ctx.fill();
            } else if (kind === "tintLow" || kind === "tintHigh") {
                ctx.fillStyle = kind === "tintLow" ? "#26c45a" : "#c862c8";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
            } else if (kind === "sepLow" || kind === "sepHigh") {
                const cols = kind === "sepLow" ? ["#646464", "#a0a0a0", "#7c7c7c"] : ["#7a4f1f", "#b6803e", "#8f612a"];
                for (let i = 0; i < 3; i++) {
                    ctx.fillStyle = cols[i];
                    ctx.fillRect(3.2 + i * 3.5, 3.2, 3.6, 10.6);
                }
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2;
                ctx.strokeRect(2.6, 2.6, 11.8, 11.8);
            } else if (kind === "shpLow") {
                const grad = ctx.createLinearGradient(3, 0, 14, 0);
                grad.addColorStop(0, "#ffffff");
                grad.addColorStop(1, "#141414");
                ctx.fillStyle = grad;
                ctx.fillRect(3, 3, 11, 11);
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2;
                ctx.strokeRect(2.6, 2.6, 11.8, 11.8);
            } else if (kind === "shpHigh") {
                ctx.fillStyle = "#ffffff"; ctx.fillRect(3, 3, 5.5, 11);
                ctx.fillStyle = "#141414"; ctx.fillRect(8.5, 3, 5.5, 11);
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2;
                ctx.strokeRect(2.6, 2.6, 11.8, 11.8);
            }
        }
    }

    Rectangle {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 328
        height: 28 + 521
        radius: 12
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 36
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // 28 pt utility title bar
        Item {
            id: titleBar
            width: parent.width
            height: 28

            Rectangle {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 12; height: 12; radius: 6
                color: "#ff5f57"
                MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Text {
                anchors.centerIn: parent
                text: "Adjust Color"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: 600
                color: sheet.ink
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 0; y: 27; width: parent.width; height: 1
                color: sheet.sepColor
            }
        }

        // Body — exact PVAdjustColor.nib coordinates (328 × 521 pt)
        Item {
            id: body
            x: 0; y: 28
            width: 328
            height: 521

            // Histogram & Levels track (x=30.5, y=15, 267×101 + levels handles at y=106..141)
            Item {
                visible: sheet.showHistogram
                x: 30.5; y: 15; width: 267; height: 124

                Rectangle {
                    width: 267; height: 101; radius: 4
                    color: Theme.dark ? "#161616" : "#f4f4f4"
                    border.width: 1
                    border.color: Theme.dark ? "#343434" : "#dcdcdc"

                    Canvas {
                        anchors.fill: parent
                        anchors.margins: 1
                        property real exp: sheet.exposure
                        property real con: sheet.contrast
                        property bool dark: Theme.dark
                        onExpChanged: requestPaint()
                        onConChanged: requestPaint()
                        onDarkChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            const shift = exp * 22;
                            const spread = 1 + con * 0.35;
                            const channels = [
                                { color: "rgba(235, 78, 61, 0.38)", mu: 0.42, s: 0.17 },
                                { color: "rgba(52, 199, 89, 0.36)", mu: 0.50, s: 0.19 },
                                { color: "rgba(50, 145, 255, 0.38)", mu: 0.58, s: 0.16 }
                            ];
                            for (const ch of channels) {
                                ctx.fillStyle = ch.color;
                                ctx.beginPath();
                                ctx.moveTo(0, height);
                                for (let x = 0; x <= width; x += 2) {
                                    const u = ((x - shift) / width - ch.mu) / (ch.s * spread);
                                    const h = Math.exp(-0.5 * u * u) * (height * 0.78);
                                    ctx.lineTo(x, height - h);
                                }
                                ctx.lineTo(width, height);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }
                    }
                }

                // Levels gradient bar + black/mid/white point handles
                Rectangle {
                    y: 106; width: 267; height: 8; radius: 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#000000" }
                        GradientStop { position: 0.5; color: "#808080" }
                        GradientStop { position: 1.0; color: "#ffffff" }
                    }
                    border.width: 0.5
                    border.color: Theme.dark ? "#444444" : "#c8c8c8"
                }
            }

            // "Auto Levels" button (x=99, y=156, w=130, h=24, radius=6)
            Rectangle {
                x: 99; y: 156; width: 130; height: 24; radius: 6
                color: autoMa.pressed ? sheet.btnPressed : sheet.btnFace
                Text {
                    anchors.centerIn: parent
                    text: "Auto Levels"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: autoMa
                    anchors.fill: parent
                    onClicked: sheet.autoLevels()
                }
            }

            HSep { y: 194.5 }

            // === Section 1: Exposure, Contrast, Highlights, Shadows ===
            Text { x: 16; y: 211; width: 82; horizontalAlignment: Text.AlignRight; text: "Exposure:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 210.5; kind: "expLow" }
            ColorSlider { x: 129; y: 209; minVal: -2.0; maxVal: 2.0; value: sheet.exposure; onMoved: (v) => sheet.exposure = v }
            AdjIcon { x: 295; y: 210.5; kind: "expHigh" }

            Text { x: 16; y: 232; width: 82; horizontalAlignment: Text.AlignRight; text: "Contrast:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 231.5; kind: "conLow" }
            ColorSlider { x: 129; y: 230; minVal: -1.0; maxVal: 1.0; value: sheet.contrast; onMoved: (v) => sheet.contrast = v }
            AdjIcon { x: 295; y: 231.5; kind: "conHigh" }

            Text { x: 16; y: 253; width: 82; horizontalAlignment: Text.AlignRight; text: "Highlights:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 252.5; kind: "hiLow" }
            ColorSlider { x: 129; y: 251; minVal: -1.0; maxVal: -0.3; value: sheet.highlights; onMoved: (v) => sheet.highlights = v }
            AdjIcon { x: 295; y: 252.5; kind: "hiHigh" }

            Text { x: 16; y: 274; width: 82; horizontalAlignment: Text.AlignRight; text: "Shadows:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 273.5; kind: "shLow" }
            ColorSlider { x: 129; y: 272; minVal: 0.0; maxVal: 1.0; value: sheet.shadows; onMoved: (v) => sheet.shadows = v }
            AdjIcon { x: 295; y: 273.5; kind: "shHigh" }

            HSep { y: 304.5 }

            // === Section 2: Saturation, Temperature, Tint (+ Eyedropper), Sepia ===
            Text { x: 16; y: 323; width: 82; horizontalAlignment: Text.AlignRight; text: "Saturation:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 322.5; kind: "satLow" }
            ColorSlider { x: 129; y: 321; minVal: 0.0; maxVal: 2.0; value: sheet.saturation; onMoved: (v) => sheet.saturation = v }
            AdjIcon { x: 295; y: 322.5; kind: "satHigh" }

            Text { x: 16; y: 344; width: 82; horizontalAlignment: Text.AlignRight; text: "Temperature:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 343.5; kind: "tempLow" }
            ColorSlider { x: 129; y: 342; minVal: 3500.0; maxVal: 6500.0; value: sheet.temperature; onMoved: (v) => sheet.temperature = v }
            AdjIcon { x: 295; y: 343.5; kind: "tempHigh" }

            // White balance eyedropper button (x=16, y=360, w=48, h=24, radius=6)
            Rectangle {
                x: 16; y: 360; width: 48; height: 24; radius: 6
                color: eyeMa.pressed ? sheet.btnPressed : sheet.btnFace
                Canvas {
                    anchors.centerIn: parent
                    width: 22; height: 22
                    property bool dark: Theme.dark
                    onDarkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.save();
                        ctx.translate(11, 11);
                        ctx.rotate(-Math.PI / 4);
                        // Pipette rubber bulb (right side after -45° rotation = top-right)
                        ctx.fillStyle = dark ? "#7a7a7a" : "#686868";
                        ctx.beginPath();
                        ctx.roundedRect(3.2, -2.8, 6.2, 5.6, 2.8, 2.8);
                        ctx.fill();
                        // Collar flange
                        ctx.fillStyle = dark ? "#9a9a9a" : "#787878";
                        ctx.beginPath();
                        ctx.roundedRect(1.2, -3.8, 2.2, 7.6, 1.0, 1.0);
                        ctx.fill();
                        // Glass barrel tapering to tip
                        ctx.fillStyle = dark ? "#c8c8c8" : "#d8d8d8";
                        ctx.strokeStyle = dark ? "#e8e8e8" : "#585858";
                        ctx.lineWidth = 1.1;
                        ctx.beginPath();
                        ctx.moveTo(1.2, -2.0);
                        ctx.lineTo(-6.2, -1.6);
                        ctx.lineTo(-9.2, 0.0);
                        ctx.lineTo(-6.2, 1.6);
                        ctx.lineTo(1.2, 2.0);
                        ctx.closePath();
                        ctx.fill();
                        ctx.stroke();
                        ctx.restore();
                    }
                }
                MouseArea {
                    id: eyeMa
                    anchors.fill: parent
                    onClicked: { sheet.temperature = 5000.0; sheet.tint = 0.0; }
                }
            }

            Text { x: 64; y: 365; width: 34; horizontalAlignment: Text.AlignRight; text: "Tint:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 364.5; kind: "tintLow" }
            ColorSlider { x: 129; y: 363; minVal: -150.0; maxVal: 150.0; value: sheet.tint; onMoved: (v) => sheet.tint = v }
            AdjIcon { x: 295; y: 364.5; kind: "tintHigh" }

            Text { x: 16; y: 386; width: 82; horizontalAlignment: Text.AlignRight; text: "Sepia:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 385.5; kind: "sepLow" }
            ColorSlider { x: 129; y: 384; minVal: 0.0; maxVal: 1.0; value: sheet.sepia; onMoved: (v) => sheet.sepia = v }
            AdjIcon { x: 295; y: 385.5; kind: "sepHigh" }

            HSep { y: 416.5 }

            // === Section 3: Sharpness ===
            Text { x: 16; y: 435; width: 82; horizontalAlignment: Text.AlignRight; text: "Sharpness:"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500; color: sheet.ink; renderType: Text.NativeRendering }
            AdjIcon { x: 106; y: 434.5; kind: "shpLow" }
            ColorSlider { x: 129; y: 433; minVal: -1.0; maxVal: 1.0; value: sheet.sharpness; onMoved: (v) => sheet.sharpness = v }
            AdjIcon { x: 295; y: 434.5; kind: "shpHigh" }

            HSep { y: 465.5 }

            // "Reset All" button (x=99, y=482, w=130, h=24, radius=6)
            Rectangle {
                x: 99; y: 482; width: 130; height: 24; radius: 6
                color: !sheet.modified ? sheet.btnDisabled
                    : resetMa.pressed ? sheet.btnPressed : sheet.btnFace
                Text {
                    anchors.centerIn: parent
                    text: "Reset All"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    color: sheet.modified ? sheet.bodyInk : sheet.disabledInk
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: resetMa
                    anchors.fill: parent
                    enabled: sheet.modified
                    onClicked: sheet.resetAll()
                }
            }
        }
    }
}
