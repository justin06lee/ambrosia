import QtQuick
import QtQuick.Effects
import Ambrosia
import "adjust.mjs" as Adjust

// Tools ▸ Adjust Color… (⌥⌘C), pixel-matched to live macOS 27.3 Preview's
// PVAdjustColor.nib neutral-gray HUD panel (328×540 pt = 24 pt dark HUD title
// bar + 516 pt body, identical in Dark & Light, true sRGB): RGB histogram +
// 3 levels handles, Auto Levels, Exposure, Contrast, Highlights, Shadows,
// Saturation, Temperature, Tint + white-balance eyedropper, Sepia, Sharpness,
// and Reset All.
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property bool showHistogram: true
    property bool cardShadow: true
    property string panelTitle: qsTr("Adjust Color")

    // Live adjustment parameters matching macOS 27.3 PVAdjustColor slider ranges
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
    property var histogramData: ({})
    property bool sessionCommitted: false
    property bool hydrating: false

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

    // macOS 27.3 Preview Adjust Color uses an always-neutral HUD palette in both
    // Dark and Light appearances (true sRGB sampled from live 27.3 captures).
    readonly property color titleBg: "#2f2c2c"
    readonly property color titleInk: "#a4a2a2"
    readonly property color titleRule: "#969594"
    readonly property color ground: "#8d8c8b"
    readonly property color sepColor: "#9c9b9a"
    readonly property color btnFace: "#a3a2a1"
    readonly property color btnPressed: "#b2b1b0"
    readonly property color btnDisabled: "#999897"
    readonly property color trackFill: "#dbdad9"
    readonly property color trackBg: "#acabaa"
    readonly property color tickColor: "#b8b7b6"
    readonly property color ink: "#ffffff"
    readonly property color bodyInk: "#ffffff"
    readonly property color disabledInk: "#cecdcc"

    function currentParams() {
        return {
            exposure: exposure,
            contrast: contrast,
            highlights: highlights,
            shadows: shadows,
            saturation: saturation,
            temperature: temperature,
            tint: tint,
            sepia: sepia,
            sharpness: sharpness,
            levelLow: levelLow,
            levelMid: levelMid,
            levelHigh: levelHigh
        };
    }

    function scheduleApply() {
        if (visible && !hydrating && window && window.view && window.view.applyColor)
            applyTimer.restart();
    }

    function refreshHistogram() {
        if (window && window.view && window.view.source !== undefined && typeof App !== "undefined" && App.colorHistogram)
            histogramData = App.colorHistogram(window.view.source);
    }

    function flushApply() {
        if (!sheet.window || !sheet.window.view || !sheet.window.view.applyColor)
            return;
        const first = !sheet.sessionCommitted;
        if (sheet.window.view.applyColor(sheet.currentParams(), first)) {
            if (first)
                sheet.sessionCommitted = true;
            sheet.refreshHistogram();
        }
    }

    Timer {
        id: applyTimer
        interval: 35
        onTriggered: sheet.flushApply()
    }

    onExposureChanged: scheduleApply()
    onContrastChanged: scheduleApply()
    onHighlightsChanged: scheduleApply()
    onShadowsChanged: scheduleApply()
    onSaturationChanged: scheduleApply()
    onTemperatureChanged: scheduleApply()
    onTintChanged: scheduleApply()
    onSepiaChanged: scheduleApply()
    onSharpnessChanged: scheduleApply()
    onLevelLowChanged: scheduleApply()
    onLevelMidChanged: scheduleApply()
    onLevelHighChanged: scheduleApply()

    function open() {
        hydrating = true;
        sessionCommitted = false;
        resetAll();
        hydrating = false;
        refreshHistogram();
        visible = true;
    }

    function dismiss() {
        if (applyTimer.running) {
            applyTimer.stop();
            flushApply();
        }
        visible = false;
    }

    function autoLevels() {
        const res = Adjust.computeAutoLevels(histogramData);
        if (!res.ok)
            return;
        levelLow = res.levelLow;
        levelMid = res.levelMid;
        levelHigh = res.levelHigh;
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

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && sheet.cardShadow
        onActivated: sheet.dismiss()
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component HSep: Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 16
        width: 296; height: 1
        color: sheet.sepColor
    }

    component AdjControlRow: Item {
        id: rowCtrl
        property string lowKind: ""
        property string highKind: ""
        property real minVal: -1.0
        property real maxVal: 1.0
        property real value: 0.0
        signal moved(real v)
        anchors.left: parent.left
        anchors.leftMargin: 105.75
        width: 206
        height: 18

        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            AdjIcon { x: 0; y: 0.5; kind: rowCtrl.lowKind }
            ColorSlider { x: 23.25; y: 0; minVal: rowCtrl.minVal; maxVal: rowCtrl.maxVal; value: rowCtrl.value; onMoved: (v) => rowCtrl.moved(v) }
            AdjIcon { x: 189; y: 0.5; kind: rowCtrl.highKind }
        }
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
                x: 4 + index * 75
                y: 14
                width: 2; height: 2; radius: 1
                color: sheet.tickColor
            }
        }

        // macOS 27.3 vertical capsule thumb with soft HUD drop shadow
        Rectangle {
            x: Math.round(cs.thumbX * 2) / 2
            y: 0
            width: cs.thumbW; height: cs.thumbH; radius: cs.thumbW / 2
            color: "#ffffff"
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.16
                shadowBlur: 0.55
                shadowVerticalOffset: 1.0
                blurMax: 12
                paddingRect: Qt.rect(6, 4, 6, 8)
            }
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
        width: 17; height: 17
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            const fg = "#f2f2f2";
            const rim = "#ffffff";
            const cx = width / 2, cy = height / 2;

            function rrect(x, y, w, h, r) {
                ctx.beginPath();
                ctx.moveTo(x + r, y);
                ctx.lineTo(x + w - r, y);
                ctx.quadraticCurveTo(x + w, y, x + w, y + r);
                ctx.lineTo(x + w, y + h - r);
                ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
                ctx.lineTo(x + r, y + h);
                ctx.quadraticCurveTo(x, y + h, x, y + h - r);
                ctx.lineTo(x, y + r);
                ctx.quadraticCurveTo(x, y, x + r, y);
                ctx.closePath();
            }

            if (kind === "expLow" || kind === "expHigh") {
                ctx.fillStyle = kind === "expLow" ? "#1a1a1a" : "#f6f6f6";
                ctx.beginPath(); ctx.arc(cx, cy, 5.4, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = kind === "expLow" ? "#f2f2f2" : "#222222";
                ctx.lineWidth = 1.15;
                const rIn = kind === "expLow" ? 1.7 : 2.8;
                for (let i = 0; i < 6; i++) {
                    const a = i * Math.PI / 3;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * rIn, cy + Math.sin(a) * rIn);
                    ctx.lineTo(cx + Math.cos(a + 0.65) * 5.2, cy + Math.sin(a + 0.65) * 5.2);
                    ctx.stroke();
                }
                ctx.strokeStyle = rim; ctx.lineWidth = 1.05;
                ctx.beginPath(); ctx.arc(cx, cy, 5.5, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "conLow") {
                ctx.fillStyle = "#141414";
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
                ctx.beginPath(); ctx.arc(cx, cy, 5.1, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = "#222222"; ctx.lineWidth = 1.0;
                ctx.beginPath(); ctx.arc(cx, cy, 4.6, 0, Math.PI * 2); ctx.stroke();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                ctx.beginPath(); ctx.arc(cx, cy, 5.5, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "shLow") {
                ctx.fillStyle = "#141414";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.2; ctx.stroke();
                ctx.fillStyle = "#ffffff";
                ctx.beginPath(); ctx.arc(cx, cy, 1.5, 0, Math.PI * 2); ctx.fill();
            } else if (kind === "shHigh") {
                ctx.fillStyle = "#ffffff";
                ctx.beginPath(); ctx.arc(cx, cy, 5.2, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = "#141414"; ctx.lineWidth = 1.4; ctx.stroke();
                ctx.strokeStyle = rim; ctx.lineWidth = 0.8;
                ctx.beginPath(); ctx.arc(cx, cy, 5.6, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "satLow" || kind === "satHigh") {
                const cols = kind === "satLow" ? ["#8c7676", "#768c76", "#76768c"] : ["#ff261b", "#26d930", "#2260ff"];
                ctx.save();
                rrect(3.0, 3.0, 11.0, 10.6, 1.3);
                ctx.clip();
                for (let i = 0; i < 3; i++) {
                    ctx.fillStyle = cols[i];
                    ctx.fillRect(3.0 + i * 3.65, 3.0, 3.75, 10.6);
                }
                ctx.restore();
                ctx.strokeStyle = "#1c1c1c"; ctx.lineWidth = 1.0;
                rrect(3.0, 3.0, 11.0, 10.6, 1.4); ctx.stroke();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                rrect(2.1, 2.1, 12.8, 12.4, 2.0); ctx.stroke();
            } else if (kind === "tempLow" || kind === "tempHigh") {
                const col = kind === "tempLow" ? "#35b4ff" : "#ff8838";
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 1.0;
                ctx.lineCap = "butt";
                for (let i = 0; i < 8; i++) {
                    const a = i * Math.PI / 4;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * 3.9, cy + Math.sin(a) * 3.9);
                    ctx.lineTo(cx + Math.cos(a) * 6.0, cy + Math.sin(a) * 6.0);
                    ctx.stroke();
                }
                ctx.fillStyle = col;
                ctx.beginPath(); ctx.arc(cx, cy, 1.65, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 1.0;
                ctx.beginPath(); ctx.arc(cx, cy, 2.25, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "tintLow" || kind === "tintHigh") {
                ctx.fillStyle = kind === "tintLow" ? "#26c45a" : "#c862c8";
                ctx.beginPath(); ctx.arc(cx, cy, 5.1, 0, Math.PI * 2); ctx.fill();
                ctx.strokeStyle = "#222222"; ctx.lineWidth = 1.0;
                ctx.beginPath(); ctx.arc(cx, cy, 4.6, 0, Math.PI * 2); ctx.stroke();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                ctx.beginPath(); ctx.arc(cx, cy, 5.5, 0, Math.PI * 2); ctx.stroke();
            } else if (kind === "sepLow" || kind === "sepHigh") {
                const cols = kind === "sepLow" ? ["#646464", "#a0a0a0", "#7c7c7c"] : ["#7a4f1f", "#b6803e", "#8f612a"];
                ctx.save();
                rrect(3.0, 3.0, 11.0, 10.6, 1.3);
                ctx.clip();
                for (let i = 0; i < 3; i++) {
                    ctx.fillStyle = cols[i];
                    ctx.fillRect(3.0 + i * 3.65, 3.0, 3.75, 10.6);
                }
                ctx.restore();
                ctx.strokeStyle = "#1c1c1c"; ctx.lineWidth = 1.0;
                rrect(3.0, 3.0, 11.0, 10.6, 1.4); ctx.stroke();
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                rrect(2.1, 2.1, 12.8, 12.4, 2.0); ctx.stroke();
            } else if (kind === "shpLow") {
                const grad = ctx.createLinearGradient(3, 0, 14, 0);
                grad.addColorStop(0, "#ffffff");
                grad.addColorStop(1, "#141414");
                ctx.fillStyle = grad;
                ctx.fillRect(3.0, 3.0, 11.0, 10.6);
                ctx.strokeStyle = "#1c1c1c"; ctx.lineWidth = 1.0;
                ctx.strokeRect(3.1, 3.1, 10.8, 10.4);
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                ctx.strokeRect(2.1, 2.1, 12.8, 12.4);
            } else if (kind === "shpHigh") {
                ctx.fillStyle = "#ffffff"; ctx.fillRect(3.0, 3.0, 5.5, 10.6);
                ctx.fillStyle = "#141414"; ctx.fillRect(8.5, 3.0, 5.5, 10.6);
                ctx.strokeStyle = "#1c1c1c"; ctx.lineWidth = 1.0;
                ctx.strokeRect(3.1, 3.1, 10.8, 10.4);
                ctx.strokeStyle = rim; ctx.lineWidth = 1.0;
                ctx.strokeRect(2.1, 2.1, 12.8, 12.4);
            }
        }
    }

    Rectangle {
        id: card
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.right: sheet.cardShadow ? parent.right : undefined
        anchors.rightMargin: sheet.cardShadow ? 20 : 0
        anchors.verticalCenter: sheet.cardShadow ? parent.verticalCenter : undefined
        width: 328
        height: 24 + 516
        radius: 16
        color: sheet.ground
        border.width: sheet.cardShadow && (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast ? "#d8d7d5" : Qt.rgba(1, 1, 1, 0.48)
        clip: true
        layer.enabled: sheet.cardShadow
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.42
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 36
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // 24 pt dark HUD utility title bar
        Item {
            id: titleBar
            width: parent.width
            height: 24

            Rectangle {
                anchors.fill: parent
                color: sheet.titleBg
            }

            // HUD circular close button (x=8, y=8, 10×10) with × glyph
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 8
                width: 10; height: 10; radius: 5
                color: closeMa.pressed ? "#b8b7b7" : "#a9a8a8"
                Canvas {
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = sheet.titleBg;
                        ctx.lineWidth = 1.45;
                        ctx.lineCap = "round";
                        ctx.beginPath();
                        ctx.moveTo(3.0, 3.0); ctx.lineTo(7.0, 7.0);
                        ctx.moveTo(7.0, 3.0); ctx.lineTo(3.0, 7.0);
                        ctx.stroke();
                    }
                }
                MouseArea { id: closeMa; anchors.fill: parent; onClicked: sheet.dismiss() }
            }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.panelTitle
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: sheet.titleInk
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 0; y: 23.5; width: parent.width; height: 0.5
                color: sheet.titleRule
            }
        }

        // Body — exact macOS 27.3 PVAdjustColor.nib coordinates (328 × 516 pt)
        Item {
            id: body
            x: 0; y: 24
            width: 328
            height: 516

            // Histogram & 3 house-shaped Levels handles (x=30, y=9.5, 268×102)
            Item {
                id: histBox
                visible: sheet.showHistogram
                anchors.horizontalCenter: parent.horizontalCenter
                y: 9.5; width: 268; height: 120

                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true

                    Rectangle {
                        width: 268; height: 102
                        color: "#ffffff"

                        Canvas {
                            id: histCanvas
                            anchors.fill: parent
                            property real exp: sheet.exposure
                            property real con: sheet.contrast
                            property var hist: sheet.histogramData
                            onExpChanged: requestPaint()
                            onConChanged: requestPaint()
                            onHistChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx || width <= 0 || height <= 0) return;
                                ctx.clearRect(0, 0, width, height);
                                if (hist && hist.r && hist.r.length > 0) {
                                    const sets = [
                                        { color: "rgba(188, 63, 63, 0.92)", bins: hist.r },
                                        { color: "rgba(63, 188, 63, 0.72)", bins: hist.g },
                                        { color: "rgba(63, 63, 188, 0.76)", bins: hist.b }
                                    ];
                                    for (const s of sets) {
                                        if (!s.bins || s.bins.length === 0) continue;
                                        const n = s.bins.length;
                                        ctx.fillStyle = s.color;
                                        ctx.beginPath();
                                        ctx.moveTo(0, height);
                                        for (let i = 0; i < n; ++i) {
                                            const x = (i / Math.max(1, n - 1)) * width;
                                            const h = Math.max(0, Math.min(1, s.bins[i])) * (height * 0.64);
                                            ctx.lineTo(x, height - h);
                                        }
                                        ctx.lineTo(width, height);
                                        ctx.closePath();
                                        ctx.fill();
                                    }
                                    return;
                                }
                                const shift = exp * 22;
                                const spread = Math.max(0.1, 1 + con * 0.35);
                                const channels = [
                                    { color: "rgba(182, 54, 48, 0.82)", mu: 0.45, s: 0.14 },
                                    { color: "rgba(56, 152, 62, 0.80)", mu: 0.58, s: 0.15 },
                                    { color: "rgba(58, 72, 168, 0.85)", mu: 0.51, s: 0.13 }
                                ];
                                for (const ch of channels) {
                                    ctx.fillStyle = ch.color;
                                    ctx.beginPath();
                                    ctx.moveTo(0, height);
                                    for (let x = 0; x <= width; x += 2) {
                                        const u = ((x - shift) / width - ch.mu) / (ch.s * spread);
                                        const h = Math.exp(-0.5 * u * u) * (height * 0.62);
                                        ctx.lineTo(x, height - h);
                                    }
                                    ctx.lineTo(width, height);
                                    ctx.closePath();
                                    ctx.fill();
                                }
                            }
                        }
                    }

                    // 3 macOS 27.3 draggable house-shaped Levels handles directly below histogram.
                    // Fixed static model so dragging never recreates delegates or destroys MouseArea.
                    Repeater {
                        id: levelsRepeater
                        model: ["low", "mid", "high"]
                        delegate: Canvas {
                            id: handleCanvas
                            required property string modelData
                            objectName: "levelHandle_" + modelData
                            readonly property real ratio: modelData === "low" ? sheet.levelLow
                                : (modelData === "mid" ? sheet.levelMid : sheet.levelHigh)
                            x: Math.round(1.25 + ratio * 267.0) - 6
                            y: 102
                            width: 12; height: 14
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                // Crisp white triangular roof (top edge y=272, base y=287 at 2x)
                                ctx.fillStyle = "#ffffff";
                                ctx.beginPath();
                                ctx.moveTo(6, 0.5);
                                ctx.lineTo(11.3, 7.5);
                                ctx.lineTo(0.7, 7.5);
                                ctx.closePath();
                                ctx.fill();
                                // Lower house outline filled with neutral HUD ground, plus bright bar for mid/high
                                ctx.fillStyle = sheet.ground;
                                ctx.strokeStyle = "#ffffff";
                                ctx.lineWidth = 1.0;
                                ctx.beginPath();
                                ctx.rect(1.2, 7.0, 9.6, 5.8);
                                ctx.fill();
                                ctx.stroke();
                                if (handleCanvas.modelData === "mid") {
                                    ctx.fillStyle = "#f9f8f7";
                                    ctx.fillRect(2.2, 9.5, 7.6, 2.0);
                                } else if (handleCanvas.modelData === "high") {
                                    ctx.fillStyle = "#ffffff";
                                    ctx.fillRect(2.2, 9.5, 7.6, 2.0);
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -3
                                cursorShape: Qt.SizeHorCursor
                                property real startMouseX: 0
                                property real startRatio: 0
                                onPressed: (mouse) => {
                                    // Track delta in fixed histBox coordinates so pressing off-centre
                                    // never jumps the handle and anchors.margins never biases x.
                                    startMouseX = mapToItem(histBox, mouse.x, 0).x;
                                    startRatio = handleCanvas.ratio;
                                }
                                onPositionChanged: (mouse) => {
                                    if (!pressed) return;
                                    const curX = mapToItem(histBox, mouse.x, 0).x;
                                    const rawRatio = startRatio + (curX - startMouseX) / 267.0;
                                    const next = Adjust.clampLevels(handleCanvas.modelData, rawRatio, sheet.levelLow, sheet.levelMid, sheet.levelHigh);
                                    sheet.levelLow = next.levelLow;
                                    sheet.levelMid = next.levelMid;
                                    sheet.levelHigh = next.levelHigh;
                                }
                            }
                        }
                    }
                }
            }

            // "Auto Levels" button (x=99, y=151, w=130, h=24, radius=7)
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 151; width: 130; height: 24; radius: 7
                color: autoMa.pressed ? sheet.btnPressed : sheet.btnFace
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1.0
                    text: qsTr("Auto Levels")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(12, text)
                    font.variableAxes: Theme.axesFor(12, true)
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: autoMa
                    anchors.fill: parent
                    onClicked: sheet.autoLevels()
                }
            }

            HSep { y: 189.5 }

            // === Section 1: Exposure, Contrast, Highlights, Shadows ===
            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 206.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Exposure:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 204; lowKind: "expLow"; highKind: "expHigh"; minVal: -2.0; maxVal: 2.0; value: sheet.exposure; onMoved: (v) => sheet.exposure = v }

            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 227.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Contrast:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 225; lowKind: "conLow"; highKind: "conHigh"; minVal: -1.0; maxVal: 1.0; value: sheet.contrast; onMoved: (v) => sheet.contrast = v }

            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 248.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Highlights:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 246; lowKind: "hiLow"; highKind: "hiHigh"; minVal: -1.0; maxVal: -0.3; value: sheet.highlights; onMoved: (v) => sheet.highlights = v }

            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 269.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Shadows:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 267; lowKind: "shLow"; highKind: "shHigh"; minVal: 0.0; maxVal: 1.0; value: sheet.shadows; onMoved: (v) => sheet.shadows = v }

            HSep { y: 299.5 }

            // === Section 2: Saturation, Temperature, Tint (+ Eyedropper), Sepia ===
            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 318.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Saturation:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 316; lowKind: "satLow"; highKind: "satHigh"; minVal: 0.0; maxVal: 2.0; value: sheet.saturation; onMoved: (v) => sheet.saturation = v }

            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 339.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Temperature:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 337; lowKind: "tempLow"; highKind: "tempHigh"; minVal: 3500.0; maxVal: 6500.0; value: sheet.temperature; onMoved: (v) => sheet.temperature = v }

            // White balance eyedropper button (x=16, y=355, w=48, h=24, radius=7)
            // Disabled until interactive pixel-pick white balance is wired in ImageView.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 16
                y: 355; width: 48; height: 24; radius: 7
                color: sheet.btnDisabled
                opacity: 0.55
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("White balance eyedropper (not available)")
                Canvas {
                    anchors.centerIn: parent
                    width: 24; height: 24
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.save();
                        ctx.translate(12, 12);
                        ctx.rotate(-Math.PI / 4);
                        // Outer soft white edge glow for the tilted dropper
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.78)";
                        ctx.lineWidth = 1.65;
                        ctx.beginPath();
                        ctx.roundedRect(3.4, -2.9, 6.8, 5.8, 2.9, 2.9);
                        ctx.stroke();
                        // Dark rubber bulb
                        const bulbGrad = ctx.createLinearGradient(3.5, -3, 3.5, 3);
                        bulbGrad.addColorStop(0.0, "#505050");
                        bulbGrad.addColorStop(0.45, "#2b2b2b");
                        bulbGrad.addColorStop(1.0, "#1c1c1c");
                        ctx.fillStyle = bulbGrad;
                        ctx.beginPath();
                        ctx.roundedRect(3.5, -2.8, 6.6, 5.6, 2.8, 2.8);
                        ctx.fill();
                        // Collar flange
                        ctx.fillStyle = "#5a5a5a";
                        ctx.strokeStyle = "#eaeaea";
                        ctx.lineWidth = 0.75;
                        ctx.beginPath();
                        ctx.roundedRect(1.5, -4.1, 2.3, 8.2, 1.1, 1.1);
                        ctx.fill();
                        ctx.stroke();
                        // Translucent bright glass barrel + tapered tip
                        const tubeGrad = ctx.createLinearGradient(0, -2.3, 0, 2.3);
                        tubeGrad.addColorStop(0.0, "#ffffff");
                        tubeGrad.addColorStop(0.55, "#e8e8e8");
                        tubeGrad.addColorStop(1.0, "#c6c6c6");
                        ctx.fillStyle = tubeGrad;
                        ctx.strokeStyle = "#767676";
                        ctx.lineWidth = 0.75;
                        ctx.beginPath();
                        ctx.moveTo(1.5, -2.3);
                        ctx.lineTo(-6.6, -2.0);
                        ctx.lineTo(-10.4, 0.0);
                        ctx.lineTo(-6.6, 2.0);
                        ctx.lineTo(1.5, 2.3);
                        ctx.closePath();
                        ctx.fill();
                        ctx.stroke();
                        ctx.restore();
                    }
                }
            }

            Text { anchors.left: parent.left; anchors.leftMargin: 62; y: 360.5; width: 34; horizontalAlignment: Text.AlignRight; text: qsTr("Tint:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 358; lowKind: "tintLow"; highKind: "tintHigh"; minVal: -150.0; maxVal: 150.0; value: sheet.tint; onMoved: (v) => sheet.tint = v }

            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 381.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Sepia:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 379; lowKind: "sepLow"; highKind: "sepHigh"; minVal: 0.0; maxVal: 1.0; value: sheet.sepia; onMoved: (v) => sheet.sepia = v }

            HSep { y: 411.5 }

            // === Section 3: Sharpness ===
            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 430.5; width: 82; horizontalAlignment: Text.AlignRight; text: qsTr("Sharpness:"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.letterSpacing: Theme.trackingFor(11, text); font.variableAxes: Theme.axesFor(11, true); color: sheet.ink; renderType: Text.NativeRendering }
            AdjControlRow { y: 428; lowKind: "shpLow"; highKind: "shpHigh"; minVal: -1.0; maxVal: 1.0; value: sheet.sharpness; onMoved: (v) => sheet.sharpness = v }

            HSep { y: 460.5 }

            // "Reset All" button (x=99, y=477, w=130, h=24, radius=7)
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 477; width: 130; height: 24; radius: 7
                color: !sheet.modified ? sheet.btnDisabled
                    : resetMa.pressed ? sheet.btnPressed : sheet.btnFace
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1.5
                    text: qsTr("Reset All")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(12, text)
                    font.variableAxes: Theme.axesFor(12, true)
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

    FocusTrap {
        active: sheet.visible
        target: card
    }
}
