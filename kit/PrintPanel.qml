import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia

// The Print panel an app of ours shows (Printing.qml shows it), measured
// from macOS 27's sheet in Dark (2026-11-28, raised behind everything by a
// program of our own): 780 by 373 with corners of 16, over the middle of
// the window it belongs to. Down its left 247 the pages as they will
// print, each 190 wide on white, 10 apart, with which page it is on a pale
// capsule near its foot. Right of them a box with the printer, a box with
// the copies, the pages, the paper and which way up, and along the foot
// PDF, Cancel and Print, 24 tall. A printer that has the choice gets a
// Mac's two rows more between the pages and the paper, the panel taller
// by a row (44.5) for each: Print in Color, a switch, and Double-sided,
// Off, On or On (Short Edge). Those two were not there to measure (the
// Mac had no such printer): they are set as the rows around them. A Mac's
// has more that nothing here is behind yet, and so are left out: presets,
// the pages chosen one by one, scaling, and the sections for layout and
// paper handling.
//
// `job` is what prints: { title, make(file, size), file, save(), paper }.
// `make` writes the PDF for a paper (the size in points, turned when it
// lies on its side) and says whether it could; an app whose document is a
// PDF already gives `file` instead, and its pages are fitted to the paper.
// `paper`, if given, is the document's own (a size, as `make` takes one):
// the panel starts on it instead of the paper last printed on.
// `save`, if given, is the app's own Export as PDF (`pdf: false`: no PDF
// button at all). The panel is made anew each time (Printing.qml), and is
// gone when it closes.
Window {
    id: panel

    property var job: null

    property bool dark: Theme.dark
    property bool forceActive: false
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    readonly property bool looksActive: active || forceActive || (menusOpen > 0 && menuOpenedWhileActive)
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // True sRGB sampled directly from live active macOS 27.3 Golden Gate NSPrintPanel (Dark & Light).
    readonly property color ground: dark ? "#272423" : "#ffffff"
    readonly property color side: dark ? "#342c28" : "#eeedec"
    readonly property color sideDivider: Theme.increaseContrast ? (dark ? "#888786" : "#969696") : (dark ? "#474645" : "#e8e8e8")
    readonly property color box: dark ? "#2f2c2b" : "#f9f9f9"
    readonly property color boxRim: Theme.increaseContrast ? (dark ? "#807d7c" : "#9c9c9c") : (dark ? "#363332" : "#f3f3f3")
    readonly property color rule: Theme.increaseContrast ? (dark ? "#8c8a89" : "#969696") : (dark ? "#4c4a49" : "#e3e3e3")
    readonly property color field: dark ? "#1a1919" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8a8988" : "#8c8c8c") : (dark ? "#444140" : "#d9d9d9")
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"
    readonly property color knob: dark ? "#413f3d" : "#e8e8e8"
    readonly property color knobLow: dark ? "#393735" : "#e4e4e4"
    readonly property color push: dark ? "#3a3837" : "#efefef"
    readonly property color pushOff: dark ? "#312e2d" : "#f6f6f6"
    readonly property color thumb: dark ? "#696765" : "#b9b9b9"
    readonly property color ink: dark ? "#e3e2e2" : "#2b2b2b"
    readonly property color quiet: dark ? "#adacab" : "#757575"

    // What is kept from one time to the next, for every app.
    Settings {
        id: kept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/printing.conf"
        category: "panel"
        property string printer: ""
        property string paper: ""
        property string sides: "one-sided"
        property string lastUsedJson: ""
        property string presetsJson: "[]"
    }

    // The printers, and the one chosen ("" while there is none).
    readonly property var printers: Array.from(Cups.printers)
    property string printer: ""
    readonly property string printerTitle: printers.find(each => each.name === printer)?.title ?? ""
    // The papers the printer takes (every one we name while there is no
    // printer), and the one chosen.
    property var papers: Array.from(Cups.papers())
    property string paper: ""
    readonly property var sheet: papers.find(each => each.key === paper) ?? papers[0]
    property bool landscape: false
    property int copies: 1
    property string pageMode: "all" // "all" | "range" | "selection"
    readonly property bool every: pageMode === "all"
    property int fromPage: 1
    property int toPage: 1
    property var selectedPages: []
    property string preset: "default"
    property var savedPresets: []
    property bool layoutOpen: false
    property bool appOptionsOpen: true
    property var appOptions: ({})
    property int pagesPerSheet: 1
    property int scalePercent: 100
    property bool printHeaderFooter: false
    function setAppOption(key, value) {
        const next = Object.assign({}, appOptions);
        next[key] = value;
        appOptions = next;
        if (key === "printHeaderFooter") {
            // PrintPanel + Cups.composePrintPdf own header/footer preview and PDF burning,
            // so toggling printHeaderFooter updates preview immediately without double-drawing in job.make().
            printHeaderFooter = Boolean(value);
            return;
        }
        make();
    }
    // Format sorted 1-based selected page numbers into a compact CUPS page-ranges string ("1,3-5,8").
    function formatPageRanges(pages) {
        const sorted = Array.from(new Set((pages ?? []).map(Number).filter(n => n >= 1 && n <= pageCount))).sort((a, b) => a - b);
        if (sorted.length === 0)
            return "";
        const out = [];
        let start = sorted[0], prev = sorted[0];
        for (let i = 1; i < sorted.length; ++i) {
            if (sorted[i] === prev + 1) {
                prev = sorted[i];
            } else {
                out.push(start === prev ? String(start) : start + "-" + prev);
                start = prev = sorted[i];
            }
        }
        out.push(start === prev ? String(start) : start + "-" + prev);
        return out.join(",");
    }
    function toggleSelectedPage(pageNum) {
        if (pageNum < 1 || pageNum > pageCount)
            return;
        const idx = selectedPages.indexOf(pageNum);
        const next = idx >= 0
            ? selectedPages.filter(n => n !== pageNum)
            : selectedPages.concat([pageNum]).sort((a, b) => a - b);
        selectedPages = next;
        pageMode = next.length > 0 ? "selection" : "all";
    }
    function loadSavedPresets() {
        try {
            const arr = JSON.parse(kept.presetsJson || "[]");
            savedPresets = Array.isArray(arr) ? arr.filter(p => p && typeof p.id === "string" && typeof p.name === "string") : [];
        } catch (_) {
            savedPresets = [];
        }
    }
    function applyPreset(id) {
        preset = id;
        const applyObj = (cfg) => {
            if (!cfg)
                return;
            if (typeof cfg.copies === "number" && Number.isFinite(cfg.copies)) copies = Math.max(1, Math.min(999, Math.round(cfg.copies)));
            if (typeof cfg.colored === "boolean" && can.color) colored = cfg.colored;
            if (typeof cfg.sides === "string" && can.duplex) { sides = cfg.sides; kept.sides = cfg.sides; }
            if (typeof cfg.pagesPerSheet === "number" && [1, 2, 4, 6, 9, 16].includes(cfg.pagesPerSheet)) pagesPerSheet = cfg.pagesPerSheet;
            if (typeof cfg.scalePercent === "number" && Number.isFinite(cfg.scalePercent)) scalePercent = Math.max(25, Math.min(400, Math.round(cfg.scalePercent)));
            if (typeof cfg.printHeaderFooter === "boolean") printHeaderFooter = cfg.printHeaderFooter;
            if (typeof cfg.landscape === "boolean") turn(cfg.landscape);
        };
        if (id === "default") {
            applyObj({ copies: 1, colored: true, sides: "one-sided", pagesPerSheet: 1, scalePercent: 100, printHeaderFooter: false, landscape: false });
        } else if (id === "bw") {
            applyObj({ colored: false, sides: "two-sided-long-edge", pagesPerSheet: 1 });
        } else if (id === "2up") {
            applyObj({ pagesPerSheet: 2, sides: "two-sided-long-edge" });
        } else if (id === "last") {
            try { applyObj(JSON.parse(kept.lastUsedJson || "null")); } catch (_) {}
        } else {
            const found = savedPresets.find(p => p.id === id);
            if (found)
                applyObj(found);
        }
    }
    function saveCurrentAsPreset() {
        const idx = savedPresets.length + 1;
        const entry = {
            id: "custom-" + Date.now(),
            name: qsTr("Custom Preset %1").arg(idx),
            copies: copies,
            colored: colored,
            sides: sides,
            pagesPerSheet: pagesPerSheet,
            scalePercent: scalePercent,
            printHeaderFooter: printHeaderFooter,
            landscape: landscape,
        };
        const next = savedPresets.concat([entry]).slice(-12);
        savedPresets = next;
        kept.presetsJson = JSON.stringify(next);
        preset = entry.id;
    }
    // What the printer can do besides ({ duplex, color }, Cups.ask), and
    // what is chosen of it.
    property var can: ({ duplex: false, color: false })
    property bool colored: true
    property string sides: "one-sided"
    readonly property real row: 44.5
    readonly property real grown: ((can.color ? 1 : 0) + (can.duplex ? 1 : 0)) * row

    // The PDF, and its pages as Cups knows them.
    property url file
    property var shown: ({ id: "", pages: [] })
    readonly property int pageCount: shown.pages.length
    property bool sending: false
    property string trouble: ""
    readonly property bool able: printer !== "" && pageCount > 0 && !sending

    function choosePrinter(name) {
        printer = name;
        kept.printer = name;
        can = { duplex: false, color: false };
        if (name !== "")
            Cups.ask(name);
    }
    function choosePaper(key) {
        if (key === paper)
            return;
        paper = key;
        kept.paper = key;
        make();
    }
    function turn(sideways) {
        if (sideways === landscape)
            return;
        landscape = sideways;
        make();
    }
    // The PDF for the paper as it is now.
    function make() {
        if (!job || !sheet)
            return;
        if (job.make) {
            const was = file, next = Cups.scratch();
            const size = landscape ? Qt.size(sheet.height, sheet.width) : Qt.size(sheet.width, sheet.height);
            // Do not pass printHeaderFooter to job.make(): PrintPanel previews it and Cups burns it once on output.
            const opts = Object.assign({}, appOptions);
            delete opts.printHeaderFooter;
            if (!job.make(next, size, opts)) {
                trouble = qsTr("The document could not be prepared for printing.");
                return;
            }
            const old = shown.id;
            file = next;
            shown = Cups.open(next);
            Cups.close(old);
            Cups.discard(was);
        } else if (shown.id === "") {
            file = job.file;
            shown = Cups.open(job.file);
        }
        fromPage = Math.max(1, Math.min(fromPage, pageCount));
        toPage = every ? pageCount : Math.max(fromPage, Math.min(toPage, pageCount));
    }
    function present() {
        loadSavedPresets();
        paper = papers.some(each => each.key === kept.paper) ? kept.paper : Cups.usual();
        // A document with a paper of its own (its Page Setup) starts on
        // that, the way up it is.
        if (job && job.paper) {
            const wide = Math.min(job.paper.width, job.paper.height), tall = Math.max(job.paper.width, job.paper.height);
            const same = papers.find(each => Math.abs(each.width - wide) < 1.5 && Math.abs(each.height - tall) < 1.5);
            if (same)
                paper = same.key;
            landscape = job.paper.width > job.paper.height;
        }
        if (job && job.initialOptions) {
            appOptions = Object.assign({}, job.initialOptions);
            if (typeof job.initialOptions.printHeaderFooter === "boolean")
                printHeaderFooter = job.initialOptions.printHeaderFooter;
        }
        make();
        toPage = pageCount;
        Cups.look();
        Qt.callLater(() => copiesField.focusAndSelect());
    }
    Component.onCompleted: Qt.callLater(() => copiesField.focusAndSelect())
    function send() {
        if (!able || !job)
            return;
        trouble = "";
        sending = true;
        kept.lastUsedJson = JSON.stringify({
            copies: copies,
            colored: colored,
            sides: sides,
            pagesPerSheet: pagesPerSheet,
            scalePercent: scalePercent,
            printHeaderFooter: printHeaderFooter,
            landscape: landscape,
        });
        const options = { copies: copies, paper: paper, scale: scalePercent, headerFooter: printHeaderFooter };
        if (can.color)
            options.color = colored;
        if (can.duplex)
            options.sides = sides;
        if (pageMode === "selection" && selectedPages.length > 0) {
            options.pageRanges = formatPageRanges(selectedPages);
        } else if (pageMode === "range") {
            options.from = fromPage;
            options.to = toPage;
        }
        if (pagesPerSheet > 1)
            options.numberUp = pagesPerSheet;
        // A PDF of the app's own isn't made for the paper.
        if (!job.make) {
            options.fit = true;
            options.landscape = landscape;
        }
        Cups.send(printer, file, job.title ?? qsTr("Untitled"), options);
    }
    function savePdf() {
        if (job && job.save && !job.accessory && !printHeaderFooter && scalePercent === 100) {
            const save = job.save;
            close();
            save();
            return;
        }
        if (pageCount <= 0)
            return;
        const title = job?.title ?? qsTr("Untitled");
        universalPdfSave.folder = Cups.defaultPdfFolder();
        universalPdfSave.currentFile = Cups.defaultPdfTarget(title);
        universalPdfSave.open();
    }

    Platform.FileDialog {
        id: universalPdfSave
        title: qsTr("Save as PDF")
        fileMode: Platform.FileDialog.SaveFile
        nameFilters: [qsTr("PDF Documents (*.pdf)")]
        onAccepted: {
            if (Cups.savePdf(panel.file, file, panel.job?.title ?? qsTr("Untitled"), { scale: panel.scalePercent, headerFooter: panel.printHeaderFooter }))
                panel.close();
            else
                panel.trouble = qsTr("The PDF could not be saved.");
        }
    }

    Connections {
        target: Cups
        function onChanged() {
            // The one chosen last time if it is still there, else the
            // system's, else the first.
            const all = panel.printers;
            if (all.some(each => each.name === panel.printer))
                return;
            const next = all.find(each => each.name === kept.printer) ?? all.find(each => each.isDefault) ?? all[0];
            panel.printer = next?.name ?? "";
            if (panel.printer !== "")
                Cups.ask(panel.printer);
        }
        function onTold(printer, papers, usual, can) {
            if (printer !== panel.printer || !can)
                return;
            panel.can = { duplex: can.duplex === true, color: can.color === true };
            panel.colored = can.colorOn !== false;
            panel.sides = can.duplex === true ? kept.sides : "one-sided";
            // Cups.told emits QVariantList, which is not a JS Array in Qt V4
            // (Array.isArray returns false); normalize any array-like sequence
            // and never wipe the fallback paper list to [].
            const nextPapers = (papers && typeof papers.length === "number") ? Array.from(papers) : [];
            if (nextPapers.length > 0)
                panel.papers = nextPapers;
            if (!panel.papers.some(each => each.key === panel.paper)) {
                panel.paper = panel.papers.some(each => each.key === kept.paper) ? kept.paper : (panel.papers.some(each => each.key === usual) ? usual : (panel.papers[0]?.key ?? ""));
                panel.make();
            }
        }
        function onSent(ok, why) {
            panel.sending = false;
            if (ok)
                panel.close();
            else
                panel.trouble = why !== "" ? why : qsTr("The document could not be printed.");
        }
    }

    title: qsTr("Print")
    flags: Qt.Dialog | Qt.FramelessWindowHint
    modality: Qt.WindowModal
    width: 780
    height: 536
    minimumWidth: 780
    maximumWidth: 780
    minimumHeight: 536
    maximumHeight: 536
    color: "transparent"

    // A printer added while the panel is up (in Settings, say) is there
    // when the panel is come back to.
    onActiveChanged: if (active) { menusOpen = 0; Cups.look(); }

    property bool shaded: false
    onVisibleChanged: {
        if (visible && !shaded) {
            shaded = true;
            Cups.shade(panel, 20);
        }
        if (!visible) {
            Cups.close(shown.id);
            if (job && job.make)
                Cups.discard(file);
        }
    }

    // ⌘W is the document's Close, and the panel belongs to its window: it
    // is claimed here before shortcuts are looked at (as ColorPanel.qml),
    // and does nothing, as on a Mac with a sheet up.
    function claims(event) {
        return (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))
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
            send();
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

    // The up-and-down chevron on a disc, at a row's right end.
    component Chevrons: Rectangle {
        width: 20
        height: 20
        radius: 10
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
                PathSvg { path: "M3.4 4.8L6 2.2l2.6 2.6M3.4 7.2L6 9.8l2.6-2.6" }
            }
        }
    }

    // A row's choice: what is chosen, written up to the chevrons, and the
    // menu under them. `items`: [{ text, value }] (no value: a separator;
    // `act`: something done, not chosen).
    component Chooser: Item {
        id: chooser
        property var items: []
        property var current
        property string text
        property string note
        property bool warns: false
        property string name
        signal chosen(var value)

        height: 26
        width: said.implicitWidth + (noted.visible ? noted.implicitWidth + 7 : 0) + (warning.visible ? 21 : 0) + 12 + 20
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: name
        Accessible.description: text
        Keys.onSpacePressed: menu.open(under)

        Shape {
            id: warning
            visible: chooser.warns
            anchors.left: parent.left
            y: 5
            width: 16
            height: 16
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: panel.ink
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: "M8 1.6c.6 0 1.1.3 1.4.9l5.4 9.9c.6 1.1-.2 2.4-1.4 2.4H2.6c-1.2 0-2-1.3-1.4-2.4l5.4-9.9c.3-.6.8-.9 1.4-.9zM7.2 5.6v4.2h1.6V5.600zM8 11a1 1 0 1 0 0 2a1 1 0 1 0 0-2z" }
            }
        }
        Words {
            id: said
            anchors.left: parent.left
            anchors.leftMargin: warning.visible ? 21 : 0
            anchors.verticalCenter: parent.verticalCenter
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
        Chevrons {
            anchors.right: parent.right
            y: 3
        }
        Item {
            id: under
            anchors.right: parent.right
            anchors.rightMargin: 19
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

    // A field for a number, 60 by 24, its figures against the right.
    component Figure: Rectangle {
        id: number
        property int value: 1
        property int least: 1
        property int most: 999
        property string name
        signal entered(int value)

        width: 62
        height: 24
        radius: 6
        color: panel.field
        border.width: 1
        border.color: panel.fieldRim
        Rectangle {
            visible: input.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 8.5
            color: "transparent"
            border.width: 2.5
            border.color: panel.focusRing
        }
        opacity: enabled ? 1 : 0.5
        Accessible.role: Accessible.EditableText
        Accessible.name: name
        onValueChanged: if (!input.activeFocus || parseInt(input.text, 10) !== value) input.text = String(value)
        Component.onCompleted: input.text = String(value)

        function focusAndSelect() {
            input.forceActiveFocus();
            input.selectAll();
        }
        function take() {
            const typed = parseInt(input.text, 10);
            const to = isNaN(typed) ? value : Math.max(least, Math.min(most, typed));
            input.text = String(to);
            if (to !== value)
                entered(to);
        }
        TextInput {
            id: input
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            horizontalAlignment: TextInput.AlignRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, panel.dark)
            color: panel.ink
            selectionColor: Theme.accentName === "blue" ? (panel.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: panel.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            maximumLength: 4
            validator: IntValidator { bottom: 1; top: 9999 }
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: number.name
            onActiveFocusChanged: {
                if (activeFocus)
                    selectAll();
                else
                    number.take();
            }
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                    number.take();
                panel.typed(event);
            }
            Keys.onUpPressed: { number.take(); if (number.value < number.most) number.entered(number.value + 1); }
            Keys.onDownPressed: { number.take(); if (number.value > number.least) number.entered(number.value - 1); }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        mouse.accepted = true;
                        input.forceActiveFocus();
                        numCtxMenu.open();
                    }
                }
            }
            Platform.Menu {
                id: numCtxMenu
                onAboutToShow: panel.menusOpen += 1
                onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
            }
        }
    }

    // A push button, 26 tall full-pill (macOS 26 Liquid Glass); the one Return
    // presses takes the accent color while the panel is in front.
    component Push: Rectangle {
        id: button
        property string text
        property bool primary: false
        signal pressed()

        width: 70
        height: 24
        radius: 6
        readonly property bool lit: primary && enabled && panel.looksActive
        color: lit ? Theme.accent.bg : enabled ? panel.push : panel.pushOff
        border.width: 0
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        Keys.onSpacePressed: pressed()
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: area.pressed
            color: panel.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
        }
        Words {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: button.text
            font.weight: 500
            color: button.lit ? Theme.accent.fg : panel.ink
            opacity: button.enabled ? 1 : 0.35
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
        radius: 20
        color: panel.ground
        border.width: 0

        FocusScope {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
            Keys.onPressed: (event) => panel.typed(event)

            // The pages.
            Rectangle {
                id: previewSide
                anchors.left: parent.left
                y: 0
                width: 247
                height: parent.height
                topLeftRadius: Theme.isRtl ? 0 : 20
                bottomLeftRadius: Theme.isRtl ? 0 : 20
                topRightRadius: Theme.isRtl ? 20 : 0
                bottomRightRadius: Theme.isRtl ? 20 : 0
                color: panel.side

                Flickable {
                    id: sheets
                    anchors.fill: parent
                    anchors.topMargin: 1
                    anchors.bottomMargin: 1
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    contentHeight: stack.height + 20
                    Accessible.role: Accessible.List
                    Accessible.name: qsTr("Pages")
                    Controls.ScrollBar.vertical: Controls.ScrollBar {
                        id: bar
                        width: 15
                        policy: sheets.contentHeight > sheets.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AlwaysOff
                        contentItem: Rectangle {
                            implicitWidth: 11
                            radius: 5.5
                            color: panel.thumb
                            opacity: bar.pressed ? 1 : 0.8
                        }
                    }
                    Column {
                        id: stack
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 8
                        spacing: 10
                        Repeater {
                            model: panel.pageCount
                            delegate: Rectangle {
                                id: leaf
                                required property int index
                                // The paper, the way up it is; the page on
                                // it, which is the paper when the PDF was
                                // made for it.
                                readonly property real paperWidth: Math.max(1, panel.landscape ? (panel.sheet?.height ?? 792) : (panel.sheet?.width ?? 612))
                                readonly property real paperHeight: Math.max(1, panel.landscape ? (panel.sheet?.width ?? 612) : (panel.sheet?.height ?? 792))
                                readonly property var page: panel.shown.pages[index] ?? { width: 1, height: 1 }
                                readonly property real fit: Math.min(width / Math.max(1, page.width), height / Math.max(1, page.height))
                                readonly property bool prints: panel.pageMode === "all"
                                    || (panel.pageMode === "range" && index + 1 >= panel.fromPage && index + 1 <= panel.toPage)
                                    || (panel.pageMode === "selection" && panel.selectedPages.indexOf(index + 1) >= 0)
                                width: 207
                                height: Math.round(207 * paperHeight / paperWidth)
                                color: "#ffffff"
                                clip: true
                                Accessible.role: Accessible.ListItem
                                Accessible.name: qsTr("Page %1 of %2").arg(index + 1).arg(panel.pageCount)

                                Image {
                                    anchors.centerIn: parent
                                    width: Math.round(leaf.page.width * leaf.fit * panel.scalePercent / 100)
                                    height: Math.round(leaf.page.height * leaf.fit * panel.scalePercent / 100)
                                    sourceSize: Qt.size(Math.max(64, Math.min(1200, width * 2)), Math.max(64, Math.min(1200, height * 2)))
                                    asynchronous: true
                                    cache: false
                                    source: panel.shown.id !== "" ? "image://printing/" + panel.shown.id + "/" + leaf.index : ""
                                }
                                // Live preview of macOS Print Headers and Footers.
                                Item {
                                    anchors.fill: parent
                                    visible: panel.printHeaderFooter
                                    Text {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 8
                                        y: 5
                                        width: parent.width * 0.56
                                        horizontalAlignment: Text.AlignLeft
                                        elide: Text.ElideRight
                                        text: panel.job?.title ?? qsTr("Untitled")
                                        textFormat: Text.PlainText
                                        font.family: Theme.uiFont
                                        font.pixelSize: 6
                                        color: "#666666"
                                    }
                                    Text {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 8
                                        y: 5
                                        text: Qt.formatDate(new Date(), "yyyy-MM-dd")
                                        font.family: Theme.uiFont
                                        font.pixelSize: 6
                                        color: "#666666"
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 5
                                        text: qsTr("Page %1 of %2").arg(leaf.index + 1).arg(panel.pageCount)
                                        font.family: Theme.uiFont
                                        font.pixelSize: 6
                                        color: "#666666"
                                    }
                                }
                                // A page left out of the range.
                                Rectangle {
                                    anchors.fill: parent
                                    visible: !leaf.prints
                                    color: panel.side
                                    opacity: 0.6
                                }
                                // Accent selection ring when picked via sidebar page selection.
                                Rectangle {
                                    anchors.fill: parent
                                    visible: panel.pageMode === "selection" && leaf.prints
                                    color: "transparent"
                                    border.width: 2
                                    border.color: Theme.accent.bg
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: panel.toggleSelectedPage(leaf.index + 1)
                                }
                                Rectangle {
                                    visible: leaf.height >= 60
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: parent.height - 14 - height
                                    width: which.implicitWidth + 28
                                    height: 30
                                    radius: 15
                                    color: "#eeeceb"
                                    opacity: leaf.prints ? 1 : 0.5
                                    Words {
                                        id: which
                                        anchors.centerIn: parent
                                        text: qsTr("Page %1 of %2").arg(leaf.index + 1).arg(panel.pageCount)
                                        font.weight: 500
                                        color: "#000000"
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Rectangle {
                anchors.left: previewSide.right
                y: 0.5
                width: 1
                height: parent.height - 1
                color: panel.sideDivider
            }

            // Card 1: Pinned Printer & Presets header card (macOS 27.3: x=267..759.5, width=493, above scrolling form).
            Rectangle {
                id: printerCard
                readonly property var activePrinterObj: panel.printers.find(each => each.name === panel.printer) ?? null
                readonly property var supplyMarkers: (activePrinterObj && Array.isArray(activePrinterObj.markers)) ? activePrinterObj.markers : []
                readonly property bool hasSupplies: supplyMarkers.length > 0
                anchors.left: previewSide.right
                anchors.leftMargin: 20
                y: 20
                width: 493
                height: hasSupplies ? 135 : 91
                radius: 12
                color: panel.box
                border.width: 1
                border.color: panel.boxRim

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 24.5 - height / 2; text: qsTr("Printer") }
                Chooser {
                    anchors.right: parent.right
                    anchors.rightMargin: 16.5
                    y: 11.5
                    name: qsTr("Printer")
                    warns: panel.printer === ""
                    text: panel.printer === "" ? (Cups.looked ? qsTr("No Printer Selected") : qsTr("Looking for Printers…")) : panel.printerTitle
                    current: panel.printer
                    items: panel.printers.map(each => ({ text: each.title, value: each.name }))
                        .concat(panel.printers.length > 0 ? [{}] : [], [{ text: qsTr("Printers && Scanners Settings…"), act: () => Cups.settings() }])
                    onChosen: (value) => panel.choosePrinter(value)
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 13; anchors.right: parent.right; anchors.rightMargin: 13; y: 44.5; height: 1; color: panel.rule }

                Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 67.5 - height / 2; text: qsTr("Presets") }
                Chooser {
                    anchors.right: parent.right
                    anchors.rightMargin: 16.5
                    y: 54.5
                    name: qsTr("Presets")
                    readonly property var presetItems: {
                        const base = [
                            { text: qsTr("Default Settings"), value: "default" },
                            { text: qsTr("Last Used Settings"), value: "last" },
                            {},
                            { text: qsTr("Black & White — Draft"), value: "bw" },
                            { text: qsTr("2 Pages per Sheet"), value: "2up" },
                        ];
                        const custom = panel.savedPresets.map(p => ({ text: p.name, value: p.id }));
                        return base
                            .concat(custom.length > 0 ? [{}] : [], custom)
                            .concat([{}, { text: qsTr("Save Current Settings as Preset…"), act: () => panel.saveCurrentAsPreset() }]);
                    }
                    text: presetItems.find(each => each.value === panel.preset)?.text ?? qsTr("Default Settings")
                    current: panel.preset
                    items: presetItems
                    onChosen: (value) => panel.applyPreset(value)
                }
                Rectangle {
                    visible: printerCard.hasSupplies
                    anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: 90.5; height: 1; color: panel.rule
                }
                Words {
                    visible: printerCard.hasSupplies
                    anchors.left: parent.left; anchors.leftMargin: 12; y: 112.5 - height / 2; text: qsTr("Supply Levels")
                }
                Row {
                    visible: printerCard.hasSupplies
                    anchors { right: parent.right; rightMargin: 12 }
                    y: 99
                    height: 28
                    spacing: 10
                    Repeater {
                        model: printerCard.supplyMarkers
                        Column {
                            required property var modelData
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(54, Math.max(36, Math.floor(260 / Math.max(1, printerCard.supplyMarkers.length)) - 8))
                            spacing: 3
                            Rectangle {
                                width: parent.width
                                height: 6
                                radius: 3
                                color: panel.dark ? "#3a3938" : "#e5e5ea"
                                Rectangle {
                                    width: Math.max(2, Math.round(parent.width * Math.max(0, Math.min(100, modelData.level)) / 100))
                                    height: parent.height
                                    radius: 3
                                    color: modelData.level <= 15 ? "#ff3b30" : modelData.color
                                }
                            }
                            Words {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData.level + "%"
                                font.pixelSize: 10
                                color: modelData.level <= 15 ? "#ff3b30" : panel.quiet
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            // Full-width hairline separating pinned Printer/Presets header from scrollable Copies form.
            Rectangle {
                anchors.left: previewSide.right
                anchors.leftMargin: 1
                anchors.right: parent.right
                y: rightForm.y
                height: 0.5
                color: panel.dark ? "#474443" : "#dedede"
            }

            // Scrollable right form (macOS 27.3 NSPrintPanel: below pinned Printer/Presets card, down to footer).
            Flickable {
                id: rightForm
                objectName: "printRightForm"
                anchors.left: previewSide.right
                anchors.leftMargin: 1
                anchors.right: parent.right
                y: printerCard.y + printerCard.height + 12
                height: 472 - y
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: rightCol.implicitHeight + 24

                Controls.ScrollBar.vertical: Controls.ScrollBar {
                    id: rightBar
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: 4
                    width: 11
                    height: parent.height - 8
                    policy: Controls.ScrollBar.AlwaysOn
                    contentItem: Rectangle {
                        implicitWidth: 11
                        radius: 5.5
                        color: panel.dark ? "#545250" : "#d8d8d8"
                        opacity: rightBar.pressed ? 0.9 : 0.65
                    }
                }

                Column {
                    id: rightCol
                    anchors.left: parent.left
                    anchors.leftMargin: 19
                    y: 0
                    width: 476
                    spacing: 12

                    // Card 2: Copies, Pages, optional Color/Double-sided, Paper Size & Orientation (macOS 27.3 unified 267 pt card).
                    Rectangle {
                        width: parent.width
                        height: 267 + panel.grown
                        radius: 12
                        color: panel.box
                        border.width: 1
                        border.color: panel.boxRim

                        Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 24.5 - height / 2; text: qsTr("Copies") }
                        Figure {
                            id: copiesField
                            anchors.left: parent.left
                            anchors.leftMargin: 375
                            y: 11.5
                            width: 61
                            name: qsTr("Copies")
                            value: panel.copies
                            onEntered: (value) => panel.copies = value
                        }
                        // Up and down, a half each.
                        Item {
                            anchors.left: parent.left
                            anchors.leftMargin: 443
                            y: 10.5
                            width: 20
                            height: 24
                            Accessible.role: Accessible.SpinBox
                            Accessible.name: qsTr("Copies")
                            Rectangle { anchors.fill: parent; radius: 6; color: panel.knobLow; border.width: panel.dark ? 0 : 0.5; border.color: panel.fieldRim }
                            Rectangle { width: parent.width; height: 12; topLeftRadius: 6; topRightRadius: 6; color: panel.knob; visible: panel.dark }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 2; anchors.right: parent.right; anchors.rightMargin: 2; y: 11.5; height: 1; color: panel.dark ? "#545251" : "#cccccc" }
                            Shape {
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: panel.copies >= 999 ? (panel.dark ? "#666361" : "#c4c4c4") : (panel.dark ? "#d4d2d0" : "#3a3a3a")
                                    strokeWidth: 1.6
                                    fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: "M6.2 8.2l3.8-3.4L13.8 8.2" }
                                }
                                ShapePath {
                                    strokeColor: panel.copies <= 1 ? (panel.dark ? "#666361" : "#c4c4c4") : (panel.dark ? "#d4d2d0" : "#3a3a3a")
                                    strokeWidth: 1.6
                                    fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: "M6.2 15.8l3.8 3.4L13.8 15.8" }
                                }
                            }
                            MouseArea { width: parent.width; height: 12; onClicked: if (panel.copies < 999) panel.copies += 1 }
                            MouseArea { y: 12; width: parent.width; height: 12; onClicked: if (panel.copies > 1) panel.copies -= 1 }
                        }
                        Rectangle { anchors.left: parent.left; anchors.leftMargin: 13; anchors.right: parent.right; anchors.rightMargin: 13; y: 44.5; height: 1; color: panel.rule }

                        Words { anchors.left: parent.left; anchors.leftMargin: 13; y: 64.5 - height / 2; text: qsTr("Pages") }
                        PrefRadio {
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            y: 80
                            dark: panel.dark
                            front: panel.looksActive
                            text: panel.pageCount > 1 ? qsTr("All %1 Pages").arg(panel.pageCount) : qsTr("All Pages")
                            chosen: panel.pageMode === "all"
                            onPicked: { panel.pageMode = "all"; panel.fromPage = 1; panel.toPage = panel.pageCount; }
                        }
                        PrefRadio {
                            id: rangeRadio
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            y: 108.5
                            dark: panel.dark
                            front: panel.looksActive
                            text: qsTr("Range from")
                            chosen: panel.pageMode === "range"
                            onPicked: panel.pageMode = "range"
                        }
                        Figure {
                            id: fromFigure
                            anchors.left: parent.left
                            anchors.leftMargin: Math.max(112, Math.ceil(13 + rangeRadio.implicitWidth + 8))
                            y: 104
                            name: qsTr("From page")
                            most: Math.max(1, panel.pageCount)
                            value: panel.fromPage
                            onEntered: (value) => {
                                panel.pageMode = "range";
                                panel.fromPage = value;
                                if (panel.toPage < value)
                                    panel.toPage = value;
                            }
                        }
                        Words { id: toLabel; anchors.left: fromFigure.right; anchors.leftMargin: 7; y: 116 - height / 2; text: qsTr("to") }
                        Figure {
                            anchors.left: toLabel.right
                            anchors.leftMargin: 7
                            y: 104
                            name: qsTr("To page")
                            most: Math.max(1, panel.pageCount)
                            value: panel.toPage
                            onEntered: (value) => {
                                panel.pageMode = "range";
                                panel.toPage = value;
                                if (panel.fromPage > value)
                                    panel.fromPage = value;
                            }
                        }
                        PrefRadio {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            y: 135
                            dark: panel.dark
                            front: panel.looksActive
                            text: qsTr("Selection")
                            chosen: panel.pageMode === "selection"
                            enabled: panel.pageCount > 1 || panel.selectedPages.length > 0
                            opacity: enabled ? 1 : 0.9
                            onPicked: panel.pageMode = "selection"
                        }
                        Words {
                            anchors.left: parent.left
                            anchors.leftMargin: 34.5
                            y: 155
                            text: qsTr("Select pages from the sidebar")
                            font.pixelSize: 11
                            color: panel.quiet
                        }

                        Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: 177.5; height: 1; color: panel.rule }

                        Item {
                            visible: panel.can.color
                            y: 178
                            width: parent.width
                            height: panel.row
                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 22.5 - height / 2; text: qsTr("Print in Color") }
                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 14.5
                                width: 36
                                height: 16
                                radius: 8
                                color: !panel.colored ? (panel.dark ? "#4a4a49" : "#e1e1e1") : panel.active ? Theme.accent.bg : (panel.dark ? "#565654" : "#cbcbcb")
                                activeFocusOnTab: true
                                Accessible.role: Accessible.CheckBox
                                Accessible.name: qsTr("Print in Color")
                                Accessible.checkable: true
                                Accessible.checked: panel.colored
                                Keys.onSpacePressed: panel.colored = !panel.colored
                                Item {
                                    anchors.fill: parent
                                    LayoutMirroring.enabled: false
                                    Rectangle {
                                        x: panel.colored ? parent.width - width - 2 : 2
                                        y: 2
                                        width: 20
                                        height: 12
                                        radius: 6
                                        color: panel.dark ? "#e9e9e9" : "#ffffff"
                                        Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea { anchors.fill: parent; onClicked: panel.colored = !panel.colored }
                            }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: parent.height; height: 1; color: panel.rule }
                        }
                        Item {
                            visible: panel.can.duplex
                            y: 178 + (panel.can.color ? panel.row : 0)
                            width: parent.width
                            height: panel.row
                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 22.5 - height / 2; text: qsTr("Double-sided") }
                            Chooser {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 9.5
                                name: qsTr("Double-sided")
                                readonly property var ways: [
                                    { text: qsTr("Off"), value: "one-sided" },
                                    { text: qsTr("On"), value: "two-sided-long-edge" },
                                    { text: qsTr("On (Short Edge)"), value: "two-sided-short-edge" },
                                ]
                                text: ways.find(each => each.value === panel.sides)?.text ?? qsTr("Off")
                                current: panel.sides
                                items: ways
                                onChosen: (value) => {
                                    panel.sides = value;
                                    kept.sides = value;
                                }
                            }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: parent.height; height: 1; color: panel.rule }
                        }

                        Item {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            y: 178 + panel.grown
                            height: 89
                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 22 - height / 2; text: qsTr("Paper Size") }
                            Chooser {
                                anchors.right: parent.right
                                anchors.rightMargin: 16.5
                                y: 9
                                name: qsTr("Paper Size")
                                text: panel.sheet?.name ?? ""
                                note: panel.sheet?.note ?? ""
                                current: panel.paper
                                items: panel.papers.map(each => ({ text: each.name, value: each.key }))
                                onChosen: (value) => panel.choosePaper(value)
                            }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: 43; height: 1; color: panel.rule }

                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 66.5 - height / 2; text: qsTr("Orientation") }
                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 16.5
                                y: 58.5
                                spacing: 12
                                PrefRadio {
                                    id: portrait
                                    dark: panel.dark
                                    front: panel.looksActive
                                    chosen: !panel.landscape
                                    onPicked: panel.turn(false)
                                    Accessible.name: qsTr("Portrait")
                                    implicitWidth: 16 + 6.5 + 18 + 5 + upright.implicitWidth
                                    Upright { anchors.left: parent.left; anchors.leftMargin: 22.5; y: 1 }
                                    Words { id: upright; anchors.left: parent.left; anchors.leftMargin: 45.5; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Portrait") }
                                }
                                PrefRadio {
                                    dark: panel.dark
                                    front: panel.looksActive
                                    chosen: panel.landscape
                                    onPicked: panel.turn(true)
                                    Accessible.name: qsTr("Landscape")
                                    implicitWidth: 16 + 6.5 + 18 + 5 + sideways.implicitWidth
                                    Upright { anchors.left: parent.left; anchors.leftMargin: 22.5; y: 1; sideways: true }
                                    Words { id: sideways; anchors.left: parent.left; anchors.leftMargin: 45.5; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Landscape") }
                                }
                            }
                        }
                    }

                    // Collapsible > Layout section (macOS 27.3: sits below Paper Size & Orientation card).
                    Item {
                        width: parent.width
                        height: 46 + (panel.layoutOpen ? 142 : 0)

                        Item {
                            width: parent.width
                            height: 44
                            Shape {
                                id: layoutDisclosure
                                anchors.left: parent.left
                                anchors.leftMargin: 4
                                y: 11
                                width: 8
                                height: 10
                                rotation: panel.layoutOpen ? 90 : 0
                                transformOrigin: Item.Center
                                transform: Scale { origin.x: layoutDisclosure.width / 2; xScale: (!panel.layoutOpen && Theme.isRtl) ? -1 : 1 }
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: panel.quiet
                                    strokeWidth: 1.5
                                    fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: "M2 1.5L6.2 5 2 8.5" }
                                }
                            }
                            Words {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                y: 8
                                text: qsTr("Layout")
                                font.weight: Font.Medium
                            }
                            Words {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                y: 25
                                visible: !panel.layoutOpen
                                text: (panel.pagesPerSheet === 1 ? qsTr("1 page per sheet") : qsTr("%1 pages per sheet").arg(panel.pagesPerSheet))
                                    + (panel.scalePercent !== 100 ? " · " + panel.scalePercent + "%" : "")
                                    + (panel.printHeaderFooter ? " · " + qsTr("Header & footer") : "")
                                px: 11
                                color: panel.quiet
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: panel.layoutOpen = !panel.layoutOpen
                            }
                        }

                        Rectangle {
                            visible: panel.layoutOpen
                            y: 44
                            width: parent.width
                            height: 135.5
                            radius: 12
                            color: panel.box
                            border.width: 1
                            border.color: panel.boxRim

                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 22.5 - height / 2; text: qsTr("Pages per Sheet") }
                            Chooser {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 9.5
                                name: qsTr("Pages per Sheet")
                                text: String(panel.pagesPerSheet)
                                current: panel.pagesPerSheet
                                items: [1, 2, 4, 6, 9, 16].map(n => ({ text: String(n), value: n }))
                                onChosen: (value) => panel.pagesPerSheet = value
                            }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: 44.5; height: 1; color: panel.rule }

                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 67.5 - height / 2; text: qsTr("Scale") }
                            Figure {
                                anchors.right: parent.right
                                anchors.rightMargin: 28
                                y: 55.5
                                name: qsTr("Scale")
                                least: 25
                                most: 400
                                value: panel.scalePercent
                                onEntered: (value) => panel.scalePercent = value
                            }
                            Words {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 67.5 - height / 2
                                text: "%"
                                color: panel.quiet
                            }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; y: 89.5; height: 1; color: panel.rule }

                            Words { anchors.left: parent.left; anchors.leftMargin: 12; y: 112.5 - height / 2; text: qsTr("Print Headers and Footers") }
                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 104.5
                                width: 36
                                height: 16
                                radius: 8
                                color: !panel.printHeaderFooter ? (panel.dark ? "#4a4a49" : "#e1e1e1") : panel.active ? Theme.accent.bg : (panel.dark ? "#565654" : "#cbcbcb")
                                activeFocusOnTab: true
                                Accessible.role: Accessible.CheckBox
                                Accessible.name: qsTr("Print Headers and Footers")
                                Accessible.checkable: true
                                Accessible.checked: panel.printHeaderFooter
                                Keys.onSpacePressed: panel.printHeaderFooter = !panel.printHeaderFooter
                                Item {
                                    anchors.fill: parent
                                    LayoutMirroring.enabled: false
                                    Rectangle {
                                        x: panel.printHeaderFooter ? parent.width - width - 2 : 2
                                        y: 2
                                        width: 20
                                        height: 12
                                        radius: 6
                                        color: panel.dark ? "#e9e9e9" : "#ffffff"
                                        Behavior on x { NumberAnimation { duration: Theme.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }
                                    }
                                }
                                MouseArea { anchors.fill: parent; onClicked: panel.printHeaderFooter = !panel.printHeaderFooter }
                            }
                        }
                    }

                    // Optional App-specific Print Accessory section (e.g. Notes PrintAccessoryView)
                    Item {
                        objectName: "printAppOptionsSection"
                        visible: panel.job !== null && panel.job.accessory !== undefined && panel.job.accessory !== null
                        width: parent.width
                        height: visible ? (panel.appOptionsOpen ? (44 + Math.max(49, appAccessoryLoader.implicitHeight + 16)) : 44) : 0

                        Item {
                            width: parent.width
                            height: 40
                            Shape {
                                id: appOptDisclosure
                                anchors.left: parent.left
                                anchors.leftMargin: 4
                                y: 11
                                width: 8
                                height: 10
                                rotation: panel.appOptionsOpen ? 90 : 0
                                transformOrigin: Item.Center
                                transform: Scale { origin.x: appOptDisclosure.width / 2; xScale: (!panel.appOptionsOpen && Theme.isRtl) ? -1 : 1 }
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    strokeColor: panel.quiet
                                    strokeWidth: 1.5
                                    fillColor: "transparent"
                                    capStyle: ShapePath.RoundCap
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: "M2 1.5L6.2 5 2 8.5" }
                                }
                            }
                            Words {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                y: 8
                                text: (panel.job && panel.job.accessoryTitle) ? String(panel.job.accessoryTitle) : qsTr("Options")
                                font.weight: Font.Medium
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: panel.appOptionsOpen = !panel.appOptionsOpen
                            }
                        }

                        Rectangle {
                            visible: panel.appOptionsOpen
                            y: 44
                            width: parent.width
                            height: Math.max(49, appAccessoryLoader.implicitHeight + 16)
                            radius: 12
                            color: panel.box
                            border.width: 1
                            border.color: panel.boxRim

                            Loader {
                                id: appAccessoryLoader
                                objectName: "printAppAccessoryLoader"
                                anchors.left: parent.left
                                anchors.leftMargin: 12
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 8
                                sourceComponent: (panel.job && panel.job.accessory) ? panel.job.accessory : null
                                onLoaded: {
                                    if (item && item.hasOwnProperty("printPanel"))
                                        item.printPanel = panel;
                                }
                            }
                        }
                    }
                }
            }

            // Soft footer feather (macOS 27.3 fades scrolling content cleanly into the footer with no harsh rule).
            Rectangle {
                anchors.left: previewSide.right
                anchors.leftMargin: 1
                anchors.right: parent.right
                y: 454
                height: 22
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: panel.ground }
                }
            }

            // Circular "?" help button (macOS 27.3 Print sheet footer).
            Rectangle {
                id: helpBtn
                anchors.left: previewSide.right
                anchors.leftMargin: 20
                y: 492
                width: 24
                height: 24
                radius: 12
                color: helpMa.pressed ? (panel.dark ? "#524e4b" : "#dfdfdf") : panel.push
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Print Help")
                Words {
                    anchors.centerIn: parent
                    text: "?"
                    px: 14
                    font.weight: 500
                }
                MouseArea {
                    id: helpMa
                    anchors.fill: parent
                    onClicked: panel.trouble = (panel.trouble === "" ? qsTr("Choose a printer, pages, or PDF ▾ to save as PDF.") : "")
                }
            }

            // PDF: Save as PDF (app's own Export or universal Print-to-PDF),
            // and under the chevron Preview, Desktop, Mail, and Web Receipts.
            Rectangle {
                id: pdf
                visible: panel.job !== null && panel.job.pdf !== false && (panel.job.save !== undefined || panel.job.make !== undefined || panel.job.file !== undefined)
                anchors.left: previewSide.right
                anchors.leftMargin: 56
                y: 492
                width: 66
                height: 24
                radius: 6
                color: panel.push
                border.width: 0
                Accessible.role: Accessible.ButtonMenu
                Accessible.name: qsTr("PDF")
                Words { anchors.left: parent.left; width: 45; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "PDF"; font.weight: 500 }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 45; y: 3; width: 0.5; height: 18; color: panel.dark ? "#656360" : "#cfcfcf" }
                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 49
                    y: 6
                    width: 12
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: panel.ink
                        strokeWidth: 1.35
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M2.800 4.600L6 7.700l3.200-3.100" }
                    }
                }
                Item { id: underPdf; y: parent.height + 3; width: 1; height: 1 }
                MouseArea {
                    anchors.left: parent.left
                    width: 45
                    height: parent.height
                    onClicked: panel.savePdf()
                }
                MouseArea { anchors.right: parent.right; width: 20; height: parent.height; onClicked: pdfMenu.open(underPdf) }
                Platform.Menu {
                    id: pdfMenu
                    onAboutToShow: panel.menusOpen++
                    onAboutToHide: panel.menusOpen = Math.max(0, panel.menusOpen - 1)
                    Platform.MenuItem {
                        text: qsTr("Open in Preview")
                        visible: panel.job !== null && (panel.job.make !== undefined || panel.job.file !== undefined)
                        enabled: panel.pageCount > 0
                        onTriggered: {
                            Cups.preview(panel.file, panel.job.title ?? "Untitled", { scale: panel.scalePercent, headerFooter: panel.printHeaderFooter });
                            panel.close();
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Save as PDF…")
                        enabled: (panel.job !== null && panel.job.save !== undefined) || panel.pageCount > 0
                        onTriggered: panel.savePdf()
                    }
                    Platform.MenuItem {
                        text: qsTr("Save PDF to Desktop")
                        enabled: panel.pageCount > 0
                        onTriggered: {
                            if (Cups.savePdfToDesktop(panel.file, panel.job?.title ?? "Untitled", { scale: panel.scalePercent, headerFooter: panel.printHeaderFooter }))
                                panel.close();
                            else
                                panel.trouble = qsTr("The PDF could not be saved.");
                        }
                    }
                    Platform.MenuSeparator {
                        visible: panel.pageCount > 0
                    }
                    Platform.MenuItem {
                        text: qsTr("Send in Mail")
                        enabled: panel.pageCount > 0
                        onTriggered: {
                            Cups.mailPdf(panel.file, panel.job?.title ?? "Untitled", { scale: panel.scalePercent, headerFooter: panel.printHeaderFooter });
                            panel.close();
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Save PDF to Web Receipts")
                        enabled: panel.pageCount > 0
                        onTriggered: {
                            if (Cups.saveWebReceipt(panel.file, panel.job?.title ?? "Untitled", { scale: panel.scalePercent, headerFooter: panel.printHeaderFooter }))
                                panel.close();
                        }
                    }
                }
            }
            // What went wrong, if something did.
            Words {
                anchors.left: previewSide.right
                anchors.leftMargin: 129
                width: 224
                y: 504 - height / 2
                horizontalAlignment: Text.AlignLeft
                visible: text !== ""
                text: panel.sending ? qsTr("Sending to the printer…") : panel.trouble
                font.pixelSize: 11
                color: panel.quiet
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Push {
                anchors.left: previewSide.right
                anchors.leftMargin: 361
                y: 492
                text: qsTr("Cancel")
                onPressed: panel.close()
            }
            Push {
                anchors.left: previewSide.right
                anchors.leftMargin: 443
                y: 492
                text: qsTr("Print")
                primary: true
                enabled: panel.able
                onPressed: panel.send()
            }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
