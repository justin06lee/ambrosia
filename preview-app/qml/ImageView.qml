import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Shapes
import Ambrosia
import Preview
import "view.mjs" as View
import "markup.mjs" as Markup

// A picture on the window's ground, in the middle of it. One that was
// shrunk to fit as it opened keeps fitting as the window is resized, until
// it is zoomed by hand; a small one stays at its own size. In a window of
// several, `window.index` says which shows. A drag over the picture
// selects a part of it (a Mac's rectangular selection: a dashed line that
// crawls, eight handles, the part moved by a drag inside it), which Copy
// copies and Tools ▸ Crop keeps; Crop, Adjust Size and the flips change
// the picture kept for it in memory (App, edits.h) until it is saved.
// Markup's marks (markup.mjs; MarkupLayer draws them) lie over the picture
// as things that can still be chosen, moved, reshaped and deleted, each
// picture's its own; they are drawn into the picture (`burn`) only when
// something needs it whole: Save, Copy, Export, Print, a turn, a crop.
// Undo takes that back too, and the marks are marks again.
Item {
    id: view

    required property Window window
    Accessible.role: Accessible.Graphic
    Accessible.name: window.title || qsTr("Image")

    readonly property var files: window.files
    readonly property int index: window.index
    readonly property url source: files[index] ?? ""
    // What shows: the file, or the picture as changed here and not yet
    // saved, read again whenever App.revision moves. (The revision is put
    // to a use in each binding: read and left unused, the QML compiler
    // drops the read and the binding never hears of a change.)
    readonly property int revision: App.revision
    readonly property url shownSource: revision >= 0 ? App.shownAs(source) : ""
    readonly property size natural: revision >= 0 ? App.imageSize(source) : Qt.size(0, 0)
    readonly property bool failed: natural.width <= 0 || natural.height <= 0
    // 1 is a picture point for each of the screen's.
    property real zoom: 1
    // "window": the zoom follows the view; "": it stays as set.
    property string fitting: ""
    property real renderZoom: zoom
    // Until the view has had its first size: the picture is placed then.
    property bool fresh: true
    // Quarter turns clockwise, by picture.
    property var turns: ({})
    readonly property int quarter: turns[index] ?? 0
    readonly property var shown: View.turned(natural, quarter)
    readonly property real least: 0.02
    readonly property real most: 32
    readonly property int pageCount: files.length
    readonly property int currentPage: index
    readonly property bool hasSelection: !failed
    // A drawing stays lines: nothing of it is selected, cropped or sized.
    readonly property bool editable: !failed && !drawing
    readonly property bool canSelectAll: editable
    // The part selected, in the picture's pixels as it shows.
    property rect selection: Qt.rect(0, 0, 0, 0)
    property string selectionShape: "rect"
    property var selectionPoints: []
    property bool lassoClosed: false
    readonly property bool selected: selectionShape === "lasso"
        ? (lassoClosed && selectionPoints.length >= 6 && selection.width >= 1 && selection.height >= 1)
        : (selection.width >= 1 && selection.height >= 1)
    // Something Save would write: a change kept in memory, or a turn.
    readonly property bool edited: !failed && revision >= 0 && (App.edited(source) || quarter !== 0 || marks.length > 0)
    readonly property bool canFind: false
    // A drawing keeps its lines sharp however far it is zoomed.
    readonly property bool drawing: /\.svgz?$/i.test(source.toString())

    function fitted() {
        return View.fit(shown.width, shown.height, Math.max(1, flick.width - 2 * Look.pictureMargin), Math.max(1, flick.height - 2 * Look.pictureMargin));
    }
    // As a picture opens: at its own size if that fits, else fitted, and
    // following the view from then on.
    function reset() {
        if (failed || flick.width <= 0 || flick.height <= 0)
            return;
        const fit = fitted();
        fitting = fit <= 1.0001 ? "window" : "";
        zoom = View.clamp(Math.min(1, fit), least, most);
        renderZoom = zoom;
        fresh = false;
        flick.contentX = 0;
        flick.contentY = 0;
    }
    function refit() {
        if (fitting === "window" && !failed && flick.width > 0 && flick.height > 0)
            setZoom(fitted());
    }
    function setZoom(next, px, py) {
        if (!Number.isFinite(next))
            return;
        next = View.clamp(next, least, most);
        if (Math.abs(next - zoom) < 1e-6)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const fx = slot.width > 0 ? (flick.contentX + x - slot.x) / slot.width : 0.5;
        const fy = slot.height > 0 ? (flick.contentY + y - slot.y) / slot.height : 0.5;
        zoom = next;
        flick.contentX = View.hold(fx, slot.width, slot.x, x, flick.width, flick.contentWidth);
        flick.contentY = View.hold(fy, slot.height, slot.y, y, flick.height, flick.contentHeight);
        settle.restart();
    }
    function zoomIn() {
        fitting = "";
        setZoom(View.zoomed(zoom, 1, least, most));
    }
    function zoomOut() {
        fitting = "";
        setZoom(View.zoomed(zoom, -1, least, most));
    }
    // A picture pixel for each of the screen's (or physical printout scale when Prefs.imagePrintout is set).
    function actualSize() {
        fitting = "";
        const dpr = Math.max(0.5, Screen.devicePixelRatio || 1);
        setZoom(Prefs.imagePrintout ? View.printScale(Screen.pixelDensity / dpr) : (1 / dpr));
    }
    function zoomToFit() {
        fitting = "window";
        refit();
    }
    // What ⌘Z / ⇧⌘Z take back and bring forward, by picture, newest last:
    // a turn, change, marks edit, or burn, with the quarter turns before it.
    property var steps: ({})
    property var redos: ({})
    property bool selectionInverted: false
    readonly property bool canUndo: (steps[index] ?? []).length > 0
    readonly property bool canRedo: (redos[index] ?? []).length > 0
    readonly property string undoLabel: {
        const list = steps[index] ?? [];
        return list.length > 0 ? String(list[list.length - 1].label ?? "") : "";
    }
    readonly property string redoLabel: {
        const list = redos[index] ?? [];
        return list.length > 0 ? String(list[list.length - 1].label ?? "") : "";
    }
    readonly property bool canGoBack: false
    readonly property bool canGoForward: false
    function clearRedo(at) {
        if ((redos[at] ?? []).length === 0)
            return;
        const next = Object.assign({}, redos);
        next[at] = [];
        redos = next;
    }
    function remember(kind, was, label) {
        const next = Object.assign({}, steps);
        next[index] = (steps[index] ?? []).concat([{ kind: kind, turns: was, label: label || "" }]).slice(-20);
        steps = next;
        clearRedo(index);
    }
    function setTurns(at, to) {
        const next = Object.assign({}, turns);
        next[at] = to;
        turns = next;
    }
    function undo() {
        const mine = (steps[index] ?? []).slice(), last = mine.pop();
        if (!last)
            return;
        const curTurns = quarter;
        const curMarks = marks.slice();
        if (last.kind === "change" || last.kind === "burn")
            App.undo(source);
        if (last.kind === "marks" || last.kind === "burn") {
            editing = -1;
            chosen = -1;
            setMarksAt(index, last.marks);
        }
        setTurns(index, last.turns);
        const nextSteps = Object.assign({}, steps);
        nextSteps[index] = mine;
        steps = nextSteps;
        const nextRedos = Object.assign({}, redos);
        nextRedos[index] = (redos[index] ?? []).concat([{ kind: last.kind, turns: curTurns, marks: curMarks, label: last.label || "" }]).slice(-20);
        redos = nextRedos;
        clearSelection();
        Qt.callLater(refit);
    }
    function redo() {
        const mine = (redos[index] ?? []).slice(), nextStep = mine.pop();
        if (!nextStep)
            return;
        const curTurns = quarter;
        const curMarks = marks.slice();
        if (nextStep.kind === "change" || nextStep.kind === "burn")
            App.redo(source);
        if (nextStep.kind === "marks" || nextStep.kind === "burn") {
            editing = -1;
            chosen = -1;
            setMarksAt(index, nextStep.marks);
        }
        setTurns(index, nextStep.turns);
        const nextRedos = Object.assign({}, redos);
        nextRedos[index] = mine;
        redos = nextRedos;
        const nextSteps = Object.assign({}, steps);
        nextSteps[index] = (steps[index] ?? []).concat([{ kind: nextStep.kind, turns: curTurns, marks: curMarks, label: nextStep.label || "" }]).slice(-20);
        steps = nextSteps;
        clearSelection();
        Qt.callLater(refit);
    }
    // After Save or Revert there is nothing to take back.
    function forget() {
        steps = ({});
        redos = ({});
    }
    function forgetAt(at) {
        const nextSteps = Object.assign({}, steps);
        delete nextSteps[at];
        steps = nextSteps;
        const nextRedos = Object.assign({}, redos);
        delete nextRedos[at];
        redos = nextRedos;
    }
    // Re-index per-image maps when a picture at `at` is removed from window.files
    // (e.g. Move to Trash in a multi-image window) so later images keep their
    // turns, markup annotations, and undo/redo history intact.
    function removedAt(at) {
        function shiftMap(obj) {
            const out = {};
            for (const key of Object.keys(obj || {})) {
                const k = Number(key);
                if (!Number.isInteger(k) || k === at)
                    continue;
                out[k > at ? k - 1 : k] = obj[key];
            }
            return out;
        }
        editing = -1;
        chosen = -1;
        clearSelection();
        turns = shiftMap(turns);
        steps = shiftMap(steps);
        redos = shiftMap(redos);
        marksBy = shiftMap(marksBy);
    }
    function rotate(direction) {
        burn(index);
        remember("turn", quarter, direction < 0 ? "Rotate Left" : "Rotate Right");
        setTurns(index, (quarter + direction + 4) % 4);
        clearSelection();
        refit();
    }
    // A change made the turn part of the picture: it shows unturned.
    function changed(did, was, label) {
        if (!did)
            return;
        remember("change", was, label);
        setTurns(index, 0);
        clearSelection();
        Qt.callLater(refit);
    }
    function crop() {
        if (!editable || !selected)
            return;
        burn(index);
        changed(App.crop(source, quarter, selection, selectionShape, selectionPoints), quarter, "Crop");
    }
    function flip(sideways) {
        if (!editable)
            return;
        burn(index);
        changed(App.flip(source, quarter, sideways), quarter, sideways ? "Flip Horizontal" : "Flip Vertical");
    }
    function removeBackground() {
        if (!editable)
            return;
        burn(index);
        changed(App.removeBackground(source, quarter), quarter, "Remove Background");
    }
    property string liveTextToast: ""
    Timer {
        id: liveTextToastTimer
        interval: 2600
        onTriggered: view.liveTextToast = ""
    }
    function copySubject() {
        if (!editable)
            return;
        burn(index);
        if (App.copySubject(source, quarter)) {
            liveTextToast = qsTr("Copied Subject");
            liveTextToastTimer.restart();
        }
    }
    function copyLiveText() {
        if (!editable)
            return;
        burn(index);
        const recognized = App.copyLiveText(source, quarter);
        liveTextToast = recognized !== "" ? qsTr("Copied Live Text") : qsTr("No text found in image");
        liveTextToastTimer.restart();
    }
    function resize(width, height, dpi, resample) {
        if (!editable)
            return;
        burn(index);
        changed(App.resize(source, quarter, width, height, dpi ?? 0, resample !== false), quarter, "Adjust Size");
    }
    function assignProfile(profileName) {
        if (!editable || !profileName)
            return;
        burn(index);
        changed(App.assignProfile(source, quarter, profileName), quarter, "Assign Profile");
    }
    function applyColor(params, commitStep) {
        if (!editable)
            return false;
        if (commitStep)
            burn(index);
        const ok = App.adjustColor(source, quarter, params, commitStep);
        if (ok && commitStep) {
            remember("change", quarter, "Adjust Color");
            setTurns(index, 0);
        }
        return ok;
    }

    // Markup. Each picture's marks, by its place in the window; the one
    // chosen (-1: none), the words being typed (-1: none), and what a drag
    // on the picture does: "" selects a part, "sketch" draws.
    property var marksBy: ({})
    readonly property var marks: marksBy[index] ?? []
    property int chosen: -1
    property int editing: -1
    property string tool: ""
    // How a new mark looks: its line's width and its words' size in the
    // screen's pixels as the picture now shows (`unit` of the picture's
    // to one of them), so a mark on a large photograph is not a hair.
    property var style: ({ color: "#e0312f", width: 3, fill: "", size: 18, dash: "solid", ends: "none", bold: false, italic: false, underline: false, align: "left", font: "sans" })
    readonly property real unit: Math.max(1, Math.round(1 / Math.max(0.01, zoom)))

    function setMarksAt(at, next) {
        const all = Object.assign({}, marksBy);
        all[at] = next;
        marksBy = all;
    }
    // What the marks were, kept for Undo before they change.
    function rememberMarks(label) {
        const next = Object.assign({}, steps);
        next[index] = (steps[index] ?? []).concat([{ kind: "marks", turns: quarter, marks: marks, label: label || qsTr("Markup") }]).slice(-20);
        steps = next;
        clearRedo(index);
    }
    function changeMarks(next, label) {
        rememberMarks(label);
        setMarksAt(index, next);
    }
    function replaceMark(at, mark) {
        if (at < 0 || at >= marks.length)
            return;
        const next = marks.slice();
        next[at] = mark;
        setMarksAt(index, next);
    }
    // A new shape, or words, in the middle of what is seen of the
    // picture, a third of it across, chosen (words: ready to be typed).
    function addMark(kind) {
        if (!editable)
            return;
        window.markupShown = true;
        endEdit();
        tool = "";
        const z = Math.max(0.01, zoom);
        const left = Math.max(0, (flick.contentX - slot.x) / z), top = Math.max(0, (flick.contentY - slot.y) / z);
        const right = Math.min(shown.width, (flick.contentX + flick.width - slot.x) / z);
        const bottom = Math.min(shown.height, (flick.contentY + flick.height - slot.y) / z);
        const span = Math.max(8, Math.min(right - left, bottom - top) / 3);
        const mark = Markup.made(kind, (left + right) / 2, (top + bottom) / 2, span, {
            color: style.color,
            width: style.width * unit,
            fill: style.fill,
            size: style.size * unit,
            dash: style.dash,
            ends: style.ends,
            bold: style.bold,
            italic: style.italic,
            underline: style.underline,
            align: style.align,
            font: style.font,
        });
        if (kind === "text")
            mark.h = sheet.heightOf(mark);
        if (Prefs.addAnnotationName && Prefs.annotationName !== "")
            mark.author = Prefs.annotationName;
        changeMarks(marks.concat([mark]), "Add Markup");
        chosen = marks.length - 1;
        clearSelection();
        if (kind === "text")
            editMark(chosen);
    }
    function addSignature(strokes) {
        if (!editable || !strokes || strokes.length === 0)
            return;
        window.markupShown = true;
        endEdit();
        tool = "";
        const z = Math.max(0.01, zoom);
        const left = Math.max(0, (flick.contentX - slot.x) / z), top = Math.max(0, (flick.contentY - slot.y) / z);
        const right = Math.min(shown.width, (flick.contentX + flick.width - slot.x) / z);
        const bottom = Math.min(shown.height, (flick.contentY + flick.height - slot.y) / z);
        const span = Math.max(40, Math.min(right - left, bottom - top) / 3);
        const mark = Markup.madeSignature((left + right) / 2, (top + bottom) / 2, span, strokes,
                                          { color: style.color, width: Math.max(2, style.width * unit) });
        changeMarks(marks.concat([mark]), "Add Markup");
        chosen = marks.length - 1;
        clearSelection();
    }
    // A look chosen in the Markup bar: new marks take it, and the chosen
    // one does now.
    function setStyle(key, value) {
        if (!key || key === "__proto__" || key === "constructor" || key === "prototype")
            return;
        const looks = Object.assign({}, style);
        looks[key] = value;
        style = looks;
        const mark = marks[chosen];
        if (!mark)
            return;
        const made = Markup.styled(mark, key, key === "width" || key === "size" ? value * unit : value);
        if (made === mark)
            return;
        if (made.kind === "text")
            made.h = sheet.heightOf(made);
        const next = marks.slice();
        next[chosen] = made;
        changeMarks(next);
    }
    function deleteMark(at) {
        const idx = at === undefined ? chosen : at;
        if (idx < 0 || idx >= marks.length)
            return false;
        const next = marks.slice();
        next.splice(idx, 1);
        editing = -1;
        chosen = -1;
        changeMarks(next, "Delete Markup");
        return true;
    }
    function nudge(dx, dy) {
        const mark = marks[chosen];
        if (!mark)
            return;
        const next = marks.slice();
        next[chosen] = Markup.moved(mark, dx, dy);
        changeMarks(next, "Move Markup");
    }
    function editMark(at) {
        if (marks[at]?.kind !== "text")
            return;
        chosen = at;
        editing = at;
        sheet.entry.text = marks[at].text;
        sheet.entry.forceActiveFocus();
        sheet.entry.selectAll();
    }
    // The typing is over: the words are the mark's (none: no mark).
    function endEdit() {
        if (editing < 0)
            return;
        const at = editing, mark = marks[at], text = sheet.entry.text, had = sheet.entry.activeFocus;
        editing = -1;
        if (mark && text.trim() === "") {
            chosen = at;
            deleteMark();
        } else if (mark && text !== mark.text) {
            const made = Object.assign({}, mark);
            made.text = text;
            made.h = sheet.heightOf(made);
            const next = marks.slice();
            next[at] = made;
            changeMarks(next);
        }
        if (had)
            window.takeKeys();
    }
    // A picture's marks drawn into it (what reads the picture reads them
    // too); Undo makes them marks again.
    function burn(at) {
        if (at === index)
            endEdit();
        const mine = marksBy[at] ?? [];
        if (mine.length === 0)
            return true;
        const was = turns[at] ?? 0;
        if (!App.draw(files[at], was, mine, Theme.uiFont))
            return false;
        const next = Object.assign({}, steps);
        next[at] = (steps[at] ?? []).concat([{ kind: "burn", turns: was, marks: mine, label: qsTr("Flatten Markup") }]).slice(-20);
        steps = next;
        clearRedo(at);
        setMarksAt(at, []);
        setTurns(at, 0);
        if (at === index)
            chosen = -1;
        return true;
    }
    function burnAll() {
        for (const key of Object.keys(marksBy)) {
            const idx = Number(key);
            if (Number.isInteger(idx) && idx >= 0 && idx < files.length)
                burn(idx);
        }
    }
    // Revert to Saved: the marks go with the other changes.
    function dropMarks() {
        editing = -1;
        chosen = -1;
        marksBy = ({});
    }
    function dropMarksAt(at) {
        if (at === index) {
            editing = -1;
            chosen = -1;
        }
        const next = Object.assign({}, marksBy);
        delete next[at];
        marksBy = next;
    }
    // The keys while a mark is chosen: Delete removes it, the arrows move
    // it (ten times as far with Shift), Return types in words, Escape
    // lets it go (and puts the Sketch tool down). False: not Markup's key.
    function markKey(event) {
        if (editing >= 0)
            return false;
        if (event.key === Qt.Key_Escape && tool !== "") {
            tool = "";
            return true;
        }
        if (chosen < 0 || chosen >= marks.length) {
            if (selected && (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete)) {
                deleteSelection();
                return true;
            }
            return false;
        }
        const far = unit * (event.modifiers & Qt.ShiftModifier ? 10 : 1);
        switch (event.key) {
        case Qt.Key_Backspace:
        case Qt.Key_Delete: deleteMark(); return true;
        case Qt.Key_Escape: chosen = -1; return true;
        case Qt.Key_Left: nudge(-far, 0); return true;
        case Qt.Key_Right: nudge(far, 0); return true;
        case Qt.Key_Up: nudge(0, -far); return true;
        case Qt.Key_Down: nudge(0, far); return true;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (marks[chosen].kind !== "text")
                return false;
            editMark(chosen);
            return true;
        }
        return false;
    }
    function jump(page) {
        goToPage(page);
    }
    function back() {}
    function forward() {}
    function goToPage(page) {
        if (page >= 0 && page < files.length)
            window.index = page;
    }
    function scroll(dx, dy) {
        flick.contentX = View.clamp(flick.contentX + dx, 0, Math.max(0, flick.contentWidth - flick.width));
        flick.contentY = View.clamp(flick.contentY + dy, 0, Math.max(0, flick.contentHeight - flick.height));
    }
    // An arrow scrolls a picture larger than the view; otherwise it goes to
    // the picture before or after.
    function arrow(dx, dy) {
        const room = dx !== 0 ? flick.contentWidth > flick.width + 1 : flick.contentHeight > flick.height + 1;
        if (room)
            scroll(dx * 40, dy * 40);
        else
            goToPage(index + (dx !== 0 ? dx : dy));
    }
    function pageStep(direction) {
        if (useAnimated && flick.contentHeight <= flick.height + 1 && files.length <= 1) {
            animPaused = !animPaused;
            return;
        }
        if (flick.contentHeight > flick.height + 1)
            scroll(0, direction * Math.max(40, flick.height - 40));
        else
            goToPage(index + direction);
    }
    function toStart() {
        flick.contentY = 0;
        if (flick.contentHeight <= flick.height + 1)
            goToPage(0);
    }
    function toEnd() {
        flick.contentY = Math.max(0, flick.contentHeight - flick.height);
        if (flick.contentHeight <= flick.height + 1)
            goToPage(files.length - 1);
    }
    function selectAll() {
        if (editable) {
            selectionInverted = false;
            selectionShape = "rect";
            selectionPoints = [];
            lassoClosed = false;
            selection = Qt.rect(0, 0, shown.width, shown.height);
        }
    }
    function clearSelection() {
        selectionInverted = false;
        selectionShape = "rect";
        selectionPoints = [];
        lassoClosed = false;
        selection = Qt.rect(0, 0, 0, 0);
    }
    function invertSelection() {
        if (!editable || !selected)
            return;
        selectionInverted = !selectionInverted;
    }
    function deleteSelection() {
        if (chosen >= 0 && chosen < marks.length) {
            deleteMark();
            return;
        }
        if (!editable || !selected)
            return;
        burn(index);
        changed(App.clearSelection(source, quarter, selection, selectionInverted, selectionShape, selectionPoints), quarter);
    }
    function cut() {
        if (!editable || !selected)
            return;
        burn(index);
        App.copyPicture(source, quarter, selection, selectionInverted, selectionShape, selectionPoints);
        changed(App.clearSelection(source, quarter, selection, selectionInverted, selectionShape, selectionPoints), quarter);
    }
    function copy() {
        if (failed)
            return;
        burn(index);
        App.copyPicture(source, quarter, selected ? selection : Qt.rect(0, 0, 0, 0), selected && selectionInverted, selected ? selectionShape : "rect", selected ? selectionPoints : []);
    }
    function findNext(direction) {}

    Timer {
        id: settle
        interval: 140
        onTriggered: view.renderZoom = view.zoom
    }

    property bool animPaused: false
    readonly property bool animatedCandidate: !failed && !edited && /\.(gif|webp)$/i.test(String(shownSource))
    readonly property bool useAnimated: animatedCandidate && animImg.status === AnimatedImage.Ready && animImg.frameCount > 1

    onWidthChanged: fresh ? reset() : refit()
    onHeightChanged: fresh ? reset() : refit()
    onSourceChanged: {
        animPaused = false;
        editing = -1;
        chosen = -1;
        clearSelection();
        Qt.callLater(reset);
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: Math.max(width, slot.width)
        contentHeight: Math.max(height, slot.height)
        boundsBehavior: Flickable.StopAtBounds
        acceptedButtons: Qt.NoButton
        clip: true

        Controls.ScrollBar.vertical: ScrollThumb {}
        Controls.ScrollBar.horizontal: ScrollThumb {}


        Item {
            id: slot
            x: Math.round((flick.contentWidth - width) / 2)
            y: Math.round((flick.contentHeight - height) / 2)
            width: Math.round(view.shown.width * view.zoom)
            height: Math.round(view.shown.height * view.zoom)

            Image {
                visible: !view.useAnimated
                anchors.centerIn: parent
                width: view.quarter % 2 !== 0 ? parent.height : parent.width
                height: view.quarter % 2 !== 0 ? parent.width : parent.height
                rotation: view.quarter * 90
                source: view.failed ? "" : view.shownSource
                autoTransform: true
                asynchronous: true
                cache: false
                mipmap: true
                // A drawing is drawn again for the zoom; a very large
                // picture is read at a size a texture can hold.
                sourceSize: {
                    const longer = Math.max(view.natural.width, view.natural.height);
                    if (view.drawing) {
                        const dpr = Math.max(0.5, Screen.devicePixelRatio || 1);
                        const scale = Math.min(Math.max(1, view.renderZoom) * dpr, 8192 / Math.max(1, longer));
                        return Qt.size(Math.round(view.natural.width * scale), Math.round(view.natural.height * scale));
                    }
                    if (longer > 8192)
                        return Qt.size(Math.round(view.natural.width * 8192 / longer), Math.round(view.natural.height * 8192 / longer));
                    return undefined;
                }
            }
            AnimatedImage {
                id: animImg
                visible: view.useAnimated
                anchors.centerIn: parent
                width: view.quarter % 2 !== 0 ? parent.height : parent.width
                height: view.quarter % 2 !== 0 ? parent.width : parent.height
                rotation: view.quarter * 90
                source: view.animatedCandidate ? view.shownSource : ""
                playing: view.useAnimated
                paused: view.animPaused
                cache: false
                mipmap: true
            }

            MarkupLayer {
                id: sheet
                view: view
            }
            // The chosen mark: words in a thin box, and the handles it is
            // reshaped by, the screen's size at any zoom.
            Rectangle {
                readonly property var mark: view.marks[view.chosen] ?? null
                visible: mark !== null && mark.kind === "text"
                x: (mark?.x ?? 0) * view.zoom - 3
                y: (mark?.y ?? 0) * view.zoom - 2
                width: (mark?.w ?? 0) * view.zoom + 6
                height: (view.editing >= 0 ? sheet.entry.contentHeight : (mark?.h ?? 0)) * view.zoom + 4
                color: "transparent"
                border.width: 1
                border.color: Theme.accent.bg
            }
            Repeater {
                model: view.editing < 0 && view.marks[view.chosen] ? Markup.handles(view.marks[view.chosen]) : []
                Rectangle {
                    required property var modelData
                    x: modelData.x * view.zoom - width / 2
                    y: modelData.y * view.zoom - height / 2
                    width: 9
                    height: 9
                    radius: 4.5
                    color: Theme.accent.bg
                    border.width: 1
                    border.color: "white"
                }
            }

            // Subtle dim inside the excluded rect + outer border when selection is inverted.
            Rectangle {
                visible: view.selected && view.selectionInverted
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Theme.accent.bg
            }
            // Freehand Lasso selection outline (while tracing or after closing).
            Shape {
                id: lassoMarquee
                visible: view.selectionShape === "lasso" && view.selectionPoints.length >= 4
                anchors.fill: parent
                readonly property string d: Markup.lassoSvgPath(view.selectionPoints, view.zoom, view.lassoClosed)
                ShapePath {
                    strokeColor: "white"
                    strokeWidth: 1.25
                    fillColor: view.selectionInverted && view.lassoClosed ? "#28000000" : "transparent"
                    PathSvg { path: lassoMarquee.d }
                }
                ShapePath {
                    strokeColor: "black"
                    strokeWidth: 1.25
                    fillColor: "transparent"
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [4, 4]
                    PathSvg { path: lassoMarquee.d }
                    NumberAnimation on dashOffset { running: lassoMarquee.visible && !Theme.reduceMotion; from: 8; to: 0; duration: 700; loops: Animation.Infinite }
                }
            }

            // Rectangular / Elliptical selection: white line with black marching ants,
            // and eight resize handles around the bounding box.
            Item {
                id: marquee
                visible: view.selected && view.selectionShape !== "lasso"
                x: Math.round(view.selection.x * view.zoom)
                y: Math.round(view.selection.y * view.zoom)
                width: Math.round(view.selection.width * view.zoom)
                height: Math.round(view.selection.height * view.zoom)

                Rectangle {
                    visible: view.selectionInverted
                    anchors.fill: parent
                    radius: view.selectionShape === "ellipse" ? Math.min(width, height) / 2 : 0
                    color: "#28000000"
                }

                Shape {
                    visible: view.selectionShape !== "ellipse"
                    anchors.fill: parent
                    ShapePath {
                        strokeColor: "white"
                        strokeWidth: 1
                        fillColor: "transparent"
                        startX: 0.5; startY: 0.5
                        PathLine { x: marquee.width - 0.5; y: 0.5 }
                        PathLine { x: marquee.width - 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: 0.5 }
                    }
                    ShapePath {
                        id: ants
                        strokeColor: "black"
                        strokeWidth: 1
                        fillColor: "transparent"
                        strokeStyle: ShapePath.DashLine
                        dashPattern: [4, 4]
                        startX: 0.5; startY: 0.5
                        PathLine { x: marquee.width - 0.5; y: 0.5 }
                        PathLine { x: marquee.width - 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: marquee.height - 0.5 }
                        PathLine { x: 0.5; y: 0.5 }
                        NumberAnimation on dashOffset { running: marquee.visible && view.selectionShape !== "ellipse" && !Theme.reduceMotion; from: 8; to: 0; duration: 700; loops: Animation.Infinite }
                    }
                }
                Shape {
                    id: ellipseMarquee
                    visible: view.selectionShape === "ellipse"
                    anchors.fill: parent
                    readonly property string d: {
                        const rx = Math.max(0.5, marquee.width / 2 - 0.5);
                        const ry = Math.max(0.5, marquee.height / 2 - 0.5);
                        const cx = marquee.width / 2, cy = marquee.height / 2;
                        return `M${cx - rx} ${cy}a${rx} ${ry} 0 1 0 ${2 * rx} 0a${rx} ${ry} 0 1 0 ${-2 * rx} 0z`;
                    }
                    ShapePath {
                        strokeColor: "white"
                        strokeWidth: 1
                        fillColor: "transparent"
                        PathSvg { path: ellipseMarquee.d }
                    }
                    ShapePath {
                        strokeColor: "black"
                        strokeWidth: 1
                        fillColor: "transparent"
                        strokeStyle: ShapePath.DashLine
                        dashPattern: [4, 4]
                        PathSvg { path: ellipseMarquee.d }
                        NumberAnimation on dashOffset { running: marquee.visible && view.selectionShape === "ellipse" && !Theme.reduceMotion; from: 8; to: 0; duration: 700; loops: Animation.Infinite }
                    }
                }
                Repeater {
                    model: hand.handles
                    Rectangle {
                        required property var modelData
                        x: modelData.fx * marquee.width - width / 2
                        y: modelData.fy * marquee.height - height / 2
                        width: 9
                        height: 9
                        radius: 4.5
                        color: Theme.accent.bg
                        border.width: 1
                        border.color: "white"
                    }
                }
            }
        }

        // The pointer over the ground and the picture: a press on the
        // picture begins a selection, on a handle reshapes the one there,
        // inside it moves it; a click anywhere else lets it go.
        MouseArea {
            id: hand
            width: flick.contentWidth
            height: flick.contentHeight
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            readonly property var handles: [
                { name: "nw", fx: 0, fy: 0 }, { name: "n", fx: 0.5, fy: 0 }, { name: "ne", fx: 1, fy: 0 }, { name: "e", fx: 1, fy: 0.5 },
                { name: "se", fx: 1, fy: 1 }, { name: "s", fx: 0.5, fy: 1 }, { name: "sw", fx: 0, fy: 1 }, { name: "w", fx: 0, fy: 0.5 },
            ]
            // What the press began: "new", "move", a handle's name, or "".
            property string doing: ""
            property string over: ""
            property point from
            property rect had
            property point pointer
            // Markup: the mark under the pointer, the one a drag began on
            // as it was then, whether the drag has moved it yet, and the
            // points of a stroke being sketched.
            property int overMark: -1
            property var hadMark: null
            property bool markMoved: false
            property var strokePoints: []

            // The place in the picture's pixels, outside it too.
            function raw(x, y) {
                const z = Math.max(0.01, view.zoom);
                return Qt.point((x - slot.x) / z, (y - slot.y) / z);
            }

            // The place in the picture's pixels, kept inside it.
            function at(x, y) {
                const z = Math.max(0.01, view.zoom);
                return Qt.point(View.clamp((x - slot.x) / z, 0, view.shown.width), View.clamp((y - slot.y) / z, 0, view.shown.height));
            }
            function onPicture(x, y) {
                return x >= slot.x && y >= slot.y && x <= slot.x + slot.width && y <= slot.y + slot.height;
            }
            // What a press here would begin.
            function hit(x, y) {
                if (!view.editable)
                    return "";
                // Markup first: Instant Alpha wand, Sketch tool, chosen mark handles, or mark hit.
                if (view.tool === "alpha" && view.window.markupShown)
                    return onPicture(x, y) ? "alpha" : "";
                if (view.tool === "sketch" && view.window.markupShown)
                    return onPicture(x, y) ? "sketch" : "";
                if (view.tool === "lasso")
                    return onPicture(x, y) ? "lasso" : "";
                if (view.marks.length > 0) {
                    const mark = view.editing < 0 ? view.marks[view.chosen] : null;
                    if (mark) {
                        for (const handle of Markup.handles(mark)) {
                            if (Math.abs(x - (slot.x + handle.x * view.zoom)) <= 7 && Math.abs(y - (slot.y + handle.y * view.zoom)) <= 7)
                                return "mark:" + handle.name;
                        }
                    }
                    const place = raw(x, y);
                    overMark = Markup.hit(view.marks, place.x, place.y, 4 / Math.max(0.01, view.zoom));
                    if (overMark >= 0)
                        return "mark";
                }
                if (view.selected && view.selectionShape !== "lasso") {
                    const left = slot.x + marquee.x, top = slot.y + marquee.y;
                    for (const handle of handles) {
                        if (Math.abs(x - (left + handle.fx * marquee.width)) <= 7 && Math.abs(y - (top + handle.fy * marquee.height)) <= 7)
                            return handle.name;
                    }
                    if (x >= left && y >= top && x <= left + marquee.width && y <= top + marquee.height)
                        return "move";
                }
                // From the ground too: the part begins at the picture's edge.
                return "new";
            }
            property int alphaTol: 0
            function drag(x, y, constrain = false) {
                if (doing === "alpha") {
                    const dist = Math.hypot(x - alphaStart.x, y - alphaStart.y);
                    alphaTol = Math.min(180, Math.round(14 + dist * 0.85));
                    return;
                }
                if (doing === "lasso") {
                    const point = at(x, y);
                    const pts = view.selectionPoints;
                    const z = Math.max(0.01, view.zoom);
                    if (pts.length < 2 || Math.hypot(point.x - pts[pts.length - 2], point.y - pts[pts.length - 1]) >= 2 / z) {
                        view.selectionPoints = pts.concat([point.x, point.y]);
                    }
                    return;
                }
                if (doing === "sketch") {
                    const point = at(x, y);
                    strokePoints.push(point.x, point.y);
                    sheet.stroke = { kind: "sketch", color: view.style.color, width: view.style.width * view.unit, points: strokePoints };
                    return;
                }
                if (doing.startsWith("mark")) {
                    if (!hadMark)
                        return;
                    const place = raw(x, y);
                    const dx = Math.round(place.x - from.x), dy = Math.round(place.y - from.y);
                    if (!markMoved) {
                        if (Math.abs(dx) + Math.abs(dy) < 2 / Math.max(0.01, view.zoom))
                            return;
                        view.rememberMarks();
                        markMoved = true;
                    }
                    let made = doing === "mark" ? Markup.moved(hadMark, dx, dy) : Markup.resized(hadMark, doing.slice(5), Math.round(place.x), Math.round(place.y), constrain);
                    if (made.kind === "text" && doing !== "mark")
                        made.h = sheet.heightOf(made);
                    view.replaceMark(view.chosen, made);
                    return;
                }
                const to = at(x, y);
                let x1 = had.x, y1 = had.y, x2 = had.x + had.width, y2 = had.y + had.height;
                if (doing === "new") {
                    x1 = from.x; y1 = from.y; x2 = to.x; y2 = to.y;
                } else if (doing === "move") {
                    const dx = View.clamp(to.x - from.x, -had.x, view.shown.width - x2);
                    const dy = View.clamp(to.y - from.y, -had.y, view.shown.height - y2);
                    x1 += dx; x2 += dx; y1 += dy; y2 += dy;
                } else {
                    if (doing.includes("w")) x1 = to.x;
                    if (doing.includes("e")) x2 = to.x;
                    if (doing.includes("n")) y1 = to.y;
                    if (doing.includes("s")) y2 = to.y;
                }
                const left = Math.round(Math.min(x1, x2)), top = Math.round(Math.min(y1, y2));
                view.selection = Qt.rect(left, top, Math.round(Math.max(x1, x2)) - left, Math.round(Math.max(y1, y2)) - top);
            }

            property point alphaStart: Qt.point(0, 0)
            cursorShape: {
                const which = doing !== "" ? doing : over;
                if (which === "sketch" || which === "alpha" || which === "lasso") return Qt.CrossCursor;
                if (which === "mark") return pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor;
                if (which === "mark:a" || which === "mark:b") return Qt.CrossCursor;
                const what = which.startsWith("mark:") ? which.slice(5) : which;
                if (what === "new") return pressed || onPicture(pointer.x, pointer.y) ? Qt.CrossCursor : Qt.ArrowCursor;
                if (what === "move") return pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor;
                if (what === "n" || what === "s") return Qt.SizeVerCursor;
                if (what === "e" || what === "w") return Qt.SizeHorCursor;
                if (what === "nw" || what === "se") return Qt.SizeFDiagCursor;
                if (what === "ne" || what === "sw") return Qt.SizeBDiagCursor;
                return Qt.ArrowCursor;
            }
            onPressed: (mouse) => {
                view.window.takeKeys();
                if (mouse.button === Qt.RightButton) {
                    doing = "";
                    const items = [];
                    if (!view.failed)
                        items.push({ text: qsTr("Copy"), value: "copy" });
                    if (view.editable) {
                        items.push({ text: qsTr("Copy Subject"), value: "copySubject" });
                        items.push({ text: qsTr("Copy Live Text"), value: "copyLiveText" });
                        items.push({ text: qsTr("Remove Background"), value: "removeBackground" });
                        if (view.selected)
                            items.push({ text: qsTr("Crop"), value: "crop" });
                    }
                    items.push({});
                    items.push({ text: qsTr("Actual Size"), value: "actualSize" });
                    items.push({ text: qsTr("Zoom to Fit"), value: "zoomToFit" });
                    items.push({ text: qsTr("Zoom In"), value: "zoomIn" });
                    items.push({ text: qsTr("Zoom Out"), value: "zoomOut" });
                    items.push({});
                    items.push({ text: qsTr("Rotate Left"), value: "rotateLeft" });
                    items.push({ text: qsTr("Rotate Right"), value: "rotateRight" });
                    items.push({});
                    items.push({ text: qsTr("Slideshow"), value: "slideshow" });
                    if (!view.failed) {
                        items.push({ text: qsTr("Set Desktop Picture"), value: "desktopPicture" });
                        items.push({ text: qsTr("Show in Files"), value: "reveal" });
                    }
                    items.push({});
                    items.push({ text: view.window.inspecting ? qsTr("Hide Inspector") : qsTr("Show Inspector"), value: "inspect" });
                    imageContextMenu.items = items;
                    const estH = items.reduce((h, it) => h + (it.value === undefined ? 11 : Look.menuRow), 10);
                    imageContextMenu.x = Math.max(6, Math.min(view.width - Math.max(imageContextMenu.implicitWidth, 180) - 6, mouse.x - flick.contentX));
                    imageContextMenu.y = Math.max(6, Math.min(view.height - estH - 6, mouse.y - flick.contentY));
                    imageContextMenu.open();
                    return;
                }
                doing = hit(mouse.x, mouse.y);
                pointer = Qt.point(mouse.x, mouse.y);
                if (doing.startsWith("mark")) {
                    if (doing === "mark")
                        view.chosen = overMark;
                    hadMark = view.marks[view.chosen];
                    markMoved = false;
                    from = raw(mouse.x, mouse.y);
                    view.clearSelection();
                    return;
                }
                view.chosen = -1;
                from = at(mouse.x, mouse.y);
                if (doing === "alpha") {
                    alphaStart = Qt.point(mouse.x, mouse.y);
                    alphaTol = 18;
                    view.clearSelection();
                    return;
                }
                if (doing === "lasso") {
                    view.clearSelection();
                    view.selectionShape = "lasso";
                    view.selectionPoints = [from.x, from.y];
                    view.lassoClosed = false;
                    return;
                }
                if (doing === "sketch") {
                    strokePoints = [from.x, from.y];
                    sheet.stroke = { kind: "sketch", color: view.style.color, width: view.style.width * view.unit, points: strokePoints };
                    view.clearSelection();
                    return;
                }
                had = view.selection;
                if (doing === "" || doing === "new") {
                    view.clearSelection();
                    view.selectionShape = view.tool === "ellipse" ? "ellipse" : "rect";
                }
            }
            // Two clicks on words: they are typed in.
            onDoubleClicked: (mouse) => {
                if (hit(mouse.x, mouse.y) === "mark" && view.marks[overMark]?.kind === "text") {
                    doing = "";
                    view.editMark(overMark);
                }
            }
            onPositionChanged: (mouse) => {
                pointer = Qt.point(mouse.x, mouse.y);
                if (pressed && doing !== "")
                    drag(mouse.x, mouse.y, !!(mouse.modifiers & Qt.ShiftModifier));
                else if (!pressed)
                    over = hit(mouse.x, mouse.y);
            }
            onReleased: (mouse) => {
                if (doing === "alpha") {
                    const tol = Math.max(8, alphaTol);
                    alphaTol = 0;
                    view.burn(view.index);
                    view.changed(App.instantAlpha(view.source, view.quarter, Math.round(from.x), Math.round(from.y), tol), view.quarter);
                    doing = "";
                    over = hit(mouse.x, mouse.y);
                    return;
                }
                if (doing === "lasso") {
                    const thinned = Markup.thinned(view.selectionPoints, 1.5 * view.unit);
                    const box = Markup.lassoBounds(thinned, view.shown.width, view.shown.height);
                    if (thinned.length >= 6 && box.w >= 2 && box.h >= 2) {
                        view.selectionPoints = thinned;
                        view.selection = Qt.rect(box.x, box.y, box.w, box.h);
                        view.lassoClosed = true;
                    } else {
                        view.clearSelection();
                    }
                    doing = "";
                    over = hit(mouse.x, mouse.y);
                    return;
                }
                if (doing === "sketch") {
                    // The stroke is a mark like the others, its points
                    // thinned to what draws the same line.
                    const points = Markup.thinned(strokePoints, 1.5 * view.unit);
                    sheet.stroke = null;
                    strokePoints = [];
                    view.changeMarks(view.marks.concat([{ kind: "sketch", color: view.style.color, width: view.style.width * view.unit, points: points }]));
                }
                if (!view.selected)
                    view.clearSelection();
                doing = "";
                over = hit(mouse.x, mouse.y);
            }
            onCanceled: {
                doing = "";
                alphaTol = 0;
                strokePoints = [];
                sheet.stroke = null;
            }
            onExited: over = ""

            // How large the part is, by the pointer while it is drawn.
            Rectangle {
                visible: hand.pressed && hand.doing !== "" && hand.doing !== "move" && view.selected
                x: Math.min(hand.pointer.x + 14, hand.width - width - 4)
                y: Math.min(hand.pointer.y + 16, hand.height - height - 4)
                width: sized.implicitWidth + 12
                height: 20
                radius: 5
                color: "#d9202020"
                Label {
                    id: sized
                    anchors.centerIn: parent
                    text: view.selection.width + " × " + view.selection.height
                    style: Theme.text.caption
                    color: "white"
                }
            }
        }
    }

    PopupMenu {
        id: imageContextMenu
        parent: view
        minimumWidth: 184
        onChosen: (value) => {
            if (value === "copy") view.copy();
            else if (value === "copySubject") view.copySubject();
            else if (value === "copyLiveText") view.copyLiveText();
            else if (value === "removeBackground") view.removeBackground();
            else if (value === "crop") view.crop();
            else if (value === "actualSize") view.actualSize();
            else if (value === "zoomToFit") view.zoomToFit();
            else if (value === "zoomIn") view.zoomIn();
            else if (value === "zoomOut") view.zoomOut();
            else if (value === "rotateLeft") view.rotate(-1);
            else if (value === "rotateRight") view.rotate(1);
            else if (value === "slideshow") view.window.toggleSlideshow();
            else if (value === "desktopPicture") view.window.setDesktopPicture();
            else if (value === "reveal") view.window.revealDocument();
            else if (value === "inspect") view.window.inspect();
        }
    }

    // Transient macOS feedback pill for Copy Subject / Copy Live Text (0 px when idle).
    Rectangle {
        visible: view.liveTextToast !== ""
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 }
        width: ltLbl.implicitWidth + 24
        height: 30
        radius: 15
        color: "#dd1e1e20"
        border.width: 0.5
        border.color: Qt.rgba(1, 1, 1, 0.22)
        z: 20
        Label {
            id: ltLbl
            anchors.centerIn: parent
            text: view.liveTextToast
            font.pixelSize: 12
            font.weight: Font.Medium
            color: "#ffffff"
        }
    }

    // macOS 27 Preview bottom-right hover Copy Subject & Live Text pills (0 px at rest).
    HoverHandler { id: imgHover }
    Row {
        visible: view.editable && !view.selected && !view.window.markupUp && imgHover.hovered
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 16; bottomMargin: 16 }
        spacing: 8
        z: 18

        Rectangle {
            width: pvSubjLbl.implicitWidth + 20
            height: 28
            radius: 14
            color: pvSubjMa.pressed ? "#e63a3a3c" : pvSubjMa.containsMouse ? "#d92c2c2e" : "#b81c1c1e"
            border.width: 0.5
            border.color: "#3dffffff"
            Label {
                id: pvSubjLbl
                anchors.centerIn: parent
                text: qsTr("Copy Subject")
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#ffffff"
            }
            MouseArea {
                id: pvSubjMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: view.copySubject()
            }
        }
        Rectangle {
            width: pvOcrLbl.implicitWidth + 20
            height: 28
            radius: 14
            color: pvOcrMa.pressed ? "#e63a3a3c" : pvOcrMa.containsMouse ? "#d92c2c2e" : "#b81c1c1e"
            border.width: 0.5
            border.color: "#3dffffff"
            Label {
                id: pvOcrLbl
                anchors.centerIn: parent
                text: qsTr("Live Text")
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#ffffff"
            }
            MouseArea {
                id: pvOcrMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: view.copyLiveText()
            }
        }
    }

    PinchHandler {
        target: null
        onScaleChanged: (delta) => {
            if (!Number.isFinite(delta) || delta <= 0)
                return;
            view.fitting = "";
            view.setZoom(view.zoom * delta, centroid.position.x, centroid.position.y);
        }
    }
}
