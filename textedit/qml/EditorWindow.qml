import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor
import "rtf.mjs" as Rtf
import "docx.mjs" as Docx
import "odt.mjs" as Odt
import "html.mjs" as Html
import "mathnotes.mjs" as MathNotes

// A TextEdit window, measured from macOS 27's (Look.qml): the title bar
// with the lights, the document's icon and name; for rich text the format
// bar and the ruler under it; then the text. Plain text is a .txt in the
// fixed-width font, rich text an .rtf (rtf.mjs reads and writes it), a
// Word document or an OpenDocument text (.docx, .odt: docx.mjs and
// odt.mjs, through the same model), or an
// .rtfd once it holds pictures or other files: a folder of its text and
// them, as a Mac's TextEdit keeps one (src/editor.h).
// Frameless: it draws its own corners and lights (KWin draws the shadow;
// App.decorate asks for it) and is moved by its title bar and resized by
// its edges.
Window {
    id: win

    // Main.qml, which made it.
    required property var app
    // The document's file, as a URL; none while it is untitled.
    property string file: ""
    // A file to open as the window is made.
    property string opening: ""
    // The name its place and size are kept under (Main.qml gives it, from
    // the document opened; a new document has none and opens where KWin
    // puts it).
    property string frameName: ""
    property bool rich: true
    // What a rich document is saved as when it isn't RTF: "docx" for one
    // opened from a Word document (or duplicated from one), "odt" for an
    // OpenDocument text, "html" for a web page.
    property string format: ""
    // In a format that doesn't keep all the file had (a Word document's
    // headers, notes, styles' names…): the first change asks whether to
    // go on in a copy, as a Mac's TextEdit does (askLossy).
    property bool lossy: false
    property string untitledName: qsTr("Untitled")
    property bool showWordCount: false
    // The document's properties (File ▸ Show Properties): title, author,
    // company, copyright, subject, comment as words and keywords as a
    // list, only those that say something (rtf.mjs's `info`). A new
    // document has the author, organization and copyright Settings name.
    // They are saved with rich text alone.
    property var info: ({})
    function setInfo(key, value) {
        if (!key || key === "__proto__" || key === "constructor" || key === "prototype")
            return;
        const now = Object.assign({}, info);
        const said = Array.isArray(value) ? value.length > 0 : String(value).trim() !== "";
        if (said)
            now[key] = value;
        else
            delete now[key];
        if (JSON.stringify(now) === JSON.stringify(info))
            return;
        info = now;
        hands.modified = true;
    }
    // A model as it is saved: with the properties.
    function whole() {
        const model = hands.model();
        if (Object.keys(info).length > 0)
            model.info = info;
        model.paper = { width: paperSize.width, height: paperSize.height };
        return model;
    }
    readonly property string name: file !== "" ? App.name(file) : untitledName
    readonly property bool edited: hands.modified
    // Nothing typed and no file: the first document opened takes its place.
    readonly property bool pristine: file === "" && opening === "" && !edited && hands.empty
    readonly property var edit: holder.item
    // Format ▸ Wrap to Page: the text in pages of the paper's size, a
    // hairline round each page's text, as a Mac's TextEdit shows them;
    // otherwise it wraps at the window's edge. A new window starts as
    // Settings say.
    property bool paged: false
    // The document's paper (File ▸ Page Setup…), in points, lying on its
    // side when it is wider than tall: a new document's is A4 where the
    // system measures in centimetres and US Letter otherwise; a file's is
    // its own (`paperOf`). `pageScale` is Page Setup's Scaling, in percent,
    // which no file keeps (a Mac's neither): the page is laid out on a
    // paper that much larger or smaller (`paper`, what Wrap to Page shows)
    // and printed down or up onto the real one.
    readonly property size usualPaper: Qt.locale().measurementSystem === Locale.MetricSystem ? Qt.size(595, 842) : Qt.size(612, 792)
    property size paperSize: usualPaper
    property int pageScale: 100
    readonly property size paper: {
        const s = Math.max(1, pageScale);
        return Qt.size(paperSize.width * 100 / s, paperSize.height * 100 / s);
    }
    // An inch all round, less on a paper too small for that.
    readonly property real pageMargin: Math.min(Look.pageMargin, paper.width / 4, paper.height / 4)
    readonly property real pageStep: paper.height + Look.pageGap
    function turnPages() {
        hands.setPaging(paged ? pageStep : 0, pageMargin, pageMargin + Look.pageGap);
    }
    onPageStepChanged: if (paged) turnPages()
    onPageMarginChanged: if (paged) turnPages()
    // A file's paper: what it says, or `otherwise`.
    function paperOf(model, otherwise) {
        const given = model.paper;
        return given && given.width >= 72 && given.height >= 72 ? Qt.size(Math.round(given.width), Math.round(given.height)) : otherwise;
    }
    // File ▸ Page Setup… (⇧⌘P): the kit's panel over this window. A paper
    // changed is a change to a rich document (its file keeps it).
    property var setupPanel: null
    property Component setupWindow: Component { PageSetupPanel {} }
    function pageSetup() {
        if (asking)
            return;
        if (setupPanel) {
            setupPanel.raise();
            setupPanel.requestActivate();
            return;
        }
        const panel = setupWindow.createObject(null, {
            transientParent: win,
            ask: { paper: paperSize, scale: pageScale, done: (size, scale) => {
                const turned = size.width !== win.paperSize.width || size.height !== win.paperSize.height;
                win.paperSize = size;
                win.pageScale = scale;
                if (turned && win.rich)
                    hands.modified = true;
                if (win.paged)
                    Qt.callLater(win.reveal);
            } },
        });
        setupPanel = panel;
        panel.visibleChanged.connect(() => {
            if (panel.visible)
                return;
            win.setupPanel = null;
            panel.destroy();
        });
        panel.present();
        panel.show();
        panel.requestActivate();
    }
    onPagedChanged: {
        turnPages();
        Qt.callLater(reveal);
    }
    readonly property Editor editor: hands
    // Counts up whenever the text is laid out anew: what is drawn over it
    // (the attachments) follows.
    property int laid: 0
    property bool finding: false
    // What the text will be once its TextEdit is made: { model } or
    // { text }, and whether it counts as changed already.
    property var content: null

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    onActiveChanged: {
        if (active) {
            menusOpen = 0;
            tellPanels();
        }
    }

    readonly property real ratio: Math.max(0.5, Screen.devicePixelRatio || 1)
    readonly property real titleBar: Look.snap(Look.titleBar, ratio)
    readonly property real formatBar: Look.snap(Look.formatBar, ratio)
    readonly property real rulerEnd: Look.snap(Look.ruler, ratio)

    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    // A sheet is asking: the window's own keys and rows wait.
    readonly property bool asking: alert.visible || linkSheet.visible || spacingSheet.visible || listSheet.visible || stylesSheet.visible || addStyleSheet.visible || selectByStyleHost.visible || rulerMarkerHost.visible
    function takeKeys() {
        if (asking)
            return;
        if (edit)
            edit.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }

    // The format keys and menu items; the format bar's controls go to the
    // Editor themselves.
    function format(what) {
        if (!styled)
            return;
        switch (what) {
        case "bold": hands.setBold(!hands.bold); break;
        case "italic": hands.setItalic(!hands.italic); break;
        case "underline": hands.setUnderline(!hands.underline); break;
        case "bigger": hands.bigger(1); break;
        case "smaller": hands.bigger(-1); break;
        default: hands.setAlignment(what);
        }
    }

    // The Fonts and Colors panels (the kit's), for the selection: each
    // choice made there goes to the Editor, and the panels show what the
    // selection has as it moves.
    function fontNow() {
        return { family: App.family(hands.family), weight: hands.weight, italic: hands.italic, size: hands.size };
    }
    function applyFont(family, weight, italic, size, what) {
        if (!styled)
            return;
        if (what === "size") {
            hands.setSize(size);
        } else {
            if (what === "family")
                hands.setFamily(family);
            hands.setStyle(weight, italic);
        }
    }
    function colorNow() {
        return hands.color.valid ? hands.color : Look.text;
    }
    function applyColor(color) {
        if (styled)
            hands.setColor(hands.storedName(color));
    }
    function showFonts() {
        if (rich)
            Fonts.show(App, fontNow(), applyFont, win);
    }
    function showColors() {
        if (rich)
            Colors.show(colorNow(), applyColor, win);
    }
    // Format ▸ Table…: the Table panel, and where the selection is in no
    // table, one put in for it (two rows of three, as a Mac's).
    // File ▸ Show Properties (and Hide Properties, once it shows).
    readonly property bool propertiesShown: propertiesPanel.item?.visible ?? false
    function showProperties() {
        if (propertiesShown) {
            if (propertiesPanel.item)
                propertiesPanel.item.close();
            return;
        }
        propertiesPanel.active = true;
        if (!propertiesPanel.item)
            return;
        propertiesPanel.item.show();
        propertiesPanel.item.raise();
        propertiesPanel.item.requestActivate();
    }
    // Edit ▸ Find ▸ Select Line… (⌘L): its panel, and what Select does
    // there: the lines named selected and shown, the keys back here.
    function showSelectLine() {
        linePanel.active = true;
        if (!linePanel.item)
            return;
        linePanel.item.show();
        linePanel.item.raise();
        linePanel.item.requestActivate();
    }
    // Edit ▸ Spelling and Grammar ▸ Show Spelling and Grammar (⌘:).
    function showSpelling() {
        spellingWindow.active = true;
        if (!spellingWindow.item)
            return;
        spellingWindow.item.show();
        spellingWindow.item.raise();
        spellingWindow.item.requestActivate();
        spellingWindow.item.findNext();
    }
    // Edit ▸ Substitutions ▸ Show Substitutions.
    function showSubstitutions() {
        substitutionsWindow.active = true;
        if (!substitutionsWindow.item)
            return;
        substitutionsWindow.item.show();
        substitutionsWindow.item.raise();
        substitutionsWindow.item.requestActivate();
    }
    function applySubstitutions(selectionOnly) {
        if (!edit || readOnly)
            return;
        typing.applySubstitutions(edit, edit.textDocument, selectionOnly, smartQuotes, smartDashes, textReplacement);
    }
    function selectLine(said) {
        if (!edit)
            return false;
        const found = hands.lineRange(said);
        if (found.start === undefined)
            return false;
        if (hands.largeMode) {
            const mapped = hands.revealRange(found.start, found.end);
            edit.select(mapped.localStart, mapped.localEnd);
        } else {
            edit.select(found.start, found.end);
        }
        reveal();
        requestActivate();
        takeKeys();
        return true;
    }
    // Edit ▸ Insert: a line's end, a paragraph's, or a new page (in plain
    // text the characters themselves, as a Mac's TextEdit puts them in).
    function insertBreak(kind) {
        if (!edit || edit.readOnly)
            return;
        if (rich) {
            hands.insertBreak(kind);
            redraw();
            return;
        }
        edit.remove(edit.selectionStart, edit.selectionEnd);
        edit.insert(edit.cursorPosition, kind === "line" ? "\u2028" : kind === "page" ? "\f" : "\n");
    }
    function insertDateTime() {
        if (!edit || edit.readOnly)
            return;
        const now = new Date();
        const loc = Qt.locale();
        const name = String(loc.name || "");
        const stamp = /^ko(?:$|[_-])/i.test(name)
            ? loc.toString(now, App.hour24 ? "yyyy년 M월 d일 HH:mm" : "yyyy년 M월 d일 AP h:mm")
            : /^ar(?:$|[_-])/i.test(name)
                ? loc.toString(now, App.hour24 ? "d MMM yyyy، HH:mm" : "d MMM yyyy، h:mm\u202FAP")
                : loc.toString(now, App.hour24 ? "MMM d, yyyy 'at' HH:mm" : "MMM d, yyyy 'at' h:mm\u202FAP");
        edit.remove(edit.selectionStart, edit.selectionEnd);
        edit.insert(edit.cursorPosition, stamp);
    }
    // Format ▸ Text ▸ Writing Direction, the selection's.
    function textDirection(direction) {
        if (styled && edit)
            tableGo(hands.setTextDirection(direction));
    }
    // Format ▸ Text ▸ Show Ruler and Hide Ruler (⌘R): the ruler alone;
    // the format bar over it stays, as in a Mac's TextEdit (seen there
    // 2026-12-10: a read-only document has no ruler and has its bar). A
    // new window has its ruler as Settings say.
    property bool ruled: true
    readonly property bool barred: rich
    readonly property bool lined: rich && ruled
    // Format ▸ Prevent Editing and Allow Editing: the text can be read,
    // selected and copied, nothing in it changed (the Editor refuses too).
    // Rich text keeps it in its file, as a Mac's TextEdit does
    // (\readonlydoc), and such a document opens without its ruler.
    property bool readOnly: false
    property var readOnlyUndo: []
    property var readOnlyRedo: []
    readonly property bool styled: rich && !readOnly
    readonly property bool canUndoAction: readOnlyUndo.length > 0 || (!readOnly && (hands.largeMode ? hands.largeCanUndo : (edit?.canUndo ?? false)))
    readonly property bool canRedoAction: readOnlyRedo.length > 0 || (!readOnly && (hands.largeMode ? hands.largeCanRedo : (edit?.canRedo ?? false)))
    function applyReadOnly(next) {
        // (Qt's TextEdit puts its cursor at the end when this changes:
        // the selection and the place scrolled to are put back.)
        const from = edit?.selectionStart ?? 0, to = edit?.selectionEnd ?? 0, at = edit?.cursorPosition ?? 0, y = flick.contentY;
        readOnly = next;
        if (edit) {
            edit.cursorPosition = at;
            if (from !== to)
                at === from ? edit.select(to, from) : edit.select(from, to);
            flick.contentY = y;
        }
        if (rich && format === "" && !lossy)
            hands.modified = true;
        takeKeys();
    }
    function toggleReadOnly() {
        readOnlyUndo = readOnlyUndo.concat([readOnly]);
        readOnlyRedo = [];
        applyReadOnly(!readOnly);
    }
    function undoAction() {
        if (readOnlyUndo.length > 0) {
            const prev = readOnlyUndo[readOnlyUndo.length - 1];
            readOnlyRedo = readOnlyRedo.concat([readOnly]);
            readOnlyUndo = readOnlyUndo.slice(0, -1);
            applyReadOnly(prev);
            return;
        }
        if (!readOnly && hands.largeMode && hands.largeCanUndo) {
            const res = hands.undoLarge();
            if (res.ok && edit) {
                edit.cursorPosition = res.localCursor;
                reveal();
            }
            return;
        }
        if (!readOnly && edit && edit.canUndo)
            edit.undo();
    }
    function redoAction() {
        if (readOnlyRedo.length > 0) {
            const next = readOnlyRedo[readOnlyRedo.length - 1];
            readOnlyUndo = readOnlyUndo.concat([readOnly]);
            readOnlyRedo = readOnlyRedo.slice(0, -1);
            applyReadOnly(next);
            return;
        }
        if (!readOnly && hands.largeMode && hands.largeCanRedo) {
            const res = hands.redoLarge();
            if (res.ok && edit) {
                edit.cursorPosition = res.localCursor;
                reveal();
            }
            return;
        }
        if (!readOnly && edit && edit.canRedo)
            edit.redo();
    }
    // View ▸ Actual Size, Zoom In and Zoom Out, as a Mac's TextEdit steps:
    // twice as large or half, between a quarter and sixteen times, and
    // from near a half or near double back to actual size. `zoom` is what
    // shows (it moves there), `zoomTo` where it is going; rich text keeps
    // it in its file (\viewscale).
    property real zoom: 1
    property real zoomTo: 1
    property point zoomHeld: Qt.point(0, 0)
    readonly property real hair: 1 / (ratio * Math.max(0.01, Math.min(1, zoomTo)))
    function setZoom(to, atOnce) {
        if (!Number.isFinite(to))
            return;
        to = Math.max(0.25, Math.min(16, to));
        const cur = Math.max(0.01, zoom);
        zoomHeld = Qt.point(flick.contentX / cur, flick.contentY / cur);
        zoomTo = to;
        zooming.stop();
        if (atOnce || !visible) {
            zoom = to;
        } else if (to !== zoom) {
            zooming.from = zoom;
            zooming.to = to;
            zooming.start();
        }
    }
    function zoomIn() {
        setZoom(zoomTo > 0.4 && zoomTo < 0.6 ? 1 : zoomTo * 2);
    }
    function zoomOut() {
        setZoom(zoomTo > 1.8 && zoomTo < 2.2 ? 1 : zoomTo / 2);
    }
    // (What was at the view's top left stays there.)
    onZoomChanged: {
        flick.contentX = zoomHeld.x * zoom;
        flick.contentY = zoomHeld.y * zoom;
        Qt.callLater(flick.returnToBounds);
    }
    property NumberAnimation zooming: NumberAnimation {
        target: win
        property: "zoom"
        duration: Theme.reduceMotion ? 0 : 200
        easing.type: Easing.InOutQuad
    }
    // Format ▸ Text ▸ Spacing… and Format ▸ List…: AppKit's sheets, for the
    // selection's paragraphs (SpacingSheet.qml, ListSheet.qml); Format ▸
    // Font ▸ Highlight: a highlighter on the selection, or off it.
    function showSpacing() {
        if (!styled || !edit || asking)
            return;
        spacingSheet.ask(hands.lineOptions(), (options) => hands.setLineOptions(options));
    }
    function showList() {
        if (!styled || !edit || asking)
            return;
        listSheet.ask(hands.listOptions(), (options) => {
            hands.setListOptions(options);
            win.redraw();
        });
    }
    // Format ▸ Font ▸ Styles…
    function showStyles() {
        if (!styled || !edit || asking)
            return;
        stylesSheet.ask();
    }
    function openSelectByStyleSheet(style, rulerInfo) {
        if (!styled || !edit)
            return;
        selectByStyleHost.targetStyle = style || ({});
        selectByStyleHost.targetRuler = rulerInfo || ({});
        selectByStyleHost.savedSelStart = edit.selectionStart;
        selectByStyleHost.savedSelEnd = edit.selectionEnd;
        const hasSel = edit.selectionEnd > edit.selectionStart;
        selectByStyleSheet.hasSelection = hasSel;
        selectByStyleSheet.byFontFamily = true;
        selectByStyleSheet.byFont = true;
        selectByStyleSheet.byStyle = true;
        selectByStyleSheet.byRuler = false;
        selectByStyleSheet.scopeIndex = 0;
        selectByStyleSheet.errorText = "";
        selectByStyleHost.show();
    }
    function openRulerMarkerSheet(kind, positionPoints) {
        if (!styled || !lined || !hands || hands.listMarker !== "" || asking)
            return;
        rulerMarkerSheet.markerType = kind || "Left Tab Stop";
        const scale = ruler.metric ? (72.0 / 2.54) : 72.0;
        rulerMarkerSheet.markerValue = positionPoints > 0 ? (positionPoints / scale).toFixed(2) : "";
        rulerMarkerSheet.errorText = "";
        rulerMarkerSheet.typeMenuOpen = false;
        rulerMarkerHost.show(rulerMarkerSheet.valueInput);
    }
    function applyRulerMarker(kind, pts) {
        if (!styled || !hands)
            return;
        const maxW = Math.max(72, ruler.textWidth > 0 ? ruler.textWidth : 468);
        if (kind === "Left Tab Stop") {
            const existing = (hands.tabs || []).slice();
            if (!existing.some(t => Math.abs(Number(t) - pts) < 0.5)) {
                existing.push(pts);
                existing.sort((a, b) => Number(a) - Number(b));
                hands.setTabs(existing);
            }
        } else if (kind === "First Line Indent") {
            const clamped = Math.max(0, Math.min(pts, maxW - hands.rightIndent));
            hands.setIndents(hands.leftIndent, clamped - hands.leftIndent, hands.rightIndent);
        } else if (kind === "Left Indent") {
            const clamped = Math.max(0, Math.min(pts, maxW - hands.rightIndent));
            hands.setIndents(clamped, hands.leftIndent + hands.firstIndent - clamped, hands.rightIndent);
        } else if (kind === "Right Indent") {
            const clamped = Math.max(hands.leftIndent, Math.min(pts, maxW));
            hands.setIndents(hands.leftIndent, hands.firstIndent, Math.max(0, maxW - clamped));
        }
        win.redraw();
    }
    function highlight(scheme) {
        if (!styled || !edit || asking)
            return;
        if (scheme === undefined)
            hands.setMark(hands.mark === "" ? "default" : "");
        else
            hands.setMark(scheme === "" ? "" : (hands.mark === scheme ? "" : scheme));
    }
    function showTable() {
        if (!styled || !edit)
            return;
        if (hands.table.rows === undefined)
            tableGo(hands.insertTable());
        tablePanel.active = true;
        tablePanel.item.show();
        tablePanel.item.raise();
        tablePanel.item.requestActivate();
    }
    // Where a change to a table leaves the cursor.
    function tableGo(to) {
        if (!edit || !to || to.start === undefined)
            return;
        edit.cursorPosition = to.start;
        if (to.end !== to.start)
            edit.select(to.start, to.end);
    }
    // (Not while a choice from a panel is on its way in: the panel knows.)
    function tellPanels() {
        if (!rich || !active)
            return;
        if (Fonts.shown)
            Fonts.follow(fontNow(), applyFont);
        if (Colors.shown)
            Colors.follow(colorNow(), applyColor);
    }

    // Reads a file into `content`; what went wrong, or nothing.
    function load(target) {
        const got = App.read(target, Prefs.openEncoding);
        if (!got.ok)
            return got.error;
        // A model as this window shows it: the fonts that are installed,
        // and black as the text's own color (white in Dark, as a Mac's
        // TextEdit shows it).
        const taken = (model) => {
            const families = {};
            for (const paragraph of model.paragraphs) {
                for (const run of paragraph.runs) {
                    run.family = families[run.family] ?? (families[run.family] = App.family(run.family));
                    if (run.color === "#000000")
                        run.color = "";
                }
            }
            return model;
        };
        if (got.docx || got.odt) {
            const model = got.odt ? Odt.parse(got.parts) : Docx.parse(got.parts);
            if (!model)
                return "The file isn’t in a format that TextEdit can open.";
            content = { model: taken(model), package: got.media };
            rich = true;
            info = model.info ?? {};
            paperSize = paperOf(model, usualPaper);
            format = got.odt ? "odt" : "docx";
            lossy = true;
            sizeAsNew();
        } else if (got.html && !Prefs.htmlAsCode) {
            // A web page as formatted text (TextEdit's Settings can show
            // its code instead): what it shows of the page is not all the
            // page holds, so the first change asks.
            // Its pictures (those that are files, or written into the
            // page itself) become attachments, as a Mac's TextEdit shows
            // them; one that can't be had is left out.
            const model = Html.parse(got.text, String(target), { pictures: true });
            const sources = [];
            for (const paragraph of model.paragraphs)
                for (const run of paragraph.runs)
                    if (run.picture && !sources.includes(run.picture))
                        sources.push(run.picture);
            const fetched = sources.length > 0 ? App.pictures(sources) : { folder: "", names: [] };
            for (const paragraph of model.paragraphs) {
                const runs = [];
                for (const run of paragraph.runs) {
                    const name = run.picture ? fetched.names[sources.indexOf(run.picture)] : "";
                    if (run.picture && !name)
                        continue;
                    if (run.picture)
                        run.attachment = name;
                    delete run.picture;
                    runs.push(run);
                }
                if (runs.length === 0) {
                    const first = Object.assign({}, paragraph.runs[0], { text: "" });
                    delete first.picture;
                    delete first.link;
                    runs.push(first);
                }
                paragraph.runs = runs;
            }
            content = { model: taken(model), package: fetched.folder };
            rich = true;
            paperSize = usualPaper;
            info = model.info ?? {};
            format = "html";
            lossy = true;
            sizeAsNew();
        } else if (got.invalidRtf && !Prefs.rtfAsCode) {
            return "The file isn’t in a format that TextEdit can open.";
        } else if (got.rtf && !Prefs.rtfAsCode) {
            // (TextEdit's Settings: an RTF file shown as its code is
            // plain text.)
            const model = Rtf.parse(got.text, (page, bytes) => App.decode(page, String.fromCharCode.apply(null, bytes)) || null);
            content = { model: taken(model), package: got.package ? target : "" };
            rich = true;
            info = model.info ?? {};
            // (A file that names no paper is on US Letter, as Cocoa reads
            // one.)
            paperSize = paperOf(model, Qt.size(612, 792));
            // (Wrapped to pages or to the window as it was saved, which a
            // Mac's TextEdit keeps in the file; Settings say for a file
            // that doesn't.)
            if (model.view)
                paged = model.paged === true;
            readOnly = model.readOnly === true;
            if (readOnly)
                ruled = false;
            setZoom((model.zoom ?? 100) / 100, true);
            if (model.view && !reverting) {
                width = Math.max(Look.richMinWidth, Math.min(Screen.width - 40, Math.round(model.view.width) + Look.viewAside));
                height = Math.max(Look.minHeight, Math.min(Screen.height - 140, Math.round(model.view.height) + Look.viewAbove));
            }
        } else {
            content = { text: got.text };
            rich = false;
            paperSize = usualPaper;
            sizeAsNew();
        }
        pageScale = 100;
        file = target;
        diskStamp = (typeof App.fileStamp === "function") ? String(App.fileStamp(target) || "") : "";
        App.noteRecent(target);
        return "";
    }
    property string diskStamp: ""
    // File ▸ Revert To ▸ Last Saved: the file read again into this window
    // as it stands, asked first when there are changes to lose.
    property bool reverting: false
    function revertFromDisk() {
        if (file === "")
            return false;
        const was = rich, kept = info, prevReadOnly = readOnly, prevZoom = zoomTo;
        const prevLossy = lossy, prevFormat = format, prevRuled = ruled;
        const prevPaged = paged, prevPaper = paperSize, prevScale = pageScale;
        const prevStamp = diskStamp;
        reverting = true;
        readOnly = false;
        setZoom(1, true);
        lossy = false;
        format = "";
        const failure = load(file);
        reverting = false;
        if (failure !== "") {
            info = kept;
            readOnly = prevReadOnly;
            setZoom(prevZoom, true);
            lossy = prevLossy;
            format = prevFormat;
            ruled = prevRuled;
            paged = prevPaged;
            paperSize = prevPaper;
            pageScale = prevScale;
            diskStamp = prevStamp;
            alert.ask(qsTr("The document “%1” could not be reverted.").arg(name), failure, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
            return false;
        }
        readOnlyUndo = [];
        readOnlyRedo = [];
        // (A TextEdit of the other kind fills itself as it is made.)
        if (rich === was) {
            fill();
            hands.modified = false;
            turnPages();
        } else {
            hands.modified = false;
        }
        return true;
    }
    function revert() {
        if (file === "" || asking)
            return;
        if (!edited) {
            revertFromDisk();
            return;
        }
        alert.ask(qsTr("Do you want to revert to the most recently saved version of the document “%1”?").arg(name),
                  qsTr("Your current changes will be lost."),
                  [{ text: qsTr("Revert"), role: "ok", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => { if (role === "ok") revertFromDisk(); });
    }
    // The TextEdit is made (anew when the document changes between plain
    // and rich): what it is to hold goes in.
    property bool filling: false
    function fill() {
        if (!edit)
            return;
        const now = content;
        content = null;
        filling = true;
        readOnlyUndo = [];
        readOnlyRedo = [];
        if (now?.model)
            hands.setModel(now.model, now.package ?? "");
        else if (now && now.text !== undefined)
            hands.setText(now.text);
        else if (rich)
            hands.startRich();
        else
            hands.setText("");
        if (now?.edited)
            hands.modified = true;
        filling = false;
        edit.cursorPosition = 0;
        takeKeys();
    }

    function safeDecode(s) {
        try { return decodeURIComponent(s); } catch (e) { return s; }
    }
    // File ▸ Rename… and File ▸ Move To… (Round 144): relocates a saved document
    // on disk and updates the window's URL, title, and recent-documents list.
    function finishRelocate(targetUrl, mode) {
        const preStamp = (typeof App.fileStamp === "function") ? String(App.fileStamp(win.file) || "") : "";
        const matchedBefore = (win.diskStamp === "" || preStamp === win.diskStamp);
        const err = App.relocate(win.file, targetUrl);
        if (err !== "") {
            alert.ask(mode === "move" ? qsTr("Could not move document.") : qsTr("Could not rename document."),
                      err, [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
            return false;
        }
        win.file = targetUrl;
        if (matchedBefore && typeof App.fileStamp === "function")
            win.diskStamp = String(App.fileStamp(targetUrl) || "");
        App.noteRecent(targetUrl);
        return true;
    }
    function relocateDocument(mode) {
        if (file === "")
            return;
        const local = String(file).replace(/^file:\/\//, "");
        const decoded = safeDecode(local);
        const slash = decoded.lastIndexOf("/");
        const dir = slash > 0 ? decoded.slice(0, slash) : "/";
        const base = slash >= 0 ? decoded.slice(slash + 1) : decoded;
        const dot = base.lastIndexOf(".");
        const ext = dot > 0 ? base.slice(dot) : "";
        const stem = dot > 0 ? base.slice(0, dot) : base;
        Saving.show({
            title: mode === "rename" ? qsTr("Rename") : qsTr("Move To"),
            prompt: mode === "rename" ? qsTr("Rename:") : qsTr("Move To:"),
            acceptText: mode === "rename" ? qsTr("Rename") : qsTr("Move"),
            name: stem,
            folder: dir,
            extension: ext,
            package: App.isPackage(file),
            save: (path) => {
                win.finishRelocate(String(Places.url(path)), mode);
            },
        }, win);
    }
    function renameDocument() { relocateDocument("rename"); }
    function moveDocument() { relocateDocument("move"); }
    property bool titlePopoverOpen: false
    function openTitlePopover() {
        if (win.file === "") {
            win.save(null);
            return;
        }
        const local = safeDecode(String(win.file).replace(/^file:\/\//, ""));
        const slash = local.lastIndexOf("/");
        const dir = slash > 0 ? local.slice(0, slash) : "/";
        const base = slash >= 0 ? local.slice(slash + 1) : local;
        const dot = base.lastIndexOf(".");
        const stem = dot > 0 ? base.slice(0, dot) : base;
        const folderName = dir === "/" ? "/" : dir.slice(dir.lastIndexOf("/") + 1);
        titlePopover.documentName = stem;
        const existingTags = Places.readTags(local);
        titlePopover.tags = Array.isArray(existingTags) ? existingTags.join(", ") : "";
        titlePopover.locationLabel = folderName;
        titlePopover.locked = win.readOnly || Places.isLocked(local);
        win.titlePopoverOpen = true;
        Qt.callLater(titlePopover.focusName);
    }
    function commitTitlePopover() {
        win.titlePopoverOpen = false;
        if (win.file === "")
            return;
        const local = safeDecode(String(win.file).replace(/^file:\/\//, ""));
        const slash = local.lastIndexOf("/");
        const dir = slash > 0 ? local.slice(0, slash) : "/";
        const base = slash >= 0 ? local.slice(slash + 1) : local;
        const dot = base.lastIndexOf(".");
        const ext = dot > 0 ? base.slice(dot) : "";
        const stem = dot > 0 ? base.slice(0, dot) : base;
        const wantedStem = titlePopover.documentName.trim().replace(/\//g, ":");
        let finalPath = local;
        if (wantedStem !== "" && wantedStem !== stem) {
            const targetPath = (dir === "/" ? "" : dir) + "/" + wantedStem + ext;
            if (!finishRelocate(String(Places.url(targetPath)), "rename"))
                return;
            finalPath = targetPath;
        }
        const rawTags = titlePopover.tags.trim();
        const tagList = rawTags === "" ? [] : rawTags.split(",").map(s => s.trim()).filter(s => s !== "");
        Places.applyTags(finalPath, tagList);
    }
    function performTrash() {
        if (win.file === "")
            return;
        if (!App.moveToTrash(win.file)) {
            alert.ask(qsTr("Could not move document to Trash."), qsTr("The file could not be moved to the Trash."),
                      [{ text: qsTr("OK"), role: "ok", primary: true }], () => {});
            return;
        }
        win.finish(null);
    }
    function trashDocument() {
        if (win.file === "")
            return;
        if (win.edited) {
            alert.ask(qsTr("Move “%1” to the Trash?").arg(name),
                      qsTr("This document has unsaved changes. Moving it to the Trash will discard your unsaved changes."),
                      [{ text: qsTr("Move to Trash"), role: "trash", primary: true },
                       { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                      (role) => {
                          if (role === "trash")
                              win.performTrash();
                      },
                      "trash",
                      () => win.file !== "" && !win.closingForSure);
            return;
        }
        performTrash();
    }

    // Saves, asking where first when it has no file (the Save panel over
    // this window, kit/Saving.qml: a rich document's format, a plain one's
    // encoding, as a Mac's TextEdit adds to its panel); `then` once saved.
    function save(then, approvedStamp, forceSaveAs, rtfdApproved) {
        // With files in its text it is an .rtfd, a folder; a Word
        // document has room for pictures, but for no other file.
        const holds = rich && hands.attachments;
        const files = holds && Docx.holdsFiles(hands.model());
        const word = isWord(file);
        if (file === "" || forceSaveAs) {
            const own = holds ? { text: qsTr("Rich Text Document with Attachments"), value: "rtfd" } : { text: qsTr("Rich Text Document"), value: "rtf" };
            Saving.show({
                name: name,
                extension: rich ? (values) => values.format === "docx" ? ".docx" : values.format === "odt" ? ".odt" : values.format === "html" ? ".html"
                                                      : holds ? ".rtfd" : ".rtf"
                                : Prefs.addTxt ? ".txt" : "",
                package: holds,
                filter: rich ? (holds ? "Rich Text Document with Attachments (*.rtfd)" : "Rich Text Document (*.rtf)") : "Plain Text (*.txt)",
                // (A web page has no room for a picture or a file; a Word
                // document and an OpenDocument text have for pictures.)
                rows: rich ? [{ key: "format", label: qsTr("File Format:"), current: format !== "" && !files && !(holds && format === "html") ? format : own.value,
                                items: [own].concat(holds ? [] : [{ text: qsTr("Web Page (.html)"), value: "html" }],
                                                    files ? [] : [{ text: qsTr("OpenDocument Text (.odt) Document"), value: "odt" },
                                                                  { text: qsTr("Word 2007 (.docx) Document"), value: "docx" }]) }]
                           : [{ key: "encoding", label: qsTr("Plain Text Encoding:"), current: Prefs.saveEncoding, items: [
                                 { text: qsTr("Automatic"), value: "auto" }, {},
                                 { text: qsTr("Unicode (UTF-8)"), value: "utf-8" }, { text: qsTr("Unicode (UTF-16)"), value: "utf-16" }, { text: qsTr("Western (ISO Latin 1)"), value: "latin1" }] }],
                save: (path, values) => {
                    if (win.write(String(Places.url(path)), values.encoding) && then)
                        then();
                },
            }, win);
            return;
        }
        // Check whether Files or another app moved, deleted, or modified this file on disk.
        // Overwrite approves ONLY the exact stamp shown on the prompt; if the file changes
        // again before Overwrite is clicked, re-prompt instead of silently overwriting.
        if (approvedStamp !== true && diskStamp !== "" && typeof App.fileStamp === "function") {
            const curStamp = String(App.fileStamp(file) || "");
            const stampApproved = (typeof approvedStamp === "string" && approvedStamp !== "" && curStamp === approvedStamp);
            if (!stampApproved) {
                if (curStamp === "missing") {
                    const stampAtPrompt = curStamp;
                    const keepRtfdApproved = Boolean(rtfdApproved);
                    addSaveContinuation("diskMissing", then);
                    alert.ask(qsTr("The document “%1” was moved or deleted.").arg(name),
                              qsTr("Another application moved or deleted this file. Do you want to save a new copy at the original location?"),
                              [{ text: qsTr("Save Again"), role: "overwrite", primary: true },
                               { text: qsTr("Save As…"), role: "saveas" },
                               { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                              (role) => {
                                  if (role === "overwrite") {
                                      const run = takeSaveContinuations("diskMissing");
                                      win.save(run, stampAtPrompt, false, keepRtfdApproved);
                                  } else if (role === "saveas") {
                                      const run = takeSaveContinuations("diskMissing");
                                      win.save(run, "", true);
                                  } else {
                                      clearSaveContinuations("diskMissing");
                                  }
                              },
                              "diskMissing",
                              () => {
                                  if (win.file === "" || typeof App.fileStamp !== "function") {
                                      clearSaveContinuations("diskMissing");
                                      return false;
                                  }
                                  if (String(App.fileStamp(win.file) || "") === stampAtPrompt)
                                      return true;
                                  const run = takeSaveContinuations("diskMissing");
                                  Qt.callLater(() => win.save(run, "", false, keepRtfdApproved));
                                  return false;
                              });
                    return;
                }
                if (curStamp !== "" && curStamp !== diskStamp) {
                    const stampAtPrompt = curStamp;
                    const keepRtfdApproved = Boolean(rtfdApproved);
                    addSaveContinuation("diskChanged", then);
                    alert.ask(qsTr("The document “%1” has been changed by another application.").arg(name),
                              qsTr("Saving will overwrite the changes made on disk since you opened or last saved it."),
                              [{ text: qsTr("Overwrite"), role: "overwrite", primary: true },
                               { text: qsTr("Revert to Disk"), role: "revert" },
                               { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                              (role) => {
                                  if (role === "overwrite") {
                                      const run = takeSaveContinuations("diskChanged");
                                      win.save(run, stampAtPrompt, false, keepRtfdApproved);
                                  } else if (role === "revert") {
                                      const run = takeSaveContinuations("diskChanged");
                                      if (win.revertFromDisk())
                                          run();
                                  } else {
                                      clearSaveContinuations("diskChanged");
                                  }
                              },
                              "diskChanged",
                              () => {
                                  if (win.file === "" || typeof App.fileStamp !== "function") {
                                      clearSaveContinuations("diskChanged");
                                      return false;
                                  }
                                  const live = String(App.fileStamp(win.file) || "");
                                  if (live === stampAtPrompt)
                                      return true;
                                  const run = takeSaveContinuations("diskChanged");
                                  Qt.callLater(() => win.save(run, "", false, keepRtfdApproved));
                                  return false;
                              });
                    return;
                }
            }
        }
        // An .rtf that now holds files becomes an .rtfd beside it, as a
        // Mac's TextEdit asks; the .rtf goes to the Trash. So does a Word
        // document that holds what it has no room for; it stays.
        const finishConvert = (oldUrl, after) => {
            if (!word && App.discard(oldUrl) === false) {
                alert.ask(qsTr("The original document “%1” could not be moved to the Trash.").arg(App.name(oldUrl)),
                          qsTr("The converted document “%1” was saved, and the original file was left in place.").arg(name),
                          [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }],
                          () => { if (after) after(); });
                return;
            }
            if (after)
                after();
        };
        if (holds && !App.isPackage(file) && (!word || files || word === "html")) {
            if (rtfdApproved) {
                const old = win.file;
                if (!win.write(String(App.packageFor(old))))
                    return;
                finishConvert(old, then);
                return;
            }
            const approvedBeforeConvert = approvedStamp === true
                ? true
                : ((typeof approvedStamp === "string" && approvedStamp !== "") ? approvedStamp : "");
            addSaveContinuation("convertRtfd", then);
            alert.ask(qsTr("Convert this document to RTFD format?"),
                      qsTr("Documents with graphics and attachments will be saved using RTFD (RTF with graphics) format. RTFD documents are not compatible with some applications. Convert anyway?"),
                      [{ text: qsTr("Convert"), role: "ok", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                      (role) => {
                          if (role !== "ok") {
                              clearSaveContinuations("convertRtfd");
                              return;
                          }
                          const run = takeSaveContinuations("convertRtfd");
                          // Re-check disk stamp right before converting & trashing the old .rtf:
                          // if another app changed or deleted it while this card was up (and the
                          // user hadn't already approved Overwrite for this exact stamp), ask the
                          // disk question first instead of silently trashing the newer version.
                          if (approvedBeforeConvert !== true && win.diskStamp !== "" && typeof App.fileStamp === "function") {
                              const liveStamp = String(App.fileStamp(win.file) || "");
                              const matchesDisk = (liveStamp === "" || liveStamp === win.diskStamp);
                              const alreadyApproved = (approvedBeforeConvert !== "" && liveStamp === approvedBeforeConvert);
                              if (!matchesDisk && !alreadyApproved) {
                                  win.save(run, "", false, true);
                                  return;
                              }
                          }
                          const old = win.file;
                          if (!win.write(String(App.packageFor(old))))
                              return;
                          finishConvert(old, run);
                      },
                      "convertRtfd",
                      () => {
                          const stillHolds = win.rich && hands.attachments;
                          const stillFiles = stillHolds && Docx.holdsFiles(hands.model());
                          const curWord = win.isWord(win.file);
                          if (win.file !== "" && stillHolds && !App.isPackage(win.file) && (!curWord || stillFiles || curWord === "html"))
                              return true;
                          const run = takeSaveContinuations("convertRtfd");
                          if (win.file !== "" && !win.closingForSure)
                              Qt.callLater(() => win.save(run, approvedBeforeConvert));
                          return false;
                      });
            return;
        }
        if (write(file) && then)
            then();
    }
    // Whether a place is a Word document's, an OpenDocument text's or a
    // web page's, and which ("docx", "odt", "html"; "" for none): by its
    // name, or because it is this document's own file and that is one.
    function isWord(target) {
        if (target === "")
            return "";
        return /\.docx$/i.test(target) ? "docx" : /\.odt$/i.test(target) ? "odt" : /\.(html?|xhtml)$/i.test(target) ? "html" : target === file ? format : "";
    }
    function write(target, encoding) {
        let failure;
        const word = rich ? isWord(target) : "";
        if (word === "html") {
            // As TextEdit's Settings say a web page is saved (HTML Saving Options).
            const charsets = { "utf-8": "utf-8", "utf-16": "utf-16", latin1: "iso-8859-1" };
            failure = App.write(target, Html.write(whole(), { type: Prefs.htmlType, styling: Prefs.htmlStyling, preserve: Prefs.htmlPreserve,
                                                                     charset: charsets[Prefs.htmlEncoding] ?? "utf-8" }),
                                false, charsets[Prefs.htmlEncoding] ? Prefs.htmlEncoding : "utf-8");
        } else if (word !== "") {
            failure = hands.writeDocx(target, word === "odt" ? Odt.write(whole()) : Docx.write(whole()));
        } else if (rich) {
            const model = whole();
            model.view = { width: win.width - Look.viewAside, height: win.height - Look.viewAbove };
            if (win.paged)
                model.paged = true;
            if (win.readOnly)
                model.readOnly = true;
            if (win.zoomTo !== 1)
                model.zoom = Math.round(win.zoomTo * 100);
            const rtf = Rtf.write(model);
            failure = App.isPackage(target) ? hands.writePackage(target, rtf) : App.write(target, rtf, true);
        } else {
            failure = App.write(target, hands.text(), false, encoding ?? Prefs.saveEncoding);
        }
        if (failure !== "") {
            alert.ask(qsTr("The document “%1” could not be saved.").arg(name), failure, [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
            return false;
        }
        file = target;
        format = word;
        diskStamp = (typeof App.fileStamp === "function") ? String(App.fileStamp(target) || "") : "";
        App.noteRecent(target);
        // (Saved from here, it holds what this window shows and no more.)
        lossy = false;
        hands.modified = false;
        return true;
    }
    // The first change to a document that won't be saved whole: go on in
    // a copy (this one is then as it was opened), in place, or not at all.
    function askLossy() {
        if (!lossy || !hands.modified || alert.visible || content !== null || filling || !edit)
            return;
        const back = () => {
            for (let n = 0; n < 200 && hands.modified && edit && edit.canUndo; ++n)
                edit.undo();
            hands.modified = false;
        };
        alert.ask(qsTr("Are you sure you want to modify the document in place?"),
                  qsTr("Modifying the document in place might cause you to lose some of the original formatting. Would you like to duplicate the document first?"),
                  [{ text: qsTr("Duplicate"), role: "duplicate", primary: true }, { text: qsTr("Overwrite"), role: "overwrite" },
                   { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "overwrite") {
                          win.lossy = false;
                          return;
                      }
                      if (role === "duplicate")
                          win.app.duplicate(win);
                      back();
                  });
    }
    function exportPdf() {
        Saving.show({
            name: name.replace(/\.[^.]+$/, ""),
            extension: ".pdf",
            filter: "PDF (*.pdf)",
            save: (path) => {
                if (!hands.exportPdf(Places.url(path), win.name, win.paperSize, win.pageScale)) {
                    alert.ask(qsTr("The document “%1” could not be exported as PDF.").arg(win.name),
                              qsTr("Check permissions and available disk space in the destination folder."),
                              [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                }
            },
        }, win);
    }
    function shareDocument(target) {
        if (file !== "" && !edited)
            App.shareFile(target, file);
        else
            App.shareText(target, win.name, hands.largeMode ? hands.text() : edit.getText(0, edit.length));
    }
    // The Print panel, over this window (kit/Printing.qml): the document
    // as a PDF made for the paper chosen there, which starts as the
    // document's own (Page Setup's), at Page Setup's scale.
    function printOut() {
        Printing.show({
            title: name.replace(/\.[^.]+$/, ""),
            paper: paperSize,
            make: (file, size) => hands.exportPdf(file, win.name, size, win.pageScale),
            save: () => win.exportPdf(),
        }, win);
    }

    // Closing a document with changes asks first; `then` once it is gone.
    // Pending continuations combine repeat calls (e.g. Close followed by Quit)
    // so each runs at most once on Save/Discard and Cancel cancels all of them.
    property bool closingForSure: false
    property var closeContinuations: []
    property var saveContinuationsByTag: ({})
    function addCloseContinuation(fn) {
        if (typeof fn === "function" && closeContinuations.indexOf(fn) < 0)
            closeContinuations = closeContinuations.concat([fn]);
    }
    function clearCloseContinuations() {
        closeContinuations = [];
    }
    function takeCloseContinuations() {
        const list = closeContinuations.slice();
        closeContinuations = [];
        let ran = false;
        return () => {
            if (ran)
                return;
            ran = true;
            for (let i = 0; i < list.length; ++i)
                list[i]();
        };
    }
    function addSaveContinuation(tag, fn) {
        if (typeof fn !== "function")
            return;
        const next = Object.assign({}, saveContinuationsByTag);
        const cur = Array.isArray(next[tag]) ? next[tag].slice() : [];
        if (cur.indexOf(fn) < 0)
            cur.push(fn);
        next[tag] = cur;
        saveContinuationsByTag = next;
    }
    function clearSaveContinuations(tag) {
        if (!tag) {
            saveContinuationsByTag = ({});
            return;
        }
        const next = Object.assign({}, saveContinuationsByTag);
        delete next[tag];
        saveContinuationsByTag = next;
    }
    function takeSaveContinuations(tag) {
        const cur = Array.isArray(saveContinuationsByTag[tag]) ? saveContinuationsByTag[tag].slice() : [];
        clearSaveContinuations(tag);
        let ran = false;
        return () => {
            if (ran)
                return;
            ran = true;
            for (let i = 0; i < cur.length; ++i)
                cur[i]();
        };
    }
    onClosing: (close) => {
        if (edited && !closingForSure) {
            close.accepted = false;
            askClose(null);
            return;
        }
        app.closed(win);
    }
    function askClose(then) {
        addCloseContinuation(then);
        const fresh = file === "";
        alert.ask(fresh ? qsTr("Do you want to keep this new document “%1”?").arg(name)
                        : qsTr("Do you want to save the changes made to the document “%1”?").arg(name),
                  fresh ? qsTr("You can choose to save your changes, or delete this document immediately. You can’t undo this action.")
                        : qsTr("Your changes will be lost if you don’t save them."),
                  [{ text: fresh ? qsTr("Save…") : qsTr("Save"), role: "save", primary: true },
                   { text: fresh ? qsTr("Delete") : qsTr("Revert Changes"), role: "discard", discard: true },
                   { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                  (role) => {
                      if (role === "save") {
                          const run = takeCloseContinuations();
                          win.save(() => win.finish(run));
                      } else if (role === "discard") {
                          const run = takeCloseContinuations();
                          win.finish(run);
                      } else {
                          clearCloseContinuations();
                      }
                  },
                  "close",
                  () => {
                      if (win.edited && !win.closingForSure)
                          return true;
                      if (!win.closingForSure) {
                          const run = takeCloseContinuations();
                          Qt.callLater(() => win.finish(run));
                      }
                      return false;
                  });
    }
    function finish(then) {
        const extra = takeCloseContinuations();
        clearSaveContinuations();
        alert.clearQueue();
        closingForSure = true;
        close();
        if (then)
            then();
        extra();
    }

    // Format > Make Plain Text and Make Rich Text. The document is then a
    // new one of the other kind, to be saved under a name again.
    function toggleRich() {
        const had = !hands.empty || file !== "";
        const turn = (to) => {
            if (file !== "") {
                untitledName = name.replace(/\.[^.]+$/, "");
                file = "";
                diskStamp = "";
            }
            format = "";
            lossy = false;
            to.edited = had;
            content = to;
            if (!rich && width < Look.richMinWidth)
                width = Look.richMinWidth;
            rich = !rich;
        };
        if (rich) {
            const plain = () => {
                info = {};
                turn({ text: hands.text() });
            };
            if (hands.empty)
                plain();
            else
                alert.ask(qsTr("Convert this document to plain text?"),
                          hands.attachments ? qsTr("Making a document plain text will remove all text styles, images, attachments, and document properties.")
                                            : qsTr("Making a document plain text will remove all text styles and document properties."),
                          [{ text: qsTr("OK"), role: "ok", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
                          (role) => { if (role === "ok") plain(); });
        } else {
            if (hands.largeMode) {
                alert.ask(qsTr("This document is too large to convert to rich text."),
                          qsTr("Plain text documents larger than 256 KB stay in plain text so TextEdit remains responsive."),
                          [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            const tabs = Array.from({ length: 12 }, (_, i) => 28 * (i + 1));
            turn({ model: { paragraphs: hands.text().split("\n").map(line => ({
                align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: tabs, list: null,
                runs: [{ text: line, family: Prefs.richFamily, size: Prefs.richSize, bold: false, italic: false, underline: false, strike: false,
                         color: "", background: "", script: "" }],
            })) } });
        }
    }

    // The clipboard. Where attachments are part of it, it is the Editor's
    // (they don't go through Qt's own copy); otherwise the TextEdit's.
    function copy() {
        if (edit && !(rich && hands.copy()))
            edit.copy();
    }
    function cut() {
        if (!edit || readOnly)
            return;
        if (rich && hands.copy())
            edit.remove(edit.selectionStart, edit.selectionEnd);
        else
            edit.cut();
    }
    function paste() {
        if (!edit || readOnly)
            return;
        if (rich && hands.paste())
            redraw();
        else
            edit.paste();
    }
    readonly property bool canPaste: !readOnly && ((edit?.canPaste ?? false) || (rich && hands.pasteable))
    // What the Editor puts in by a cursor of its own leaves the caret
    // drawn where it was: moved off and back, it is drawn anew.
    function redraw() {
        if (!edit || edit.selectionStart !== edit.selectionEnd)
            return;
        const at = edit.cursorPosition;
        edit.cursorPosition = at > 0 ? at - 1 : at + 1;
        edit.cursorPosition = at;
        Qt.callLater(reveal);
    }
    // Edit ▸ Attach Files…, and files dropped on the text: put in where
    // the cursor is, a picture as itself and any other file as its icon.
    function attach() {
        if (styled)
            App.chooseAttachments(win);
    }
    function attachFiles(files) {
        if (!styled || !edit || files.length === 0)
            return;
        const done = hands.attach(files);
        if (done > 0)
            redraw();
        if (done < files.length)
            alert.ask(done === 0 ? qsTr("None of the items could be attached.") : qsTr("Some of the items could not be attached."), "",
                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    // Two clicks on a file in the text open it (a place in the TextEdit).
    function openAttachmentAt(x, y) {
        if (!rich || !edit)
            return;
        const px = x - edit.leftPadding - edit.textMargin, py = y - edit.topPadding - edit.textMargin;
        const one = attached.all.find(a => px >= a.x && px < a.x + a.width && py >= a.y && py < a.y + a.height);
        if (one)
            hands.openAttachment(one.at);
    }
    property Connections chooser: Connections {
        target: App
        function onAttachmentsChosen(files, asker) {
            if (asker === win)
                win.attachFiles(files);
        }
        function onRecentsCorrupt(path) {
            alert.ask(qsTr("Recent documents couldn’t be updated."),
                      qsTr("“%1” is unreadable or corrupt and was left unchanged. Choose File ▸ Open Recent ▸ Clear Menu (or move that file aside) to reset it.").arg(path),
                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null, "recentsCorrupt");
        }
    }

    // Edit ▸ Link…: where the selection leads (or, with nothing selected,
    // the link the cursor is in), asked on the sheet. An address typed
    // without saying what kind is a web page's, or mail's if it reads as
    // one. With nothing selected and no link there, the address goes in
    // as its own text.
    function addressOf(typed) {
        const link = typed.trim().replace(/\s+/g, "");
        if (link === "" || /^[a-z][a-z0-9+.-]*:/i.test(link))
            return link;
        return (/^[^\/@]+@[^\/@]+$/.test(link) ? "mailto:" : "https://") + link;
    }
    function link() {
        if (!styled || !edit || asking)
            return;
        const here = hands.linkHere();
        linkSheet.ask(here.link, (typed) => {
            hands.setLink(here.start, here.end, win.addressOf(typed));
            if (here.start === here.end)
                win.redraw();
        });
    }
    function removeLink(at) {
        const found = hands.linkAt(at);
        if (found.link !== undefined)
            hands.setLink(found.start, found.end, "");
    }
    // The address under a place in the flickable's contents ("": none).
    function linkUnder(item, x, y) {
        if (!rich || !edit)
            return "";
        const at = item.mapToItem(edit, x, y);
        return edit.linkAt(at.x, at.y);
    }

    // Find… leaves the Replace row as it was; Find and Replace… shows it.
    function find(replacing) {
        if (replacing === true)
            findBar.replacing = true;
        finding = true;
        findBar.focusField();
    }
    // Use Selection for Find: what ⌘G then looks for, the bar left shut.
    function useSelection() {
        if (edit && edit.selectedText !== "")
            findBar.text = edit.selectedText;
    }
    // Check Document Now: the next word no dictionary has, selected.
    function checkSpelling() {
        if (!edit)
            return;
        const found = spelling.next(edit.selectionEnd);
        if (found.start === undefined)
            return;
        edit.select(found.start, found.start + found.length);
        reveal();
    }
    // Edit ▸ Substitutions, for this window: curly quotes and a long dash
    // as they are typed (kit/typing.h). A new window starts as Settings
    // say; the menu's rows then set its own.
    property bool smartQuotes: Prefs.smartQuotes && (rich || !Prefs.smartRichOnly)
    property bool smartDashes: Prefs.smartDashes && (rich || !Prefs.smartRichOnly)
    property bool smartLinks: Prefs.smartLinks && (rich || !Prefs.smartRichOnly)
    property bool dataDetectors: Prefs.dataDetectors
    property bool textReplacement: Prefs.textReplacement
    property bool smartCopyPaste: Prefs.smartCopyPaste
    property string mathSuggestion: ""
    function refreshMathSuggestion() {
        if (Prefs.mathResults === "off" || readOnly || !edit || edit.selectionStart !== edit.selectionEnd) {
            mathSuggestion = "";
            return;
        }
        const pos = edit.cursorPosition;
        if (pos <= 1) {
            mathSuggestion = "";
            return;
        }
        // Fast check on the current line tail only — never copy the full 20 MB document on every keystroke.
        const tail = String(edit.getText(Math.max(0, pos - 256), pos) || "").replace(/\u2029/g, "\n").replace(/\u2028/g, "\n");
        const curLine = tail.slice(tail.lastIndexOf("\n") + 1);
        if (!/=\s*$/.test(curLine)) {
            mathSuggestion = "";
            return;
        }
        const before = String(edit.getText(Math.max(0, pos - 65536), pos) || "").replace(/\u2029/g, "\n").replace(/\u2028/g, "\n");
        const solved = MathNotes.evaluateMathNotes(before, { places: 8, grouped: true });
        const last = solved.lines.length > 0 ? solved.lines[solved.lines.length - 1] : null;
        mathSuggestion = (last && last.kind === "eval" && last.formatted !== "") ? last.formatted : "";
    }
    function acceptMathSuggestion() {
        if (mathSuggestion === "" || readOnly || !edit)
            return false;
        const pos = edit.cursorPosition;
        const prevChar = pos > 0 ? String(edit.getText(pos - 1, pos) || "") : "";
        const text = (prevChar === " " ? "" : " ") + mathSuggestion;
        mathSuggestion = "";
        edit.insert(pos, text);
        edit.cursorPosition = pos + text.length;
        return true;
    }
    function smartKey(event) {
        if (readOnly || (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
            return false;
        if (mathSuggestion !== "") {
            if (event.key === Qt.Key_Tab || (Prefs.mathResults === "insert" && event.key === Qt.Key_Space))
                return acceptMathSuggestion();
            if (event.key === Qt.Key_Escape) {
                mathSuggestion = "";
                return true;
            }
        }
        const isBoundary = event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Tab
            || (event.text.length === 1 && ".,;:!?".includes(event.text));
        if (Prefs.autoCorrect && Prefs.spelling && (!Prefs.spellRichOnly || rich) && edit.selectionStart === edit.selectionEnd && isBoundary) {
            const fix = spelling.autoCorrect(edit.selectionStart);
            if (fix.replacement !== undefined) {
                spelling.replace(fix.start, fix.length, fix.replacement);
                edit.cursorPosition = fix.start + fix.replacement.length;
            }
        }
        if (rich && smartLinks && edit.selectionStart === edit.selectionEnd
                && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Tab)) {
            const hit = typing.detectLink(edit, edit.selectionStart);
            if (hit.url !== undefined && hands.linkAt(hit.start).link === undefined)
                hands.setLink(hit.start, hit.end, hit.url);
        }
        if (!(smartQuotes || smartDashes || textReplacement))
            return false;
        return typing.typed(edit, event.text, smartQuotes, smartDashes, textReplacement);
    }
    // Edit ▸ Transformations and Paste and Match Style.
    function transform(how) {
        if (edit && !readOnly)
            typing.transform(edit, edit.textDocument, how);
    }
    function startSpeaking() {
        if (!edit)
            return;
        const spoken = edit.selectedText !== "" ? edit.selectedText : (hands.largeMode ? hands.text() : edit.getText(0, edit.length));
        App.speak(spoken);
    }
    function stopSpeaking() {
        App.stopSpeaking();
    }
    function pastePlain() {
        if (edit && !readOnly)
            typing.pastePlain(edit, edit.textDocument, smartCopyPaste);
    }
    function show(found) {
        if (found.start === undefined)
            return false;
        if (hands.largeMode) {
            const mapped = hands.revealRange(found.start, found.end);
            edit.select(mapped.localStart, mapped.localEnd);
        } else {
            edit.select(found.start, found.end);
        }
        reveal();
        return true;
    }
    readonly property bool hasFindQuery: findBar.text !== ""
    function findNext(direction) {
        if (findBar.text === "") {
            find();
            return;
        }
        const anchor = direction < 0 ? hands.toGlobal(edit.selectionStart) : hands.toGlobal(edit.selectionEnd);
        show(hands.find(findBar.text, anchor, direction < 0));
    }
    function endFind() {
        finding = false;
        takeKeys();
    }
    // The cursor (or what was found) scrolled into sight.
    // (Not before the window has a size: a view of no height would be
    // scrolled down to show a cursor that is at the top.)
    function reveal() {
        if (!edit || flick.height <= 0)
            return;
        const at = edit.cursorRectangle;
        const top = (holder.y + at.y) * zoom, bottom = (holder.y + at.y + at.height) * zoom;
        if (top < flick.contentY)
            flick.contentY = Math.max(0, top - 4);
        else if (bottom > flick.contentY + flick.height)
            flick.contentY = Math.min(Math.max(0, flick.contentHeight - flick.height), bottom - flick.height + 4);
    }

    // A new document's window is as wide and tall as TextEdit's Settings
    // say (Prefs.windowSize), within the screen.
    function sizeAsNew() {
        if (reverting)
            return;
        const size = Prefs.windowSize(rich);
        width = Math.max(rich ? Look.richMinWidth : Look.minWidth, Math.min(Screen.width - 40, size.width));
        height = Math.max(Look.minHeight, Math.min(Screen.height - 140, size.height));
    }
    width: Look.richWidth
    height: Look.richHeight
    minimumWidth: rich ? Look.richMinWidth : Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: name

    readonly property Appearance appearance: Appearance {}
    MenuBar { doc: win }
    // Spelling as it is typed (kit/spelling.h, the system's dictionaries):
    // red dots under a word none of them has, drawn over the text below,
    // and on such a word the shortcut menu starts with what may have been
    // meant, as a Mac's. The document itself is left as typed.
    Spelling {
        id: spelling
        document: win.edit ? win.edit.textDocument : null
        cursorPosition: win.edit?.cursorPosition ?? 0
        active: Prefs.spelling && !win.readOnly
        viewTop: flick.contentY / win.zoom - holder.y
        viewBottom: (flick.contentY + flick.height) / win.zoom - holder.y
        across: win.edit?.width ?? 0
    }
    Typing { id: typing }
    // The selection's shape as a Mac draws it (kit/selection.h): whole
    // lines to the text's edges, drawn under the TextEdit's own coloring.
    SelectionShape {
        id: shape
        document: win.edit ? win.edit.textDocument : null
        start: win.edit?.selectionStart ?? 0
        end: win.edit?.selectionEnd ?? 0
        viewTop: flick.contentY / win.zoom - holder.y
        viewBottom: (flick.contentY + flick.height) / win.zoom - holder.y
        laid: win.laid
        cells: true
    }
    Editor {
        id: hands
        document: win.edit ? win.edit.textDocument : null
        // (The paper's darkness: View ▸ Use Dark Background for Windows.)
        dark: Look.paperDark
        // (A highlighter's own color is the accent's.)
        accent: Theme.accent.bg
        // (Not while a document goes in: the Editor builds it by its own
        // changing methods.)
        readOnly: win.readOnly && !win.filling
        cursorPosition: win.edit?.cursorPosition ?? 0
        selectionStart: win.edit?.selectionStart ?? 0
        selectionEnd: win.edit?.selectionEnd ?? 0
        onFormatChanged: {
            win.tellPanels();
            marks.revision += 1;
        }
        onTablesChanged: win.laid += 1
        onModifiedChanged: win.askLossy()
    }
    Loader {
        id: propertiesPanel
        active: false
        sourceComponent: PropertiesPanel {
            doc: win
            transientParent: win
        }
    }
    Loader {
        id: linePanel
        active: false
        sourceComponent: SelectLinePanel {
            doc: win
            transientParent: win
        }
    }
    Loader {
        id: spellingWindow
        active: false
        sourceComponent: SpellingWindow {
            owner: win
            edit: win.edit
            spelling: spelling
            readOnly: win.readOnly
            revealFn: () => win.reveal()
            transientParent: win
        }
    }
    Loader {
        id: substitutionsWindow
        active: false
        sourceComponent: SubstitutionsWindow {
            owner: win
            smartDashes: win.smartDashes
            smartLinks: win.smartLinks
            textReplacement: win.textReplacement
            smartQuotes: win.smartQuotes
            doubleQuoteStyle: typing.doubleQuoteStyle
            singleQuoteStyle: typing.singleQuoteStyle
            transientParent: win
            onSmartDashesToggled: (v) => win.smartDashes = v
            onSmartLinksToggled: (v) => { if (win.rich) win.smartLinks = v; }
            onTextReplacementToggled: (v) => win.textReplacement = v
            onSmartQuotesToggled: (v) => win.smartQuotes = v
            onDoubleQuoteStyleSelected: (v) => typing.doubleQuoteStyle = v
            onSingleQuoteStyleSelected: (v) => typing.singleQuoteStyle = v
            onReplaceAllRequested: win.applySubstitutions(false)
            onReplaceInSelectionRequested: win.applySubstitutions(true)
            onTextSettingsRequested: Preferences.show("TextEditor", "SettingsWindow")
        }
    }
    Loader {
        id: tablePanel
        active: false
        sourceComponent: TablePanel {
            doc: win
            editor: hands
            transientParent: win
        }
    }

    Component.onCompleted: {
        paged = Prefs.wrapToPage;
        ruled = Prefs.ruler;
        let failure = "";
        if (opening !== "") {
            failure = load(opening);
            if (failure !== "")
                untitledName = App.name(opening);
            opening = "";
        } else if (content === null) {
            // (A duplicate comes with its text, its size and its properties.)
            sizeAsNew();
            info = Prefs.newInfo();
        }
        holder.active = true;
        visible = true;
        if (failure !== "") {
            alert.ask(qsTr("The document “%1” could not be opened.").arg(untitledName), failure,
                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], () => win.finish(null));
        } else if (App.find !== "") {
            findBar.text = App.find;
            finding = true;
        }
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
        }
    }

    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; onActivated: win.act("new", () => win.app.newDocument()); onActivatedAmbiguously: win.act("new", () => win.app.newDocument()) }
    Shortcut { sequences: ["Ctrl+O", "Meta+O"]; onActivated: win.act("open", () => App.chooseFiles()); onActivatedAmbiguously: win.act("open", () => App.chooseFiles()) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+Shift+W", "Meta+Shift+W"]; onActivated: win.act("wrap", () => win.paged = !win.paged); onActivatedAmbiguously: win.act("wrap", () => win.paged = !win.paged) }
    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: win.act("settings", () => Preferences.show("TextEditor", "SettingsWindow")); onActivatedAmbiguously: win.act("settings", () => Preferences.show("TextEditor", "SettingsWindow")) }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; onActivated: win.act("save", () => win.save(null)); onActivatedAmbiguously: win.act("save", () => win.save(null)) }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; onActivated: win.act("duplicate", () => win.app.duplicate(win)); onActivatedAmbiguously: win.act("duplicate", () => win.app.duplicate(win)) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; onActivated: win.act("print", win.printOut); onActivatedAmbiguously: win.act("print", win.printOut) }
    Shortcut { sequences: ["Ctrl+Shift+P", "Meta+Shift+P"]; onActivated: win.act("pageSetup", win.pageSetup); onActivatedAmbiguously: win.act("pageSetup", win.pageSetup) }
    Shortcut { sequences: ["Ctrl+Alt+P", "Meta+Alt+P"]; onActivated: win.act("properties", win.showProperties); onActivatedAmbiguously: win.act("properties", win.showProperties) }
    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: win.readOnlyUndo.length > 0 || (hands.largeMode && !win.readOnly); onActivated: win.act("undoReadOnly", win.undoAction); onActivatedAmbiguously: win.act("undoReadOnly", win.undoAction) }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: win.readOnlyRedo.length > 0 || (hands.largeMode && !win.readOnly); onActivated: win.act("redoReadOnly", win.redoAction); onActivatedAmbiguously: win.act("redoReadOnly", win.redoAction) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", win.app.quit); onActivatedAmbiguously: win.act("quit", win.app.quit) }
    Shortcut { sequences: ["Ctrl+T", "Meta+T"]; enabled: win.rich; onActivated: win.act("fonts", win.showFonts); onActivatedAmbiguously: win.act("fonts", win.showFonts) }
    Shortcut { sequences: ["Ctrl+Shift+C", "Meta+Shift+C"]; enabled: win.rich; onActivated: win.act("colors", win.showColors); onActivatedAmbiguously: win.act("colors", win.showColors) }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; onActivated: win.act("find", () => win.find(false)); onActivatedAmbiguously: win.act("find", () => win.find(false)) }
    Shortcut { sequences: ["Ctrl+Alt+F", "Meta+Alt+F"]; onActivated: win.act("findReplace", () => win.find(true)); onActivatedAmbiguously: win.act("findReplace", () => win.find(true)) }
    Shortcut { sequences: ["Ctrl+E", "Meta+E"]; onActivated: win.act("useSelection", win.useSelection); onActivatedAmbiguously: win.act("useSelection", win.useSelection) }
    Shortcut { sequences: ["Ctrl+J", "Meta+J"]; onActivated: win.act("jump", win.reveal); onActivatedAmbiguously: win.act("jump", win.reveal) }
    Shortcut { sequences: ["Ctrl+;", "Meta+;"]; onActivated: win.act("checkSpelling", win.checkSpelling); onActivatedAmbiguously: win.act("checkSpelling", win.checkSpelling) }
    Shortcut { sequences: ["Ctrl+Shift+;", "Ctrl+:", "Meta+Shift+;", "Meta+:"]; onActivated: win.act("showSpelling", win.showSpelling); onActivatedAmbiguously: win.act("showSpelling", win.showSpelling) }
    Shortcut { sequences: ["Ctrl+Shift+A", "Meta+Shift+A"]; enabled: win.styled; onActivated: win.act("attach", win.attach); onActivatedAmbiguously: win.act("attach", win.attach) }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; onActivated: win.act("duplicate", () => win.app.duplicate(win)); onActivatedAmbiguously: win.act("duplicate", () => win.app.duplicate(win)) }
    Shortcut { sequences: ["Ctrl+K", "Meta+K"]; enabled: win.styled; onActivated: win.act("link", win.link); onActivatedAmbiguously: win.act("link", win.link) }
    Shortcut { sequences: ["Ctrl+Alt+Shift+V", "Meta+Alt+Shift+V"]; onActivated: win.act("pastePlain", win.pastePlain); onActivatedAmbiguously: win.act("pastePlain", win.pastePlain) }
    Shortcut { sequences: ["Ctrl+G", "Meta+G"]; onActivated: win.act("findNext", () => win.findNext(1)); onActivatedAmbiguously: win.act("findNext", () => win.findNext(1)) }
    Shortcut { sequences: ["Ctrl+Shift+G", "Meta+Shift+G"]; onActivated: win.act("findPrevious", () => win.findNext(-1)); onActivatedAmbiguously: win.act("findPrevious", () => win.findNext(-1)) }
    Shortcut { sequences: ["Ctrl+B", "Meta+B"]; enabled: win.styled; onActivated: win.act("bold", () => win.format("bold")); onActivatedAmbiguously: win.act("bold", () => win.format("bold")) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; enabled: win.styled; onActivated: win.act("italic", () => win.format("italic")); onActivatedAmbiguously: win.act("italic", () => win.format("italic")) }
    Shortcut { sequences: ["Ctrl+U", "Meta+U"]; enabled: win.styled; onActivated: win.act("underline", () => win.format("underline")); onActivatedAmbiguously: win.act("underline", () => win.format("underline")) }
    Shortcut { sequences: ["Ctrl++", "Ctrl+=", "Meta++", "Meta+="]; enabled: win.styled; onActivated: win.act("bigger", () => win.format("bigger")); onActivatedAmbiguously: win.act("bigger", () => win.format("bigger")) }
    Shortcut { sequences: ["Ctrl+-", "Meta+-"]; enabled: win.styled; onActivated: win.act("smaller", () => win.format("smaller")); onActivatedAmbiguously: win.act("smaller", () => win.format("smaller")) }
    Shortcut { sequences: ["Ctrl+{", "Meta+{"]; enabled: win.styled; onActivated: win.act("left", () => win.format("left")); onActivatedAmbiguously: win.act("left", () => win.format("left")) }
    Shortcut { sequences: ["Ctrl+|", "Meta+|"]; enabled: win.styled; onActivated: win.act("center", () => win.format("center")); onActivatedAmbiguously: win.act("center", () => win.format("center")) }
    Shortcut { sequences: ["Ctrl+}", "Meta+}"]; enabled: win.styled; onActivated: win.act("right", () => win.format("right")); onActivatedAmbiguously: win.act("right", () => win.format("right")) }
    Shortcut { sequences: ["Ctrl+Shift+T", "Meta+Shift+T"]; enabled: !win.readOnly; onActivated: win.act("toggleRich", win.toggleRich); onActivatedAmbiguously: win.act("toggleRich", win.toggleRich) }
    Shortcut { sequences: ["Ctrl+L", "Meta+L"]; onActivated: win.act("selectLine", win.showSelectLine); onActivatedAmbiguously: win.act("selectLine", win.showSelectLine) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; enabled: win.rich; onActivated: win.act("ruler", () => win.ruled = !win.ruled); onActivatedAmbiguously: win.act("ruler", () => win.ruled = !win.ruled) }
    Shortcut { sequences: ["Ctrl+Alt+C", "Meta+Alt+C"]; enabled: win.rich; onActivated: win.act("copyStyle", hands.copyStyle); onActivatedAmbiguously: win.act("copyStyle", hands.copyStyle) }
    Shortcut { sequences: ["Ctrl+Alt+V", "Meta+Alt+V"]; enabled: win.styled; onActivated: win.act("pasteStyle", hands.pasteStyle); onActivatedAmbiguously: win.act("pasteStyle", hands.pasteStyle) }
    Shortcut { sequences: ["Meta+Ctrl+C"]; enabled: win.rich; onActivated: win.act("copyRuler", hands.copyRuler); onActivatedAmbiguously: win.act("copyRuler", hands.copyRuler) }
    Shortcut { sequences: ["Meta+Ctrl+V"]; enabled: win.styled; onActivated: win.act("pasteRuler", hands.pasteRuler); onActivatedAmbiguously: win.act("pasteRuler", hands.pasteRuler) }
    Shortcut { sequences: ["Ctrl+0", "Meta+0"]; onActivated: win.act("actualSize", () => win.setZoom(1)); onActivatedAmbiguously: win.act("actualSize", () => win.setZoom(1)) }
    Shortcut { sequences: ["Ctrl+Shift+.", "Ctrl+>", "Ctrl+Shift+>", "Meta+Shift+.", "Meta+>", "Meta+Shift+>"]; onActivated: win.act("zoomIn", win.zoomIn); onActivatedAmbiguously: win.act("zoomIn", win.zoomIn) }
    Shortcut { sequences: ["Ctrl+Shift+,", "Ctrl+<", "Ctrl+Shift+<", "Meta+Shift+,", "Meta+<", "Meta+Shift+<"]; onActivated: win.act("zoomOut", win.zoomOut); onActivatedAmbiguously: win.act("zoomOut", win.zoomOut) }
    Shortcut { sequences: ["Ctrl+Alt+[", "Meta+Alt+["]; enabled: win.styled; onActivated: win.act("tighten", () => hands.kern("tighten")); onActivatedAmbiguously: win.act("tighten", () => hands.kern("tighten")) }
    Shortcut { sequences: ["Ctrl+Alt+]", "Meta+Alt+]"]; enabled: win.styled; onActivated: win.act("loosen", () => hands.kern("loosen")); onActivatedAmbiguously: win.act("loosen", () => hands.kern("loosen")) }

    Component {
        id: richEdit
        TextEdit {
            textFormat: TextEdit.RichText
            font.family: Prefs.richFamily
            font.pointSize: Prefs.richSize
            font.hintingPreference: Font.PreferNoHinting
            renderType: TextEdit.NativeRendering
            leftPadding: Look.richInset
            rightPadding: Look.richInset
            onContentSizeChanged: win.laid += 1
            onWidthChanged: win.laid += 1
            onTextChanged: {
                win.laid += 1;
                win.refreshMathSuggestion();
                if (!win.filling && !win.readOnly) {
                    if (win.readOnlyUndo.length > 0) win.readOnlyUndo = [];
                    if (win.readOnlyRedo.length > 0) win.readOnlyRedo = [];
                }
            }
            onCursorPositionChanged: win.refreshMathSuggestion()
            TapHandler {
                acceptedButtons: Qt.LeftButton
                onDoubleTapped: (point) => win.openAttachmentAt(point.position.x, point.position.y)
            }
            Keys.onPressed: (event) => {
                if (inputMethodComposing) {
                    event.accepted = false;
                    return;
                }
                // A list's keys: Return in an empty item ends the list,
                // Tab and Shift-Tab move an item a level.
                const bare = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
                // The clipboard's keys are the window's: a copy may hold
                // attachments, a paste be files or a picture.
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier))
                        && (event.key === Qt.Key_C || event.key === Qt.Key_X || event.key === Qt.Key_V)) {
                    if (event.key === Qt.Key_C)
                        win.copy();
                    else if (event.key === Qt.Key_X)
                        win.cut();
                    else
                        win.paste();
                    event.accepted = true;
                    return;
                }
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && bare && !(event.modifiers & Qt.ShiftModifier))
                    event.accepted = hands.returnInList();
                else if ((event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) && bare && hands.table.rows !== undefined) {
                    // In a table: to the next cell, or the one before.
                    win.tableGo(hands.tableKey(event.key === Qt.Key_Tab ? "tab" : "backtab"));
                    event.accepted = true;
                } else if (event.key === Qt.Key_Tab && bare)
                    event.accepted = win.mathSuggestion !== "" ? win.acceptMathSuggestion() : hands.indentList(1);
                else if (event.key === Qt.Key_Backtab && bare)
                    event.accepted = hands.indentList(-1);
                else
                    event.accepted = win.smartKey(event);
            }
        }
    }
    Component {
        id: plainEdit
        TextEdit {
            textFormat: TextEdit.PlainText
            font.family: Prefs.plainFont
            font.pointSize: Prefs.plainSize
            font.hintingPreference: Font.PreferNoHinting
            renderType: TextEdit.NativeRendering
            leftPadding: Look.plainInset
            rightPadding: Look.plainInset
            onContentSizeChanged: {
                win.laid += 1;
                if (hands.largeMode)
                    hands.setLargeMetrics(implicitHeight, Math.max(100, width - leftPadding - rightPadding));
            }
            onWidthChanged: win.laid += 1
            onTextChanged: {
                win.laid += 1;
                win.refreshMathSuggestion();
                if (!win.filling && !win.readOnly) {
                    if (win.readOnlyUndo.length > 0) win.readOnlyUndo = [];
                    if (win.readOnlyRedo.length > 0) win.readOnlyRedo = [];
                }
            }
            onCursorPositionChanged: win.refreshMathSuggestion()
            Keys.onPressed: (event) => {
                if (inputMethodComposing) {
                    event.accepted = false;
                    return;
                }
                if (hands.largeMode && !win.readOnly && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
                        && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Z) {
                    if (event.modifiers & Qt.ShiftModifier)
                        win.redoAction();
                    else
                        win.undoAction();
                    event.accepted = true;
                    return;
                }
                const bare = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
                if (event.key === Qt.Key_Tab && bare && win.mathSuggestion !== "") {
                    event.accepted = win.acceptMathSuggestion();
                    return;
                }
                event.accepted = win.smartKey(event);
            }
        }
    }

    Item {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        Rectangle {
            z: 999
            visible: Theme.increaseContrast || Theme.showBorders
            anchors.fill: parent
            radius: win.corner
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#9a9a9a" : "#444444"
        }

        // Under the bars: the ruler, the Find bar and the text, cut to the
        // window's bottom corners.
        Item {
            id: body
            y: win.barred ? win.formatBar : win.titleBar
            width: parent.width
            height: parent.height - y
            // (The off-screen renderer draws no masks: a grab goes without.)
            layer.enabled: !win.maximized && Qt.platform.pluginName !== "offscreen"
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle { anchors.fill: parent; color: win.paged ? Look.desk : Look.page }

            Ruler {
                id: ruler
                objectName: "textEditRuler"
                visible: win.lined
                width: parent.width
                height: win.lined ? win.rulerEnd - win.formatBar : 0
                window: win
                zoom: win.zoom
                enabled: !win.readOnly
                textWidth: win.paged ? win.paper.width - 2 * win.pageMargin : flick.width / win.zoom - 2 * Look.richInset
                origin: win.paged ? win.pageMargin * win.zoom + 0.5 - flick.contentX : Look.richInset * win.zoom + 0.5
                onMarkerInputRequested: (kind, pts) => win.openRulerMarkerSheet(kind, pts)
            }
            FindBar {
                id: findBar
                objectName: "editorFindBar"
                visible: win.finding
                y: ruler.height
                width: parent.width
                window: win
                onNext: (direction) => win.findNext(direction)
                onDone: win.endFind()
                onTextChanged: looking.restart()
                onReplaceOne: {
                    if (win.readOnly || !win.edit)
                        return;
                    const chosen = win.edit.selectedText;
                    if (chosen !== "" && chosen.toLowerCase() === text.toLowerCase())
                        hands.replace(hands.toGlobal(win.edit.selectionStart), hands.toGlobal(win.edit.selectionEnd), replacement);
                    win.findNext(1);
                    matches = hands.count(text);
                }
                onReplaceEvery: {
                    if (win.readOnly || !win.edit || text === "")
                        return;
                    hands.replaceAll(text, replacement);
                    matches = hands.count(text);
                }
            }
            // What's typed in the Find bar is looked for a moment after the
            // typing stops, from where the selection begins.
            Timer {
                id: looking
                interval: 150
                onTriggered: {
                    findBar.matches = findBar.text === "" ? -1 : hands.count(findBar.text);
                    if (findBar.matches > 0)
                        win.show(hands.find(findBar.text, hands.toGlobal(win.edit.selectionStart), false));
                }
            }

            Flickable {
                id: flick
                y: ruler.height + (win.finding ? findBar.height : 0)
                width: parent.width
                height: parent.height - y
                contentWidth: win.paged ? Math.max(width, win.paper.width * win.zoom) : width
                contentHeight: win.paged ? hands.pages * win.pageStep * win.zoom
                    : (hands.largeMode ? Math.max(hands.largeContentHeight, height / win.zoom) * win.zoom
                        : (holder.item ? holder.item.height * win.zoom : height))
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                onContentYChanged: if (hands.largeMode) hands.syncViewport(contentY / win.zoom, height / win.zoom, Math.max(100, width / win.zoom - 2 * Look.plainInset))
                onHeightChanged: if (hands.largeMode) hands.syncViewport(contentY / win.zoom, height / win.zoom, Math.max(100, width / win.zoom - 2 * Look.plainInset))
                onWidthChanged: if (hands.largeMode) hands.syncViewport(contentY / win.zoom, height / win.zoom, Math.max(100, width / win.zoom - 2 * Look.plainInset))

                // Two-finger trackpad pinch-to-zoom (continuous 0.25x–16x, as on macOS).
                PinchHandler {
                    target: null
                    property real startZoom: 1
                    onActiveChanged: {
                        if (active)
                            startZoom = win.zoom;
                    }
                    onActiveScaleChanged: {
                        if (active)
                            win.setZoom(startZoom * activeScale, true);
                    }
                }
                // (On light paper in a dark window the thumb is dark.)
                Controls.ScrollBar.vertical: ScrollThumb { ink: Look.paperDark === Look.dark ? Theme.color.label.tertiary : "#59000000"; paperDark: Look.paperDark }
                Controls.ScrollBar.horizontal: ScrollThumb { ink: Look.paperDark === Look.dark ? Theme.color.label.tertiary : "#59000000"; paperDark: Look.paperDark }

                // All that scrolls, on one sheet: View ▸ Zoom In and Zoom
                // Out make it larger and smaller from its top left, and
                // the text wraps at what the window then has room for.
                Item {
                    id: sheet
                    width: flick.contentWidth / win.zoom
                    height: flick.contentHeight / win.zoom
                    scale: win.zoom
                    transformOrigin: Item.TopLeft

                    // The pages: each a sheet (which only Light tells from the
                    // ground) with a hairline one out from where its text goes.
                    Repeater {
                        model: win.paged ? hands.pages : 0

                        Rectangle {
                            required property int index
                            y: index * win.pageStep
                            width: win.paper.width
                            height: win.paper.height
                            color: Look.page

                            Rectangle {
                                // (A screen pixel at the least, however small the page shows.)
                                readonly property real line: Math.max(1, 1 / win.zoomTo)
                                x: win.pageMargin - holder.inset - line
                                y: win.pageMargin - line
                                width: parent.width - 2 * (win.pageMargin - holder.inset) + 2 * line
                                height: parent.height - 2 * win.pageMargin + 2 * line
                                color: "transparent"
                                border.width: line
                                border.color: Look.pageLine
                            }
                        }
                    }

                    // A table's cells, of which the text's own drawing shows
                    // nothing: each one's fill, under the selection.
                    Item {
                        id: tables
                        x: holder.x + (holder.item ? holder.item.leftPadding + holder.item.textMargin : 0)
                        y: holder.y + (holder.item ? holder.item.topPadding + holder.item.textMargin : 0)
                        readonly property var cells: win.rich && holder.item ? hands.tableCells : []
                        // The lines of cells whose sides aren't alike, thin
                        // ones first, on whole pixels as a border all round
                        // is.
                        readonly property var lines: {
                            const out = [];
                            for (const cell of cells) {
                                if (!cell.edged)
                                    continue;
                                for (const line of cell.lines) {
                                    const w = Math.max(win.hair, line.w), half = w / 2;
                                    const x0 = Math.round(cell.x - half), y0 = Math.round(cell.y - half);
                                    const x1 = Math.round(cell.x + cell.width + half), y1 = Math.round(cell.y + cell.height + half);
                                    const across = line.side === 0 || line.side === 2;
                                    out.push({ x: line.side === 3 ? x1 - w : x0, y: line.side === 2 ? y1 - w : y0,
                                               width: across ? x1 - x0 : w, height: across ? w : y1 - y0, w: w, color: line.color });
                                }
                            }
                            return out.sort((a, b) => a.w - b.w);
                        }
                        Repeater {
                            model: tables.cells.filter(cell => cell.fill !== undefined)
                            Rectangle {
                                required property var modelData
                                x: modelData.x
                                y: modelData.y
                                width: modelData.width
                                height: modelData.height
                                color: modelData.fill
                            }
                        }
                    }
                    // A highlighter's fills, which the text's own drawing
                    // doesn't do: under each highlighted stretch a rounded
                    // box as AppKit draws one (the Editor says where), in
                    // the scheme's pale color; the words are in its ink.
                    Item {
                        id: marks
                        x: tables.x
                        y: tables.y
                        property int revision: 0
                        readonly property var boxes: {
                            win.laid;
                            revision;
                            return win.rich && holder.item ? hands.marks(shape.viewTop - 40, shape.viewBottom + 40) : [];
                        }
                        Repeater {
                            model: marks.boxes
                            Rectangle {
                                required property var modelData
                                x: modelData.x
                                y: modelData.y
                                width: modelData.width
                                height: modelData.height
                                radius: Math.min(height * 0.21, width / 2)
                                color: modelData.color
                            }
                        }
                    }
                    Item {
                        x: holder.x + (holder.item ? holder.item.leftPadding + holder.item.textMargin : 0)
                        y: holder.y + (holder.item ? holder.item.topPadding + holder.item.textMargin : 0)
                        Repeater {
                            model: shape.rects
                            Rectangle {
                                required property rect modelData
                                x: modelData.x
                                y: modelData.y
                                width: modelData.width
                                height: modelData.height
                                color: win.looksActive ? Look.selection : Look.selectionInactive
                            }
                        }
                    }
                    // Each cell's border, half of it either side of the line
                    // between two cells (a thicker one lies over its
                    // neighbors'), in the document's own color whatever the
                    // appearance, as a Mac draws them. (No line is thinner
                    // than a pixel of the screen: a word processor's
                    // hairlines are a twentieth of a point, and a Rectangle
                    // with such a border draws a hole in the window.)
                    Item {
                        x: tables.x
                        y: tables.y
                        Repeater {
                            model: tables.cells.filter(cell => cell.border > 0 && !cell.edged).sort((a, b) => a.border - b.border)
                            Rectangle {
                                required property var modelData
                                readonly property real line: Math.max(win.hair, modelData.border)
                                readonly property real out: line / 2
                                x: Math.round(modelData.x - out)
                                y: Math.round(modelData.y - out)
                                width: Math.round(modelData.x + modelData.width + out) - x
                                height: Math.round(modelData.y + modelData.height + out) - y
                                color: "transparent"
                                border.width: line
                                border.color: modelData.borderColor
                            }
                        }
                        // A cell whose sides aren't alike (a rule under a
                        // heading row, lines above and below only): each
                        // side's line where the border all round would have
                        // it.
                        Repeater {
                            model: tables.lines
                            Rectangle {
                                required property var modelData
                                x: modelData.x
                                y: modelData.y
                                width: modelData.width
                                height: modelData.height
                                color: modelData.color
                            }
                        }
                    }
                    Loader {
                        id: holder
                        active: false
                        sourceComponent: win.rich ? richEdit : plainEdit
                        // The room the TextEdit leaves either side of its text.
                        readonly property real inset: win.rich ? Look.richInset : Look.plainInset
                        x: win.paged ? win.pageMargin - inset : 0
                        y: hands.largeMode ? hands.windowY : 0
                        onLoaded: {
                            item.width = Qt.binding(() => win.paged ? win.paper.width - 2 * (win.pageMargin - holder.inset) : flick.width / win.zoom);
                            item.height = Qt.binding(() => win.paged ? item.implicitHeight : Math.max(item.implicitHeight, flick.height / win.zoom));
                            item.readOnly = Qt.binding(() => win.readOnly);
                            item.selectByKeyboard = true;
                            item.wrapMode = TextEdit.Wrap;
                            item.tabStopDistance = 28;
                            item.topPadding = Qt.binding(() => win.paged ? 0 : Look.richTopInset);
                            item.bottomPadding = Qt.binding(() => win.paged ? 0 : 6);
                            item.color = Qt.binding(() => Look.text);
                            item.selectionColor = Qt.binding(() => win.looksActive ? Look.selection : Look.selectionInactive);
                            item.selectedTextColor = Qt.binding(() => Look.text);
                            item.selectByMouse = true;
                            item.persistentSelection = true;
                            item.cursorDelegate = caret;
                            item.cursorRectangleChanged.connect(win.reveal);
                            win.fill();
                            win.turnPages();
                        }
                    }
                    // The files the text holds, each drawn where the Editor
                    // says its character is (the text's own drawing leaves its
                    // room empty: src/attachments.cpp says why): a picture as
                    // large as its file says and cut off where its paragraph's
                    // text ends, any other file as its icon. One selected is
                    // under the selection's color, as text is.
                    Item {
                        id: attached
                        x: holder.x + (holder.item ? holder.item.leftPadding + holder.item.textMargin : 0)
                        y: holder.y + (holder.item ? holder.item.topPadding + holder.item.textMargin : 0)
                        readonly property var all: win.rich && holder.item && win.laid >= 0 && hands.pages > 0 ? hands.attachmentsIn(0, 1073741823) : []
                        readonly property int from: holder.item?.selectionStart ?? 0
                        readonly property int to: holder.item?.selectionEnd ?? 0
                        // (What the text's own drawing colors left of a
                        // selected one that begins a centered line: covered,
                        // in the page's color, or the selection's when it
                        // came into this line from the one before.)
                        Repeater {
                            model: attached.all.filter(one => one.gap > 0 && one.at >= attached.from && one.at < attached.to)
                            Rectangle {
                                required property var modelData
                                x: modelData.x - modelData.gap
                                y: modelData.lineY
                                width: modelData.gap
                                height: modelData.lineHeight
                                color: attached.from < modelData.at ? (win.looksActive ? Look.selection : Look.selectionInactive) : Look.page
                            }
                        }
                        Repeater {
                            model: attached.all
                            Item {
                                id: one
                                required property var modelData
                                x: modelData.x
                                y: modelData.y
                                width: modelData.width
                                height: modelData.height
                                clip: true
                                Image {
                                    width: one.modelData.whole
                                    height: one.height
                                    sourceSize: Qt.size(Math.ceil(width * Math.max(1, win.zoomTo)), Math.ceil(height * Math.max(1, win.zoomTo)))
                                    source: "image://attachment/" + one.modelData.id
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    visible: one.modelData.at >= attached.from && one.modelData.at < attached.to
                                    color: win.looksActive ? Look.selection : Look.selectionInactive
                                    opacity: 0.5
                                }
                            }
                        }
                    }
                    // Files dragged in from elsewhere land where they are let go.
                    DropArea {
                        id: fileDropArea
                        objectName: "textEditDropArea"
                        anchors.fill: holder
                        enabled: win.styled && !win.asking && !win.readOnly
                        function dropFileUrls(ev) {
                            const out = [];
                            const raw = ev.urls;
                            if (raw && raw.length > 0) {
                                for (let i = 0; i < raw.length; ++i)
                                    out.push(String(raw[i]));
                            }
                            if (out.length === 0 && typeof ev.getDataAsString === "function") {
                                const rawList = String(ev.getDataAsString("text/uri-list") || ev.getDataAsString("application/x-ambrosia-uri-list") || "");
                                const lines = rawList.split(/\r?\n/);
                                for (let i = 0; i < lines.length; ++i) {
                                    const s = lines[i].trim();
                                    if (s !== "" && !s.startsWith("#"))
                                        out.push(s);
                                }
                            }
                            return out;
                        }
                        onEntered: (drag) => {
                            const fmts = drag.formats || [];
                            const hasUri = drag.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                            if (!hasUri) { drag.accepted = false; return; }
                            const urls = Array.from(drag.urls ?? [], url => url.toString());
                            drag.accepted = urls.length === 0 || urls.some(u => u.startsWith("file://"));
                        }
                        onDropped: (drop) => {
                            const fmts = drop.formats || [];
                            const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                            if (!hasUri || !win.edit || !win.styled || win.readOnly)
                                return;
                            const urls = dropFileUrls(drop).filter(u => u.startsWith("file://"));
                            if (urls.length === 0)
                                return;
                            const at = mapToItem(win.edit, drop.x, drop.y);
                            win.edit.cursorPosition = win.edit.positionAt(at.x, at.y);
                            win.takeKeys();
                            win.attachFiles(urls);
                            drop.accept();
                        }
                    }
                    Rectangle {
                        objectName: "textEditDropRing"
                        visible: fileDropArea.containsDrag
                        anchors.fill: holder
                        anchors.margins: 4
                        radius: 6
                        color: Qt.alpha(Theme.accent.bg, 0.06)
                        border.width: 2
                        border.color: Theme.accent.bg
                        z: 5
                    }
                    // A Mac's red dots under each word the dictionaries don't
                    // have (Spelling's marks: where, on the line's baseline).
                    Item {
                        x: holder.x + (holder.item ? holder.item.leftPadding + holder.item.textMargin : 0)
                        y: holder.y + (holder.item ? holder.item.topPadding + holder.item.textMargin : 0)
                        Repeater {
                            model: spelling.marks
                            Row {
                                id: dots
                                required property var modelData
                                x: modelData.x
                                y: modelData.y + 1.5
                                spacing: 1.5
                                Repeater {
                                    model: Math.max(1, Math.round((dots.modelData.width + 1.5) / 3.5))
                                    Rectangle { width: 2; height: 2; radius: 1; color: Look.paperDark ? "#ff453a" : "#ff3b30" }
                                }
                            }
                        }
                    }
                    // Over a link the pointer is a hand and a click opens it,
                    // as in a Mac's TextEdit; anywhere else the click is the
                    // text's own. Right-click: the usual three, under what
                    // there is to do with the link or the word there.
                    MouseArea {
                        id: pointer
                        anchors.fill: holder
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        hoverEnabled: win.rich
                        property string over: ""
                        // The line right of a table's column under the
                        // pointer: dragged, it makes the column's text as
                        // wide as it is taken ({ table, column, text }).
                        property var line: null
                        property var dragged: null
                        function lineAt(mouse) {
                            if (!win.styled || !win.edit)
                                return null;
                            const px = mouse.x - win.edit.leftPadding - win.edit.textMargin, py = mouse.y - win.edit.topPadding - win.edit.textMargin;
                            for (const cell of hands.tableCells) {
                                if (cell.columns === 1 && Math.abs(px - cell.x - cell.width) <= 3 && py >= cell.y && py <= cell.y + cell.height)
                                    return { table: cell.table, column: cell.column, text: cell.width - 10 - cell.border };
                            }
                            return null;
                        }
                        function look(mouse) {
                            over = win.linkUnder(pointer, mouse.x, mouse.y);
                            line = over === "" ? lineAt(mouse) : null;
                        }
                        cursorShape: dragged || line ? Qt.SplitHCursor : over !== "" ? Qt.PointingHandCursor : Qt.IBeamCursor
                        onPositionChanged: (mouse) => {
                            if (dragged) {
                                // (One step to undo, however far it goes.)
                                hands.setColumnWidth(dragged.table, dragged.column, Math.max(8, dragged.text + mouse.x - dragged.from), dragged.moved);
                                dragged.moved = true;
                            } else {
                                look(mouse);
                            }
                        }
                        onReleased: dragged = null
                        onExited: {
                            over = "";
                            line = null;
                        }
                        onPressed: (mouse) => {
                            look(mouse);
                            if (mouse.button === Qt.LeftButton && line && mouse.modifiers === Qt.NoModifier) {
                                dragged = { table: line.table, column: line.column, text: line.text, from: mouse.x, moved: false };
                                return;
                            }
                            // (With Shift or Command held it is a click in the
                            // text, to select with.)
                            if (mouse.button === Qt.LeftButton && (over === "" || mouse.modifiers !== Qt.NoModifier))
                                mouse.accepted = false;
                        }
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.LeftButton) {
                                if (over !== "")
                                    App.openLink(over);
                                return;
                            }
                            win.takeKeys();
                            context.link = "";
                            if (win.edit && over !== "") {
                                const at = mapToItem(win.edit, mouse.x, mouse.y);
                                context.link = over;
                                context.linkAt = win.edit.positionAt(at.x, at.y);
                            }
                            // On a word the dictionaries don't have: what it
                            // may have been.
                            context.word = "";
                            context.detected = ({});
                            if (win.edit) {
                                const at = mapToItem(win.edit, mouse.x, mouse.y);
                                const pos = win.edit.positionAt(at.x, at.y);
                                if (Prefs.spelling && !win.readOnly) {
                                    const found = spelling.wordAt(pos);
                                    if (found.wrong) {
                                        context.at = found.start;
                                        context.length = found.length;
                                        context.guesses = found.guesses;
                                        context.word = found.word;
                                    }
                                }
                                if (win.dataDetectors && context.link === "")
                                    context.detected = typing.detectDataAt(win.edit.textDocument, pos);
                            }
                            context.open();
                        }
                    }
                }
            }
            // The insertion point: the accent color, two wide, as macOS
            // draws it since 14.
            Component {
                id: caret
                Rectangle {
                    id: point
                    width: 2
                    radius: 1
                    color: Theme.accent.bg
                    visible: win.looksActive && win.edit && win.edit.activeFocus && !win.readOnly && win.edit.selectionStart === win.edit.selectionEnd
                    // (The TextEdit puts it where the cursor is when the
                    // cursor moves; text that moves under a cursor that
                    // doesn't, a table's above it or a cell's own upright,
                    // takes it along here.)
                    Connections {
                        target: win
                        function onLaidChanged() {
                            if (!win.edit)
                                return;
                            const at = win.edit.cursorRectangle;
                            point.x = at.x;
                            point.y = at.y;
                            point.height = at.height;
                        }
                    }
                    SequentialAnimation on opacity {
                        running: point.visible && win.active && win.visibility !== Window.Minimized
                        loops: Animation.Infinite
                        onRunningChanged: if (!running) point.opacity = 1
                        PauseAnimation { duration: 500 }
                        NumberAnimation { to: 0; duration: 120 }
                        PauseAnimation { duration: 380 }
                        NumberAnimation { to: 1; duration: 120 }
                    }
                }
            }
            Platform.Menu {
                id: context
                onAboutToShow: win.menusOpen += 1
                onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                // The misspelled word it was opened on ("" for none),
                // where, and what it may have been.
                property string word: ""
                property int at: 0
                property int length: 0
                property var guesses: []
                // The link it was opened on ("" for none), and a place in it.
                property string link: ""
                property int linkAt: 0
                // Data Detector hit ({ kind, text, value }) when enabled and not on an explicit link.
                property var detected: ({})

                readonly property string selText: (win.edit?.selectedText ?? "").trim()
                readonly property string selShort: selText.length > 22 ? (selText.slice(0, 22) + "…") : selText
                readonly property bool hasDet: link === "" && !!(detected && detected.kind)

                // Link items
                Platform.MenuItem { visible: context.link !== ""; text: qsTr("Open Link"); onTriggered: { App.openLink(context.link); win.takeKeys(); } }
                Platform.MenuItem {
                    visible: context.link !== ""
                    text: qsTr("Copy Link")
                    onTriggered: {
                        const found = hands.linkAt(context.linkAt);
                        const label = found.link !== undefined ? win.edit.getText(found.start, found.end) : context.link;
                        App.copyLink(context.link, label);
                        win.takeKeys();
                    }
                }
                Platform.MenuItem {
                    visible: context.link !== "" && !win.readOnly
                    text: qsTr("Edit Link…")
                    onTriggered: {
                        const found = hands.linkAt(context.linkAt);
                        if (found.link !== undefined)
                            linkSheet.ask(found.link, (typed) => hands.setLink(found.start, found.end, win.addressOf(typed)));
                    }
                }
                Platform.MenuItem { visible: context.link !== "" && !win.readOnly; text: qsTr("Remove Link"); onTriggered: { win.removeLink(context.linkAt); win.takeKeys(); } }
                Platform.MenuSeparator { visible: context.link !== "" }

                // Data Detector items
                Platform.MenuItem {
                    visible: context.hasDet && (context.detected.kind === "url" || context.detected.kind === "email" || context.detected.kind === "phone")
                    text: !context.hasDet ? "" : (
                        context.detected.kind === "url" ? ("Open “" + String(context.detected.text ?? "").replace(/&/g, "&&") + "”")
                        : context.detected.kind === "email" ? ("New Email to “" + String(context.detected.text ?? "").replace(/&/g, "&&") + "”")
                        : ("Call “" + String(context.detected.text ?? "").replace(/&/g, "&&") + "”")
                    )
                    onTriggered: { App.openLink(context.detected.value); win.takeKeys(); }
                }
                Platform.MenuItem {
                    visible: context.hasDet
                    text: !context.hasDet ? "" : (
                        context.detected.kind === "url" ? "Copy Link"
                        : context.detected.kind === "email" ? "Copy Email Address"
                        : context.detected.kind === "phone" ? "Copy Phone Number"
                        : ("Copy Date “" + String(context.detected.text ?? "").replace(/&/g, "&&") + "”")
                    )
                    onTriggered: {
                        if (context.detected.kind === "url")
                            App.copyLink(context.detected.value, context.detected.text);
                        else
                            App.copyText(context.detected.text);
                        win.takeKeys();
                    }
                }
                Platform.MenuSeparator { visible: context.hasDet }

                // Spelling suggestions
                Instantiator {
                    model: context.word !== "" ? context.guesses : []
                    delegate: Platform.MenuItem {
                        required property var modelData
                        text: String(modelData ?? "").replace(/&/g, "&&")
                        onTriggered: { spelling.replace(context.at, context.length, String(modelData)); win.takeKeys(); }
                    }
                    onObjectAdded: (index, item) => context.insertItem(index, item)
                    onObjectRemoved: (index, item) => context.removeItem(item)
                }
                Platform.MenuItem { visible: context.word !== "" && context.guesses.length === 0; text: qsTr("No Guesses Found"); enabled: false }
                Platform.MenuSeparator { visible: context.word !== "" }
                Platform.MenuItem { visible: context.word !== ""; text: qsTr("Ignore Spelling"); onTriggered: { spelling.ignore(context.word); win.takeKeys(); } }
                Platform.MenuItem { visible: context.word !== ""; text: qsTr("Learn Spelling"); onTriggered: { spelling.learn(context.word); win.takeKeys(); } }
                Platform.MenuSeparator { visible: context.word !== "" }

                // Look Up & Web Search
                Platform.MenuItem {
                    visible: context.selText !== ""
                    text: qsTr("Look Up “%1”").arg(String(context.selShort ?? "").replace(/&/g, "&&"))
                    onTriggered: { Qt.openUrlExternally("https://en.wiktionary.org/wiki/" + encodeURIComponent(context.selText.split(/\s+/)[0])); win.takeKeys(); }
                }
                Platform.MenuItem {
                    visible: context.selText !== ""
                    text: qsTr("Search with DuckDuckGo")
                    onTriggered: { Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(context.selText)); win.takeKeys(); }
                }
                Platform.MenuSeparator { visible: context.selText !== "" }

                // Clipboard
                Platform.MenuItem { text: qsTr("Cut"); enabled: !win.readOnly && (win.edit?.selectedText ?? "") !== ""; onTriggered: { win.cut(); win.takeKeys(); } }
                Platform.MenuItem { text: qsTr("Copy"); enabled: (win.edit?.selectedText ?? "") !== ""; onTriggered: { win.copy(); win.takeKeys(); } }
                Platform.MenuItem { text: qsTr("Paste"); enabled: win.canPaste; onTriggered: { win.paste(); win.takeKeys(); } }
                Platform.MenuItem { text: qsTr("Paste and Match Style"); enabled: !win.readOnly && (win.edit?.canPaste ?? false); onTriggered: { win.pastePlain(); win.takeKeys(); } }
                Platform.MenuItem { text: qsTr("Delete"); enabled: !win.readOnly && (win.edit?.selectedText ?? "") !== ""; onTriggered: { win.edit.remove(win.edit.selectionStart, win.edit.selectionEnd); win.takeKeys(); } }
                Platform.MenuItem { text: qsTr("Select All"); enabled: (win.edit?.length ?? 0) > 0; onTriggered: { win.edit.selectAll(); win.takeKeys(); } }

                Platform.MenuSeparator {}

                // Font submenu
                Platform.Menu {
                    title: qsTr("Font")
                    visible: win.rich
                    Platform.MenuItem { text: qsTr("Show Fonts"); enabled: win.rich; onTriggered: win.showFonts() }
                    Platform.MenuItem { text: qsTr("Bold"); enabled: win.styled; onTriggered: { win.format("bold"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Italic"); enabled: win.styled; onTriggered: { win.format("italic"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Underline"); enabled: win.styled; onTriggered: { win.format("underline"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Highlight"); enabled: win.styled; onTriggered: { win.highlight(); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Styles…"); enabled: win.styled; onTriggered: win.showStyles() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Bigger"); enabled: win.styled; onTriggered: { win.format("bigger"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Smaller"); enabled: win.styled; onTriggered: { win.format("smaller"); win.takeKeys(); } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Show Colors"); enabled: win.rich; onTriggered: win.showColors() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Copy Style"); enabled: win.rich; onTriggered: { hands.copyStyle(); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Paste Style"); enabled: win.styled; onTriggered: { hands.pasteStyle(); win.takeKeys(); } }
                }

                // Substitutions submenu
                Platform.Menu {
                    title: qsTr("Substitutions")
                    Platform.MenuItem { text: qsTr("Show Substitutions"); onTriggered: win.showSubstitutions() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Smart Copy/Paste"); checkable: true; checked: win.smartCopyPaste; onTriggered: win.smartCopyPaste = !win.smartCopyPaste }
                    Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: win.smartQuotes; onTriggered: win.smartQuotes = !win.smartQuotes }
                    Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: win.smartDashes; onTriggered: win.smartDashes = !win.smartDashes }
                    Platform.MenuItem { text: qsTr("Smart Links"); checkable: true; enabled: win.rich; checked: win.smartLinks; onTriggered: win.smartLinks = !win.smartLinks }
                    Platform.MenuItem { text: qsTr("Data Detectors"); checkable: true; checked: win.dataDetectors; onTriggered: win.dataDetectors = !win.dataDetectors }
                    Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: win.textReplacement; onTriggered: win.textReplacement = !win.textReplacement }
                }

                // Transformations submenu
                Platform.Menu {
                    title: qsTr("Transformations")
                    Platform.MenuItem { text: qsTr("Make Upper Case"); enabled: !win.readOnly; onTriggered: { win.transform("upper"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Make Lower Case"); enabled: !win.readOnly; onTriggered: { win.transform("lower"); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Capitalize"); enabled: !win.readOnly; onTriggered: { win.transform("capitalize"); win.takeKeys(); } }
                }

                // Speech submenu
                Platform.Menu {
                    title: qsTr("Speech")
                    Platform.MenuItem { text: qsTr("Start Speaking"); enabled: (win.edit?.length ?? 0) > 0; onTriggered: { win.startSpeaking(); win.takeKeys(); } }
                    Platform.MenuItem { text: qsTr("Stop Speaking"); enabled: App.speaking; onTriggered: { win.stopSpeaking(); win.takeKeys(); } }
                }

                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Add Link…"); visible: win.rich; enabled: win.styled; onTriggered: win.link() }
                Platform.Menu {
                    title: qsTr("Share")
                    Platform.MenuItem { text: qsTr("Mail"); onTriggered: win.shareDocument("mail") }
                    Platform.MenuItem { text: qsTr("Messages"); onTriggered: win.shareDocument("messages") }
                    Platform.MenuItem { text: qsTr("Notes"); onTriggered: win.shareDocument("notes") }
                }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Print…"); onTriggered: win.printOut() }
            }
        }
        Item {
            id: bodyShape
            width: body.width
            height: body.height
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                bottomLeftRadius: Look.windowRadius
                bottomRightRadius: Look.windowRadius
                color: "black"
            }
        }

        // The title bar's band, which a rich text window's format bar
        // shares.
        Rectangle {
            width: parent.width
            height: body.y
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.bar

            // The window moves by its title bar; two clicks zoom it.
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onTapped: win.takeKeys()
                onDoubleTapped: App.titleBarDoubleClick(win)
            }
        }
        TrafficLights {
            anchors.left: parent.left
            anchors.leftMargin: Look.lightsX
            y: Look.lightsY
            window: win
        }
        // Miniature macOS 26 document proxy icon beside the filename (crisp vector
        // fallback when image://icon/ is unavailable in standalone or stripped sessions).
        Item {
            id: icon
            visible: win.file !== "" || App.showWindowTitleIcons
            anchors.left: parent.left
            anchors.leftMargin: Look.titleIconX
            y: 8
            width: 14
            height: 16
            opacity: win.looksActive ? 1 : 0.5

            // Miniature diagonal-folded document sheet with micro-preview lines & inset
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: Look.dark ? "#c5c5c5" : "#f7f7f7"
                    strokeColor: Look.dark ? "#7a7a78" : "#cfcfcf"
                    strokeWidth: 0.75
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M2.2 0.75H9.4L13.25 4.6V14.0A1.25 1.25 0 0 1 12.0 15.25H2.2A1.25 1.25 0 0 1 0.95 14.0V2.0A1.25 1.25 0 0 1 2.2 0.75Z" }
                }
                ShapePath {
                    fillColor: Look.dark ? "#a8a8a8" : "#e3e3e3"
                    strokeColor: Look.dark ? "#7a7a78" : "#cfcfcf"
                    strokeWidth: 0.6
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M9.4 0.75V4.0A0.6 0.6 0 0 0 10.0 4.6H13.25Z" }
                }
            }
            // Miniature header drop-cap + body micro-text rows
            Rectangle { x: 2.5; y: 2.5; width: 2.5; height: 2.5; radius: 0.4; color: "#4c4c4c"; visible: win.rich }
            Column {
                x: 2.5; y: 2.5; spacing: 1.1
                Row {
                    spacing: 1
                    Item { width: win.rich ? 3 : 0; height: 1 }
                    Column {
                        spacing: 1.1
                        Rectangle { width: win.rich ? 3.5 : 6.2; height: 0.75; color: "#a6a6a6" }
                        Rectangle { width: win.rich ? 3.5 : 6.2; height: 0.75; color: "#b6b6b6" }
                    }
                }
                Rectangle { width: 8.8; height: 0.75; color: "#a8a8a8" }
                Rectangle { width: 8.2; height: 0.75; color: "#b6b6b6" }
                Rectangle { width: win.rich ? 4.4 : 8.5; height: 0.75; color: "#a8a8a8" }
                Rectangle { width: win.rich ? 4.4 : 7.5; height: 0.75; color: "#b6b6b6" }
                Rectangle { width: win.rich ? 4.4 : 6.0; height: 0.75; color: "#a8a8a8" }
            }
            // Tiny warm landscape thumbnail inset on rich-text documents
            Rectangle {
                visible: win.rich
                x: 7.6; y: 8.7; width: 3.9; height: 5.0; radius: 0.5
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#79b4df" }
                    GradientStop { position: 0.45; color: "#e5963e" }
                    GradientStop { position: 0.75; color: "#c96f28" }
                    GradientStop { position: 1.0; color: "#4f7c33" }
                }
            }
            Image {
                anchors.fill: parent
                sourceSize: Qt.size(32, 32)
                source: win.file !== "" ? "image://icon/" + App.iconName(win.file) : ""
                visible: status === Image.Ready && implicitWidth > 1
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    const cmd = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                    if (mouse.button === Qt.RightButton || cmd)
                        titleRow.openPathPopup();
                    else
                        win.openTitlePopover();
                }
            }
        }
        Row {
            id: titleRow
            readonly property real logicalX: icon.visible ? Look.titleX : Look.titleIconX
            anchors.left: parent.left
            anchors.leftMargin: logicalX
            height: 32
            spacing: 4
            function openPathPopup() {
                if (win.file === "")
                    return;
                const local = win.safeDecode(String(win.file).replace(/^file:\/\//, "")).replace(/\/+$/, "") || "/";
                const parts = local === "/" ? [] : local.split("/").filter(s => s.length > 0);
                const list = [];
                for (let i = parts.length; i >= 1; i--) {
                    const sub = "/" + parts.slice(0, i).join("/");
                    list.push({ value: sub, text: parts[i - 1] });
                }
                list.push({ value: "/", text: "/" });
                titlePathMenu.items = list;
                titlePathMenu.current = local;
                titlePathMenu.openUnder(titleRow);
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: win.name
                font.weight: 700
                elide: Text.ElideMiddle
                width: Math.min(implicitWidth, Math.max(0, win.width - titleRow.logicalX - (win.edited ? 120 : 60)))
                color: win.looksActive ? Look.title : Look.titleInactive
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onPressed: (mouse) => {
                        const cmd = (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                        if (win.file !== "" && (mouse.button === Qt.RightButton || cmd)) {
                            titleRow.openPathPopup();
                            mouse.accepted = true;
                        } else {
                            mouse.accepted = false;
                        }
                    }
                }
            }
            PopupMenu {
                id: titlePathMenu
                onChosen: (value) => App.reveal(Places.url(value))
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: win.edited
                text: qsTr("— Edited")
                color: win.looksActive ? Look.titleNote : Look.titleInactive
            }
            Glyph {
                visible: win.file !== ""
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                name: "chevronDown"
                size: 9.5
                opacity: 0.78
                color: win.looksActive ? Look.titleNote : Look.titleInactive
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.openTitlePopover()
                }
            }
        }
        Item {
            visible: win.titlePopoverOpen
            anchors.fill: parent
            z: 80
            MouseArea {
                anchors.fill: parent
                onPressed: win.titlePopoverOpen = false
            }
            TitlebarRenamePopover {
                id: titlePopover
                x: Math.max(12, Math.min(parent.width - width - 12, Look.titleX - 18))
                y: 34
                canMove: win.file !== ""
                onCommitted: win.commitTitlePopover()
                onCancelled: win.titlePopoverOpen = false
                onLocationClicked: {
                    win.titlePopoverOpen = false;
                    win.moveDocument();
                }
                onLockToggled: (isLocked) => {
                    if (win.file !== "") {
                        const local = safeDecode(String(win.file).replace(/^file:\/\//, ""));
                        if (!Places.setLocked(local, isLocked)) {
                            titlePopover.locked = win.readOnly || Places.isLocked(local);
                            win.titlePopoverOpen = false;
                            alert.ask(qsTr("Could not change lock state."),
                                      qsTr("Check permissions for “%1”.").arg(win.name),
                                      [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], () => {});
                            return;
                        }
                        titlePopover.locked = Places.isLocked(local);
                    }
                    if (isLocked !== win.readOnly)
                        win.toggleReadOnly();
                }
            }
        }
        FormatBar {
            id: formatBar
            visible: win.barred
            width: parent.width
            window: win
            enabled: !win.readOnly
        }

        LinkSheet {
            id: linkSheet
            anchors.fill: parent
            window: win
        }
        SpacingSheet {
            id: spacingSheet
            anchors.fill: parent
            window: win
        }
        ListSheet {
            id: listSheet
            anchors.fill: parent
            window: win
        }
        StylesSheet {
            id: stylesSheet
            objectName: "textEditStylesSheet"
            anchors.fill: parent
            window: win
            // Add to Favorites asks on a sheet of its own over this one,
            // and the keys come back here after it.
            onAdding: addStyleSheet.ask(stylesSheet.builtIn.map(each => each.name), (said) => {
                if (said)
                    stylesSheet.add(said.name, said.font, said.ruler);
                stylesSheet.show();
            })
            onSelecting: (style, rulerInfo) => {
                stylesSheet.hide();
                win.openSelectByStyleSheet(style, rulerInfo);
            }
        }
        Sheet {
            id: selectByStyleHost
            objectName: "selectByStyleHost"
            anchors.fill: parent
            window: win
            dark: Look.dark
            cardWidth: 288
            cardHeight: 148
            property var targetStyle: ({})
            property var targetRuler: ({})
            property int savedSelStart: 0
            property int savedSelEnd: 0
            onCancelled: hide()
            onAccepted: selectByStyleSheet.selectClicked()
            SelectByStyleSheet {
                id: selectByStyleSheet
                objectName: "selectByStyleSheet"
                visible: selectByStyleHost.visible
                hostedInSheet: true
                dark: Look.dark
                onCancelClicked: selectByStyleHost.hide()
                onSelectClicked: {
                    if (!byFontFamily && !byFont && !byStyle && !byRuler) {
                        errorText = "Choose at least one attribute to match.";
                        return;
                    }
                    const withinSel = scopeIndex === 1 && hasSelection;
                    const fromPos = withinSel ? selectByStyleHost.savedSelStart : (edit ? edit.selectionEnd : 0);
                    const opts = {
                        byFontFamily: byFontFamily,
                        byFont: byFont,
                        byStyle: byStyle,
                        byRuler: byRuler,
                        withinSelection: withinSel,
                        scopeStart: selectByStyleHost.savedSelStart,
                        scopeEnd: selectByStyleHost.savedSelEnd,
                        ruler: selectByStyleHost.targetRuler,
                    };
                    const hit = (hands && hands.nextInStyleMatching)
                        ? hands.nextInStyleMatching(selectByStyleHost.targetStyle, fromPos, opts)
                        : (hands ? hands.nextInStyle(selectByStyleHost.targetStyle, fromPos) : ({}));
                    if (!hit || hit.start === undefined || hit.end === undefined) {
                        errorText = "No matching text found.";
                        return;
                    }
                    if (edit)
                        edit.select(hit.start, hit.end);
                    selectByStyleHost.hide();
                }
            }
        }
        Sheet {
            id: rulerMarkerHost
            objectName: "rulerMarkerHost"
            anchors.fill: parent
            window: win
            dark: Look.dark
            cardWidth: 349
            cardHeight: 128
            onCancelled: {
                if (rulerMarkerSheet.typeMenuOpen)
                    rulerMarkerSheet.typeMenuOpen = false;
                else
                    hide();
            }
            onAccepted: rulerMarkerSheet.okClicked()
            RulerMarkerInputSheet {
                id: rulerMarkerSheet
                objectName: "rulerMarkerInputSheet"
                visible: rulerMarkerHost.visible
                hostedInSheet: true
                dark: Look.dark
                onCancelClicked: {
                    typeMenuOpen = false;
                    rulerMarkerHost.hide();
                }
                onOkClicked: {
                    typeMenuOpen = false;
                    const maxW = Math.max(72, ruler.textWidth > 0 ? ruler.textWidth : 468);
                    // Single source of truth: C++ Editor::parseRulerMarker (textedit/src/ruler_marker.h)
                    const parsed = hands.parseRulerMarker(markerValue, ruler.metric, maxW);
                    if (!parsed || !parsed.ok) {
                        errorText = (parsed && parsed.error) ? String(parsed.error) : "Enter a valid number.";
                        return;
                    }
                    win.applyRulerMarker(markerType, Number(parsed.points));
                    rulerMarkerHost.hide();
                }
            }
        }
        AddStyleSheet {
            id: addStyleSheet
            anchors.fill: parent
            window: win
        }
        Alert {
            id: alert
            objectName: "textEditAlert"
            anchors.fill: parent
            window: win
        }

        // Live Math Results pill (Format ▸ Math Results; 0 px when idle).
        Rectangle {
            visible: win.mathSuggestion !== ""
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 16
            anchors.bottomMargin: win.showWordCount ? 44 : 12
            z: 21
            width: teMathRow.implicitWidth + 18
            height: 24
            radius: 12
            color: Look.dark ? "#e8342b1c" : "#f5fff6e5"
            border.width: 0.5
            border.color: Look.dark ? "#80ff9f0a" : "#80d98200"

            Row {
                id: teMathRow
                anchors.centerIn: parent
                spacing: 6
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "= " + win.mathSuggestion
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#ff9f0a" : "#b86b00"
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Prefs.mathResults === "insert" ? qsTr("␣ / ⇥ Insert") : qsTr("⇥ Insert")
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    color: Look.dark ? "#adacab" : "#707070"
                    renderType: Text.NativeRendering
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: win.acceptMathSuggestion()
            }
        }

        // Live Word Count / Document Statistics pill (Edit ▸ Show Word Count).
        Rectangle {
            id: wordCountPill
            visible: win.showWordCount
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 16
            anchors.bottomMargin: 12
            z: 20
            width: wcRow.implicitWidth + 22
            height: 26
            radius: 13
            color: Look.dark ? "#e02b2927" : "#eef5f5f5"
            border.width: 0.5
            border.color: Look.dark ? "#545250" : "#d0d0d0"

            // Zero work when hidden; when visible, debounced single-pass C++ count
            // via hands.stats() so a 20 MB document never copies strings into QML JS.
            property bool isSel: false
            property int chars: 0
            property int words: 0
            property int lines: 0
            function refresh() {
                if (!win.showWordCount || !win.edit) {
                    isSel = false;
                    chars = 0;
                    words = 0;
                    lines = 0;
                    return;
                }
                const s0 = win.edit.selectionStart ?? 0;
                const s1 = win.edit.selectionEnd ?? 0;
                const lo = Math.min(s0, s1);
                const hi = Math.max(s0, s1);
                const hasSel = hi > lo;
                isSel = hasSel;
                if (typeof hands.stats === "function") {
                    const st = hasSel ? hands.stats(hands.toGlobal(lo), hands.toGlobal(hi)) : hands.stats(-1, -1);
                    chars = st.chars ?? 0;
                    words = st.words ?? 0;
                    lines = st.lines ?? 0;
                    return;
                }
                const sample = hasSel ? (win.edit.selectedText ?? "") : (win.edit.getText(0, win.edit.length) ?? "");
                chars = sample.length;
                const m = sample.trim().match(/\S+/g);
                words = m ? m.length : 0;
                lines = sample.length === 0 ? 0 : sample.split(/\r?\n|\u2029/).length;
            }
            Timer {
                id: wcTimer
                interval: 120
                onTriggered: wordCountPill.refresh()
            }
            Connections {
                target: win
                function onShowWordCountChanged() {
                    if (win.showWordCount)
                        wordCountPill.refresh();
                    else
                        wcTimer.stop();
                }
                function onLaidChanged() {
                    if (win.showWordCount)
                        wcTimer.restart();
                }
            }
            Connections {
                target: win.edit ?? null
                function onSelectionStartChanged() { if (win.showWordCount) wcTimer.restart(); }
                function onSelectionEndChanged() { if (win.showWordCount) wcTimer.restart(); }
            }

            Row {
                id: wcRow
                anchors.centerIn: parent
                spacing: 8
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: (wordCountPill.isSel ? qsTr("Selection: ") : "")
                        + (wordCountPill.words === 1 ? qsTr("1 word") : qsTr("%1 words").arg(wordCountPill.words))
                        + " · " + (wordCountPill.chars === 1 ? qsTr("1 char") : qsTr("%1 chars").arg(wordCountPill.chars))
                        + " · " + (wordCountPill.lines === 1 ? qsTr("1 line") : qsTr("%1 lines").arg(wordCountPill.lines))
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    font.features: ({ "tnum": 1 })
                    color: Look.dark ? "#e5e5e5" : "#2c2c2c"
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "×"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#9e9e9e" : "#707070"
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.showWordCount = false
                    }
                }
            }
        }

        // Resizing by the edges and corners.
        Repeater {
            model: win.maximized ? [] : [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.TopEdge | Qt.LeftEdge, x: 0, y: 0, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
                { edges: Qt.TopEdge | Qt.RightEdge, x: -10, y: 0, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }
}
