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
// scoop). Right of it a box of four rows, 43 apart: Format For (Any Printer,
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
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || forceActive || (menusOpen > 0 && menuOpenedWhileActive)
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
    readonly property string sheetName: named ? named.name : qsTr("Other")
    readonly property string sheetNote: named ? named.note
                                              : qsTr("%1 by %2 mm").arg(Math.round(sheet.width * 25.4 / 72)).arg(Math.round(sheet.height * 25.4 / 72))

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

    title: qsTr("Page Setup")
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
        font.letterSpacing: Theme.trackingFor(px, text)
        font.variableAxes: Theme.axesFor(px, panel.dark)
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

        readonly property real iconLead: printerIcon ? 25 : 0
        height: 26
        width: iconLead + said.implicitWidth + (noted.visible ? noted.implicitWidth + 7 : 0) + 12 + 21
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: name
        Accessible.description: text
        Keys.onSpacePressed: menu.open(under)
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.open(under); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.open(under); }
        Keys.onDownPressed: menu.open(under)
        Keys.onUpPressed: menu.open(under)

        Shape {
            visible: chooser.printerIcon
            anchors.left: parent.left
            y: 3
            width: 21
            height: 20
            preferredRendererType: Shape.CurveRenderer
            // Top paper sheet
            ShapePath {
                strokeColor: panel.dark ? "#8e8c8a" : "#8a8a8e"
                strokeWidth: 0.8
                fillColor: panel.dark ? "#d8d6d4" : "#f5f5f7"
                PathSvg { path: "M5.4 1.6h10.2v5.8H5.4z" }
            }
            // Filled grey printer chassis
            ShapePath {
                strokeColor: panel.dark ? "#7d7b79" : "#68686c"
                strokeWidth: 0.85
                fillColor: panel.dark ? "#969492" : "#808084"
                PathSvg { path: "M2.4 6.8h16.2a1.7 1.7 0 0 1 1.7 1.7v5.4a1.5 1.5 0 0 1-1.5 1.5H2.2a1.5 1.5 0 0 1-1.5-1.5V8.5a1.7 1.7 0 0 1 1.7-1.7z" }
            }
            // Dark recessed output slot
            ShapePath {
                strokeWidth: -1
                fillColor: panel.dark ? "#4c4a48" : "#4e4e52"
                PathSvg { path: "M4.0 11.4h13.0v2.6H4.0z" }
            }
            // Front output paper sheet
            ShapePath {
                strokeColor: panel.dark ? "#8a8886" : "#7e7e82"
                strokeWidth: 0.8
                fillColor: panel.dark ? "#e2e0de" : "#ffffff"
                PathSvg { path: "M5.2 12.6h10.6v5.8H5.2z" }
            }
            // Paper lines
            ShapePath {
                strokeColor: panel.dark ? "#807e7c" : "#98989c"
                strokeWidth: 0.8
                fillColor: "transparent"
                PathSvg { path: "M7.0 14.6h7.0M7.0 16.4h4.8" }
            }
        }
        Words {
            id: said
            anchors.left: parent.left
            anchors.leftMargin: chooser.iconLead
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: chooser.text
        }
        Words {
            id: noted
            visible: chooser.note !== ""
            anchors.left: said.right
            anchors.leftMargin: 7
            anchors.baseline: said.baseline
            text: chooser.note
            px: 11
            font.weight: 400
            color: panel.quiet
        }
        Rectangle {
            anchors.right: parent.right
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
            anchors.right: parent.right
            anchors.rightMargin: 20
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
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } pressed(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } pressed(); }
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

    // Which way up: an arrow for the way the paper goes in, and an upright page
    // whose figure turns sideways for Landscape (matching macOS 27.3).
    component Upright: Shape {
        property bool sideways: false
        width: 18
        height: 14
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: panel.ink
            strokeWidth: 1.05
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M3.1 9.6V4.4M1.8 5.7L3.1 4.4l1.3 1.3"
            }
        }
        ShapePath {
            strokeColor: panel.ink
            strokeWidth: 1.2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: "M8 1h6a1.5 1.5 0 0 1 1.5 1.500v9a1.5 1.5 0 0 1-1.5 1.5H8A1.500 1.5 0 0 1 6.500 11.500V2.500A1.500 1.5 0 0 1 8 1z"
            }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: panel.ink
            PathSvg {
                path: sideways ? "M7.95 7a1.45 1.45 0 1 0 2.9 0a1.45 1.45 0 1 0-2.9 0zM14.2 4.35c-1.75 0-2.85 1.05-2.85 2.65s1.1 2.65 2.85 2.65z"
                               : "M9.500 5a1.500 1.500 0 1 0 3 0a1.500 1.500 0 1 0-3 0zM8.300 11.100c0-1.900 1.100-3.100 2.700-3.100s2.700 1.200 2.700 3.100z"
            }
        }
    }

    Rectangle {
        id: body
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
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
                anchors.left: parent.left
                anchors.leftMargin: 0.5
                y: 0.5
                width: 223.5
                height: parent.height - 1
                topLeftRadius: Theme.isRtl ? 0 : 15.5
                bottomLeftRadius: Theme.isRtl ? 0 : 15.5
                topRightRadius: Theme.isRtl ? 15.5 : 0
                bottomRightRadius: Theme.isRtl ? 15.5 : 0
                color: panel.well
                Accessible.role: Accessible.Graphic
                Accessible.name: qsTr("%1, %2, %3 percent").arg(panel.sheetName).arg(panel.landscape ? qsTr("landscape") : qsTr("portrait")).arg(panel.scaling)

                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true

                    Rectangle {
                        id: leaf
                        // As large as 184 by 221 holds, in the paper's shape.
                        readonly property real fit: Math.min(184 / Math.max(1, panel.turned.width), 221 / Math.max(1, panel.turned.height))
                        // What a printer leaves bare: 18 points, 41 at the
                        // edge that leaves it last (a Mac's Any Printer).
                        readonly property real edge: 18 * fit
                        readonly property real last: 41 * fit
                        width: Math.ceil(panel.turned.width * fit)
                        height: Math.round(panel.turned.height * fit)
                        x: Math.floor((224 - width) / 2)
                        y: Math.floor((261 - height) / 2) - 0.5
                        color: "#ffffff"
                        border.width: panel.dark ? 0 : 1
                        border.color: "#c8c8c8"
                        clip: true

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: "#8e8e8e"
                                strokeWidth: 1.0
                                fillColor: "transparent"
                                capStyle: ShapePath.FlatCap
                                strokeStyle: ShapePath.DashLine
                                dashPattern: [5.5, 4.5]
                                startX: leaf.edge
                                startY: leaf.edge
                                PathLine { x: leaf.width - (panel.landscape ? leaf.last : leaf.edge); y: leaf.edge }
                                PathLine { x: leaf.width - (panel.landscape ? leaf.last : leaf.edge); y: leaf.height - (panel.landscape ? leaf.edge : leaf.last) }
                                PathLine { x: leaf.edge; y: leaf.height - (panel.landscape ? leaf.edge : leaf.last) }
                                PathLine { x: leaf.edge; y: leaf.edge }
                            }
                        }
                        // The scoop, two thirds of the paper's shorter side at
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
                                    path: "M5.388 9.826A0.52 0.52 0 0 1 4.87 9.265A7.152 7.152 0 0 1 14.923 3.299A0.24 0.24 0 0 1 15.058 3.575A3.835 3.835 0 0 0 18.796 8.332A0.24 0.24 0 0 1 19.033 8.529A7.152 7.152 0 0 1 19.13 9.265A0.52 0.52 0 0 1 18.612 9.826ZM2.534 11.326H21.466A0.52 0.52 0 0 1 21.985 11.875A10 10 0 0 1 2.015 11.875A0.52 0.52 0 0 1 2.534 11.326Z"
                                }
                            }
                        }
                    }
                }
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 224
                y: 0.5
                width: 1
                height: parent.height - 1
                color: panel.wellDivider
            }

            Rectangle {
                id: rows
                anchors.left: parent.left
                anchors.leftMargin: 245
                y: 20
                width: 404
                height: 177
                radius: 12
                color: panel.box
                border.width: 1
                border.color: panel.boxRim

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 24.5 - height / 2; text: qsTr("Format For") }
                Chooser {
                    anchors.right: parent.right
                    anchors.rightMargin: 16.5
                    y: 11
                    name: qsTr("Format For")
                    text: qsTr("Any Printer")
                    printerIcon: true
                    current: "any"
                    items: [{ text: qsTr("Any Printer"), value: "any" }, {}, { text: qsTr("Printers & Scanners Settings…").replace(/&/g, "&&"), act: () => Cups.settings() }]
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 13; y: 44.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 67.5 - height / 2; text: qsTr("Paper Size") }
                Chooser {
                    anchors.right: parent.right
                    anchors.rightMargin: 16.5
                    y: 54
                    name: qsTr("Paper Size")
                    text: panel.sheetName
                    note: panel.sheetNote
                    current: panel.paper
                    items: panel.papers.map(each => ({ text: each.name + "  " + each.note, value: each.key }))
                           .concat(panel.named ? [] : [{}, { text: qsTr("Other") + "  " + panel.sheetNote, value: "" }])
                    onChosen: (value) => panel.paper = value
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 13; y: 87.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 110.5 - height / 2; text: qsTr("Orientation") }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 13
                    y: 102
                    spacing: 8
                    PrefRadio {
                        dark: panel.dark
                        front: panel.looksActive
                        chosen: !panel.landscape
                        onPicked: panel.landscape = false
                        Accessible.name: qsTr("Portrait")
                        implicitWidth: 16 + 6.5 + 18 + 5 + upright.implicitWidth
                        Upright { anchors.left: parent.left; anchors.leftMargin: 22.5; y: 1 }
                        Words { id: upright; anchors.left: parent.left; anchors.leftMargin: 45.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Portrait") }
                    }
                    PrefRadio {
                        dark: panel.dark
                        front: panel.looksActive
                        chosen: panel.landscape
                        onPicked: panel.landscape = true
                        Accessible.name: qsTr("Landscape")
                        implicitWidth: 16 + 6.5 + 18 + 5 + sideways.implicitWidth
                        Upright { anchors.left: parent.left; anchors.leftMargin: 22.5; y: 1; sideways: true }
                        Words { id: sideways; anchors.left: parent.left; anchors.leftMargin: 45.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: qsTr("Landscape") }
                    }
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 13; y: 130.5; width: parent.width - 26; height: 1; color: panel.rule }

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 153.5 - height / 2; text: qsTr("Scaling") }
                // The scale in percent, 60 by 24, its figures against the
                // right; the stepper beside it, one percent a press.
                Rectangle {
                    id: number
                    anchors.right: parent.right
                    anchors.rightMargin: 37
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
                    Accessible.name: qsTr("Scaling")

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
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        width: parent.width - 12
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: 0.5
                        horizontalAlignment: TextInput.AlignRight
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(13, displayText)
                        font.variableAxes: Theme.axesFor(13, panel.dark)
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
                        Accessible.name: qsTr("Scale")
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
                            Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
                        }
                    }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 13
                    y: 141
                    width: 20
                    height: 24
                    radius: 6
                    color: steps.pressed ? (panel.dark ? "#55534f" : "#e2e2e2") : panel.knob
                    border.width: panel.dark ? 0 : 0.5
                    border.color: panel.fieldRim
                    Accessible.role: Accessible.SpinBox
                    Accessible.name: qsTr("Scaling")
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 2
                        y: 11.5; width: parent.width - 4; height: 1
                        color: panel.dark ? "#545251" : "#cccccc"
                    }
                    Shape {
                        anchors.centerIn: parent
                        width: 14
                        height: 22
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: panel.ink
                            strokeWidth: 1.55
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M2.8 6.4L7 2.2l4.2 4.2M2.8 15.6L7 19.8l4.2-4.2" }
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
                anchors.left: parent.left
                anchors.leftMargin: 245
                y: 217
                width: 24
                height: 24
                radius: 12
                color: helpArea.pressed ? (panel.dark ? "#4a4643" : "#dfdfdf") : panel.push
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Help")
                Words {
                    anchors.centerIn: parent
                    text: "?"
                    px: 15
                    font.weight: panel.dark ? 500 : 400
                    color: panel.ink
                }
                MouseArea {
                    id: helpArea
                    anchors.fill: parent
                    onClicked: Cups.settings()
                }
            }
            Push {
                anchors.right: parent.right
                anchors.rightMargin: 92
                y: 217
                text: qsTr("Cancel")
                onPressed: panel.close()
            }
            Push {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 217
                text: qsTr("OK")
                primary: true
                onPressed: panel.done()
            }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
