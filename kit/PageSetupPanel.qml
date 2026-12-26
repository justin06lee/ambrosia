import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia

// The Page Setup panel an app of ours shows (Printing.setup shows it), laid
// out by the frames of macOS 27's own (asked of AppKit by a program of ours
// that showed nothing, 2026-12-11): 663 by 261 with corners of 16, over the
// middle of the window it belongs to. Down its left 224 the paper, the way
// up it is, with the edge a printer leaves bare in dashes and a figure that
// grows and shrinks with the scale (a Mac has its dogcow there; ours is the
// bowl). Right of it a box of four rows, 43 apart: Format For (Any Printer,
// the only one there is: a paper here is the document's, not a printer's),
// Paper Size, Orientation and Scaling; Cancel and OK along the foot. The
// colors are the Print panel's; a Mac's help button is left out.
//
// `ask` is { paper, scale, done(paper, scale) }: the paper as a size in
// points, lying on its side when it is wider than tall, and the scale in
// percent. `done` hears what was chosen when OK is pressed. The panel is
// made anew each time and is gone when it closes.
Window {
    id: panel

    property var ask: null

    property bool dark: Theme.dark
    property bool forceActive: false
    property bool forceFocus: false
    property int menusOpen: 0
    readonly property bool looksActive: active || forceActive || menusOpen > 0
    onActiveChanged: if (active) menusOpen = 0
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // True sRGB sampled directly from live active macOS 27.3 Golden Gate NSPageLayout over neutral backdrop (Dark & Light).
    readonly property color ground: dark ? "#292626" : "#ffffff"
    readonly property color well: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellDivider: Theme.increaseContrast ? (dark ? "#7a7876" : "#8c8c8c") : (dark ? "#484646" : "#e8e8e8")
    readonly property color box: dark ? "#302d2d" : "#f9f9f9"
    readonly property color boxRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#82807e" : "#7a7a7a") : (dark ? "#383636" : "#f3f3f3")
    readonly property color rule: Theme.increaseContrast ? (dark ? "#7e7c7a" : "#8c8c8c") : (dark ? "#4e4c4c" : "#e3e3e3")
    readonly property color field: dark ? "#1a1a1a" : "#fefefe"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8e8c8a" : "#707070") : (dark ? "#383736" : "#d9d9d9")
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"
    readonly property color knob: dark ? "#424040" : "#e8e8e8"
    readonly property color push: dark ? "#3b3939" : "#efefef"
    readonly property color ink: dark ? "#e3e2e2" : "#2b2b2b"
    readonly property color quiet: dark ? "#adacab" : "#757575"

    // The papers we name, and the one chosen: "" is a paper of the
    // document's own that has no name here (`other`, upright).
    readonly property var papers: Array.from(Cups.papers())
    property string paper: ""
    property size other: Qt.size(612, 792)
    property bool landscape: false
    property int scaling: 100
    readonly property int least: 25
    readonly property int most: 400
    readonly property var named: papers.find(each => each.key === paper) ?? null
    // Upright, in whole points (as a Mac counts a paper).
    readonly property size sheet: named ? Qt.size(Math.round(named.width), Math.round(named.height)) : other
    readonly property size turned: landscape ? Qt.size(sheet.height, sheet.width) : sheet
    readonly property string sheetName: named ? named.name : "Other"
    readonly property string sheetNote: named ? named.note
                                              : Math.round(sheet.width * 25.4 / 72) + " by " + Math.round(sheet.height * 25.4 / 72) + " mm"

    function present() {
        const size = ask?.paper ?? Qt.size(612, 792);
        landscape = size.width > size.height;
        const wide = Math.max(1, Math.min(size.width, size.height)), tall = Math.max(1, Math.max(size.width, size.height));
        const same = papers.find(each => Math.abs(each.width - wide) < 1.5 && Math.abs(each.height - tall) < 1.5);
        paper = same ? same.key : "";
        other = Qt.size(Math.round(wide), Math.round(tall));
        const rawScale = Number(ask?.scale ?? 100);
        scaling = Math.max(least, Math.min(most, Math.round(Number.isFinite(rawScale) ? rawScale : 100)));
        input.forceActiveFocus();
        input.selectAll();
    }
    function done() {
        number.take();
        const answer = ask?.done;
        const size = turned, scale = scaling;
        close();
        if (answer)
            answer(size, scale);
    }

    title: "Page Setup"
    flags: Qt.Dialog | Qt.FramelessWindowHint
    modality: Qt.WindowModal
    width: 663
    height: 261
    minimumWidth: 663
    maximumWidth: 663
    minimumHeight: 261
    maximumHeight: 261
    color: "transparent"

    property bool shaded: false
    onVisibleChanged: {
        if (visible && !shaded) {
            shaded = true;
            Cups.shade(panel, 16);
        }
    }

    // ⌘W is the document's Close, and the panel belongs to its window: it
    // is claimed here before shortcuts are looked at, and does nothing, as
    // on a Mac with a sheet up (PrintPanel.qml).
    function claims(event) {
        return (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            && (event.key === Qt.Key_W || event.key === Qt.Key_P || event.key === Qt.Key_Period);
    }
    function typed(event) {
        if (claims(event)) {
            if (event.key === Qt.Key_Period)
                close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape) {
            close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            done();
            event.accepted = true;
        }
    }

    component Words: Text {
        property int px: 13
        font.family: Theme.uiFont
        font.pixelSize: px
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(px)
        font.variableAxes: ({ "opsz": px })
        color: panel.ink
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    // A row's choice: what is chosen, written up to the chevrons on their
    // disc, and the menu under them. `items`: [{ text, value }] (no value:
    // a separator; `act`: something done, not chosen).
    component Chooser: Item {
        id: chooser
        property var items: []
        property var current
        property string text
        property string note
        property string name
        property bool printerIcon: false
        signal chosen(var value)

        readonly property real iconLead: printerIcon ? 22 : 0
        height: 26
        width: iconLead + said.implicitWidth + (noted.visible ? noted.implicitWidth + 7 : 0) + 12 + 21
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: name
        Accessible.description: text
        Keys.onSpacePressed: menu.open(under)
        Keys.onReturnPressed: menu.open(under)
        Keys.onEnterPressed: menu.open(under)
        Keys.onDownPressed: menu.open(under)
        Keys.onUpPressed: menu.open(under)

        Shape {
            visible: chooser.printerIcon
            x: 0
            y: 5
            width: 16
            height: 16
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: panel.dark ? "#9e9c9a" : "#6f6f6f"
                strokeWidth: 1.2
                fillColor: panel.dark ? "#54514e" : "#d8d8d8"
                PathSvg { path: "M2 6.5h12a1.2 1.2 0 0 1 1.2 1.2v3.6a1 1 0 0 1-1 1H1.8a1 1 0 0 1-1-1V7.7A1.2 1.2 0 0 1 2 6.5z" }
            }
            ShapePath {
                strokeColor: panel.dark ? "#b2b0ae" : "#808080"
                strokeWidth: 1
                fillColor: panel.dark ? "#dcdad8" : "#ffffff"
                PathSvg { path: "M4.2 2.2h7.6v4.3H4.2zM4.2 10.5h7.6v3.5H4.2z" }
            }
        }
        Words {
            id: said
            x: chooser.iconLead
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: chooser.text
        }
        Words {
            id: noted
            visible: chooser.note !== ""
            x: chooser.iconLead + said.implicitWidth + 7
            anchors.baseline: said.baseline
            text: chooser.note
            px: 11
            font.weight: 400
            color: panel.quiet
        }
        Rectangle {
            x: parent.width - 21
            y: 2.5
            width: 21
            height: 21
            radius: 10.5
            color: panel.knob
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: panel.fieldRim
            Shape {
                anchors.centerIn: parent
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
        }
        Item {
            id: under
            x: parent.width - 21
            y: parent.height + 2
            width: 1
            height: 1
        }
        MouseArea { anchors.fill: parent; onClicked: menu.open(under) }
        Platform.Menu {
            id: menu
            onAboutToShow: panel.menusOpen++
            onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
            Instantiator {
                model: chooser.items
                delegate: Platform.MenuItem {
                    required property var modelData
                    separator: modelData.value === undefined && modelData.act === undefined
                    text: String(modelData.text ?? "").replace(/&/g, "&&")
                    checkable: modelData.value !== undefined
                    checked: modelData.value !== undefined && modelData.value === chooser.current
                    onTriggered: modelData.act ? modelData.act() : chooser.chosen(modelData.value)
                }
                onObjectAdded: (index, object) => menu.insertItem(index, object)
                onObjectRemoved: (index, object) => menu.removeItem(object)
            }
        }
    }

    // A push button, 24 tall with corners of 6; the one Return presses
    // takes the accent color while the panel is in front.
    component Push: Rectangle {
        id: button
        property string text
        property bool primary: false
        signal pressed()

        width: 66
        height: 24
        radius: 6
        readonly property bool lit: primary && panel.looksActive
        color: lit ? Theme.accent.bg : panel.push
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: panel.fieldRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        Keys.onSpacePressed: pressed()
        Keys.onReturnPressed: pressed()
        Keys.onEnterPressed: pressed()
        Rectangle {
            visible: button.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: button.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: panel.focusRing
        }
        Rectangle {
            anchors.fill: parent
            radius: 6
            visible: area.pressed
            color: panel.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
        }
        Words {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            font.weight: button.primary ? 600 : 500
            text: button.text
            color: button.lit ? Theme.accent.fg : panel.ink
        }
        MouseArea { id: area; anchors.fill: parent; onClicked: button.pressed() }
    }

    // Which way up: an arrow for the way the paper goes in, and the page
    // with someone on it (the Print panel's).
    component Upright: Shape {
        property bool sideways: false
        width: 18
        height: 14
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: panel.ink
            strokeWidth: 1.2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M2.5 11.5V3M0.6 4.9L2.5 3l1.9 1.9"
                    + (sideways ? "M7 2.5h9a1.5 1.5 0 0 1 1.5 1.500v6a1.5 1.5 0 0 1-1.5 1.5H7A1.500 1.5 0 0 1 5.5 10V4A1.500 1.5 0 0 1 7 2.5z"
                                : "M8 1h6a1.5 1.5 0 0 1 1.5 1.500v9a1.5 1.5 0 0 1-1.5 1.5H8A1.500 1.5 0 0 1 6.500 11.500V2.500A1.500 1.5 0 0 1 8 1z")
            }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: panel.ink
            PathSvg {
                path: sideways ? "M8 7a1.500 1.500 0 1 0 3 0a1.500 1.500 0 1 0-3 0zM15.600 4.300c-1.900 0-3.100 1.100-3.100 2.700s1.200 2.700 3.100 2.700z"
                               : "M9.500 5a1.500 1.500 0 1 0 3 0a1.500 1.500 0 1 0-3 0zM8.300 11.100c0-1.900 1.100-3.100 2.700-3.100s2.700 1.200 2.700 3.100z"
            }
        }
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: 16
        color: panel.ground
        border.width: 0

        FocusScope {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            Keys.onPressed: (event) => panel.typed(event)

            // The paper.
            Rectangle {
                x: 0.5
                y: 0.5
                width: 223.5
                height: parent.height - 1
                topLeftRadius: 15.5
                bottomLeftRadius: 15.5
                color: panel.well
                Accessible.role: Accessible.Graphic
                Accessible.name: panel.sheetName + ", " + (panel.landscape ? "landscape" : "portrait") + ", " + panel.scaling + " percent"

                Rectangle {
                    id: leaf
                    // As large as 184 by 221 holds, in the paper's shape.
                    readonly property real fit: Math.min(184 / Math.max(1, panel.turned.width), 221 / Math.max(1, panel.turned.height))
                    // What a printer leaves bare: 18 points, 41 at the
                    // edge that leaves it last (a Mac's Any Printer).
                    readonly property real edge: 18 * fit
                    readonly property real last: 41 * fit
                    width: Math.round(panel.turned.width * fit)
                    height: Math.round(panel.turned.height * fit)
                    x: Math.round((224 - width) / 2 - 0.5)
                    y: Math.round((261 - height) / 2 - 0.5)
                    color: "#ffffff"
                    border.width: panel.dark ? 0 : 1
                    border.color: "#c8c8c8"
                    clip: true

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: "#a4a4a8"
                            strokeWidth: 1
                            fillColor: "transparent"
                            strokeStyle: ShapePath.DashLine
                            dashPattern: [4, 3]
                            startX: leaf.edge
                            startY: leaf.edge
                            PathLine { x: leaf.width - (panel.landscape ? leaf.last : leaf.edge); y: leaf.edge }
                            PathLine { x: leaf.width - (panel.landscape ? leaf.last : leaf.edge); y: leaf.height - (panel.landscape ? leaf.edge : leaf.last) }
                            PathLine { x: leaf.edge; y: leaf.height - (panel.landscape ? leaf.edge : leaf.last) }
                            PathLine { x: leaf.edge; y: leaf.edge }
                        }
                    }
                    // The bowl, two thirds of the paper's shorter side at
                    // 100%.
                    Shape {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        scale: Math.min(leaf.width, leaf.height) * 2 / 3 * panel.scaling / 100 / 24
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1
                            fillColor: "#000000"
                            fillRule: ShapePath.WindingFill
                            PathSvg {
                                path: "M18.6 12.4H2.4A8.1 7.2 0 0 0 18.6 12.4Z"
                                    + "M3.2 11.4a2.9 2.9 0 1 0 5.8 0a2.9 2.9 0 1 0-5.8 0Z"
                                    + "M6.8 9.5a3.7 3.7 0 1 0 7.4 0a3.7 3.7 0 1 0-7.4 0Z"
                                    + "M12 11.3a2.9 2.9 0 1 0 5.8 0a2.9 2.9 0 1 0-5.8 0Z"
                                    + "M17.25 10.21L22.05 3.51A1.05 1.05 0 0 0 20.35 2.29L15.55 8.99A1.05 1.05 0 0 0 17.25 10.21Z"
                            }
                        }
                    }
                }
            }
            Rectangle {
                x: 224
                y: 0.5
                width: 1
                height: parent.height - 1
                color: panel.wellDivider
            }

            Rectangle {
                id: rows
                x: 245
                y: 20
                width: 404
                height: 177
                radius: 12
                color: panel.box
                border.width: 1
                border.color: panel.boxRim

                Words { x: 13; y: 24.5 - height / 2; text: "Format For" }
                Chooser {
                    x: parent.width - 13 - width
                    y: 11
                    name: "Format For"
                    text: "Any Printer"
                    printerIcon: true
                    current: "any"
                    items: [{ text: "Any Printer", value: "any" }, {}, { text: "Printers && Scanners Settings…", act: () => Cups.settings() }]
                }
                Rectangle { x: 13; y: 44.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { x: 13; y: 67.5 - height / 2; text: "Paper Size" }
                Chooser {
                    x: parent.width - 13 - width
                    y: 54
                    name: "Paper Size"
                    text: panel.sheetName
                    note: panel.sheetNote
                    current: panel.paper
                    items: panel.papers.map(each => ({ text: each.name + "  " + each.note, value: each.key }))
                           .concat(panel.named ? [] : [{}, { text: "Other  " + panel.sheetNote, value: "" }])
                    onChosen: (value) => panel.paper = value
                }
                Rectangle { x: 13; y: 87.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { x: 13; y: 110.5 - height / 2; text: "Orientation" }
                Row {
                    x: parent.width - 13 - width
                    y: 102
                    spacing: 8
                    PrefRadio {
                        dark: panel.dark
                        front: panel.looksActive
                        chosen: !panel.landscape
                        onPicked: panel.landscape = false
                        Accessible.name: "Portrait"
                        implicitWidth: 16 + 6.5 + 18 + 5 + upright.implicitWidth
                        Upright { x: 22.5; y: 1 }
                        Words { id: upright; x: 45.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "Portrait" }
                    }
                    PrefRadio {
                        dark: panel.dark
                        front: panel.looksActive
                        chosen: panel.landscape
                        onPicked: panel.landscape = true
                        Accessible.name: "Landscape"
                        implicitWidth: 16 + 6.5 + 18 + 5 + sideways.implicitWidth
                        Upright { x: 22.5; y: 1; sideways: true }
                        Words { id: sideways; x: 45.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "Landscape" }
                    }
                }
                Rectangle { x: 13; y: 130.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { x: 13; y: 153.5 - height / 2; text: "Scaling" }
                // The scale in percent, 60 by 24, its figures against the
                // right; the stepper beside it, one percent a press.
                Rectangle {
                    id: number
                    x: 307
                    y: 141
                    width: 60
                    height: 24
                    radius: 6
                    color: panel.field
                    border.width: (input.activeFocus || panel.forceFocus) ? 0 : 1
                    border.color: panel.fieldRim
                    Rectangle {
                        visible: input.activeFocus || panel.forceFocus
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 9
                        color: "transparent"
                        border.width: 3
                        border.color: panel.focusRing
                    }
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Scaling"

                    function take() {
                        const typed = parseInt(input.text, 10);
                        panel.scaling = isNaN(typed) ? panel.scaling : Math.max(panel.least, Math.min(panel.most, typed));
                        input.text = String(panel.scaling);
                    }
                    function step(by) {
                        take();
                        panel.scaling = Math.max(panel.least, Math.min(panel.most, panel.scaling + by));
                    }
                    Connections {
                        target: panel
                        function onScalingChanged() {
                            if (parseInt(input.text, 10) !== panel.scaling)
                                input.text = String(panel.scaling);
                        }
                    }
                    TextInput {
                        id: input
                        x: 6
                        width: parent.width - 14
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: 0.5
                        horizontalAlignment: TextInput.AlignRight
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(13)
                        font.variableAxes: ({ "opsz": 13 })
                        color: panel.ink
                        selectionColor: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
                        selectedTextColor: panel.dark ? "#ffffff" : "#000000"
                        renderType: Text.NativeRendering
                        selectByMouse: true
                        clip: true
                        maximumLength: 4
                        text: "100"
                        validator: IntValidator { bottom: 1; top: 9999 }
                        activeFocusOnTab: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: "Scale"
                        onActiveFocusChanged: {
                            if (activeFocus)
                                selectAll();
                            else
                                number.take();
                        }
                        // (Typed figures show on the paper as they come.)
                        onTextEdited: {
                            const typed = parseInt(text, 10);
                            if (!isNaN(typed) && typed >= panel.least && typed <= panel.most)
                                panel.scaling = typed;
                        }
                        Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                        Keys.onPressed: (event) => panel.typed(event)
                        Keys.onUpPressed: number.step(1)
                        Keys.onDownPressed: number.step(-1)
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    input.forceActiveFocus();
                                    scaleCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: scaleCtxMenu
                            onAboutToShow: panel.menusOpen++
                            onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
                            Platform.MenuItem { text: "Cut"; enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                            Platform.MenuItem { text: "Copy"; enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: input.canPaste; onTriggered: input.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: input.text.length > 0; onTriggered: input.selectAll() }
                        }
                    }
                }
                Rectangle {
                    x: 371
                    y: 141
                    width: 20
                    height: 24
                    radius: 6
                    color: steps.pressed ? (panel.dark ? "#55534f" : "#e2e2e2") : panel.knob
                    border.width: panel.dark ? 0 : 0.5
                    border.color: panel.fieldRim
                    Accessible.role: Accessible.SpinBox
                    Accessible.name: "Scaling"
                    Rectangle {
                        x: 2; y: 12; width: parent.width - 4; height: 0.5
                        color: panel.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10)
                    }
                    Shape {
                        anchors.centerIn: parent
                        width: 14
                        height: 18
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: panel.ink
                            strokeWidth: 1.5
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M3.2 6.8L7 3.2l3.8 3.6M3.2 11.2L7 14.8l3.8-3.6" }
                        }
                    }
                    MouseArea {
                        id: steps
                        anchors.fill: parent
                        onClicked: (mouse) => number.step(mouse.y < height / 2 ? 1 : -1)
                    }
                }
            }

            Rectangle {
                x: 245
                y: 217
                width: 24
                height: 24
                radius: 12
                color: helpArea.pressed ? (panel.dark ? "#4a4643" : "#dfdfdf") : panel.push
                Accessible.role: Accessible.Button
                Accessible.name: "Help"
                Words {
                    anchors.centerIn: parent
                    text: "?"
                    px: 14
                    font.weight: 500
                    color: panel.ink
                }
                MouseArea {
                    id: helpArea
                    anchors.fill: parent
                    onClicked: Cups.settings()
                }
            }
            Push {
                x: 505
                y: 217
                text: "Cancel"
                onPressed: panel.close()
            }
            Push {
                x: 583
                y: 217
                text: "OK"
                primary: true
                onPressed: panel.done()
            }
        }
    }
}
