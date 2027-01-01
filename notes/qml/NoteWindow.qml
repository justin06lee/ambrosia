import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// A note in a window of its own (two clicks on it in the list, or Window ▸
// Open Note in New Window): the note under a bar with the lights, the
// Format group and what else can be done with it; named for the note. It
// has its own Editor and pane, and the main window (`main`) behind it: the
// list, the folders and all writing stay there, so what is typed here is
// shown there when it is written, and the other way round. Deleted, the
// note takes its window along; moved or recovered, it keeps it. Its size
// and bar are ours: a Mac's weren't measured (Notes there isn't ours to
// open).
Window {
    id: win

    // The main window (NotesWindow.qml), and which of its notes this is.
    required property var main
    property string key: ""
    property var open: null
    property double openStamp: 0
    property bool dirty: false
    property bool closingForSure: false
    readonly property bool alertOpen: alert.visible
    property bool formatShown: false
    property bool finding: false
    readonly property bool sketchOpen: pane.sketchOpen
    readonly property bool canUndoSketch: pane.canUndoSketch
    function undoSketchStroke() { pane.undoSketchStroke(); }
    readonly property bool canUndoNoteAction: false
    readonly property bool canRedoNoteAction: false
    readonly property string undoNoteActionLabel: ""
    readonly property string redoNoteActionLabel: ""
    function undoNoteAction() { return false; }
    function redoNoteAction() { return false; }

    // What the menu bar, the keys and the pane ask a Notes window.
    readonly property string chosen: key
    readonly property bool inDeleted: key.startsWith(Logic.deleted + "/")
    readonly property bool isChosenLocked: main.rowOf(key)?.locked ?? false
    readonly property bool hasUnlockedLockedNotes: main.hasUnlockedLockedNotes
    readonly property bool editable: open !== null && !inDeleted
    readonly property var edit: pane.edit
    readonly property string currentKind: open !== null ? hands.kind : ""
    readonly property bool currentQuote: open !== null && hands.quote
    readonly property bool currentChecked: open !== null && hands.checked
    readonly property string currentLink: open !== null ? hands.link : ""
    readonly property bool inTable: open !== null && hands.inTable
    readonly property double shownDate: open === null ? 0 : Prefs.sortBy === "created" ? open.created : open.modified
    readonly property bool sidebarShown: main.sidebarShown
    readonly property string viewMode: main.viewMode
    readonly property bool mainShown: main.visible
    // (Window ▸ Open Note in New Window: it is in one.)
    readonly property bool canWindow: false

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    onActiveChanged: {
        if (active)
            menusOpen = 0;
        else
            flush();
    }

    // The note as it is on disk, in the editor: at first, and whenever it
    // was written elsewhere (the insertion point where it was, as near as
    // can be).
    function reread() {
        const row = main.rowOf(key);
        const note = row ? main.read(row) : null;
        if (!note)
            return;
        const first = open === null;
        const at = pane.edit.cursorPosition, top = pane.scrolled;
        open = note;
        openStamp = (note && note._diskStamp) ? note._diskStamp : (row ? (row.stamp || 0) : 0);
        dirty = false;
        hands.setParagraphs(note.paragraphs);
        if (first) {
            pane.toTop();
        } else {
            pane.edit.cursorPosition = Math.min(at, pane.edit.length);
            pane.scrolled = top;
        }
        if (finding)
            pane.recount();
    }
    function flush() {
        saver.stop();
        return dirty ? save() : true;
    }
    function save() {
        if (!open || key === "") {
            dirty = false;
            return true;
        }
        open.paragraphs = Array.from(hands.paragraphs());
        open.modified = Date.now();
        if (main.keepFrom(win)) {
            dirty = false;
            openChanged();
            return true;
        }
        dirty = true;
        return false;
    }
    // The note is no more (deleted, or gone from the disk): the window
    // goes, writing nothing.
    function gone() {
        saver.stop();
        pane.forceCloseSketch();
        dirty = false;
        closingForSure = true;
        key = "";
        close();
    }

    // What is the main window's to do.
    function newNote() {
        main.showMain();
        main.newNote();
    }
    function newFolder() {
        main.showMain();
        main.newFolder();
    }
    function newSubfolder(parent) {
        main.showMain();
        main.newSubfolder(parent);
    }
    function newSmartFolder() {
        main.showMain();
        main.newSmartFolder();
    }
    function editSmartFolder(id) {
        main.showMain();
        main.editSmartFolder(id);
    }
    function search() {
        main.showMain();
        main.search();
    }
    function toggleFolders() {
        main.showMain();
        main.toggleFolders();
    }
    function setViewMode(mode) {
        main.showMain();
        main.setViewMode(mode);
    }
    function showMain() {
        main.showMain();
    }
    function showSettings() {
        main.showSettings();
    }
    function quit() {
        main.quit();
    }
    function openWindow(which) {
        main.openWindow(which);
    }
    function togglePin(which) {
        main.togglePin(which);
    }
    function duplicateNote(which) {
        main.showMain();
        main.duplicateNote(which);
    }
    function lockNote(which) {
        main.showMain();
        main.lockNote(which);
    }
    function removeLock(which) {
        main.showMain();
        main.removeLock(which);
    }
    function closeAllLockedNotes() {
        main.closeAllLockedNotes();
    }
    function recover(which) {
        main.recover(which);
    }
    // Into Recently Deleted; from there, for good (asked first, here).
    function deleteNote(which) {
        if (!inDeleted) {
            main.drop(which, false);
            return;
        }
        alert.ask(qsTr("Are you sure you want to delete this note permanently?"), qsTr("You can’t undo this action."),
            [{ text: qsTr("Delete"), role: "delete", primary: true }, { text: qsTr("Cancel"), role: "cancel", cancel: true }],
            (role) => {
                if (role === "delete")
                    main.drop(which, true);
            });
    }

    // What is done to the note in the pane (Editing.qml).
    function find(replacing) { deeds.find(replacing); }
    function findNext(direction) { deeds.findNext(direction); }
    function endFind() { deeds.endFind(); }
    function findSelection() { deeds.findSelection(); }
    function jump() { deeds.jump(); }
    function checkSpelling() { deeds.checkSpelling(); }
    function showSpelling() {
        if (open === null)
            return;
        spellingWindow.active = true;
        spellingWindow.item.show();
        spellingWindow.item.raise();
        spellingWindow.item.requestActivate();
        spellingWindow.item.findNext();
    }
    function showSubstitutions() {
        if (open === null)
            return;
        substitutionsWindow.active = true;
        substitutionsWindow.item.show();
        substitutionsWindow.item.raise();
        substitutionsWindow.item.requestActivate();
    }
    function changeCase(how) { deeds.changeCase(how); }
    function startSpeaking() { deeds.startSpeaking(); }
    function stopSpeaking() { deeds.stopSpeaking(); }
    function insertDateTime() { deeds.insertDateTime(); }
    function exportPdf() { deeds.exportPdf(); }
    function exportMarkdown() { deeds.exportMarkdown(); }
    function shareNote(target) { deeds.shareNote(target); }
    function importNotes() { main.importNotes(); }
    function printOut() { deeds.printOut(); }
    function addLink() { deeds.addLink(); }
    function table(what) { deeds.table(what); }
    function removeLink(found) { deeds.removeLink(found); }
    function openLink(link) {
        if (Logic.isNoteLink(link)) {
            main.openLink(link);
            return;
        }
        if (Logic.isSafeExternalUrl(link))
            Qt.openUrlExternally(link);
    }
    function attach() { deeds.attach(); }
    function toggleSketch() { pane.toggleSketch(); }
    function addPictures(files) { deeds.addPictures(files); }
    function format(what, stay) { deeds.format(what, stay); }
    function clip(what) { deeds.clip(what); }
    function paste() { deeds.paste(); }
    function act(name, run) { deeds.act(name, run); }

    function takeKeys() {
        if (!alert.visible && !linkCard.visible)
            focusNote();
    }
    function focusNote() {
        if (open !== null)
            pane.edit.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    onFormatShownChanged: if (!formatShown && !alert.visible) focusNote()

    width: 520
    height: Math.min(480, Screen.height - 150)
    minimumWidth: 340
    minimumHeight: 220
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where the last of its name was left, as large
    // (../kit/placing.h; App.frameFor names it for its note).
    property string frameName: ""
    title: open !== null ? Logic.titleOf(open) : qsTr("Notes")

    readonly property Appearance appearance: Appearance {}
    MenuBar { notes: win }
    Editor {
        id: hands
        document: pane.edit.textDocument
        monoFamily: Theme.monoFont
        linkColor: Look.tint
        dark: Look.noteDark
        textScale: Look.noteTextScale
        sortCheckedItems: Prefs.sortCheckedItems
        attachments: Store.attachments
        cursorPosition: pane.edit.cursorPosition
        selectionStart: pane.edit.selectionStart
        selectionEnd: pane.edit.selectionEnd
        onEdited: {
            if (win.editable) {
                win.dirty = true;
                saver.restart();
            }
            if (win.finding)
                pane.recount();
        }
    }
    Editing {
        id: deeds
        window: win
        pane: pane
        hands: hands
        alert: alert
        linkCard: linkCard
    }
    Loader {
        id: spellingWindow
        active: false
        sourceComponent: SpellingWindow {
            owner: win
            edit: pane.edit
            spelling: pane.spelling
            readOnly: !win.editable
            revealFn: () => pane.reveal(true)
            transientParent: win
        }
    }
    Loader {
        id: substitutionsWindow
        active: false
        sourceComponent: SubstitutionsWindow {
            owner: win
            smartDashes: Prefs.smartDashes
            smartLinks: Prefs.smartLinks
            textReplacement: Prefs.textReplacement
            smartQuotes: Prefs.smartQuotes
            doubleQuoteStyle: pane.typist.doubleQuoteStyle
            singleQuoteStyle: pane.typist.singleQuoteStyle
            transientParent: win
            onSmartDashesToggled: (v) => Prefs.smartDashes = v
            onSmartLinksToggled: (v) => Prefs.smartLinks = v
            onTextReplacementToggled: (v) => Prefs.textReplacement = v
            onSmartQuotesToggled: (v) => Prefs.smartQuotes = v
            onDoubleQuoteStyleSelected: (v) => pane.typist.doubleQuoteStyle = v
            onSingleQuoteStyleSelected: (v) => pane.typist.singleQuoteStyle = v
            onReplaceAllRequested: pane.applySubstitutions(false)
            onReplaceInSelectionRequested: pane.applySubstitutions(true)
            onTextSettingsRequested: win.showSettings()
        }
    }
    // A note is written a moment after the typing stops.
    Timer {
        id: saver
        interval: 500
        onTriggered: if (win.dirty) win.save()
    }
    // Closed as the session ends, it is open again at the next start.
    onClosing: (close) => {
        const was = key;
        if (!closingForSure && was !== "") {
            if (pane.sketchOpen && pane.hasSketchStrokes) {
                close.accepted = false;
                pane.requestCloseSketch(() => {
                    if (win.flush()) {
                        win.closingForSure = true;
                        win.close();
                    } else {
                        win.close();
                    }
                });
                return;
            }
            pane.forceCloseSketch();
            if (!flush()) {
                close.accepted = false;
                const title = main.rowOf(was)?.title || qsTr("Untitled");
                alert.ask(
                    qsTr("The note “%1” could not be saved.").arg(title),
                    qsTr("Check that the Notes folder is writable and has free space. You can stay on this note, export a copy elsewhere, or discard your unsaved changes."),
                    [
                        { text: qsTr("Stay"), role: "cancel", primary: true, cancel: true },
                        { text: qsTr("Export Copy…"), role: "export" },
                        { text: qsTr("Discard Changes"), role: "discard", discard: true }
                    ],
                    (role) => {
                        if (role === "export") {
                            win.exportMarkdown();
                        } else if (role === "discard") {
                            win.dirty = false;
                            win.closingForSure = true;
                            win.close();
                        }
                    });
                return;
            }
        }
        if (was !== "" && App.leaving())
            App.keep(was);
        main.closed(win, was);
    }
    Component.onCompleted: {
        reread();
        focusNote();
    }
    onVisibleChanged: {
        if (visible)
            App.decorate(win, Look.windowRadius);
    }

    Item {
        id: frame
        LayoutMirroring.enabled: Theme.isRtl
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

        Shortcuts { window: win }

        // Under the bar: the note, cut to the window's bottom corners (not
        // when drawn off-screen, where a mask draws nothing).
        Item {
            id: body
            y: Look.toolbar
            width: parent.width
            height: parent.height - Look.toolbar
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            NotePane {
                id: pane
                anchors.fill: parent
                window: win
                hands: hands
                alert: alert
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

        // The bar: the window moves by it, and two clicks zoom it.
        Rectangle {
            width: parent.width
            height: Look.toolbar
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.noteBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
        }
        TrafficLights {
            x: Look.lightsX
            y: Look.lightsY
            window: win
        }
        // The Format group, as in the main window's bar: the Format menu,
        // Checklist and Table.
        Capsule {
            id: group
            front: win.looksActive
            x: Look.lightsX + 3 * Look.lightPitch + 4
            y: Look.controlY
            Item {
                width: Look.groupCell
                height: Look.control
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Format")
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: Look.pressed
                    visible: formatArea.pressed || win.formatShown
                }
                Label {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: 0.5
                    anchors.verticalCenterOffset: -0.75
                    text: "Aa"
                    font.pixelSize: 17
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 17, "GRAD": 400 })
                    color: !win.editable ? Look.glyphOff : win.looksActive ? Look.glyph : Look.glyphInactive
                }
                MouseArea {
                    id: formatArea
                    anchors.fill: parent
                    enabled: win.editable
                    onClicked: win.formatShown = !win.formatShown
                }
            }
            ToolButton {
                width: Look.groupCell
                window: win
                glyph: "checklist"
                glyphSize: 23.5
                usable: win.editable
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Checklist")
                onClicked: win.format("check")
            }
            ToolButton {
                width: Look.groupCell
                window: win
                glyph: "table"
                glyphSize: 23.5
                usable: win.editable && !win.inTable
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Table")
                onClicked: win.table("insert")
            }
        }
        Capsule {
            front: win.looksActive
            anchors.right: parent.right
            anchors.rightMargin: Look.edge
            y: Look.controlY
            width: Look.control
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("More")
            ToolButton {
                window: win
                glyph: "more"
                glyphSize: 20
                usable: win.open !== null
                onClicked: moreMenu.open(underMore)
            }
            Item { id: underMore; y: Look.control + 4; width: 1; height: 1 }
        }

        FormatMenu {
            anchors.fill: parent
            window: win
            hands: hands
            center: group.x + Look.groupCell / 2
        }
        LinkCard {
            id: linkCard
            anchors.fill: parent
            window: win
        }
        Alert {
            id: alert
            anchors.fill: parent
            window: win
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

    Platform.Menu {
        id: moreMenu
        onAboutToShow: win.menusOpen++
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            visible: !win.inDeleted
            text: win.open?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note")
            onTriggered: win.togglePin(win.key)
        }
        Platform.MenuItem { visible: win.inDeleted; text: qsTr("Recover"); onTriggered: win.recover(win.key) }
        Platform.MenuItem { text: qsTr("Export as Markdown…"); visible: !win.isChosenLocked; onTriggered: win.exportMarkdown() }
        Platform.MenuItem { text: qsTr("Export as PDF…"); onTriggered: win.exportPdf() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: win.inDeleted ? qsTr("Delete Permanently…") : qsTr("Delete"); onTriggered: win.deleteNote(win.key) }
    }
}
