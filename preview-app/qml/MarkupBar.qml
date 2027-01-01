import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import Preview
import "markup.mjs" as Markup

// The Markup toolbar, under the window's own while View ▸ Show Markup
// Toolbar is on: pixel-matched to live active macOS 27.3 Golden Gate Preview
// (36 pt flush strip, 14 tools centered in 573 pt span, true sRGB).
Item {
    id: bar

    required property var window
    readonly property var view: window.view
    readonly property bool ready: view !== null && window.canMarkup
    readonly property var style: view?.style ?? ({ color: "#4d4c4b", width: 3, fill: "", size: 18, dash: "solid", ends: "none", bold: false, italic: false, underline: false, align: "left", font: "sans" })
    readonly property color ink: !ready ? Look.glyphOff : window.looksActive ? Look.markupInk : Look.glyphInactive

    readonly property var colors: ["#e0312f", "#f5871f", "#f8d020", "#3cb44b", "#2f7df6", "#9b51e0", "#000000", "#7f7f7f", "#ffffff", "#8b5a2b", "#ff66b3", "#19b5b5"]
    readonly property var widths: [1, 2, 3, 5, 8]
    readonly property var sizes: [12, 14, 18, 24, 36, 48, 64]

    height: Look.markupBar

    Rectangle {
        anchors.fill: parent
        color: Look.markupFill
    }
    Rectangle {
        y: parent.height
        width: parent.width
        height: 0.5
        color: Look.hairline
    }
    // (A click on the bar's ground is not the picture's.)
    MouseArea { anchors.fill: parent; onPressed: bar.window.takeKeys() }

    component Divider: Rectangle {
        y: 6
        width: 1
        height: 19
        color: Look.markupDivider
    }

    component Tool: Item {
        id: tool
        property string glyph
        property bool lit: false
        property bool menu: false
        property bool dimmed: false
        property string name
        default property alias content: inner.data
        readonly property bool pressed: area.pressed && bar.ready && !dimmed
        signal clicked()
        width: menu ? 38 : 30
        height: Look.markupControl
        opacity: dimmed ? 0.36 : 1.0
        activeFocusOnTab: bar.ready && !dimmed
        Accessible.role: Accessible.Button
        Accessible.name: name
        Keys.onSpacePressed: (event) => { if (bar.ready && !tool.dimmed) { tool.clicked(); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (bar.ready && !tool.dimmed) { tool.clicked(); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (bar.ready && !tool.dimmed) { tool.clicked(); event.accepted = true; } }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 2
            height: parent.height - 4
            radius: 7
            color: Look.pressed
            visible: tool.pressed
        }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 2
            height: parent.height - 4
            radius: 7
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
            visible: tool.activeFocus && bar.ready && !tool.dimmed
        }
        Glyph {
            visible: tool.glyph !== ""
            anchors.left: tool.menu ? parent.left : undefined
            anchors.leftMargin: tool.menu ? 1 : 0
            anchors.horizontalCenter: tool.menu ? undefined : parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            name: tool.glyph
            size: 18
            color: tool.lit && bar.ready && bar.window.looksActive ? Look.markupLit : bar.ink
        }
        Item { id: inner; anchors.left: parent.left; width: tool.menu ? parent.width - 13 : parent.width; height: parent.height }
        Glyph {
            visible: tool.menu
            anchors.right: parent.right
            anchors.rightMargin: 2.5
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronDown"
            size: 11
            opacity: Look.dark ? 0.92 : 0.78
            color: tool.lit && bar.ready && bar.window.looksActive ? Look.markupLit : bar.ink
        }
        MouseArea {
            id: area
            anchors.fill: parent
            enabled: bar.ready && !tool.dimmed
            onClicked: tool.clicked()
        }
    }
    component Popover: Controls.Popup {
        function openUnder(control) {
            parent = control;
            x = 0;
            y = control.height + 6;
            open();
        }
        padding: 8
        focus: true
        closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutside
        onClosed: bar.window.takeKeys()
        background: Rectangle {
            radius: 12
            color: Look.menu
            border.width: 1
            border.color: (Theme.increaseContrast || Theme.showBorders)
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.32))
                : Look.menuRim
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: Theme.dark ? 0.5 : 0.2
                shadowBlur: 0.8
                shadowVerticalOffset: 4
                blurMax: 24
            }
        }
    }
    // Colors to choose from, twelve of them; `none` adds no color at all.
    component Palette: Popover {
        id: swatches
        property bool none: false
        property string current
        signal chosen(string color)
        contentItem: Column {
            LayoutMirroring.enabled: Theme.isRtl
            LayoutMirroring.childrenInherit: true
            spacing: 8
            Grid {
                columns: 6
                spacing: 6
                Repeater {
                    model: bar.colors
                    Rectangle {
                        required property string modelData
                        width: 22
                        height: 22
                        radius: 11
                        color: modelData
                        border.width: 0.5
                        border.color: Theme.dark ? "#40ffffff" : "#30000000"
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData
                        Rectangle {
                            visible: swatches.current === parent.modelData
                            anchors.centerIn: parent
                            width: 28
                            height: 28
                            radius: 14
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent.bg
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                swatches.close();
                                swatches.chosen(parent.modelData);
                            }
                        }
                    }
                }
            }
            Item {
                visible: swatches.none
                width: 162
                height: 24
                Rectangle {
                    anchors.fill: parent
                    radius: 5
                    color: noneArea.containsMouse ? Theme.accent.bg : "transparent"
                }
                Glyph {
                    visible: swatches.current === ""
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: 13
                    color: noneArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("No Fill")
                    color: noneArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    id: noneArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        swatches.close();
                        swatches.chosen("");
                    }
                }
            }
            Rectangle {
                width: 162
                height: 1
                color: Look.menuRim
            }
            Item {
                width: 162
                height: 24
                Rectangle {
                    anchors.fill: parent
                    radius: 5
                    color: showColorsArea.containsMouse ? Theme.accent.bg : "transparent"
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    radius: 6
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#ff453a" }
                        GradientStop { position: 0.33; color: "#ffd60a" }
                        GradientStop { position: 0.66; color: "#30d158" }
                        GradientStop { position: 1.0; color: "#0a84ff" }
                    }
                    border.width: 0.5
                    border.color: Theme.dark ? "#50ffffff" : "#30000000"
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Show Colors…")
                    color: showColorsArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea {
                    id: showColorsArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        const initial = swatches.current !== "" ? swatches.current : "#007aff";
                        swatches.close();
                        Colors.show(initial, (color) => swatches.chosen(color.toString()), bar.window);
                    }
                }
            }
        }
    }

    // Exact macOS 27.3 14-tool Markup bar centered in the window (573 pt span -> x0 = 133.5 at 840 pt).
    Item {
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: 573
        height: Look.markupControl

        // Group 1: Selection (Rect / Ellipse / Lasso menu), Instant Alpha, Draw/Sketch
        Tool {
            id: selectTool
            anchors.left: parent.left
            anchors.leftMargin: -3
            width: 35
            glyph: bar.ready && bar.view.tool === "lasso" ? "selectLasso" : bar.ready && bar.view.tool === "ellipse" ? "selectOval" : "selectRect"
            menu: true
            name: bar.ready && bar.view.tool === "lasso" ? qsTr("Lasso Selection") : bar.ready && bar.view.tool === "ellipse" ? qsTr("Elliptical Selection") : qsTr("Rectangular Selection")
            lit: bar.ready && (bar.view.tool === "" || bar.view.tool === "ellipse" || bar.view.tool === "lasso")
            onClicked: selectionMenu.openUnder(selectTool)
        }
        Tool { anchors.left: parent.left; anchors.leftMargin: 38.5; glyph: "magicWand"; name: qsTr("Instant Alpha"); lit: bar.ready && bar.view.tool === "alpha"; onClicked: bar.view.tool = bar.view.tool === "alpha" ? "" : "alpha" }
        Tool { anchors.left: parent.left; anchors.leftMargin: 72.5; glyph: "penNib"; name: qsTr("Sketch"); lit: bar.ready && bar.view.tool === "sketch"; onClicked: bar.view.tool = bar.view.tool === "sketch" ? "" : "sketch" }

        Divider { anchors.left: parent.left; anchors.leftMargin: 112 }

        // Group 2: Shapes, Text, Signature, Adjust Color, Adjust Size
        Tool {
            id: shapesTool
            anchors.left: parent.left
            anchors.leftMargin: 127.5
            width: 34
            glyph: "shapes"
            menu: true
            name: qsTr("Shapes")
            lit: shapes.visible
            onClicked: shapes.openUnder(shapesTool)
        }
        Tool { anchors.left: parent.left; anchors.leftMargin: 166.5; glyph: "textBox"; name: qsTr("Text"); onClicked: bar.view.addMark("text") }
        Tool {
            id: signTool
            anchors.left: parent.left
            anchors.leftMargin: 204
            width: 35
            glyph: "signature"
            menu: true
            name: qsTr("Sign")
            lit: signPopover.visible
            onClicked: signPopover.openUnder(signTool)
        }
        Tool { anchors.left: parent.left; anchors.leftMargin: 244.5; glyph: "adjustColor"; name: qsTr("Adjust Color"); onClicked: bar.window.adjustColor() }
        Tool { anchors.left: parent.left; anchors.leftMargin: 278.5; glyph: "adjustSize"; name: qsTr("Adjust Size"); onClicked: bar.window.adjustSize() }

        Divider { anchors.left: parent.left; anchors.leftMargin: 319 }

        // Group 3: Shape Style, Border Color, Fill Color, Text Style, Note
        Tool {
            id: widthTool
            anchors.left: parent.left
            anchors.leftMargin: 335
            width: 34
            glyph: "lineWeight"
            menu: true
            name: qsTr("Shape Style")
            lit: widthsMenu.visible
            onClicked: widthsMenu.openUnder(widthTool)
        }
        Tool {
            id: colorTool
            anchors.left: parent.left
            anchors.leftMargin: 383
            width: 38
            menu: true
            name: qsTr("Border Color")
            lit: borderColors.visible
            onClicked: borderColors.openUnder(colorTool)
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.verticalCenter: parent.verticalCenter
                width: 15
                height: 15
                radius: 4
                color: Look.dark ? "#969594" : "#838383"
                opacity: bar.ready ? 1 : 0.4
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 2.5
                    color: Look.dark ? "#969594" : "#838383"
                    border.width: 1.1
                    border.color: bar.style.color === "#4d4c4b" ? "#141414" : bar.style.color
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 5.5
                    height: 5.5
                    radius: 0.75
                    color: Look.markupFill
                }
            }
        }
        Tool {
            id: fillTool
            anchors.left: parent.left
            anchors.leftMargin: 433
            width: 34
            menu: true
            name: qsTr("Fill Color")
            lit: fillColors.visible
            onClicked: fillColors.openUnder(fillTool)
            Rectangle {
                id: fillChip
                anchors.left: parent.left
                anchors.leftMargin: 0.5
                anchors.verticalCenter: parent.verticalCenter
                width: 15
                height: 15
                radius: 4
                color: bar.style.fill !== "" ? bar.style.fill : "#ffffff"
                border.width: bar.style.fill !== "" ? 0.75 : 2.35
                border.color: bar.style.fill !== "" ? (Theme.dark ? "#40ffffff" : "#30000000") : (Look.dark ? "#969594" : "#838383")
                opacity: bar.ready ? 1 : 0.4
                clip: true
                // No fill: a crisp red slash across a white rounded tile, as macOS 27.3.
                Rectangle {
                    visible: bar.style.fill === ""
                    anchors.centerIn: parent
                    width: 8.5
                    height: 2.2
                    radius: 1.1
                    rotation: -45
                    color: Look.dark ? "#ff453a" : "#ff3b30"
                }
            }
        }
        Tool {
            id: sizeTool
            objectName: "markupTextStyleTool"
            anchors.left: parent.left
            anchors.leftMargin: 479
            width: 34
            menu: true
            name: qsTr("Text Style")
            lit: sizesMenu.visible
            onClicked: sizesMenu.openUnder(sizeTool)
            Label {
                anchors.centerIn: parent
                text: "Aa"
                font.pixelSize: 14
                font.weight: 400
                color: bar.ink
            }
        }
        Tool { anchors.left: parent.left; anchors.leftMargin: 517.5; glyph: "noteQuote"; name: qsTr("Note"); onClicked: bar.view.addMark("text") }

        // Group 4: Crop (enabled when a selection exists)
        Tool {
            anchors.left: parent.left
            anchors.leftMargin: 558
            glyph: "crop"
            name: qsTr("Crop")
            dimmed: !(bar.view && bar.view.selected)
            onClicked: bar.view.crop()
        }
    }

    PopupMenu {
        id: selectionMenu
        items: [
            { text: qsTr("Rectangular Selection"), value: "" },
            { text: qsTr("Elliptical Selection"), value: "ellipse" },
            { text: qsTr("Lasso Selection"), value: "lasso" },
        ]
        current: (bar.view && (bar.view.tool === "" || bar.view.tool === "ellipse" || bar.view.tool === "lasso")) ? bar.view.tool : ""
        onChosen: (value) => bar.view.tool = value
        onClosed: bar.window.takeKeys()
    }

    PopupMenu {
        id: shapes
        items: [
            { text: qsTr("Line"), value: "line" },
            { text: qsTr("Arrow"), value: "arrow" },
            { text: qsTr("Rectangle"), value: "rect" },
            { text: qsTr("Rounded Rectangle"), value: "round" },
            { text: qsTr("Oval"), value: "oval" },
            { text: qsTr("Star"), value: "star" },
            { text: qsTr("Polygon"), value: "polygon" },
            { text: qsTr("Speech Bubble"), value: "bubble" },
            { text: qsTr("Highlight Mask"), value: "mask" },
            { text: qsTr("Loupe (2× Magnifier)"), value: "loupe" },
        ]
        onChosen: (value) => bar.view.addMark(value)
        onClosed: bar.window.takeKeys()
    }
    Popover {
        id: signPopover
        property bool creating: false
        property var draftStrokes: []
        property var activeStroke: []
        property var savedSignatures: {
            try {
                const arr = JSON.parse(Prefs.signaturesJson || "[]");
                return Array.isArray(arr) ? arr : [];
            } catch (_) {
                return [];
            }
        }
        function persist(list) {
            Prefs.signaturesJson = JSON.stringify(list);
        }
        onOpened: {
            creating = savedSignatures.length === 0;
            draftStrokes = [];
            activeStroke = [];
            padCanvas.requestPaint();
        }
        contentItem: Column {
            LayoutMirroring.enabled: Theme.isRtl
            LayoutMirroring.childrenInherit: true
            width: 260
            spacing: 8

            // Saved signatures list
            Column {
                visible: !signPopover.creating
                width: parent.width
                spacing: 6

                Repeater {
                    model: signPopover.savedSignatures
                    Rectangle {
                        id: sigTile
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 52
                        radius: 8
                        color: sigHover.containsMouse ? Qt.alpha(Theme.accent.bg, 0.14) : (Theme.dark ? "#2a2929" : "#f3f3f5")
                        border.width: 0.5
                        border.color: Look.menuRim

                        Shape {
                            anchors.fill: parent
                            anchors.margins: 8
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: Theme.dark ? "#f5f5f5" : "#111111"
                                strokeWidth: 2
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg {
                                    path: Markup.outline({
                                        kind: "signature",
                                        x: 0, y: 0,
                                        w: sigTile.width - 36,
                                        h: sigTile.height - 16,
                                        strokes: sigTile.modelData,
                                    })
                                }
                            }
                        }

                        MouseArea {
                            id: sigHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                bar.view.addSignature(sigTile.modelData);
                                signPopover.close();
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.top: parent.top
                            anchors.topMargin: 6
                            width: 16; height: 16; radius: 8
                            color: delSigArea.containsMouse ? "#e5484d" : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                font.pixelSize: 12
                                color: delSigArea.containsMouse ? "#ffffff" : Theme.color.label.secondary
                            }
                            MouseArea {
                                id: delSigArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    const next = signPopover.savedSignatures.slice();
                                    next.splice(sigTile.index, 1);
                                    signPopover.persist(next);
                                    if (next.length === 0)
                                        signPopover.creating = true;
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 26
                    radius: 6
                    color: newSigArea.containsMouse ? Theme.accent.bg : (Theme.dark ? "#353434" : "#e8e8ea")
                    Label {
                        anchors.centerIn: parent
                        text: qsTr("Create Signature")
                        font.pixelSize: 12
                        font.weight: 500
                        color: newSigArea.containsMouse ? "#ffffff" : Theme.color.label.primary
                    }
                    MouseArea {
                        id: newSigArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            signPopover.draftStrokes = [];
                            signPopover.activeStroke = [];
                            signPopover.creating = true;
                            padCanvas.requestPaint();
                        }
                    }
                }
            }

            // Freehand signature drawing pad
            Column {
                visible: signPopover.creating
                width: parent.width
                spacing: 8

                Rectangle {
                    width: parent.width
                    height: 112
                    radius: 8
                    color: Theme.dark ? "#1b1a1a" : "#ffffff"
                    border.width: 1
                    border.color: Look.menuRim
                    clip: true

                    // Signature baseline guide
                    Rectangle {
                        x: 14; y: parent.height - 26
                        width: parent.width - 28; height: 1
                        color: Theme.dark ? "#353434" : "#dcdce0"
                    }
                    Label {
                        visible: signPopover.draftStrokes.length === 0 && signPopover.activeStroke.length === 0
                        anchors.centerIn: parent
                        text: qsTr("Draw your signature here")
                        font.pixelSize: 12
                        color: Theme.color.label.tertiary
                    }

                    Canvas {
                        id: padCanvas
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = Theme.dark ? "#f5f5f5" : "#111111";
                            ctx.lineWidth = 2.2;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            const all = signPopover.activeStroke.length >= 2
                                ? signPopover.draftStrokes.concat([signPopover.activeStroke])
                                : signPopover.draftStrokes;
                            for (const s of all) {
                                if (s.length < 2) continue;
                                ctx.beginPath();
                                ctx.moveTo(s[0], s[1]);
                                for (let i = 2; i + 1 < s.length; i += 2)
                                    ctx.lineTo(s[i], s[i + 1]);
                                ctx.stroke();
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.CrossCursor
                        onPressed: (mouse) => {
                            signPopover.activeStroke = [mouse.x, mouse.y];
                            padCanvas.requestPaint();
                        }
                        onPositionChanged: (mouse) => {
                            if (!pressed) return;
                            signPopover.activeStroke = signPopover.activeStroke.concat([mouse.x, mouse.y]);
                            padCanvas.requestPaint();
                        }
                        onReleased: {
                            if (signPopover.activeStroke.length >= 2) {
                                signPopover.draftStrokes = signPopover.draftStrokes.concat([Markup.thinned(signPopover.activeStroke, 2)]);
                            }
                            signPopover.activeStroke = [];
                            padCanvas.requestPaint();
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    spacing: 8
                    Rectangle {
                        width: 58; height: 24; radius: 6
                        color: Theme.dark ? "#353434" : "#e8e8ea"
                        Label { anchors.centerIn: parent; text: qsTr("Clear"); font.pixelSize: 12; color: Theme.color.label.primary }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                signPopover.draftStrokes = [];
                                signPopover.activeStroke = [];
                                padCanvas.requestPaint();
                            }
                        }
                    }
                    Rectangle {
                        width: 58; height: 24; radius: 6
                        color: signPopover.draftStrokes.length > 0 ? Theme.accent.bg : (Theme.dark ? "#2c2b2b" : "#dcdce0")
                        Label {
                            anchors.centerIn: parent
                            text: qsTr("Done")
                            font.pixelSize: 12
                            font.weight: 600
                            color: signPopover.draftStrokes.length > 0 ? "#ffffff" : Theme.color.label.tertiary
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: signPopover.draftStrokes.length > 0
                            onClicked: {
                                const norm = Markup.normalizeSignature(signPopover.draftStrokes);
                                if (norm.length > 0) {
                                    const next = signPopover.savedSignatures.concat([norm]).slice(-8);
                                    signPopover.persist(next);
                                    bar.view.addSignature(norm);
                                }
                                signPopover.close();
                            }
                        }
                    }
                }
            }
        }
    }
    Popover {
        id: widthsMenu
        contentItem: Column {
            LayoutMirroring.enabled: Theme.isRtl
            LayoutMirroring.childrenInherit: true
            spacing: 4
            Repeater {
                model: bar.widths
                Item {
                    id: row
                    required property int modelData
                    width: 144
                    height: 24
                    Rectangle {
                        anchors.fill: parent
                        radius: 5
                        color: rowArea.containsMouse ? Theme.accent.bg : "transparent"
                    }
                    Glyph {
                        visible: bar.style.width === row.modelData
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        name: "check"
                        size: 13
                        color: rowArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 34
                        height: row.modelData
                        radius: height / 2
                        color: rowArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: bar.view.setStyle("width", row.modelData)
                    }
                }
            }
            Rectangle { width: 144; height: 1; color: Look.menuRim }
            // Line Dash Style: Solid, Dashed, Dotted
            Row {
                spacing: 4
                Repeater {
                    model: [{ key: "solid", label: "───" }, { key: "dashed", label: "- - -" }, { key: "dotted", label: "· · · ·" }]
                    Rectangle {
                        required property var modelData
                        readonly property bool active: (bar.style.dash ?? "solid") === modelData.key
                        width: 45
                        height: 24
                        radius: 5
                        color: active ? Theme.accent.bg : (dashMouse.containsMouse ? Look.pressed : "transparent")
                        Label {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            font.pixelSize: 11
                            font.weight: 600
                            color: parent.active ? Theme.accent.fg : Theme.color.label.primary
                        }
                        MouseArea {
                            id: dashMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: bar.view.setStyle("dash", parent.modelData.key)
                        }
                    }
                }
            }
            Rectangle { width: 144; height: 1; color: Look.menuRim }
            // Arrowhead Ends: None, End, Both
            Row {
                spacing: 4
                Repeater {
                    model: [{ key: "none", label: "───" }, { key: "end", label: "──▸" }, { key: "both", label: "◂─▸" }]
                    Rectangle {
                        required property var modelData
                        readonly property bool active: (bar.style.ends ?? "none") === modelData.key
                        width: 45
                        height: 24
                        radius: 5
                        color: active ? Theme.accent.bg : (endMouse.containsMouse ? Look.pressed : "transparent")
                        Label {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            font.pixelSize: 12
                            font.weight: 600
                            color: parent.active ? Theme.accent.fg : Theme.color.label.primary
                        }
                        MouseArea {
                            id: endMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: bar.view.setStyle("ends", parent.modelData.key)
                        }
                    }
                }
            }
        }
    }
    Palette {
        id: borderColors
        current: bar.style.color
        onChosen: (color) => bar.view.setStyle("color", color)
    }
    Palette {
        id: fillColors
        none: true
        current: bar.style.fill
        onChosen: (color) => bar.view.setStyle("fill", color)
    }
    Popover {
        id: sizesMenu
        objectName: "markupTextPopover"
        padding: 0
        onClosed: {
            textAttrsPopover.fontMenuOpen = false;
            bar.window.takeKeys();
        }
        contentItem: MarkupTextAttributesPopover {
            id: textAttrsPopover
            LayoutMirroring.enabled: Theme.isRtl
            LayoutMirroring.childrenInherit: true
            objectName: "markupTextAttributesPopover"
            dark: Look.dark
            fontKey: bar.style.font ?? "sans"
            swatchColor: bar.style.color || "#000000"
            fontSizeText: String(bar.style.size ?? 18)
            boldOn: !!(bar.style.bold)
            italicOn: !!(bar.style.italic)
            underlineOn: !!(bar.style.underline)
            alignmentIndex: Math.max(0, ["left", "center", "right", "justify"].indexOf(bar.style.align ?? "left"))
            onFontSelected: (key) => bar.view.setStyle("font", key)
            onSizeCommitted: (pt) => bar.view.setStyle("size", pt)
            onIncrementSize: bar.view.setStyle("size", Math.min(200, (bar.style.size ?? 18) + 1))
            onDecrementSize: bar.view.setStyle("size", Math.max(6, (bar.style.size ?? 18) - 1))
            onBoldToggled: (on) => bar.view.setStyle("bold", on)
            onItalicToggled: (on) => bar.view.setStyle("italic", on)
            onUnderlineToggled: (on) => bar.view.setStyle("underline", on)
            onAlignmentSelected: (align) => bar.view.setStyle("align", align)
            onColorWellClicked: {
                sizesMenu.close();
                borderColors.openUnder(sizeTool);
            }
        }
    }
}
