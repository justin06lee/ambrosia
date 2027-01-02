import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic
import "mathnotes.mjs" as MathNotes

// The note: when it was last changed, small and centered, over its text.
// The TextEdit shows the document; the window's Editor (`hands`) keeps it a
// note and says where the marks go, which are drawn here beside the text:
// a list's bullets, dashes and numbers, a checklist's rings (a click ticks
// one) and the bar beside quoted paragraphs. A table's lines are drawn
// here too, from where the Editor says its cells are: a rounded box, a
// hairline between rows and columns, Notes' yellow round the cell being
// typed in (or the cells selected), and a handle over its column and
// beside its row, which selects the column or the row and then opens a
// menu for adding and deleting. While the window is finding, the Find bar
// stands over it.
Item {
    id: pane

    required property var window
    required property var hands
    readonly property alias edit: edit
    readonly property alias findBar: findBar
    readonly property alias spelling: spelling
    // How far down the note is scrolled.
    property alias scrolled: flick.contentY
    readonly property bool front: window.looksActive
    // Counts up whenever the text is laid out anew: the marks follow.
    property int laid: 0
    // Live inline Math Results suggestion (Format ▸ Math Results).
    property string mathSuggestion: ""
    // Inline Markup / Sketch drawing sheet (A11).
    property var alert: null
    property bool sketchOpen: false
    property string sketchNoteKey: ""
    readonly property bool hasSketchStrokes: sketchSheet.strokes.length > 0 || sketchSheet.currentStroke !== null
    readonly property bool canUndoSketch: sketchOpen && sketchSheet.strokes.length > 0
    function openSketch() {
        if (!pane.window.editable)
            return;
        sketchSheet.resetCanvas();
        sketchNoteKey = String(pane.window.chosen || "");
        sketchOpen = true;
        sketchSheet.forceActiveFocus();
    }
    function forceCloseSketch() {
        sketchOpen = false;
        sketchNoteKey = "";
        sketchSheet.resetCanvas();
        edit.forceActiveFocus();
    }
    function requestCloseSketch(onClosed) {
        if (!sketchOpen) {
            if (onClosed) onClosed();
            return true;
        }
        if (!hasSketchStrokes) {
            forceCloseSketch();
            if (onClosed) onClosed();
            return true;
        }
        if (pane.alert) {
            pane.alert.ask(
                qsTr("Discard unfinished sketch?"),
                qsTr("Your drawing has not been inserted into the note yet."),
                [
                    { text: qsTr("Keep Drawing"), role: "cancel", primary: true, cancel: true },
                    { text: qsTr("Discard"), role: "discard", discard: true }
                ],
                (role) => {
                    if (role === "discard") {
                        pane.forceCloseSketch();
                        if (onClosed) onClosed();
                    } else {
                        sketchSheet.forceActiveFocus();
                    }
                });
            return false;
        }
        forceCloseSketch();
        if (onClosed) onClosed();
        return true;
    }
    function closeSketch() {
        requestCloseSketch(null);
    }
    function toggleSketch() {
        if (sketchOpen) requestCloseSketch(null);
        else openSketch();
    }
    function undoSketchStroke() {
        if (sketchOpen)
            sketchSheet.undoStroke();
    }
    Connections {
        target: pane.window
        function onEditableChanged() {
            if (!pane.window.editable && pane.sketchOpen)
                pane.forceCloseSketch();
        }
        function onChosenChanged() {
            if (pane.sketchOpen && pane.sketchNoteKey !== "" && String(pane.window.chosen || "") !== pane.sketchNoteKey)
                pane.forceCloseSketch();
        }
    }
    function refreshMathSuggestion() {
        if (Prefs.mathResults === "off" || !pane.window.editable || !edit || edit.selectionStart !== edit.selectionEnd) {
            mathSuggestion = "";
            return;
        }
        const pos = edit.cursorPosition;
        if (pos <= 1) {
            mathSuggestion = "";
            return;
        }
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
        if (mathSuggestion === "" || !pane.window.editable || !edit)
            return false;
        const pos = edit.cursorPosition;
        const prevChar = pos > 0 ? String(edit.getText(pos - 1, pos) || "") : "";
        const prefix = prevChar === " " ? "" : " ";
        const text = prefix + mathSuggestion;
        mathSuggestion = "";
        edit.insert(pos, text);
        edit.cursorPosition = pos + text.length;
        return true;
    }

    // A note just shown stays at its top, wherever its insertion point is
    // (after its last word, far down a long one), until a key or a click.
    property bool fresh: false
    function toTop() {
        flick.contentY = 0;
        fresh = true;
    }
    // Keeps the insertion point in sight (while the note has the keys; or
    // `always`, for what the Find bar found).
    function reveal(always) {
        if ((!edit.activeFocus || fresh) && always !== true)
            return;
        fresh = false;
        const at = edit.cursorRectangle;
        const top = edit.y + at.y, bottom = top + at.height;
        if (top < flick.contentY + 4)
            flick.contentY = Math.max(0, top - 12);
        else if (bottom > flick.contentY + flick.height - 4)
            flick.contentY = Math.min(Math.max(0, flick.contentHeight - flick.height), bottom + 12 - flick.height);
    }

    Rectangle {
        anchors.fill: parent
        color: Look.noteFill
    }

    // Where a table's lines are, in the note's scrolled sheet: the left of
    // each column and the table's right, the top of each row and the
    // table's foot.
    function gridOf(table) {
        if (!table || !table.cells || table.columns <= 0 || table.rows <= 0)
            return { xs: [0, 0], ys: [0, 0] };
        const pad = Look.cellPad, cells = table.cells, columns = table.columns, rows = table.rows;
        if (cells.length < 2 * rows * columns)
            return { xs: [0, 0], ys: [0, 0] };
        const xs = [], ys = [];
        for (let c = 0; c < columns; ++c)
            xs.push(Math.round(edit.x + edit.positionToRectangle(cells[2 * c]).x - pad));
        xs.push(Math.round(edit.x + edit.width - edit.rightPadding));
        for (let r = 0; r < rows; ++r)
            ys.push(Math.round(edit.y + edit.positionToRectangle(cells[2 * r * columns]).y - pad));
        let foot = 0;
        for (let c = 0; c < columns; ++c) {
            const at = edit.positionToRectangle(cells[2 * ((rows - 1) * columns + c) + 1]);
            foot = Math.max(foot, edit.y + at.y + at.height + pad);
        }
        ys.push(Math.round(foot));
        return { xs: xs, ys: ys };
    }
    // The selection where a deed of the Editor's says it goes.
    function go(to) {
        if (!to || to.start === undefined)
            return;
        if (to.start !== to.end)
            edit.select(to.start, to.end);
        else if (edit.cursorPosition !== to.start || edit.selectionStart !== edit.selectionEnd)
            edit.cursorPosition = to.start;
        else
            redraw();
        reveal(true);
    }
    // The insertion point drawn where it is. (What the Editor puts in
    // moves it without the TextEdit hearing: its caret stays where the
    // text was while it was being put in.)
    function redraw() {
        if (edit.selectionStart !== edit.selectionEnd || edit.length === 0)
            return;
        const at = edit.cursorPosition;
        picking = true;
        edit.cursorPosition = at > 0 ? at - 1 : at + 1;
        edit.cursorPosition = at;
        picking = false;
    }
    // The cursor's column or row selected whole, by its handle ("column",
    // "row"; "" once the selection is another).
    property string picked: ""
    property bool picking: false
    // One of the note's own menus is open (the window's keys are with it:
    // what is selected among the cells stays drawn).
    property int menuShown: 0
    function pick(what) {
        const at = hands.cells;
        const table = at.table !== undefined ? hands.tables[at.table] : undefined;
        if (!table || !table.cells || table.rows <= 0 || table.columns <= 0)
            return;
        const cells = table.cells, n = table.columns;
        const startIdx = what === "column" ? (2 * at.column) : (2 * at.row * n);
        const endIdx = what === "column"
            ? (2 * ((table.rows - 1) * n + at.column + at.columns - 1) + 1)
            : (2 * ((at.row + at.rows - 1) * n + n - 1) + 1);
        if (startIdx < 0 || endIdx < 0 || startIdx >= cells.length || endIdx >= cells.length)
            return;
        picking = true;
        edit.forceActiveFocus();
        edit.select(cells[startIdx], cells[endIdx]);
        picked = what;
        picking = false;
    }
    Connections {
        target: edit
        function onSelectionStartChanged() { if (!pane.picking) pane.picked = ""; pane.refreshMathSuggestion(); }
        function onSelectionEndChanged() { if (!pane.picking) pane.picked = ""; pane.refreshMathSuggestion(); }
        function onCursorPositionChanged() { if (!pane.picking) pane.picked = ""; pane.refreshMathSuggestion(); }
    }

    // The character under a point of the text, or -1 where there is none
    // (positionAt gives the nearest place for an insertion point: the
    // character is before or after it).
    function charAt(x, y) {
        const place = edit.positionAt(x, y);
        const at = edit.positionToRectangle(place);
        if (y < at.y || y > at.y + at.height)
            return -1;
        return x < at.x ? place - 1 : place;
    }
    function openPicture(file) {
        if (file !== "")
            App.openFile(file);
    }
    function savePicture(file) {
        if (file === "")
            return;
        const display = Logic.attachmentDisplayName(file);
        const dot = display.lastIndexOf(".");
        const ext = dot > 0 ? display.slice(dot) : "";
        const stem = dot > 0 ? display.slice(0, dot) : (display || "Attachment");
        const isImg = Logic.isImageAttachment(display);
        Saving.show({
            name: stem,
            extension: ext,
            filter: isImg && ext !== "" ? "Pictures (*" + ext + ")" : (ext !== "" ? "Files (*" + ext + ");;All Files (*)" : "All Files (*)"),
            save: (path) => pane.hands.savePicture(file, Places.url(path)),
        }, pane.window);
    }

    // Pictures dragged in from elsewhere land where they are let go.
    DropArea {
        id: notesDropArea
        objectName: "notesDropArea"
        anchors.fill: flick
        enabled: pane.window.editable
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
            if (!hasUri || !pane.window.editable)
                return;
            const urls = dropFileUrls(drop).filter(u => u.startsWith("file://"));
            if (urls.length === 0)
                return;
            const at = edit.mapFromItem(pane, drop.x + flick.x, drop.y + flick.y);
            edit.cursorPosition = edit.positionAt(at.x, at.y);
            edit.forceActiveFocus();
            pane.window.addPictures(urls);
            drop.accept();
        }
    }
    Rectangle {
        objectName: "notesDropRing"
        visible: notesDropArea.containsDrag
        anchors.fill: flick
        anchors.margins: 4
        radius: 8
        color: Qt.alpha(Theme.accent.bg, 0.06)
        border.width: 2
        border.color: Theme.accent.bg
        z: 5
    }

    // What was found, chosen and brought in sight. False: it isn't there.
    function show(found) {
        if (!found || found.start === undefined)
            return false;
        edit.select(found.start, found.end);
        reveal(true);
        return true;
    }
    function findNext(direction) {
        show(hands.find(findBar.text, direction < 0 ? edit.selectionStart : edit.selectionEnd, direction < 0));
    }
    // How many there are now (the note changed, or another is shown).
    function recount() {
        findBar.matches = findBar.text === "" ? -1 : hands.count(findBar.text);
    }

    FindBar {
        id: findBar
        visible: pane.window.finding && pane.window.open !== null
        width: parent.width
        z: 1
        window: pane.window
        onNext: (direction) => pane.findNext(direction)
        onDone: pane.window.endFind()
        onTextChanged: looking.restart()
        onReplaceOne: {
            const chosen = edit.selectedText;
            if (pane.window.editable && chosen !== "" && chosen.toLowerCase() === text.toLowerCase())
                pane.hands.replace(edit.selectionStart, edit.selectionEnd, replacement);
            pane.findNext(1);
            pane.recount();
        }
        onReplaceEvery: {
            if (pane.window.editable)
                pane.hands.replaceAll(text, replacement);
            pane.recount();
        }
    }
    // What's typed in the Find bar is looked for a moment after the typing
    // stops, from where the selection begins.
    Timer {
        id: looking
        interval: 150
        onTriggered: {
            pane.recount();
            if (findBar.matches > 0 && findBar.visible)
                pane.show(pane.hands.find(findBar.text, edit.selectionStart, false));
        }
    }

    Flickable {
        id: flick
        y: findBar.visible ? findBar.height : 0
        width: parent.width
        height: parent.height - y
        visible: pane.window.open !== null
        contentWidth: width
        contentHeight: edit.y + edit.height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        Controls.ScrollBar.vertical: ScrollThumb {}

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.noteDateY - height / 2
            text: pane.window.open ? Logic.longDate(pane.window.shownDate, App.hour24) : ""
            style: Theme.text.callout
            color: Look.faint
        }

        // The selection's shape as a Mac draws it (kit/selection.h): whole
        // lines to the text's edges, under the TextEdit's own coloring.
        Item {
            x: edit.x + edit.leftPadding + edit.textMargin
            y: edit.y + edit.topPadding + edit.textMargin
            visible: pane.hands.cells.range !== true
            Repeater {
                model: shape.rects
                Rectangle {
                    required property rect modelData
                    x: modelData.x
                    y: modelData.y
                    width: modelData.width
                    height: modelData.height
                    color: pane.front ? Look.noteSelection : Look.selectionInactive
                }
            }
        }

        TextEdit {
            id: edit
            y: Look.noteTextY
            width: flick.width
            height: Math.max(implicitHeight, flick.height - y)
            textFormat: TextEdit.RichText
            font.family: Theme.uiFont
            font.pixelSize: Math.round(13 * Look.noteTextScale)
            leftPadding: Look.noteInset
            rightPadding: Look.noteInset
            bottomPadding: 24
            wrapMode: TextEdit.Wrap
            tabStopDistance: 28
            color: Look.noteText
            // (Cells selected are a rectangle of them, drawn below: the
            // TextEdit's own would run from the first to the last.)
            selectionColor: pane.hands.cells.range === true ? "transparent" : pane.front ? Look.noteSelection : Look.selectionInactive
            selectedTextColor: pane.hands.cells.range === true ? "transparent" : Look.noteText
            selectByMouse: true
            persistentSelection: true
            readOnly: !pane.window.editable
            cursorDelegate: caret
            Accessible.name: qsTr("Note")
            onLinkActivated: (link) => pane.window.openLink(link)
            // (Asked for, so that hoveredLink is kept: the pointer is a
            // hand over a link.)
            onLinkHovered: (link) => {}
            onCursorRectangleChanged: pane.reveal()
            onContentSizeChanged: pane.laid += 1
            onWidthChanged: pane.laid += 1
            onTextChanged: { pane.laid += 1; pane.refreshMathSuggestion(); }

            // Two clicks on a picture open it (in Preview).
            TapHandler {
                acceptedButtons: Qt.LeftButton
                onPressedChanged: if (pressed) pane.fresh = false
                onDoubleTapped: (point) => pane.openPicture(pane.hands.pictureAt(pane.charAt(point.position.x, point.position.y)))
            }

            Keys.onPressed: (event) => {
                if (inputMethodComposing) {
                    event.accepted = false;
                    return;
                }
                pane.fresh = false;
                // Escape puts the Find bar away from here too.
                if (event.key === Qt.Key_Escape && pane.window.finding) {
                    pane.window.endFind();
                    event.accepted = true;
                    return;
                }
                const command = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                const bare = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
                // ⌥Return: a new line that ends no paragraph (in a cell,
                // where Return goes to the next row).
                if (!command && (event.modifiers & Qt.AltModifier) && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                    if (!edit.readOnly)
                        pane.hands.lineBreak();
                    event.accepted = true;
                    return;
                }
                // The clipboard is the Editor's: paragraphs whole between
                // notes, text alone from anywhere else.
                if (command && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier))) {
                    if (event.key === Qt.Key_C) {
                        pane.hands.copy();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_X) {
                        if (!edit.readOnly)
                            pane.hands.cut();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_V) {
                        if (!edit.readOnly)
                            pane.window.paste();
                        event.accepted = true;
                    }
                    return;
                }
                if (edit.readOnly || !bare)
                    return;
                // Format ▸ Math Results: Tab accepts suggestion; Space also accepts in "insert" mode.
                if (pane.mathSuggestion !== "" && !pane.hands.inTable) {
                    if (event.key === Qt.Key_Tab || (Prefs.mathResults === "insert" && event.key === Qt.Key_Space)) {
                        if (pane.acceptMathSuggestion()) {
                            event.accepted = true;
                            return;
                        }
                    } else if (event.key === Qt.Key_Escape) {
                        pane.mathSuggestion = "";
                        event.accepted = true;
                        return;
                    }
                }
                if (event.text !== "")
                    pane.hands.keyed();
                // Among a table's cells: Tab to the next, ⇧Tab back,
                // Return down.
                if (pane.hands.inTable && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab
                        || ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !(event.modifiers & Qt.ShiftModifier)))) {
                    pane.go(pane.hands.tableKey(event.key === Qt.Key_Tab ? "tab" : event.key === Qt.Key_Backtab ? "backtab" : "return"));
                    event.accepted = true;
                    return;
                }
                const isBoundary = event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Tab
                    || (event.text.length === 1 && ".,;:!?".includes(event.text));
                if (Prefs.autoCorrect && Prefs.spelling && pane.window.currentKind !== "mono" && edit.selectionStart === edit.selectionEnd && isBoundary) {
                    const fix = spelling.autoCorrect(edit.selectionStart);
                    if (fix.replacement !== undefined) {
                        spelling.replace(fix.start, fix.length, fix.replacement);
                        edit.cursorPosition = fix.start + fix.replacement.length;
                    }
                }
                if (Prefs.smartLinks && pane.window.currentKind !== "mono" && edit.selectionStart === edit.selectionEnd
                        && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Tab)) {
                    const hit = typing.detectLink(edit, edit.selectionStart);
                    if (hit.url !== undefined && pane.hands.linkAt(hit.start).link === undefined)
                        pane.hands.setLink(hit.start, hit.end, hit.url, hit.text);
                }
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !(event.modifiers & Qt.ShiftModifier))
                    event.accepted = pane.hands.returnKey();
                else if (event.key === Qt.Key_Tab)
                    event.accepted = pane.hands.indent(1);
                else if (event.key === Qt.Key_Backtab)
                    event.accepted = pane.hands.indent(-1);
                else if (event.key === Qt.Key_Backspace)
                    event.accepted = pane.hands.backspaceKey();
                else if (pane.window.currentKind !== "mono" && (Prefs.smartQuotes || Prefs.smartDashes || Prefs.textReplacement))
                    // Edit ▸ Substitutions: curly quotes, a long dash, text replacement
                    // (kit/typing.h); monostyled text is left as typed.
                    event.accepted = typing.typed(edit, event.text, Prefs.smartQuotes, Prefs.smartDashes, Prefs.textReplacement);
            }
        }

        // A Mac's red dots under each word the dictionaries don't have
        // (kit/spelling.h: where each lies, on its line's baseline).
        Item {
            x: edit.x + edit.leftPadding + edit.textMargin
            y: edit.y + edit.topPadding + edit.textMargin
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
                        Rectangle { width: 2; height: 2; radius: 1; color: Look.dark ? "#ff453a" : "#ff3b30" }
                    }
                }
            }
        }

        // The tables' lines.
        Repeater {
            model: pane.hands.tables

            Item {
                id: grid
                required property var modelData
                readonly property var lines: pane.laid >= 0 ? pane.gridOf(modelData) : ({ xs: [0, 0], ys: [0, 0] })
                x: lines.xs[0]
                y: lines.ys[0]
                width: lines.xs[lines.xs.length - 1] - x
                height: lines.ys[lines.ys.length - 1] - y

                Rectangle {
                    anchors.fill: parent
                    radius: Look.tableRadius
                    color: "transparent"
                    border.width: 1
                    border.color: Look.tableLine
                }
                Repeater {
                    model: Math.max(0, grid.modelData.columns - 1)
                    Rectangle {
                        required property int index
                        x: (grid.lines.xs[index + 1] ?? 0) - grid.x
                        y: 1
                        width: 1
                        height: grid.height - 2
                        color: Look.tableLine
                    }
                }
                Repeater {
                    model: Math.max(0, grid.modelData.rows - 1)
                    Rectangle {
                        required property int index
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 1
                        anchors.rightMargin: 1
                        y: (grid.lines.ys[index + 1] ?? 0) - grid.y
                        height: 1
                        color: Look.tableLine
                    }
                }
            }
        }
        // The cell being typed in, or the cells selected: Notes' yellow
        // round them (and over them, faintly, when they are more than a
        // cell's text).
        Item {
            id: chosenCells
            readonly property var at: pane.hands.cells
            readonly property var table: at.table !== undefined && at.table < pane.hands.tables.length ? pane.hands.tables[at.table] : null
            readonly property var lines: table !== null && pane.laid >= 0 ? pane.gridOf(table) : null
            readonly property bool shown: lines !== null && at.row + at.rows < lines.ys.length && at.column + at.columns < lines.xs.length
            visible: shown && (edit.activeFocus || pane.menuShown > 0)
            x: shown ? lines.xs[at.column] : 0
            y: shown ? lines.ys[at.row] : 0
            width: shown ? lines.xs[at.column + at.columns] - x + (at.column + at.columns === table.columns ? 0 : 1) : 0
            height: shown ? lines.ys[at.row + at.rows] - y + (at.row + at.rows === table.rows ? 0 : 1) : 0
            Rectangle {
                anchors.fill: parent
                radius: 2
                color: chosenCells.at.range === true ? Look.cellChosen : "transparent"
                border.width: 2
                border.color: Look.tint
            }
        }

        // The marks beside the text.
        Repeater {
            model: pane.hands.markers

            Item {
                id: mark
                required property var modelData
                // Where the paragraph's first line is, and its last.
                readonly property rect first: pane.laid >= 0 ? edit.positionToRectangle(modelData.start) : Qt.rect(0, 0, 0, 0)
                readonly property rect last: pane.laid >= 0 ? edit.positionToRectangle(modelData.last) : Qt.rect(0, 0, 0, 0)
                // Where its text begins.
                readonly property real textX: edit.leftPadding + modelData.x

                y: edit.y + first.y
                width: flick.width
                height: first.height

                Rectangle {
                    visible: mark.modelData.quote
                    x: edit.leftPadding + 1
                    width: 3
                    // (To the next line's top: one quoted paragraph after
                    // another has one bar.)
                    height: mark.last.y + mark.last.height - mark.first.y + 1
                    color: Look.quoteBar
                }
                Label {
                    visible: mark.modelData.kind === "bullet" || mark.modelData.kind === "dash" || mark.modelData.kind === "number"
                    x: mark.textX - width - (mark.modelData.kind === "number" ? 5 : 9)
                    y: (parent.height - height) / 2
                    text: mark.modelData.kind === "number" ? mark.modelData.number + "." : mark.modelData.kind === "dash" ? "–" : "•"
                    font.pixelSize: 13
                    color: Look.noteText
                }
                Rectangle {
                    id: ring
                    visible: mark.modelData.kind === "check"
                    x: mark.textX - 25
                    y: (parent.height - height) / 2
                    width: 17
                    height: 17
                    radius: 8.5
                    color: mark.modelData.checked ? Look.tint : "transparent"
                    border.width: mark.modelData.checked ? 0 : 1.25
                    border.color: Look.ring
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: mark.modelData.checked ? qsTr("Checked") : qsTr("Unchecked")
                    Glyph {
                        visible: mark.modelData.checked
                        anchors.centerIn: parent
                        name: "check"
                        size: 12
                        weight: 2.6
                        color: Look.dark ? "#1e1e1e" : "#ffffff"
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -3
                        enabled: pane.window.editable
                        onClicked: pane.hands.toggleChecked(mark.modelData.start)
                    }
                }
            }
        }

        // Right-click: the usual three.
        MouseArea {
            x: edit.x
            y: edit.y
            width: edit.width
            height: edit.height
            acceptedButtons: Qt.RightButton
            cursorShape: edit.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.IBeamCursor
            onClicked: (mouse) => {
                edit.forceActiveFocus();
                // On a link, or a picture: what can be done with it.
                const under = pane.charAt(mouse.x, mouse.y);
                context.link = under >= 0 ? pane.hands.linkAt(under) : ({});
                context.picture = under >= 0 ? pane.hands.pictureAt(under) : "";
                if (context.picture !== "")
                    edit.select(under, under + 1);
                // On a word the dictionaries don't have: what it may have
                // been.
                const found = Prefs.spelling && pane.window.editable ? spelling.wordAt(edit.positionAt(mouse.x, mouse.y)) : { wrong: false };
                context.word = found.wrong ? found.word : "";
                context.at = found.wrong ? found.start : 0;
                context.length = found.wrong ? found.length : 0;
                context.guesses = found.wrong ? found.guesses : [];
                // In a table: the cell under the pointer takes the cursor,
                // unless it is one of the cells selected.
                const place = edit.positionAt(mouse.x, mouse.y);
                context.detected = (Prefs.dataDetectors && !context.linked) ? typing.detectDataAt(edit.textDocument, place) : ({});
                if (pane.window.editable && pane.hands.tables.some(table => place >= table.start && place <= table.end)
                        && (place < edit.selectionStart || place > edit.selectionEnd))
                    edit.cursorPosition = place;
                context.tabled = pane.window.editable && pane.hands.tables.some(table => place >= table.start && place <= table.end);
                context.open();
            }
        }

        // The handles of the table the cursor is in: one over its column,
        // one beside its row. A click selects the column or the row; a
        // click on a chosen one, or a right click, opens its menu.
        component Handle: Rectangle {
            id: handle
            property string what
            readonly property bool chosen: pane.picked === what
            readonly property bool across: what === "column"
            // (With a column chosen the rows' handle is away, and the
            // other way round.)
            visible: chosenCells.visible && pane.window.editable && (pane.picked === "" || chosen)
            radius: 4
            color: chosen ? Look.tint : Look.handleFill
            Accessible.role: Accessible.Button
            Accessible.name: across ? qsTr("Column selection handle") : qsTr("Row selection handle")
            Row {
                anchors.centerIn: parent
                spacing: 2.5
                rotation: handle.across ? 0 : 90
                Repeater {
                    model: 3
                    Rectangle {
                        width: 2.5
                        height: 2.5
                        radius: 1.25
                        color: handle.chosen ? Look.handleDotsChosen : Look.handleDots
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -2
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.ArrowCursor
                onClicked: (mouse) => {
                    const open = handle.chosen || mouse.button === Qt.RightButton;
                    if (!handle.chosen)
                        pane.pick(handle.what);
                    if (open)
                        (handle.across ? columnMenu : rowMenu).open();
                }
            }
        }
        Handle {
            what: "column"
            x: chosenCells.x
            y: chosenCells.shown ? chosenCells.lines.ys[0] - Look.handleGap - Look.handle : 0
            width: chosenCells.width
            height: Look.handle
        }
        Handle {
            what: "row"
            x: chosenCells.shown ? chosenCells.lines.xs[0] - Look.handleGap - Look.handle : 0
            y: chosenCells.y
            width: Look.handle
            height: chosenCells.height
        }
    }
    Platform.Menu {
        id: columnMenu
        readonly property int count: pane.hands.cells.columns ?? 1
        onAboutToShow: { pane.menuShown += 1; pane.window.menusOpen += 1; }
        onAboutToHide: { pane.menuShown = Math.max(0, pane.menuShown - 1); pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1); }
        Platform.MenuItem { text: qsTr("Add Column Before"); onTriggered: pane.window.table("columnBefore") }
        Platform.MenuItem { text: qsTr("Add Column After"); onTriggered: pane.window.table("columnAfter") }
        Platform.MenuItem { text: columnMenu.count > 1 ? qsTr("Delete %1 Columns").arg(columnMenu.count) : qsTr("Delete Column"); onTriggered: pane.window.table("deleteColumns") }
    }
    Platform.Menu {
        id: rowMenu
        readonly property int count: pane.hands.cells.rows ?? 1
        onAboutToShow: { pane.menuShown += 1; pane.window.menusOpen += 1; }
        onAboutToHide: { pane.menuShown = Math.max(0, pane.menuShown - 1); pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1); }
        Platform.MenuItem { text: qsTr("Add Row Above"); onTriggered: pane.window.table("rowAbove") }
        Platform.MenuItem { text: qsTr("Add Row Below"); onTriggered: pane.window.table("rowBelow") }
        Platform.MenuItem { text: rowMenu.count > 1 ? qsTr("Delete %1 Rows").arg(rowMenu.count) : qsTr("Delete Row"); onTriggered: pane.window.table("deleteRows") }
    }
    readonly property var typist: typing
    Typing { id: typing }
    // Edit ▸ Transformations. (Not `transform`: an Item has a property
    // of that name, which a function here would never be reached past.)
    function changeCase(how) {
        if (pane.window.editable)
            typing.transform(edit, edit.textDocument, how);
    }
    function applySubstitutions(selectionOnly) {
        if (pane.window.editable)
            typing.applySubstitutions(edit, edit.textDocument, selectionOnly, Prefs.smartQuotes, Prefs.smartDashes, Prefs.textReplacement);
    }
    // Check Document Now: the next word no dictionary has, selected.
    function checkSpelling() {
        const found = spelling.next(edit.selectionEnd);
        if (found.start === undefined)
            return;
        edit.select(found.start, found.start + found.length);
        pane.reveal(true);
    }
    SelectionShape {
        id: shape
        document: edit.textDocument
        start: edit.selectionStart
        end: edit.selectionEnd
        viewTop: flick.contentY - edit.y
        viewBottom: flick.contentY - edit.y + flick.height
        laid: pane.laid
    }
    Spelling {
        id: spelling
        document: edit.textDocument
        cursorPosition: edit.cursorPosition
        active: Prefs.spelling && pane.window.open !== null
        viewTop: flick.contentY - edit.y
        viewBottom: flick.contentY - edit.y + flick.height
        across: edit.width
    }

    // The insertion point: Notes' yellow, two wide.
    Component {
        id: caret
        Rectangle {
            id: point
            width: 2
            radius: 1
            color: Look.tint
            visible: pane.window.looksActive && edit.activeFocus && !edit.readOnly && edit.selectionStart === edit.selectionEnd
            SequentialAnimation on opacity {
                running: point.visible && pane.window.active && pane.window.visibility !== Window.Minimized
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
        onAboutToShow: { pane.menuShown += 1; pane.window.menusOpen += 1; }
        onAboutToHide: { pane.menuShown = Math.max(0, pane.menuShown - 1); pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1); }
        // The misspelled word it was opened on ("" for none), where, and
        // what it may have been (five at most).
        property string word: ""
        property int at: 0
        property int length: 0
        property var guesses: []
        // The link it was opened on ({ start, end, link, text }, or
        // nothing), and the picture's file ("" for none).
        property var link: ({})
        property var detected: ({})
        property string picture: ""
        readonly property bool linked: link.link !== undefined
        readonly property bool hasDetected: !linked && (detected.kind ?? "") !== ""
        // It was opened in a table (of a note that can be changed).
        property bool tabled: false
        component Guess: Platform.MenuItem {
            property int nth
            visible: context.word !== "" && nth < context.guesses.length
            text: String(context.guesses[nth] ?? "").replace(/&/g, "&&")
            onTriggered: spelling.replace(context.at, context.length, context.guesses[nth] ?? "")
        }
        Guess { nth: 0 }
        Guess { nth: 1 }
        Guess { nth: 2 }
        Guess { nth: 3 }
        Guess { nth: 4 }
        Platform.MenuItem { text: qsTr("No Guesses Found"); enabled: false; visible: context.word !== "" && context.guesses.length === 0 }
        Platform.MenuSeparator { visible: context.word !== "" }
        Platform.MenuItem { text: qsTr("Ignore Spelling"); visible: context.word !== ""; onTriggered: spelling.ignore(context.word) }
        Platform.MenuItem { text: qsTr("Learn Spelling"); visible: context.word !== ""; onTriggered: spelling.learn(context.word) }
        Platform.MenuSeparator { visible: context.word !== "" }
        Platform.MenuItem {
            text: Logic.isNoteLink(context.link.link) ? qsTr("Open Note") : qsTr("Open Link")
            visible: context.linked
            onTriggered: pane.window.openLink(context.link.link)
        }
        Platform.MenuItem {
            text: qsTr("Copy Link")
            visible: context.linked
            onTriggered: if (context.linked && context.link.start !== undefined) pane.hands.copyLink(context.link.link, edit.getText(context.link.start, context.link.end))
        }
        Platform.MenuItem {
            text: qsTr("Edit Link…")
            visible: context.linked && pane.window.editable
            onTriggered: {
                if (!context.linked || context.link.start === undefined)
                    return;
                edit.cursorPosition = context.link.start;
                pane.window.addLink();
            }
        }
        Platform.MenuItem { text: qsTr("Remove Link"); visible: context.linked && pane.window.editable; onTriggered: pane.window.removeLink(context.link) }
        Platform.MenuSeparator { visible: context.linked }
        Platform.MenuItem {
            visible: context.hasDetected && context.detected.kind !== "date"
            text: context.detected.kind === "email" ? qsTr("New Email to “%1”").arg(String(context.detected.text ?? "").replace(/&/g, "&&"))
                : context.detected.kind === "phone" ? qsTr("Call “%1”").arg(String(context.detected.text ?? "").replace(/&/g, "&&"))
                : qsTr("Open “%1”").arg(String(context.detected.text ?? "").replace(/&/g, "&&"))
            onTriggered: {
                if (Logic.isSafeExternalUrl(context.detected.value))
                    Qt.openUrlExternally(context.detected.value);
            }
        }
        Platform.MenuItem {
            visible: context.hasDetected
            text: context.detected.kind === "email" ? qsTr("Copy Email Address")
                : context.detected.kind === "phone" ? qsTr("Copy Phone Number")
                : context.detected.kind === "date" ? qsTr("Copy Date “%1”").arg(String(context.detected.text ?? "").replace(/&/g, "&&"))
                : qsTr("Copy Link")
            onTriggered: context.detected.kind === "url"
                ? pane.hands.copyLink(context.detected.value, context.detected.text)
                : pane.hands.copyText(context.detected.text)
        }
        Platform.MenuSeparator { visible: context.hasDetected }
        Platform.MenuItem { text: qsTr("Open Attachment"); visible: context.picture !== ""; onTriggered: pane.openPicture(context.picture) }
        Platform.MenuItem { text: qsTr("Save Attachment…"); visible: context.picture !== ""; onTriggered: pane.savePicture(context.picture) }
        Platform.MenuSeparator { visible: context.picture !== "" }
        // In a table: its rows and columns.
        Platform.MenuItem { text: qsTr("Add Row Above"); visible: context.tabled; onTriggered: pane.window.table("rowAbove") }
        Platform.MenuItem { text: qsTr("Add Row Below"); visible: context.tabled; onTriggered: pane.window.table("rowBelow") }
        Platform.MenuItem { text: qsTr("Add Column Before"); visible: context.tabled; onTriggered: pane.window.table("columnBefore") }
        Platform.MenuItem { text: qsTr("Add Column After"); visible: context.tabled; onTriggered: pane.window.table("columnAfter") }
        Platform.MenuItem { text: rowMenu.count > 1 ? qsTr("Delete %1 Rows").arg(rowMenu.count) : qsTr("Delete Row"); visible: context.tabled; onTriggered: pane.window.table("deleteRows") }
        Platform.MenuItem { text: columnMenu.count > 1 ? qsTr("Delete %1 Columns").arg(columnMenu.count) : qsTr("Delete Column"); visible: context.tabled; onTriggered: pane.window.table("deleteColumns") }
        Platform.MenuItem { text: qsTr("Convert Table To Text"); visible: context.tabled; onTriggered: pane.window.table("text") }
        Platform.MenuSeparator { visible: context.tabled }
        Platform.MenuItem {
            readonly property string sel: (edit.selectedText || "").trim()
            visible: sel !== ""
            text: qsTr("Look Up “%1”").arg((sel.length > 22 ? (sel.slice(0, 22) + "…") : sel).replace(/&/g, "&&"))
            onTriggered: if (sel !== "") Qt.openUrlExternally("https://en.wiktionary.org/wiki/" + encodeURIComponent(sel.split(/\s+/)[0]))
        }
        Platform.MenuItem {
            readonly property string sel: (edit.selectedText || "").trim()
            visible: sel !== ""
            text: qsTr("Search with DuckDuckGo")
            onTriggered: if (sel !== "") Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(sel))
        }
        Platform.MenuSeparator { visible: (edit.selectedText || "").trim() !== "" }
        Platform.MenuItem { text: qsTr("Cut"); enabled: pane.window.editable && edit.selectedText !== ""; onTriggered: pane.hands.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: edit.selectedText !== ""; onTriggered: pane.hands.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: pane.window.editable; onTriggered: pane.window.paste() }
        Platform.MenuItem { text: qsTr("Paste and Match Style"); enabled: pane.window.editable; onTriggered: pane.window.clip("pastePlain") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Add Link…"); visible: !context.linked && pane.window.editable; onTriggered: pane.window.addLink() }
        Platform.Menu {
            title: qsTr("Font")
            visible: pane.window.editable
            Platform.MenuItem { text: qsTr("Bold"); onTriggered: pane.window.format("bold", false) }
            Platform.MenuItem { text: qsTr("Italic"); onTriggered: pane.window.format("italic", false) }
            Platform.MenuItem { text: qsTr("Underline"); onTriggered: pane.window.format("underline", false) }
            Platform.MenuItem { text: qsTr("Strikethrough"); onTriggered: pane.window.format("strike", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Highlight Purple"); onTriggered: pane.window.format("highlight:purple", false) }
            Platform.MenuItem { text: qsTr("Highlight Pink"); onTriggered: pane.window.format("highlight:pink", false) }
            Platform.MenuItem { text: qsTr("Highlight Orange"); onTriggered: pane.window.format("highlight:orange", false) }
            Platform.MenuItem { text: qsTr("Highlight Mint"); onTriggered: pane.window.format("highlight:mint", false) }
            Platform.MenuItem { text: qsTr("Highlight Blue"); onTriggered: pane.window.format("highlight:blue", false) }
            Platform.MenuItem { text: qsTr("Remove Highlight"); onTriggered: pane.window.format("highlight:", false) }
        }
        Platform.Menu {
            title: qsTr("Substitutions")
            visible: pane.window.editable
            Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
            Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
            Platform.MenuItem { text: qsTr("Smart Links"); checkable: true; checked: Prefs.smartLinks; onTriggered: Prefs.smartLinks = !Prefs.smartLinks }
            Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
        }
        Platform.Menu {
            title: qsTr("Transformations")
            visible: pane.window.editable
            Platform.MenuItem { text: qsTr("Make Upper Case"); onTriggered: pane.changeCase("upper") }
            Platform.MenuItem { text: qsTr("Make Lower Case"); onTriggered: pane.changeCase("lower") }
            Platform.MenuItem { text: qsTr("Capitalize"); onTriggered: pane.changeCase("capitalize") }
        }
        Platform.MenuItem {
            text: App.speaking ? qsTr("Stop Speaking") : qsTr("Start Speaking")
            enabled: App.speaking || pane.window.open !== null
            onTriggered: App.speaking ? pane.window.stopSpeaking() : pane.window.startSpeaking()
        }
        Platform.MenuSeparator { visible: pane.window.editable && pane.window.currentKind === "check" }
        Platform.Menu {
            title: qsTr("Checklist")
            visible: pane.window.editable && pane.window.currentKind === "check"
            Platform.MenuItem { text: qsTr("Move Checked to Bottom"); onTriggered: pane.window.format("moveChecked", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Check All"); onTriggered: pane.window.format("checkAll", false) }
            Platform.MenuItem { text: qsTr("Uncheck All"); onTriggered: pane.window.format("uncheckAll", false) }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Delete Checked"); onTriggered: pane.window.format("deleteChecked", false) }
        }
    }

    // Live floating Math Results pill (Format ▸ Math Results; 0 px when no active equation).
    Rectangle {
        visible: pane.mathSuggestion !== "" && pane.window.open !== null && !pane.window.isLockedCover
        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: 14
            bottomMargin: Prefs.showWordCount ? 38 : 10
        }
        width: mathRow.implicitWidth + 18
        height: 24
        radius: 12
        color: Look.dark ? "#e8342b1c" : "#f5fff6e5"
        border.width: 0.5
        border.color: Look.dark ? "#80ff9f0a" : "#80d98200"
        z: 16

        Row {
            id: mathRow
            anchors.centerIn: parent
            spacing: 6
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "= " + pane.mathSuggestion
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Look.dark ? "#ff9f0a" : "#b86b00"
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Prefs.mathResults === "insert" ? qsTr("␣ / ⇥ Insert") : qsTr("⇥ Insert")
                font.pixelSize: 10
                color: Theme.color.label.secondary
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pane.acceptMathSuggestion()
        }
    }

    // Inline Markup / Sketch drawing overlay (Toolbar Markup button & Edit ▸ Insert Sketch…).
    Item {
        id: sketchSheet
        objectName: "notesSketchSheet"
        visible: pane.sketchOpen && pane.window.editable
        anchors.fill: parent
        z: 28

        property string activeTool: "pen" // "pen" | "marker" | "eraser"
        property string activeColor: Look.dark ? "#f5f5f5" : "#1c1c1e"
        property real activeWidth: 4
        property var strokes: []
        property var currentStroke: null
        property string errorText: ""
        readonly property color canvasBg: Look.dark ? "#1e1e1e" : "#ffffff"

        function resetCanvas() {
            strokes = [];
            currentStroke = null;
            errorText = "";
            activeTool = "pen";
            activeColor = Look.dark ? "#f5f5f5" : "#1c1c1e";
            activeWidth = 4;
            sketchCanvas.requestPaint();
        }
        function undoStroke() {
            if (strokes.length === 0)
                return;
            strokes = strokes.slice(0, strokes.length - 1);
            errorText = "";
            sketchCanvas.requestPaint();
        }
        function clearAll() {
            strokes = [];
            currentStroke = null;
            errorText = "";
            sketchCanvas.requestPaint();
        }
        function commitSketch() {
            if (pane.sketchNoteKey !== "" && String(pane.window.chosen || "") !== pane.sketchNoteKey) {
                errorText = qsTr("Note changed while sketching; sketch was not inserted.");
                return;
            }
            if (strokes.length === 0) {
                errorText = qsTr("Draw something before inserting the sketch.");
                return;
            }
            const w = Math.max(200, Math.round(sketchCanvas.width));
            const h = Math.max(160, Math.round(sketchCanvas.height));
            // Save transparent PNG so sketches adapt cleanly across Light & Dark mode.
            const ok = pane.hands.insertSketch(w, h, strokes, Qt.rgba(0, 0, 0, 0));
            if (!ok) {
                errorText = qsTr("Couldn’t save sketch. Check that the Notes folder is writable.");
                return;
            }
            pane.redraw();
            Qt.callLater(pane.reveal, true);
            pane.forceCloseSketch();
        }

        readonly property bool keysLive: sketchSheet.visible && !(pane.alert && pane.alert.visible)
        Keys.onShortcutOverride: (event) => {
            if (!sketchSheet.keysLive)
                return;
            const mod = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
            if (event.key === Qt.Key_Escape
                || event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                || (mod && event.key === Qt.Key_Period)
                || (mod && !(event.modifiers & Qt.ShiftModifier) && event.key === Qt.Key_Z)) {
                event.accepted = true;
            }
        }
        Keys.onPressed: (event) => {
            if (!sketchSheet.keysLive)
                return;
            const mod = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
            if (event.key === Qt.Key_Escape || (mod && event.key === Qt.Key_Period)) {
                pane.requestCloseSketch(null);
                event.accepted = true;
            } else if (mod && !(event.modifiers & Qt.ShiftModifier) && event.key === Qt.Key_Z) {
                if (pane.window && typeof pane.window.act === "function")
                    pane.window.act("undoSketch", sketchSheet.undoStroke);
                else
                    sketchSheet.undoStroke();
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                sketchSheet.commitSketch();
                event.accepted = true;
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Look.dark ? "#aa000000" : "#55000000"
            MouseArea { anchors.fill: parent }
        }

        Rectangle {
            id: sketchCard
            anchors.centerIn: parent
            width: Math.min(parent.width - 36, 560)
            height: Math.min(parent.height - 36, 420)
            radius: 14
            color: Look.dark ? "#282726" : "#f7f7f7"
            border.width: 1
            border.color: Look.dark ? "#474645" : "#dcdcdc"

            // Tool strip
            Row {
                id: toolRow
                anchors.left: parent.left; anchors.leftMargin: 14; y: 10
                spacing: 6
                Repeater {
                    model: [
                        { id: "pen", label: qsTr("Pen") },
                        { id: "marker", label: qsTr("Marker") },
                        { id: "eraser", label: qsTr("Eraser") }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        objectName: "notesSketchTool_" + modelData.id
                        width: 58; height: 24; radius: 6
                        color: sketchSheet.activeTool === modelData.id
                            ? Theme.accent.bg
                            : (Look.dark ? "#3a3938" : "#e9e9e9")
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            font.weight: sketchSheet.activeTool === modelData.id ? Font.Medium : Font.Normal
                            color: sketchSheet.activeTool === modelData.id ? "#ffffff" : (Look.dark ? "#e8e8e8" : "#222222")
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                sketchSheet.activeTool = modelData.id;
                                if (modelData.id === "marker" && sketchSheet.activeWidth < 10)
                                    sketchSheet.activeWidth = 14;
                                else if (modelData.id === "pen" && sketchSheet.activeWidth > 8)
                                    sketchSheet.activeWidth = 4;
                                else if (modelData.id === "eraser" && sketchSheet.activeWidth < 10)
                                    sketchSheet.activeWidth = 14;
                            }
                        }
                    }
                }
                Item { width: 8; height: 1 }
                // Color swatches
                Repeater {
                    model: [Look.dark ? "#f5f5f5" : "#1c1c1e", "#007aff", "#ff3b30", "#34c759", "#ffcc00", "#ff9500"]
                    delegate: Rectangle {
                        required property string modelData
                        required property int index
                        objectName: "notesSketchColor_" + index
                        width: 18; height: 18; radius: 9
                        anchors.verticalCenter: parent.verticalCenter
                        color: modelData
                        border.width: sketchSheet.activeColor === modelData ? 2 : 1
                        border.color: sketchSheet.activeColor === modelData ? Theme.accent.bg : (Look.dark ? "#666" : "#bbb")
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                sketchSheet.activeColor = modelData;
                                if (sketchSheet.activeTool === "eraser")
                                    sketchSheet.activeTool = "pen";
                            }
                        }
                    }
                }
            }

            // Drawing surface
            Rectangle {
                id: canvasFrame
                anchors.left: parent.left; anchors.leftMargin: 14
                anchors.right: parent.right; anchors.rightMargin: 14
                y: 44
                height: parent.height - 96
                radius: 8
                color: sketchSheet.canvasBg
                border.width: 1
                border.color: Look.dark ? "#444342" : "#dddddd"
                clip: true

                Canvas {
                    id: sketchCanvas
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        const all = sketchSheet.currentStroke
                            ? sketchSheet.strokes.concat([sketchSheet.currentStroke])
                            : sketchSheet.strokes;
                        for (let i = 0; i < all.length; ++i) {
                            const s = all[i];
                            const pts = s.points || [];
                            if (pts.length === 0) continue;
                            ctx.save();
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            ctx.lineWidth = s.width || 4;
                            if (s.tool === "eraser") {
                                ctx.globalCompositeOperation = "destination-out";
                                ctx.strokeStyle = "rgba(0,0,0,1)";
                                ctx.fillStyle = "rgba(0,0,0,1)";
                            } else {
                                ctx.globalCompositeOperation = "source-over";
                                ctx.strokeStyle = s.color;
                                ctx.fillStyle = s.color;
                                ctx.globalAlpha = s.tool === "marker" ? 0.38 : 1.0;
                            }
                            if (pts.length === 1) {
                                ctx.beginPath();
                                ctx.arc(pts[0].x, pts[0].y, (s.width || 4) / 2, 0, Math.PI * 2);
                                ctx.fill();
                            } else {
                                ctx.beginPath();
                                ctx.moveTo(pts[0].x, pts[0].y);
                                for (let j = 1; j < pts.length; ++j)
                                    ctx.lineTo(pts[j].x, pts[j].y);
                                ctx.stroke();
                            }
                            ctx.restore();
                        }
                    }
                }

                MouseArea {
                    id: sketchArea
                    objectName: "notesSketchCanvas"
                    anchors.fill: parent
                    cursorShape: Qt.CrossCursor
                    onPressed: (mouse) => {
                        sketchSheet.errorText = "";
                        sketchSheet.currentStroke = {
                            tool: sketchSheet.activeTool,
                            color: sketchSheet.activeColor,
                            width: sketchSheet.activeWidth,
                            points: [{ x: mouse.x, y: mouse.y }]
                        };
                        sketchCanvas.requestPaint();
                    }
                    onPositionChanged: (mouse) => {
                        if (!pressed || !sketchSheet.currentStroke)
                            return;
                        const pts = sketchSheet.currentStroke.points.concat([{ x: mouse.x, y: mouse.y }]);
                        sketchSheet.currentStroke = Object.assign({}, sketchSheet.currentStroke, { points: pts });
                        sketchCanvas.requestPaint();
                    }
                    onReleased: {
                        if (sketchSheet.currentStroke) {
                            sketchSheet.strokes = sketchSheet.strokes.concat([sketchSheet.currentStroke]);
                            sketchSheet.currentStroke = null;
                            sketchCanvas.requestPaint();
                        }
                    }
                }
            }

            // Footer: Undo / Clear / inline error / Cancel / Done
            Row {
                id: sketchLeftRow
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                spacing: 8
                Rectangle {
                    objectName: "notesSketchUndoBtn"
                    width: 54; height: 24; radius: 6
                    color: Look.dark ? "#3a3938" : "#e9e9e9"
                    opacity: sketchSheet.strokes.length > 0 ? 1.0 : 0.45
                    Text { anchors.centerIn: parent; text: qsTr("Undo"); font.family: Theme.uiFont; font.pixelSize: 12; color: Look.dark ? "#e8e8e8" : "#222222"; renderType: Text.NativeRendering }
                    MouseArea { anchors.fill: parent; enabled: sketchSheet.strokes.length > 0; cursorShape: Qt.PointingHandCursor; onClicked: sketchSheet.undoStroke() }
                }
                Rectangle {
                    objectName: "notesSketchClearBtn"
                    width: 54; height: 24; radius: 6
                    color: Look.dark ? "#3a3938" : "#e9e9e9"
                    opacity: sketchSheet.strokes.length > 0 ? 1.0 : 0.45
                    Text { anchors.centerIn: parent; text: qsTr("Clear"); font.family: Theme.uiFont; font.pixelSize: 12; color: Look.dark ? "#e8e8e8" : "#222222"; renderType: Text.NativeRendering }
                    MouseArea { anchors.fill: parent; enabled: sketchSheet.strokes.length > 0; cursorShape: Qt.PointingHandCursor; onClicked: sketchSheet.clearAll() }
                }
            }

            Text {
                objectName: "notesSketchErrorLabel"
                visible: sketchSheet.errorText !== ""
                anchors.left: sketchLeftRow.right
                anchors.leftMargin: 8
                anchors.right: sketchRightRow.left
                anchors.rightMargin: 8
                anchors.verticalCenter: sketchLeftRow.verticalCenter
                text: sketchSheet.errorText
                textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 11
                color: Look.dark ? "#ff6961" : "#c62828"
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            Row {
                id: sketchRightRow
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                spacing: 8
                Rectangle {
                    objectName: "notesSketchCancelBtn"
                    width: 64; height: 24; radius: 6
                    color: Look.dark ? "#3a3938" : "#e9e9e9"
                    Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 12; color: Look.dark ? "#e8e8e8" : "#222222"; renderType: Text.NativeRendering }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pane.closeSketch() }
                }
                Rectangle {
                    objectName: "notesSketchDoneBtn"
                    width: 64; height: 24; radius: 6
                    color: Theme.accent.bg
                    Text { anchors.centerIn: parent; text: qsTr("Done"); font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sketchSheet.commitSketch() }
                }
            }
        }
    }

    // Live floating word & character count pill (View ▸ Show Word Count).
    Rectangle {
        visible: Prefs.showWordCount && pane.window.open !== null && !pane.window.isLockedCover
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 14; bottomMargin: 10 }
        width: wcLabel.implicitWidth + 18
        height: 22
        radius: 11
        color: Look.dark ? "#e02c2b2a" : "#e8f2f2f2"
        border.width: 0.5
        border.color: Look.dark ? "#464544" : "#d8d8d8"
        z: 15

        Label {
            id: wcLabel
            anchors.centerIn: parent
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: {
                const raw = (edit.selectionStart !== edit.selectionEnd)
                    ? edit.getText(edit.selectionStart, edit.selectionEnd)
                    : edit.getText(0, edit.length);
                const clean = String(raw || "").replace(/\ufffc/g, " ");
                const trimmed = clean.trim();
                const words = trimmed === "" ? 0 : trimmed.split(/\s+/).length;
                const chars = clean.length;
                const prefix = (edit.selectionStart !== edit.selectionEnd) ? "Selection: " : "";
                return prefix + words + (words === 1 ? " word" : " words")
                    + " · " + chars + (chars === 1 ? " char" : " chars");
            }
        }
    }
}
