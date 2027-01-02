import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia

// The Colors panel every app of ours shows (Colors.qml shows it), measured
// from macOS 27's in Dark (2026-11-28, raised behind everything by a
// program of our own: its grays are a panel's that isn't in front): 266
// wide; a strip of the ways to choose, each a picture on a 44 by 25 fill
// when chosen; the chosen way's page; a rule; the color itself in a well
// 32 by 28 with the eyedropper under it, and thirty places to keep colors
// in, 17 square and 19 apart. The ways: the wheel (hue round it,
// saturation out from its middle, brightness on the bar under it), the
// sliders (gray, RGB, CMYK or HSB, with figures and the hex), the lists of
// named colors, and the pencils. A Mac's fifth, colors from a picture, is
// not here; nor its opacity bar and color spaces. The window is the
// session's frame around this (a Mac's panel has smaller lights and a
// lower bar). It says `picked` at every change made in it.
Window {
    id: panel

    // The color, as the three it is chosen by (a hue outlives a brightness
    // of nothing, which red, green and blue alone would not keep).
    property real hue: 0.6
    property real saturation: 0.78
    property real brightness: 0.9
    property real colorAlpha: 1.0
    property bool showsAlpha: true
    // (`value`: a window's own `color` is its ground.)
    readonly property color value: Qt.hsva(hue, saturation, brightness, showsAlpha ? colorAlpha : 1)
    signal picked(color color)
    // Asked to take a color off the screen (the app's part: KWin's picker).
    signal dropper()
    property bool canDrop: false

    property bool dark: Theme.dark
    property int swatchRows: 3
    property bool forceOpacityFocus: false
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    readonly property color ground: dark ? "#292623" : "#ffffff"
    readonly property color raised: dark ? "#373737" : "#ececec"
    readonly property color chosenFill: dark ? "#4c4946" : "#fcfcfc"
    readonly property color chosenRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b0acab" : "#8c8c8c") : (dark ? "#635e5c" : "#ededed")
    readonly property color panelRim: Theme.increaseContrast ? (dark ? "#8c8a87" : "#8c8c8c") : (dark ? "#3c3c3c" : "#18000000")
    readonly property color field: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#858383" : "#8c8c8c") : (dark ? "#3e3c3b" : "#e5e5e5")
    readonly property color rule: Theme.increaseContrast ? (dark ? "#888683" : "#969696") : (dark ? "#404040" : "#e8e8e8")
    readonly property color cellRim: Theme.increaseContrast ? (dark ? "#9c9a99" : "#7e7e7e") : (dark ? "#646261" : "#c5c5c5")
    readonly property color ink: colors.label.primary
    readonly property color faint: dark ? "#a5a4a4" : "#797979"

    // What is kept from one time to the next, for every app: the way, the
    // kind of sliders, the list, and the colors kept.
    Settings {
        id: kept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/colors.conf"
        category: "panel"
        property string mode: "wheel"
        property string sliders: "rgb"
        property string list: "basic"
        property string swatches: ""
        property string paletteImage: ""
    }
    property string mode: "wheel"
    property string sliders: "rgb"
    property string list: "basic"
    property var swatches: []
    property string paletteImage: ""
    Component.onCompleted: {
        mode = ["wheel", "sliders", "palettes", "spectrum", "pencils"].includes(kept.mode) ? kept.mode : "wheel";
        sliders = ["gray", "rgb", "cmyk", "hsb"].includes(kept.sliders) ? kept.sliders : "rgb";
        list = ["basic", "apple", "crayons", "web"].includes(kept.list) ? kept.list : "basic";
        const savedPalette = kept.paletteImage ?? "";
        paletteImage = /^file:\/\//i.test(savedPalette) ? savedPalette : "";
        const saved = kept.swatches.split(",");
        const cells = [];
        for (let at = 0; at < 40; ++at)
            cells.push(/^#[0-9a-f]{6}$/i.test(saved[at] ?? "") ? saved[at] : "");
        swatches = cells;
    }
    onModeChanged: kept.mode = mode
    onSlidersChanged: kept.sliders = sliders
    onListChanged: kept.list = list
    onPaletteImageChanged: kept.paletteImage = paletteImage
    function keep(index, value) {
        if (index < 0 || index >= 40)
            return;
        const hex = String(value ?? "");
        if (hex !== "" && !/^#[0-9a-f]{6}$/i.test(hex))
            return;
        const cells = swatches.slice();
        cells[index] = hex;
        swatches = cells;
        kept.swatches = cells.join(",");
    }

    // A color shown (`tell`: it was chosen here, and whoever asked for the
    // panel hears of it).
    function present(color) {
        take(color, false);
    }
    function take(color, tell) {
        const c = Qt.color(color);
        if (c.hsvSaturation > 0 && c.hsvValue > 0 && c.hsvHue >= 0)
            hue = c.hsvHue;
        saturation = c.hsvSaturation;
        brightness = c.hsvValue;
        if (showsAlpha)
            colorAlpha = c.a;
        if (tell)
            picked(panel.value);
    }
    function set(h, s, v) {
        if (!Number.isFinite(h) || !Number.isFinite(s) || !Number.isFinite(v))
            return;
        hue = Math.max(0, Math.min(1, h));
        saturation = Math.max(0, Math.min(1, s));
        brightness = Math.max(0, Math.min(1, v));
        picked(panel.value);
    }
    function setAlpha(a) {
        if (!Number.isFinite(a))
            return;
        colorAlpha = Math.max(0, Math.min(1, a));
        picked(panel.value);
    }
    // One part of the color in the kind of sliders chosen: its name, where
    // it stands of `top`, the colors along its bar (and for cyan, magenta,
    // yellow and black, all four).
    function part(key) {
        const c = panel.value, h = hue, s = saturation, v = brightness;
        switch (key) {
        case "h": return { name: qsTr("Hue"), top: 360, at: h, stops: [0, 1, 2, 3, 4, 5, 6].map(n => Qt.hsva(n === 6 ? 0 : n / 6, 1, 1, 1)) };
        case "s": return { name: qsTr("Saturation"), top: 100, at: s, stops: [Qt.hsva(h, 0, v, 1), Qt.hsva(h, 1, v, 1)] };
        case "v": return { name: qsTr("Brightness"), top: 100, at: v, stops: sliders === "gray" ? ["#000000", "#ffffff"] : ["#000000", Qt.hsva(h, s, 1, 1)] };
        case "r": return { name: qsTr("Red"), top: 255, at: c.r, stops: [Qt.rgba(0, c.g, c.b, 1), Qt.rgba(1, c.g, c.b, 1)] };
        case "g": return { name: qsTr("Green"), top: 255, at: c.g, stops: [Qt.rgba(c.r, 0, c.b, 1), Qt.rgba(c.r, 1, c.b, 1)] };
        case "b": return { name: qsTr("Blue"), top: 255, at: c.b, stops: [Qt.rgba(c.r, c.g, 0, 1), Qt.rgba(c.r, c.g, 1, 1)] };
        }
        const k = 1 - Math.max(c.r, c.g, c.b), d = 1 - k;
        const all = [d > 0 ? (1 - c.r - k) / d : 0, d > 0 ? (1 - c.g - k) / d : 0, d > 0 ? (1 - c.b - k) / d : 0, k];
        const of = (inks) => Qt.rgba((1 - inks[0]) * (1 - inks[3]), (1 - inks[1]) * (1 - inks[3]), (1 - inks[2]) * (1 - inks[3]), 1);
        const at = "cmyk".indexOf(key), none = all.slice(), full = all.slice();
        none[at] = 0;
        full[at] = 1;
        return { name: [qsTr("Cyan"), qsTr("Magenta"), qsTr("Yellow"), qsTr("Black")][at], top: 100, at: all[at], stops: [of(none), of(full)], all: all };
    }
    function hex(color) {
        const two = (n) => Math.round(n * 255).toString(16).padStart(2, "0");
        return (two(color.r) + two(color.g) + two(color.b)).toUpperCase();
    }
    function cssRgb(color) {
        return `rgb(${Math.round(color.r * 255)}, ${Math.round(color.g * 255)}, ${Math.round(color.b * 255)})`;
    }
    function cssHsl(color) {
        const r = color.r, g = color.g, b = color.b;
        const max = Math.max(r, g, b), min = Math.min(r, g, b);
        const l = (max + min) / 2;
        let h = 0, s = 0;
        if (max !== min) {
            const d = max - min;
            s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
            if (max === r) h = (g - b) / d + (g < b ? 6 : 0);
            else if (max === g) h = (b - r) / d + 2;
            else h = (r - g) / d + 4;
            h *= 60;
        }
        return `hsl(${Math.round(h)}, ${Math.round(s * 100)}%, ${Math.round(l * 100)}%)`;
    }
    function parseColorText(raw) {
        const s = String(raw ?? "").trim();
        let hexStr = s.replace(/^#/, "");
        if (/^[0-9a-fA-F]{3}$/.test(hexStr))
            hexStr = hexStr[0] + hexStr[0] + hexStr[1] + hexStr[1] + hexStr[2] + hexStr[2];
        if (/^[0-9a-fA-F]{6}$/.test(hexStr))
            return "#" + hexStr;
        if (/^[0-9a-fA-F]{8}$/.test(hexStr)) {
            const r = parseInt(hexStr.slice(0, 2), 16) / 255;
            const g = parseInt(hexStr.slice(2, 4), 16) / 255;
            const b = parseInt(hexStr.slice(4, 6), 16) / 255;
            const a = parseInt(hexStr.slice(6, 8), 16) / 255;
            return Qt.rgba(r, g, b, a);
        }
        const rgb = s.match(/^rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})(?:\s*,\s*([0-9.]+%?))?\s*\)$/i);
        if (rgb) {
            const r = Math.max(0, Math.min(255, parseInt(rgb[1], 10)));
            const g = Math.max(0, Math.min(255, parseInt(rgb[2], 10)));
            const b = Math.max(0, Math.min(255, parseInt(rgb[3], 10)));
            let a = 1;
            if (rgb[4] !== undefined) {
                a = rgb[4].endsWith("%") ? parseFloat(rgb[4]) / 100 : parseFloat(rgb[4]);
                a = Math.max(0, Math.min(1, isNaN(a) ? 1 : a));
            }
            return Qt.rgba(r / 255, g / 255, b / 255, a);
        }
        const hsl = s.match(/^hsla?\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)%\s*,\s*(\d+(?:\.\d+)?)%(?:\s*,\s*([0-9.]+%?))?\s*\)$/i);
        if (hsl) {
            const h = (((parseFloat(hsl[1]) % 360) + 360) % 360) / 360;
            const sat = Math.max(0, Math.min(100, parseFloat(hsl[2]))) / 100;
            const lig = Math.max(0, Math.min(100, parseFloat(hsl[3]))) / 100;
            let a = 1;
            if (hsl[4] !== undefined) {
                a = hsl[4].endsWith("%") ? parseFloat(hsl[4]) / 100 : parseFloat(hsl[4]);
                a = Math.max(0, Math.min(1, isNaN(a) ? 1 : a));
            }
            return Qt.hsla(h, sat, lig, a);
        }
        return null;
    }
    function copyText(text) {
        clipHelper.text = text;
        clipHelper.selectAll();
        clipHelper.copy();
    }
    function pasteColor() {
        clipHelper.text = "";
        clipHelper.paste();
        const parsed = parseColorText(clipHelper.text);
        if (parsed !== null)
            take(parsed, true);
    }

    // The page of each way is this tall (macOS 27.3 exact 266x454 pt with 3 swatch rows, 266x476 pt with 4).
    readonly property real titleBar: 22
    readonly property real pageHeight: mode === "wheel" ? 256 : mode === "palettes" ? 248 : 238
    readonly property real opacityHeight: showsAlpha ? 50 : 0
    readonly property real swatchHeight: Math.max(1, swatchRows) * 19 - 2
    readonly property real bottomPad: swatchRows <= 3 ? 20 : 23
    readonly property real tall: titleBar + 38 + pageHeight + opacityHeight + 13 + swatchHeight + bottomPad
    title: qsTr("Colors")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 266
    height: tall
    minimumWidth: 266
    maximumWidth: 266
    minimumHeight: tall
    maximumHeight: tall
    color: "transparent"

    // ⌘W closes the panel. Not by a Shortcut: the key is the menu's Close
    // too, and with the panel belonging to a document's window Qt takes
    // the two for one window's and hands the key to each in turn, so the
    // document closed. Whatever has the keys here claims it before
    // shortcuts are looked at.
    function claims(event) {
        return (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))
            && (event.key === Qt.Key_W || event.key === Qt.Key_Period);
    }

    component Words: Text {
        property int px: 13
        font.family: Theme.uiFont
        font.pixelSize: px
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(px, text)
        font.variableAxes: Theme.axesFor(px, panel.dark)
        color: panel.ink
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    // A bar with a knob on it: `value` 0 to 1 from its left; its ground a
    // run of colors.
    component Bar: Item {
        id: bar
        property real value: 0
        property var stops: []
        property color knob: "white"
        property string name
        property bool verticalThumb: false
        property bool centerTick: false
        signal moved(real value)
        height: verticalThumb ? 20 : 21
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: name
        Keys.onLeftPressed: (event) => {
            const step = (event.modifiers & Qt.ShiftModifier) ? 0.01 : 0.05;
            bar.moved(Math.max(0, Math.min(1, bar.value - step)));
            event.accepted = true;
        }
        Keys.onRightPressed: (event) => {
            const step = (event.modifiers & Qt.ShiftModifier) ? 0.01 : 0.05;
            bar.moved(Math.max(0, Math.min(1, bar.value + step)));
            event.accepted = true;
        }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Home) { bar.moved(0); event.accepted = true; }
            else if (event.key === Qt.Key_End) { bar.moved(1); event.accepted = true; }
        }
        Rectangle {
            visible: bar.activeFocus && bar.focusReason === Qt.TabFocusReason
            anchors.fill: paint
            anchors.margins: -3
            radius: (bar.verticalThumb ? 4 : paint.height / 2) + 3
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            Canvas {
                id: paint
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                height: bar.verticalThumb ? 12 : parent.height
                property var stops: bar.stops
                onStopsChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx || width <= 0 || height <= 0 || !stops || stops.length === 0)
                        return;
                    ctx.reset();
                    const r = Math.min(bar.verticalThumb ? 4 : height / 2, width / 2);
                    ctx.beginPath();
                    ctx.moveTo(r, 0);
                    ctx.lineTo(width - r, 0);
                    ctx.arcTo(width, 0, width, r, r);
                    ctx.lineTo(width, height - r);
                    ctx.arcTo(width, height, width - r, height, r);
                    ctx.lineTo(r, height);
                    ctx.arcTo(0, height, 0, height - r, r);
                    ctx.lineTo(0, r);
                    ctx.arcTo(0, 0, r, 0, r);
                    ctx.closePath();
                    const fill = ctx.createLinearGradient(r, 0, width - r, 0);
                    for (let at = 0; at < stops.length; ++at)
                        fill.addColorStop(at / Math.max(1, stops.length - 1), stops[at]);
                    ctx.fillStyle = fill;
                    ctx.fill();
                }
            }
            Rectangle {
                anchors.fill: paint
                radius: bar.verticalThumb ? 4 : height / 2
                color: "transparent"
                border.width: 0.5
                border.color: panel.dark ? "#26ffffff" : "#26000000"
            }
            // Center 50% tick mark matching macOS 26 Brightness bar.
            Rectangle {
                visible: bar.centerTick
                x: Math.round(bar.width / 2) - 1
                y: paint.y
                width: 2
                height: 4
                color: panel.dark ? "#d0ffffff" : "#b0000000"
            }
            Rectangle {
                readonly property real pad: bar.verticalThumb ? 0 : 1.5
                x: pad + bar.value * (bar.width - width - 2 * pad)
                anchors.verticalCenter: parent.verticalCenter
                width: bar.verticalThumb ? 10 : Math.max(12, bar.height - 3.5)
                height: bar.verticalThumb ? 20 : Math.max(12, bar.height - 3.5)
                radius: bar.verticalThumb ? 5 : height / 2
                color: "white"
                border.width: bar.verticalThumb ? 0.5 : 0
                border.color: "#38000000"
                Rectangle {
                    visible: !bar.verticalThumb
                    anchors.fill: parent
                    anchors.margins: 2.25
                    radius: height / 2
                    color: bar.knob
                }
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                function at(mouse) {
                    const pad = bar.verticalThumb ? 0 : 2;
                    const thumbW = bar.verticalThumb ? 10 : Math.max(12, bar.height - 4);
                    bar.moved(Math.max(0, Math.min(1, (mouse.x - pad - thumbW / 2) / Math.max(1, bar.width - thumbW - 2 * pad))));
                }
                onPressed: (mouse) => at(mouse)
                onPositionChanged: (mouse) => { if (pressed) at(mouse); }
            }
        }
    }

    // A field of figures: Return or leaving it takes what was typed, the
    // up and down arrows step it.
    component Figure: Rectangle {
        id: figure
        property string value
        property string name
        property bool letters: false
        property bool forceFocus: false
        property int textSize: 13
        signal entered(string text)
        signal stepped(int by)
        width: 48
        height: 22
        radius: 6
        color: panel.field
        border.width: 1
        border.color: (input.activeFocus || figure.forceFocus) ? "transparent" : panel.fieldRim
        Rectangle {
            visible: input.activeFocus || figure.forceFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.75
            border.color: Theme.accentName === "blue" ? (panel.dark ? "#2a6e9c" : "#97b7fb") : Qt.alpha(Theme.accent.bg, panel.dark ? 0.55 : 0.42)
        }
        Rectangle {
            visible: figure.forceFocus && !input.activeFocus
            anchors.centerIn: parent
            width: Math.min(parent.width - 10, Math.max(24, input.contentWidth + 2))
            height: Math.min(parent.height - 6, figure.textSize + 4)
            color: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
        }
        Accessible.role: Accessible.EditableText
        Accessible.name: name
        onValueChanged: if (!input.activeFocus) input.text = value
        Component.onCompleted: input.text = value
        TextInput {
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            id: input
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 0.5
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: figure.textSize
            font.weight: 500
            font.letterSpacing: Theme.trackingFor(figure.textSize, displayText)
            font.variableAxes: Theme.axesFor(figure.textSize, panel.dark)
            color: panel.ink
            selectionColor: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: panel.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            maximumLength: figure.letters ? 7 : 4
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: figure.name
            onActiveFocusChanged: {
                if (activeFocus)
                    selectAll();
                else
                    commit();
            }
            // What was typed is taken (or, if it is nothing of the kind,
            // given up for what stands).
            function commit() {
                if (text !== figure.value)
                    figure.entered(text);
                text = figure.value;
            }
            function step(by) {
                commit();
                figure.stepped(by);
                text = figure.value;
                selectAll();
            }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commit(); selectAll(); }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        mouse.accepted = true;
                        input.forceActiveFocus();
                        figCtxMenu.open();
                    }
                }
            }
            Platform.Menu {
                id: figCtxMenu
                Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
            }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commit(); selectAll(); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = figure.value; keys.forceActiveFocus(); }
            Keys.onUpPressed: step(1)
            Keys.onDownPressed: step(-1)
        }
    }

    // A pop-up button across the page: its list is the platform's menu.
    component Choice: Rectangle {
        id: choice
        property var items: []
        property string current
        signal chosen(string value)
        height: 24
        radius: 7
        color: panel.raised
        Accessible.role: Accessible.ComboBox
        Accessible.name: label.text
        Words {
            id: label
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 24
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            text: choice.items.find(item => item.value === choice.current)?.text ?? ""
        }
        Shape {
            anchors.right: parent.right
            anchors.rightMargin: 9
            y: 6
            width: 12
            height: 12
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: panel.ink
                strokeWidth: 1.5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M3.2 4.6L6 1.9l2.8 2.7M3.2 7.4L6 10.1l2.8-2.7" }
            }
        }
        Item {
            id: under
            y: choice.height + 3
            width: 1
            height: 1
        }
        MouseArea {
            anchors.fill: parent
            onClicked: choiceMenu.open(under)
        }
        Platform.Menu {
            id: choiceMenu
            Instantiator {
                model: choice.items
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.text ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: modelData.value === choice.current
                    onTriggered: choice.chosen(modelData.value)
                }
                onObjectAdded: (index, object) => choiceMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => choiceMenu.removeItem(object)
            }
        }
    }

    FocusScope {
        id: keys
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        focus: true
        Keys.onShortcutOverride: (event) => {
            if (panel.claims(event)) {
                event.accepted = true;
            } else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))
                    && (event.key === Qt.Key_C || event.key === Qt.Key_V || (event.key >= Qt.Key_1 && event.key <= Qt.Key_5))) {
                event.accepted = true;
            }
        }
        Keys.onPressed: (event) => {
            if (panel.claims(event)) {
                panel.close();
                event.accepted = true;
            } else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))) {
                if (event.key === Qt.Key_C) {
                    panel.copyText("#" + panel.hex(panel.value));
                    event.accepted = true;
                } else if (event.key === Qt.Key_V) {
                    panel.pasteColor();
                    event.accepted = true;
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_5) {
                    const modes = ["wheel", "sliders", "palettes", "spectrum", "pencils"];
                    panel.mode = modes[event.key - Qt.Key_1];
                    event.accepted = true;
                }
            }
        }
        TextEdit {
            id: clipHelper
            visible: false
            width: 0
            height: 0
        }

        Rectangle {
            id: card
            anchors.fill: parent
            radius: 14
            color: panel.ground
            border.width: 1
            border.color: panel.panelRim
            clip: true

            // Unified macOS 27.3 utility title bar: close & zoom lit (minimize disabled) + centered charcoal title.
            Item {
                width: parent.width
                height: panel.titleBar
                DragHandler {
                    target: null
                    onActiveChanged: if (active) panel.startSystemMove()
                }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    y: 8
                    spacing: 7
                    HoverHandler { id: colorLightsHover }
                    Repeater {
                        model: 3
                        Rectangle {
                            id: cLight
                            required property int index
                            readonly property bool lit: (index === 0 || index === 2) && (panel.active || colorLightsHover.hovered)
                            readonly property color _litTop: cLight.index === 0 ? (panel.dark ? "#f8645a" : "#fd6860") : (panel.dark ? "#44c316" : "#59c923")
                            readonly property color _litMid: cLight.index === 0 ? (panel.dark ? "#f65246" : "#fc726a") : (panel.dark ? "#02bc00" : "#6bd241")
                            readonly property color _litBot: cLight.index === 0 ? (panel.dark ? "#ef6a61" : "#f7928c") : (panel.dark ? "#4fc33a" : "#9ee082")
                            readonly property color _litRimLight: cLight.index === 0 ? "#dc5047" : "#44ac20"
                            readonly property color _litSpecDark: cLight.index === 0 ? "#f7c4bb" : "#b0f690"
                            readonly property color _litSideDark: cLight.index === 0 ? "#c93d33" : "#209400"
                            width: 10
                            height: 10
                            radius: 5
                            color: "transparent"
                            Rectangle {
                                visible: cLight.lit && panel.dark
                                anchors.fill: parent
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: cLight._litSpecDark }
                                    GradientStop { position: 0.26; color: cLight._litSideDark }
                                    GradientStop { position: 0.74; color: cLight._litSideDark }
                                    GradientStop { position: 1.0; color: cLight._litSpecDark }
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 0.85
                                    radius: width / 2
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: cLight._litTop }
                                        GradientStop { position: 0.45; color: cLight._litMid }
                                        GradientStop { position: 1.0; color: cLight._litBot }
                                    }
                                }
                            }
                            Rectangle {
                                visible: cLight.lit && !panel.dark
                                anchors.fill: parent
                                radius: width / 2
                                border.width: 0.75
                                border.color: cLight._litRimLight
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: cLight._litTop }
                                    GradientStop { position: 0.48; color: cLight._litMid }
                                    GradientStop { position: 1.0; color: cLight._litBot }
                                }
                            }
                            Rectangle {
                                visible: !cLight.lit && panel.dark
                                anchors.fill: parent
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#b2b2b1" }
                                    GradientStop { position: 0.28; color: "#555451" }
                                    GradientStop { position: 0.72; color: "#52514e" }
                                    GradientStop { position: 1.0; color: "#aeaead" }
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 0.85
                                    radius: width / 2
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: "#5b5a58" }
                                        GradientStop { position: 1.0; color: "#504f4c" }
                                    }
                                }
                            }
                            Rectangle {
                                visible: !cLight.lit && !panel.dark
                                anchors.fill: parent
                                radius: width / 2
                                border.width: 0.75
                                border.color: "#d2d1d5"
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#efeff0" }
                                    GradientStop { position: 0.55; color: "#ebebee" }
                                    GradientStop { position: 1.0; color: "#ececf1" }
                                }
                            }
                            Shape {
                                anchors.fill: parent
                                visible: colorLightsHover.hovered && cLight.index === 0
                                scale: cLight.width / Theme.size.windowControls.diameter
                                transformOrigin: Item.TopLeft
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeWidth: -1
                                    fillColor: Theme.windowControls.closeGlyph
                                    PathSvg { path: Theme.windowGlyphs.close }
                                }
                            }
                            TapHandler { enabled: cLight.index === 0; onTapped: panel.close() }
                        }
                    }
                }
                Words {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1.5
                    text: qsTr("Colors")
                    px: 11
                    font.weight: 500
                    color: panel.active ? (panel.dark ? "#a6a5a4" : "#646464") : (panel.dark ? "#666564" : "#b8b8b8")
                }
            }

            Item {
                y: panel.titleBar
                width: parent.width
                height: parent.height - panel.titleBar

                // The strip: the five macOS 27.3 ways to choose (44 pt pitch, y=24..53.5 pt).
                Row {
                    id: strip
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 2
            spacing: 0

            Repeater {
                model: ["wheel", "sliders", "palettes", "spectrum", "pencils"]

                Rectangle {
                    id: way
                    required property string modelData
                    readonly property bool selected: panel.mode === modelData
                    width: 44
                    height: 29.5
                    radius: 7.5
                    color: "transparent"
                    Accessible.role: Accessible.PageTab
                    Accessible.name: ({ wheel: qsTr("Color Wheel"), sliders: qsTr("Color Sliders"), palettes: qsTr("Color Palettes"), spectrum: qsTr("Image Palettes"), pencils: qsTr("Pencils") })[modelData]

                    // macOS 27.3 selected mode-tab vertical specular glass rim.
                    Rectangle {
                        visible: way.selected
                        anchors.fill: parent
                        radius: way.radius
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: panel.dark ? "#635e5c" : "#f2f2f2" }
                            GradientStop { position: 0.16; color: panel.dark ? "#55534e" : "#eeeeee" }
                            GradientStop { position: 0.84; color: panel.dark ? "#54524e" : "#eeeeee" }
                            GradientStop { position: 1.0; color: panel.dark ? "#625e5b" : "#e8e8e8" }
                        }
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            radius: Math.max(0, way.radius - 1)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: panel.dark ? "#4f4b49" : "#fefefe" }
                                GradientStop { position: 0.5; color: panel.dark ? "#4a4844" : "#fcfcfc" }
                                GradientStop { position: 1.0; color: panel.dark ? "#4f4c4a" : "#fcfcfc" }
                            }
                        }
                    }

                    // The wheel, small (vivid rainbow matching macOS 27.3 NSColorPanel).
                    Item {
                        visible: way.modelData === "wheel"
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        Shape {
                            anchors.fill: parent
                            ShapePath {
                                strokeColor: "transparent"
                                fillGradient: ConicalGradient {
                                    centerX: 10; centerY: 10; angle: 0
                                    GradientStop { position: 0; color: "#ff2018" }
                                    GradientStop { position: 0.167; color: "#ffe600" }
                                    GradientStop { position: 0.333; color: "#1ee020" }
                                    GradientStop { position: 0.5; color: "#00e4f0" }
                                    GradientStop { position: 0.667; color: "#1a44ff" }
                                    GradientStop { position: 0.833; color: "#ee1ce8" }
                                    GradientStop { position: 1; color: "#ff2018" }
                                }
                                PathAngleArc { centerX: 10; centerY: 10; radiusX: 10; radiusY: 10; startAngle: 0; sweepAngle: 360 }
                            }
                            ShapePath {
                                strokeColor: "transparent"
                                fillGradient: RadialGradient {
                                    centerX: 10; centerY: 10; centerRadius: 10; focalX: 10; focalY: 10
                                    GradientStop { position: 0; color: "#ffffffff" }
                                    GradientStop { position: 0.52; color: "#28ffffff" }
                                    GradientStop { position: 1; color: "#00ffffff" }
                                }
                                PathAngleArc { centerX: 10; centerY: 10; radiusX: 10; radiusY: 10; startAngle: 0; sweepAngle: 360 }
                            }
                        }
                    }
                    // Three slim slider bars with round knobs (matching macOS 27.3 Color Sliders tab).
                    Column {
                        visible: way.modelData === "sliders"
                        LayoutMirroring.enabled: false
                        LayoutMirroring.childrenInherit: true
                        anchors.centerIn: parent
                        spacing: 3
                        Repeater {
                            model: [["#ff8c85", "#ff3b30", 0.72], ["#8ae896", "#34c759", 0.34], ["#8eb6ff", "#2f78ff", 0.58]]
                            Item {
                                id: sliderRow
                                required property var modelData
                                width: 22
                                height: 4
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 3
                                    radius: 1.5
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0; color: sliderRow.modelData[1] }
                                        GradientStop { position: 1; color: sliderRow.modelData[0] }
                                    }
                                }
                                Rectangle {
                                    x: sliderRow.modelData[2] * (sliderRow.width - width)
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 6
                                    height: 6
                                    radius: 3
                                    color: "#ffffff"
                                    border.width: 0.5
                                    border.color: "#44000000"
                                }
                            }
                        }
                    }
                    // Squares of color on a card, another behind it.
                    Item {
                        visible: way.modelData === "palettes"
                        anchors.centerIn: parent
                        width: 21
                        height: 20
                        Rectangle { x: 6; y: 6; width: 15; height: 14; radius: 2.5; color: panel.dark ? "#545352" : "#989898"; border.width: 1; border.color: "white" }
                        Rectangle {
                            width: 15
                            height: 14
                            radius: 2.5
                            color: "white"
                            Grid {
                                anchors.centerIn: parent
                                columns: 2
                                spacing: 1.5
                                Repeater {
                                    model: ["#ff3b30", "#34c759", "#ffb800", "#3478f6"]
                                    Rectangle { required property string modelData; width: 5; height: 4.5; radius: 1; color: modelData }
                                }
                            }
                        }
                    }
                    // Image / Spectrum palette card (sunset over hills, matching macOS 26 4th tab).
                    Rectangle {
                        visible: way.modelData === "spectrum"
                        anchors.centerIn: parent
                        width: 22
                        height: 17
                        radius: 2.5
                        color: "#ffffff"
                        border.width: 1
                        border.color: "#ffffff"
                        clip: true

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            radius: 1.5
                            clip: true
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#c8889c" }
                                GradientStop { position: 0.55; color: "#f6c99b" }
                                GradientStop { position: 1.0; color: "#58446e" }
                            }
                            Shape {
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: "transparent"
                                    fillColor: "#503966"
                                    PathSvg { path: "M0 15L0 11L5.5 7.5L11.5 11.5L16.5 8.5L20 11L20 15Z" }
                                }
                            }
                        }
                    }
                    // Pencils in a row, standing in their tray.
                    Item {
                        visible: way.modelData === "pencils"
                        LayoutMirroring.enabled: false
                        LayoutMirroring.childrenInherit: true
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        Row {
                            x: 1
                            spacing: 0
                            Repeater {
                                model: ["#ff3b30", "#ff9500", "#ffd60a", "#34c759", "#3478f6", "#af52de"]
                                Item {
                                    required property string modelData
                                    required property int index
                                    width: 3
                                    height: 14
                                    Rectangle { y: 3 + (index % 2); width: 3; height: 12; color: parent.modelData }
                                    Rectangle { x: 0.75; y: (index % 2); width: 1.5; height: 3; color: "#e8c9a0" }
                                }
                            }
                        }
                        Rectangle { y: 13; width: 20; height: 7; radius: 1.5; color: panel.dark ? "#e7e7e7" : "#f7f7f7"; border.width: 0.5; border.color: "#b0b0b0" }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: panel.mode = way.modelData
                    }
                }
            }
        }

        // macOS 26 Colors panel flows continuously with no divider line under the mode tabs.

        // The page.
        Item {
            id: page
            y: 38
            width: parent.width
            height: panel.pageHeight

            // The wheel: hue round it from three o'clock against the clock,
            // saturation out from its middle; brightness on the bar under it,
            // full at its left. 48-stop cubic smoothstep across each 60° HSV
            // sector (matching macOS 27.3 NSColorPanel, eliminating spokes).
            Item {
                id: wheel
                visible: panel.mode === "wheel"
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                anchors.horizontalCenter: parent.horizontalCenter
                y: 28
                width: 178
                height: 178
                readonly property real r: width / 2
                Accessible.role: Accessible.Graphic
                Accessible.name: qsTr("Color wheel")
                Shape {
                    anchors.fill: parent
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: ConicalGradient {
                            centerX: wheel.r; centerY: wheel.r; angle: 0
                            // Sector 0: Red -> Yellow (0..60 deg, cubic smoothstep f = t^2*(3-2t))
                            GradientStop { position: 0.00000; color: "#ff0000" }
                            GradientStop { position: 0.02083; color: "#ff0b00" }
                            GradientStop { position: 0.04167; color: "#ff2800" }
                            GradientStop { position: 0.06250; color: "#ff5100" }
                            GradientStop { position: 0.08333; color: "#ff8000" }
                            GradientStop { position: 0.10417; color: "#ffae00" }
                            GradientStop { position: 0.12500; color: "#ffd700" }
                            GradientStop { position: 0.14583; color: "#fff400" }
                            // Sector 1: Yellow -> Green (60..120 deg)
                            GradientStop { position: 0.16667; color: "#ffff00" }
                            GradientStop { position: 0.18750; color: "#f4ff00" }
                            GradientStop { position: 0.20833; color: "#d7ff00" }
                            GradientStop { position: 0.22917; color: "#aeff00" }
                            GradientStop { position: 0.25000; color: "#80ff00" }
                            GradientStop { position: 0.27083; color: "#51ff00" }
                            GradientStop { position: 0.29167; color: "#28ff00" }
                            GradientStop { position: 0.31250; color: "#0bff00" }
                            // Sector 2: Green -> Cyan (120..180 deg)
                            GradientStop { position: 0.33333; color: "#00ff00" }
                            GradientStop { position: 0.35417; color: "#00ff0b" }
                            GradientStop { position: 0.37500; color: "#00ff28" }
                            GradientStop { position: 0.39583; color: "#00ff51" }
                            GradientStop { position: 0.41667; color: "#00ff80" }
                            GradientStop { position: 0.43750; color: "#00ffae" }
                            GradientStop { position: 0.45833; color: "#00ffd7" }
                            GradientStop { position: 0.47917; color: "#00fff4" }
                            // Sector 3: Cyan -> Blue (180..240 deg)
                            GradientStop { position: 0.50000; color: "#00ffff" }
                            GradientStop { position: 0.52083; color: "#00f4ff" }
                            GradientStop { position: 0.54167; color: "#00d7ff" }
                            GradientStop { position: 0.56250; color: "#00aeff" }
                            GradientStop { position: 0.58333; color: "#0080ff" }
                            GradientStop { position: 0.60417; color: "#0051ff" }
                            GradientStop { position: 0.62500; color: "#0028ff" }
                            GradientStop { position: 0.64583; color: "#000bff" }
                            // Sector 4: Blue -> Magenta (240..300 deg)
                            GradientStop { position: 0.66667; color: "#0000ff" }
                            GradientStop { position: 0.68750; color: "#0b00ff" }
                            GradientStop { position: 0.70833; color: "#2800ff" }
                            GradientStop { position: 0.72917; color: "#5100ff" }
                            GradientStop { position: 0.75000; color: "#8000ff" }
                            GradientStop { position: 0.77083; color: "#ae00ff" }
                            GradientStop { position: 0.79167; color: "#d700ff" }
                            GradientStop { position: 0.81250; color: "#f400ff" }
                            // Sector 5: Magenta -> Red (300..360 deg)
                            GradientStop { position: 0.83333; color: "#ff00ff" }
                            GradientStop { position: 0.85417; color: "#ff00f4" }
                            GradientStop { position: 0.87500; color: "#ff00d7" }
                            GradientStop { position: 0.89583; color: "#ff00ae" }
                            GradientStop { position: 0.91667; color: "#ff0080" }
                            GradientStop { position: 0.93750; color: "#ff0051" }
                            GradientStop { position: 0.95833; color: "#ff0028" }
                            GradientStop { position: 0.97917; color: "#ff000b" }
                            GradientStop { position: 1.00000; color: "#ff0000" }
                        }
                        PathAngleArc { centerX: wheel.r; centerY: wheel.r; radiusX: wheel.r; radiusY: wheel.r; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeColor: "transparent"
                        fillGradient: RadialGradient {
                            centerX: wheel.r; centerY: wheel.r; centerRadius: wheel.r; focalX: wheel.r; focalY: wheel.r
                            GradientStop { position: 0; color: "#ffffffff" }
                            GradientStop { position: 1; color: "#00ffffff" }
                        }
                        PathAngleArc { centerX: wheel.r; centerY: wheel.r; radiusX: wheel.r; radiusY: wheel.r; startAngle: 0; sweepAngle: 360 }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: wheel.r
                    color: "black"
                    opacity: 1 - panel.brightness
                }
                Rectangle {
                    anchors.fill: parent
                    radius: wheel.r
                    color: "transparent"
                    border.width: 1
                    border.color: panel.dark ? "#38ffffff" : "#18000000"
                }
                // Where the color is (macOS 27.3 navy crosshair: 15 pt arms + 11.5 pt ring).
                Item {
                    id: crosshair
                    x: wheel.r + panel.saturation * wheel.r * Math.cos(panel.hue * 2 * Math.PI) - 7.5
                    y: wheel.r - panel.saturation * wheel.r * Math.sin(panel.hue * 2 * Math.PI) - 7.5
                    width: 15
                    height: 15
                    readonly property color ink: "#000a64"
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: crosshair.ink
                            strokeWidth: 1.05
                            fillColor: "transparent"
                            PathAngleArc { centerX: 7.5; centerY: 7.5; radiusX: 4.75; radiusY: 4.75; startAngle: 0; sweepAngle: 360 }
                        }
                    }
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 1; height: 15; color: crosshair.ink }
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 15; height: 1; color: crosshair.ink }
                }
                MouseArea {
                    anchors.fill: parent
                    preventStealing: true
                    function at(mouse) {
                        const dx = mouse.x - wheel.r, dy = wheel.r - mouse.y;
                        const far = Math.sqrt(dx * dx + dy * dy) / wheel.r;
                        let turn = Math.atan2(dy, dx) / (2 * Math.PI);
                        if (turn < 0)
                            turn += 1;
                        panel.set(turn, Math.min(1, far), panel.brightness);
                    }
                    onPressed: (mouse) => {
                        const dx = mouse.x - wheel.r, dy = wheel.r - mouse.y;
                        if (dx * dx + dy * dy > (wheel.r + 3) * (wheel.r + 3)) {
                            mouse.accepted = false;
                            return;
                        }
                        at(mouse);
                    }
                    onPositionChanged: (mouse) => at(mouse)
                }
            }
            Bar {
                visible: panel.mode === "wheel"
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 226.5
                height: 23
                verticalThumb: false
                centerTick: false
                name: qsTr("Brightness")
                value: 1 - panel.brightness
                stops: [0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1].map(t => Qt.hsva(panel.hue, panel.saturation, Math.pow(1 - t, 1.32), 1))
                knob: panel.value
                onMoved: (value) => panel.set(panel.hue, panel.saturation, 1 - value)
            }

            // The sliders.
            Choice {
                visible: panel.mode === "sliders"
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 19
                width: 226
                items: [{ text: qsTr("Grayscale Slider"), value: "gray" }, { text: qsTr("RGB Sliders"), value: "rgb" }, { text: qsTr("CMYK Sliders"), value: "cmyk" }, { text: qsTr("HSB Sliders"), value: "hsb" }]
                current: panel.sliders
                onChosen: (value) => panel.sliders = value
            }
            Repeater {
                // One row for each part of the color in the kind chosen (the
                // rows stay while the color changes under a held knob: only
                // what each shows is asked anew).
                model: panel.mode !== "sliders" ? [] : panel.sliders === "gray" ? ["v"] : panel.sliders === "hsb" ? ["h", "s", "v"]
                     : panel.sliders === "cmyk" ? ["c", "m", "y", "k"] : ["r", "g", "b"]

                Item {
                    id: part
                    required property string modelData
                    required property int index
                    readonly property var info: panel.part(modelData)
                    // (Four rows stand closer than three.)
                    readonly property real pitch: panel.sliders === "cmyk" ? 40 : 46
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 52 + index * pitch
                    width: 226
                    height: 38

                    // One part of the color moved to `value` of 1.
                    function move(value) {
                        const to = Math.max(0, Math.min(1, value)), c = panel.value;
                        switch (modelData) {
                        case "h": panel.set(to, panel.saturation, panel.brightness); break;
                        case "s": panel.set(panel.hue, to, panel.brightness); break;
                        case "v": panel.sliders === "gray" ? panel.set(panel.hue, 0, to) : panel.set(panel.hue, panel.saturation, to); break;
                        case "r": panel.take(Qt.rgba(to, c.g, c.b, 1), true); break;
                        case "g": panel.take(Qt.rgba(c.r, to, c.b, 1), true); break;
                        case "b": panel.take(Qt.rgba(c.r, c.g, to, 1), true); break;
                        default: {
                            const all = info.all.slice();
                            all["cmyk".indexOf(modelData)] = to;
                            panel.take(Qt.rgba((1 - all[0]) * (1 - all[3]), (1 - all[1]) * (1 - all[3]), (1 - all[2]) * (1 - all[3]), 1), true);
                        }
                        }
                    }
                    Words {
                        anchors.left: parent.left
                        y: Theme.hasArabicScript(text) ? -5 : -1
                        text: part.info.name
                        color: panel.faint
                    }
                    Bar {
                        anchors.left: parent.left
                        y: 17
                        width: 168.5
                        name: part.info.name
                        value: part.info.at
                        stops: part.info.stops
                        knob: panel.value
                        onMoved: (value) => part.move(value)
                    }
                    Figure {
                        anchors.right: parent.right
                        y: 16.5
                        name: part.info.name
                        value: String(Math.round(part.info.at * part.info.top))
                        onEntered: (text) => {
                            const typed = parseFloat(text);
                            if (!isNaN(typed))
                                part.move(typed / part.info.top);
                        }
                        onStepped: (by) => part.move((Math.round(part.info.at * part.info.top) + by) / part.info.top)
                    }
                }
            }
            Words {
                visible: panel.mode === "sliders"
                anchors.right: hexFigure.left
                anchors.rightMargin: 8.5
                y: 208 - height / 2
                text: qsTr("Hex Color #")
                color: panel.faint
            }
            Figure {
                id: hexFigure
                visible: panel.mode === "sliders"
                // (Wider than a Mac's 48: Inter's capitals are.)
                anchors.right: parent.right
                anchors.rightMargin: 21
                y: 197
                width: 54
                letters: true
                name: qsTr("Hex color")
                value: panel.hex(panel.value)
                onEntered: (text) => {
                    let typed = text.trim().replace(/^#/, "");
                    if (/^[0-9a-fA-F]{3}$/.test(typed))
                        typed = typed[0] + typed[0] + typed[1] + typed[1] + typed[2] + typed[2];
                    if (/^[0-9a-fA-F]{6}$/.test(typed))
                        panel.take("#" + typed, true);
                }
            }

            // The lists.
            Choice {
                visible: panel.mode === "palettes"
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 19
                width: 226
                items: [
                    { text: qsTr("Apple"), value: "apple" },
                    { text: qsTr("Basic"), value: "basic" },
                    { text: qsTr("Crayons"), value: "crayons" },
                    { text: qsTr("Web Safe Colors"), value: "web" },
                ]
                current: panel.list
                onChosen: (value) => panel.list = value
            }
            Rectangle {
                id: search
                visible: panel.mode === "palettes"
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 53
                width: 226
                height: 24
                radius: 12
                color: panel.dark ? "#1d1d1c" : "#ffffff"
                border.width: 1
                border.color: panel.fieldRim
                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    y: 5
                    width: 14
                    height: 14
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: panel.faint
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: "M2 6.2a4.2 4.2 0 1 0 8.4 0a4.2 4.2 0 1 0-8.4 0M9.4 9.4L12.4 12.4" }
                    }
                }
                TextInput {
                    Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                    id: wanted
                    anchors.left: parent.left
                    anchors.leftMargin: 26
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: panel.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: panel.ink
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    clip: true
                    Accessible.name: qsTr("Search")
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; }
                }
                Words {
                    anchors.left: parent.left
                    anchors.leftMargin: 26
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    visible: wanted.text === ""
                    text: qsTr("Search")
                    color: panel.faint
                }
            }
            Rectangle {
                visible: panel.mode === "palettes"
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 88
                width: 226
                height: 148
                radius: 6
                color: panel.dark ? "#2a2726" : "#f8f8f8"
                border.width: 1
                border.color: panel.dark ? "#403e3c" : "#d9d9d9"

                ListView {
                    id: names
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    topMargin: 4
                    bottomMargin: 4
                    readonly property var basic: [["Black", "#000000"], ["Blue", "#0433ff"], ["Brown", "#aa7942"], ["Cyan", "#00fdff"], ["Green", "#00f900"],
                                                  ["Magenta", "#ff40ff"], ["Orange", "#ff9300"], ["Purple", "#942192"], ["Red", "#ff2600"], ["Yellow", "#fffb00"],
                                                  ["Gray", "#929292"], ["White", "#ffffff"]]
                    readonly property var apple: [
                        ["Red", "#ff3b30"], ["Orange", "#ff9500"], ["Yellow", "#ffcc00"], ["Green", "#34c759"],
                        ["Mint", "#00c7be"], ["Teal", "#30b0c7"], ["Cyan", "#32ade6"], ["Blue", "#007aff"],
                        ["Indigo", "#5856d6"], ["Purple", "#af52de"], ["Pink", "#ff2d55"], ["Brown", "#a2845e"],
                        ["Graphite", "#8e8e93"],
                    ]
                    readonly property var crayons: {
                        const out = [];
                        for (let i = 0; i < pencils.names.length; ++i) {
                            const row = Math.floor(i / 12), col = i % 12;
                            const c = row === 0 ? Qt.hsva(0, 0, col / 11, 1)
                                : Qt.hsva(col / 12, row === 3 ? 0.55 : 1, row === 1 ? 0.5 : 1, 1);
                            out.push([pencils.names[i], "#" + panel.hex(c).toLowerCase()]);
                        }
                        return out;
                    }
                    readonly property var web: {
                        const made = [], steps = ["00", "33", "66", "99", "CC", "FF"];
                        for (const r of steps) {
                            for (const g of steps) {
                                for (const b of steps)
                                    made.push([r + g + b, "#" + (r + g + b).toLowerCase()]);
                            }
                        }
                        return made;
                    }
                    model: {
                        const all = panel.list === "web" ? web : panel.list === "apple" ? apple : panel.list === "crayons" ? crayons : basic;
                        const asked = wanted.text.trim().toLowerCase();
                        return asked === "" ? all : all.filter(entry => entry[0].toLowerCase().includes(asked));
                    }
                    delegate: Item {
                        id: named
                        required property var modelData
                        readonly property bool chosen: panel.hex(panel.value).toLowerCase() === modelData[1].slice(1)
                        width: names.width
                        height: 20
                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData[0]
                        Rectangle {
                            visible: named.chosen
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.right: parent.right
                            anchors.rightMargin: 4
                            height: parent.height
                            radius: 5
                            color: panel.chosenFill
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 26
                            y: 1
                            width: 18
                            height: 18
                            radius: 3
                            color: named.modelData[1]
                            border.width: 1
                            border.color: Qt.lighter(named.modelData[1], 1.25)
                        }
                        Words {
                            anchors.left: parent.left
                            anchors.leftMargin: 53
                            anchors.verticalCenter: parent.verticalCenter
                            text: named.modelData[0]
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: panel.take(named.modelData[1], true)
                        }
                    }
                }
            }

            // Image Palettes / Spectrum picker (4th tab, matching macOS Image Palettes):
            // 2D continuous Spectrum by default, or sample pixels directly from any
            // picture chosen via "New from File…" or dropped onto the palette.
            Item {
                id: spectrum
                visible: panel.mode === "spectrum"
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 8
                width: 228
                height: 222

                property string sourceMode: panel.paletteImage !== "" ? "image" : "spectrum"
                property point pickPt: Qt.point(-1, -1)
                readonly property string imageName: {
                    if (panel.paletteImage === "") return "";
                    const stripped = panel.paletteImage.replace(/^file:\/\//, "");
                    let clean = stripped;
                    try { clean = decodeURIComponent(stripped); } catch (e) {}
                    const slash = clean.lastIndexOf("/");
                    return slash >= 0 ? clean.slice(slash + 1) : clean;
                }

                Choice {
                    id: paletteChoice
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: 0
                    current: spectrum.sourceMode
                    items: {
                        const arr = [{ text: qsTr("Spectrum"), value: "spectrum" }];
                        if (panel.paletteImage !== "")
                            arr.push({ text: spectrum.imageName || qsTr("Image"), value: "image" });
                        arr.push({ text: qsTr("New from File…"), value: "browse" });
                        return arr;
                    }
                    onChosen: (value) => {
                        if (value === "browse") {
                            imagePicker.open();
                        } else {
                            spectrum.sourceMode = value;
                            spectrum.pickPt = Qt.point(-1, -1);
                            specCanvas.requestPaint();
                        }
                    }
                }

                Platform.FileDialog {
                    id: imagePicker
                    title: qsTr("Choose Image for Color Palette")
                    nameFilters: [qsTr("Images (*.png *.jpg *.jpeg *.webp *.gif *.bmp *.tiff *.svg)")]
                    onAccepted: {
                        const url = String(imagePicker.file);
                        if (url !== "") {
                            panel.paletteImage = url;
                            spectrum.sourceMode = "image";
                            spectrum.pickPt = Qt.point(-1, -1);
                            specCanvas.loadImage(url);
                            specCanvas.requestPaint();
                        }
                    }
                }

                Item {
                    id: specBox
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: 32
                    height: 188

                    Canvas {
                        id: specCanvas
                        anchors.fill: parent
                        Component.onCompleted: {
                            if (panel.paletteImage !== "")
                                loadImage(panel.paletteImage);
                        }
                        onImageLoaded: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx || width <= 0 || height <= 0)
                                return;
                            ctx.reset();
                            if (spectrum.sourceMode === "image" && panel.paletteImage !== "" && isImageLoaded(panel.paletteImage)) {
                                ctx.fillStyle = panel.dark ? "#191918" : "#f2f2f2";
                                ctx.fillRect(0, 0, width, height);
                                ctx.drawImage(panel.paletteImage, 0, 0, width, height);
                                return;
                            }
                            const hg = ctx.createLinearGradient(0, 0, width, 0);
                            for (let i = 0; i <= 6; ++i)
                                hg.addColorStop(i / 6, Qt.hsva(i === 6 ? 0 : i / 6, 1, 1, 1));
                            ctx.fillStyle = hg;
                            ctx.fillRect(0, 0, width, height);
                            const vg1 = ctx.createLinearGradient(0, 0, 0, height / 2);
                            vg1.addColorStop(0, "rgba(255,255,255,1)");
                            vg1.addColorStop(1, "rgba(255,255,255,0)");
                            ctx.fillStyle = vg1;
                            ctx.fillRect(0, 0, width, height / 2);
                            const vg2 = ctx.createLinearGradient(0, height / 2, 0, height);
                            vg2.addColorStop(0, "rgba(0,0,0,0)");
                            vg2.addColorStop(1, "rgba(0,0,0,1)");
                            ctx.fillStyle = vg2;
                            ctx.fillRect(0, height / 2, width, height / 2);
                        }
                    }
                    // Sampling crosshair reticle over custom image or spectrum.
                    Rectangle {
                        visible: spectrum.pickPt.x >= 0 && spectrum.pickPt.y >= 0
                        x: Math.round(spectrum.pickPt.x) - 5
                        y: Math.round(spectrum.pickPt.y) - 5
                        width: 10
                        height: 10
                        radius: 5
                        color: "transparent"
                        border.width: 1.5
                        border.color: "#ffffff"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -1
                            radius: 6
                            color: "transparent"
                            border.width: 1
                            border.color: "#80000000"
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        border.width: 0.5
                        border.color: specDrop.containsDrag ? Theme.accent.bg : panel.rule
                    }
                    DropArea {
                        id: specDrop
                        anchors.fill: parent
                        keys: ["text/uri-list"]
                        onDropped: (drop) => {
                            if (drop.hasUrls && drop.urls.length > 0) {
                                const url = String(drop.urls[0]);
                                if (/^file:\/\//i.test(url) && /\.(png|jpe?g|webp|gif|bmp|tiff?|svg)$/i.test(url)) {
                                    if (panel.paletteImage !== "" && panel.paletteImage !== url)
                                        specCanvas.unloadImage(panel.paletteImage);
                                    panel.paletteImage = url;
                                    spectrum.sourceMode = "image";
                                    spectrum.pickPt = Qt.point(-1, -1);
                                    specCanvas.loadImage(url);
                                    specCanvas.requestPaint();
                                    drop.accept();
                                }
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.CrossCursor
                        function pick(mouse) {
                            if (width <= 0 || height <= 0)
                                return;
                            const px = Math.max(0, Math.min(width - 1, Math.floor(mouse.x)));
                            const py = Math.max(0, Math.min(height - 1, Math.floor(mouse.y)));
                            spectrum.pickPt = Qt.point(px, py);
                            if (spectrum.sourceMode === "image" && panel.paletteImage !== "" && specCanvas.isImageLoaded(panel.paletteImage)) {
                                const ctx = specCanvas.getContext("2d");
                                if (ctx) {
                                    try {
                                        const dpr = (Screen.devicePixelRatio && Number.isFinite(Screen.devicePixelRatio) && Screen.devicePixelRatio > 0) ? Screen.devicePixelRatio : 1;
                                        const sx = Math.max(0, Math.floor(px * dpr));
                                        const sy = Math.max(0, Math.floor(py * dpr));
                                        const data = ctx.getImageData(sx, sy, 1, 1).data;
                                        if (data && data.length >= 3) {
                                            panel.take(Qt.rgba(data[0] / 255, data[1] / 255, data[2] / 255, 1), true);
                                            return;
                                        }
                                    } catch (e) {}
                                }
                            }
                            const fx = Math.max(0, Math.min(1, mouse.x / Math.max(1, width)));
                            const fy = Math.max(0, Math.min(1, mouse.y / Math.max(1, height)));
                            if (fy <= 0.5) panel.set(fx, fy * 2, 1);
                            else panel.set(fx, 1, (1 - fy) * 2);
                        }
                        onPressed: (mouse) => pick(mouse)
                        onPositionChanged: (mouse) => pick(mouse)
                    }
                }
            }

            // The pencils: twelve across, four deep (grays; deep, full and
            // pale colors round the wheel), each with its authentic macOS
            // crayon name shown above the tray on hover or selection.
            Item {
                id: pencils
                visible: panel.mode === "pencils"
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                anchors.horizontalCenter: parent.horizontalCenter
                y: 36
                width: 226
                height: 191
                clip: true
                readonly property real each: width / 12
                property string activeName: ""
                readonly property var names: [
                    "Licorice", "Lead", "Tungsten", "Iron", "Steel", "Tin", "Nickel", "Aluminum", "Magnesium", "Silver", "Mercury", "Snow",
                    "Cayenne", "Mocha", "Asparagus", "Fern", "Clover", "Moss", "Teal", "Ocean", "Midnight", "Eggplant", "Plum", "Maroon",
                    "Maraschino", "Tangerine", "Lemon", "Lime", "Spring", "Sea Foam", "Turquoise", "Aqua", "Blueberry", "Grape", "Magenta", "Strawberry",
                    "Salmon", "Cantaloupe", "Banana", "Honeydew", "Flora", "Spindrift", "Ice", "Sky", "Orchid", "Lavender", "Bubblegum", "Carnation"
                ]
                Words {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 0
                    text: pencils.activeName
                    font.pixelSize: 11
                    color: panel.faint
                }
                Repeater {
                    model: 48
                    Item {
                        id: pencil
                        required property int index
                        readonly property int row: Math.floor(index / 12)
                        readonly property int column: index % 12
                        readonly property string colorName: pencils.names[index] ?? ("Pencil " + (index + 1))
                        readonly property color lead: row === 0 ? Qt.hsva(0, 0, column / 11, 1)
                                                    : Qt.hsva(column / 12, row === 3 ? 0.55 : 1, row === 1 ? 0.5 : 1, 1)
                        x: column * pencils.each
                        y: 18 + row * 39 - (pencilMouse.containsMouse ? 5 : 0)
                        z: row
                        width: pencils.each
                        height: pencils.height - y
                        Accessible.role: Accessible.Button
                        Accessible.name: colorName
                        Behavior on y { NumberAnimation { duration: Theme.reduceMotion ? 0 : 100; easing.type: Easing.OutCubic } }
                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            // The wood, the lead's point, the painted body.
                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: "#e3c59c"
                                PathSvg { path: "M" + (pencil.width / 2) + " 0L" + (pencil.width - 0.5) + " 25L0.5 25z" }
                            }
                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: pencil.lead
                                PathSvg { path: "M" + (pencil.width / 2) + " 0L" + (pencil.width / 2 + 3.1) + " 8.5L" + (pencil.width / 2 - 3.1) + " 8.5z" }
                            }
                        }
                        Rectangle {
                            x: 0.5
                            y: 25
                            width: parent.width - 1
                            height: parent.height - 25
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Qt.darker(pencil.lead, 1.25) }
                                GradientStop { position: 0.35; color: Qt.lighter(pencil.lead, pencil.lead.hsvValue < 0.15 ? 2.6 : 1.12) }
                                GradientStop { position: 0.7; color: pencil.lead }
                                GradientStop { position: 1; color: Qt.darker(pencil.lead, 1.45) }
                            }
                        }
                        MouseArea {
                            id: pencilMouse
                            // (What shows of it: the row before stands over the rest.)
                            width: parent.width
                            height: pencil.row === 3 ? parent.height : 39
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: pencils.activeName = pencil.colorName
                            onClicked: {
                                pencils.activeName = pencil.colorName;
                                panel.take(pencil.lead, true);
                            }
                        }
                    }
                }
                // The tray's lip along the bottom.
                Rectangle {
                    y: parent.height - 1
                    z: 9
                    width: parent.width
                    height: 1
                    color: panel.rule
                }
            }
        }

        // macOS 27.3 Opacity slider row (label + 22.5pt checkerboard pill track + 52x23.5pt percentage box).
        Item {
            id: opacityRow
            visible: panel.showsAlpha
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 38 + panel.pageHeight - 1
            height: 46

            Words {
                anchors.left: parent.left
                y: Theme.hasArabicScript(text) ? -2 : 3
                text: qsTr("Opacity")
                px: 11
                font.weight: 400
                color: panel.faint
            }

            // macOS 27.3 full-pill 22.5pt checkerboard + alpha gradient bar with inset 18pt white-ring thumb.
            Item {
                id: opTrackArea
                anchors.left: parent.left
                y: 18
                width: parent.width - 56
                height: 22.5

                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    Canvas {
                        id: opCanvas
                        anchors.fill: parent
                        property color fg: Qt.hsva(panel.hue, panel.saturation, panel.brightness, 1)
                        property bool dark: panel.dark
                        onFgChanged: requestPaint()
                        onDarkChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx || width <= 0 || height <= 0)
                                return;
                            ctx.reset();
                            const r = Math.min(height / 2, width / 2);
                            ctx.beginPath();
                            ctx.moveTo(r, 0);
                            ctx.lineTo(width - r, 0);
                            ctx.arcTo(width, 0, width, r, r);
                            ctx.lineTo(width, height - r);
                            ctx.arcTo(width, height, width - r, height, r);
                            ctx.lineTo(r, height);
                            ctx.arcTo(0, height, 0, height - r, r);
                            ctx.lineTo(0, r);
                            ctx.arcTo(0, 0, r, 0, r);
                            ctx.closePath();
                            ctx.save();
                            ctx.clip();
                            const sq = height / 3;
                            const c1 = dark ? "#ffffff" : "#e5e5e5";
                            const c2 = dark ? "#333333" : "#ffffff";
                            for (let row = 0; row < 3; ++row) {
                                for (let col = 0; col * sq < width; ++col) {
                                    ctx.fillStyle = ((col + row) % 2 === 0) ? c1 : c2;
                                    ctx.fillRect(col * sq, row * sq, sq + 0.5, sq + 0.5);
                                }
                            }
                            const grad = ctx.createLinearGradient(r, 0, width - r, 0);
                            grad.addColorStop(0, Qt.rgba(fg.r, fg.g, fg.b, 0));
                            grad.addColorStop(1, Qt.rgba(fg.r, fg.g, fg.b, 1));
                            ctx.fillStyle = grad;
                            ctx.fillRect(0, 0, width, height);
                            ctx.restore();
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: "transparent"
                        border.width: 0.5
                        border.color: panel.dark ? "#26ffffff" : "#24000000"
                    }
                    Rectangle {
                        x: 1.5 + panel.colorAlpha * (opTrackArea.width - width - 3)
                        anchors.verticalCenter: parent.verticalCenter
                        width: 19.5
                        height: 19.5
                        radius: 9.75
                        color: "white"
                        border.width: 0.5
                        border.color: "#38000000"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 2.25
                            radius: width / 2
                            color: Qt.hsva(panel.hue, panel.saturation, panel.brightness, 1)
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true
                        function update(mouse) {
                            panel.setAlpha((mouse.x - 10) / Math.max(1, opTrackArea.width - 20));
                        }
                        onPressed: (mouse) => update(mouse)
                        onPositionChanged: (mouse) => update(mouse)
                    }
                }
            }

            Figure {
                anchors.right: parent.right
                y: opTrackArea.y
                width: 50
                height: 22.5
                radius: 7
                textSize: 12
                name: qsTr("Opacity")
                forceFocus: panel.forceOpacityFocus
                value: Math.round(panel.colorAlpha * 100) + "%"
                onEntered: (text) => {
                    const n = parseFloat(text.replace("%", ""));
                    if (!isNaN(n)) panel.setAlpha(n / 100);
                }
                onStepped: (by) => panel.setAlpha(panel.colorAlpha + by / 100)
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 38 + panel.pageHeight + panel.opacityHeight + 0.5
            height: 0.5
            color: panel.rule
        }

        // The color itself (32x28 rounded well) + eyedropper beneath it + swatchRows x 10 rounded swatch grid.
        Item {
            id: bottom
            y: 38 + panel.pageHeight + panel.opacityHeight + 13
            width: parent.width
            height: panel.swatchHeight

            property bool draggingWell: false
            property int dropSwatchIndex: -1
            property point dragWellPos: Qt.point(0, 0)

            function swatchAt(px, py) {
                const col = Math.floor(px / 19);
                const row = Math.floor(py / 19);
                if (col < 0 || col >= 10 || row < 0 || row >= panel.swatchRows)
                    return -1;
                return row * 10 + col;
            }

            Rectangle {
                id: wellRect
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 0
                width: 32
                height: 28
                radius: 6
                color: panel.value
                Accessible.role: Accessible.Graphic
                Accessible.name: qsTr("Current color (drag to a swatch to save)")
                // Inner translucent rim painted over panel.value (matching macOS 27.3 light-blue / dark-blue well border).
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "transparent"
                    border.width: 1
                    border.color: panel.dark ? "#46ffffff" : "#38000000"
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            wellMenu.open();
                            return;
                        }
                        bottom.draggingWell = true;
                        bottom.dragWellPos = mapToItem(bottom, mouse.x, mouse.y);
                        bottom.dropSwatchIndex = -1;
                    }
                    onPositionChanged: (mouse) => {
                        if (!bottom.draggingWell)
                            return;
                        const pt = mapToItem(bottom, mouse.x, mouse.y);
                        const spt = mapToItem(swatchGrid, mouse.x, mouse.y);
                        bottom.dragWellPos = pt;
                        bottom.dropSwatchIndex = bottom.swatchAt(spt.x, spt.y);
                    }
                    onReleased: {
                        if (bottom.draggingWell && bottom.dropSwatchIndex >= 0)
                            panel.keep(bottom.dropSwatchIndex, "#" + panel.hex(panel.value).toLowerCase());
                        bottom.draggingWell = false;
                        bottom.dropSwatchIndex = -1;
                    }
                    onCanceled: {
                        bottom.draggingWell = false;
                        bottom.dropSwatchIndex = -1;
                    }
                }
                Platform.Menu {
                    id: wellMenu
                    Platform.MenuItem { text: qsTr("Copy Hex (#%1)").arg(panel.hex(panel.value)); onTriggered: panel.copyText("#" + panel.hex(panel.value)) }
                    Platform.MenuItem {
                        visible: panel.showsAlpha && panel.colorAlpha < 0.999
                        text: qsTr("Copy Hex with Alpha (#%1)").arg(panel.hex(panel.value) + Math.round(panel.colorAlpha * 255).toString(16).padStart(2, "0").toUpperCase())
                        onTriggered: panel.copyText("#" + panel.hex(panel.value) + Math.round(panel.colorAlpha * 255).toString(16).padStart(2, "0").toUpperCase())
                    }
                    Platform.MenuItem { text: qsTr("Copy RGB (%1)").arg(panel.cssRgb(panel.value)); onTriggered: panel.copyText(panel.cssRgb(panel.value)) }
                    Platform.MenuItem { text: qsTr("Copy HSL (%1)").arg(panel.cssHsl(panel.value)); onTriggered: panel.copyText(panel.cssHsl(panel.value)) }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Paste Color"); onTriggered: panel.pasteColor() }
                }
            }
            Rectangle {
                visible: bottom.draggingWell
                x: bottom.dragWellPos.x - 8
                y: bottom.dragWellPos.y - 8
                width: 16
                height: 16
                radius: 4
                color: panel.value
                border.width: 1
                border.color: "#ffffff"
                opacity: 0.92
                z: 20
            }
            // The eyedropper: sits right below the color well, matching macOS 27.3 pipette silhouette.
            Item {
                id: dropperItem
                visible: true
                anchors.left: parent.left
                anchors.leftMargin: 25
                y: 35
                width: 22
                height: 22
                readonly property color dropInk: panel.dark ? "#a6a6a5" : "#8b8b8b"
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Pick a color from the screen")
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: dropperItem.dropInk
                        PathSvg { path: "M14.2 3.2a2.5 2.5 0 0 1 3.5 3.5l-2.3 2.3-3.5-3.5z" }
                    }
                    ShapePath {
                        strokeColor: dropperItem.dropInk
                        strokeWidth: 1.65
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M10.8 4.8l5.4 5.4M13.6 7.8L5.8 15.6l-1.9 3.1 3.1-1.9 7.8-7.8" }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    enabled: panel.canDrop
                    onClicked: panel.dropper()
                }
            }
            Item {
                id: swatchGrid
                anchors.left: parent.left
                anchors.leftMargin: 57
                y: 0
                width: 10 * 19
                height: panel.swatchHeight
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    Repeater {
                        model: panel.swatches.slice(0, panel.swatchRows * 10)
                        Rectangle {
                            id: cell
                            required property string modelData
                            required property int index
                            x: (index % 10) * 19
                            y: Math.floor(index / 10) * 19
                            width: 17
                            height: 17
                            radius: 3.5
                            color: modelData === "" ? "transparent" : modelData
                            border.width: bottom.dropSwatchIndex === index ? 2 : 1
                            border.color: bottom.dropSwatchIndex === index ? Theme.accent.bg : (modelData === "" ? panel.cellRim : (panel.dark ? "#40ffffff" : "#22000000"))
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData === "" ? qsTr("Empty swatch") : qsTr("Swatch %1").arg(modelData)
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        swatchMenu.index = cell.index;
                                        swatchMenu.swatchColor = cell.modelData;
                                        swatchMenu.open();
                                    } else if (cell.modelData === "") {
                                        panel.keep(cell.index, "#" + panel.hex(panel.value).toLowerCase());
                                    } else {
                                        panel.take(cell.modelData, true);
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Platform.Menu {
                id: swatchMenu
                property int index: -1
                property string swatchColor: ""
                Platform.MenuItem {
                    text: qsTr("Use Swatch")
                    enabled: swatchMenu.swatchColor !== ""
                    onTriggered: panel.take(swatchMenu.swatchColor, true)
                }
                Platform.MenuItem {
                    text: swatchMenu.swatchColor !== "" ? qsTr("Copy Hex (%1)").arg(swatchMenu.swatchColor.toUpperCase()) : qsTr("Copy Hex")
                    enabled: swatchMenu.swatchColor !== ""
                    onTriggered: panel.copyText(swatchMenu.swatchColor.toUpperCase())
                }
                Platform.MenuSeparator {}
                Platform.MenuItem {
                    text: swatchMenu.swatchColor !== "" ? qsTr("Replace with Current Color") : qsTr("Save Current Color")
                    enabled: swatchMenu.index >= 0
                    onTriggered: panel.keep(swatchMenu.index, "#" + panel.hex(panel.value).toLowerCase())
                }
                Platform.MenuItem {
                    text: qsTr("Remove Swatch")
                    enabled: swatchMenu.swatchColor !== "" && swatchMenu.index >= 0
                    onTriggered: panel.keep(swatchMenu.index, "")
                }
            }
        }
            }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
