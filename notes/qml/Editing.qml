import QtQuick
import Ambrosia
import Notes
import "notes.mjs" as Logic

// What is done to the note in a window, the same in the main window and in
// a note's own (NoteWindow.qml): the Format menu's and the menu bar's
// deeds, the clipboard, finding, links, pictures, the PDF and the
// printout. The window says which note is `open`, whether it is
// `editable`, and holds `finding` and `formatShown`; it hands over its
// pane, its Editor, its alert and its link card.
QtObject {
    id: editing

    required property var window
    required property var pane
    required property var hands
    required property var alert
    required property var linkCard

    // What the Format menu, the menu bar and the keys ask of the note.
    function format(what, stay) {
        if (!window.editable)
            return;
        switch (what) {
        case "bold": hands.setBold(!hands.bold); break;
        case "italic": hands.setItalic(!hands.italic); break;
        case "underline": hands.setUnderline(!hands.underline); break;
        case "strike": hands.setStrike(!hands.strike); break;
        case "quote": hands.setQuote(!hands.quote); break;
        case "checked": hands.setChecked(!hands.checked); break;
        case "moveChecked": hands.moveCheckedToBottom(); break;
        case "checkAll": hands.setAllChecked(true); break;
        case "uncheckAll": hands.setAllChecked(false); break;
        case "deleteChecked": hands.deleteChecked(); break;
        case "in": hands.indent(1); break;
        case "out": hands.indent(-1); break;
        default:
            if (String(what).startsWith("highlight:"))
                hands.setHighlight(String(what).slice(10));
            else
                hands.setKind(what);
        }
        if (!stay)
            window.focusNote();
    }
    // A table put in where the cursor is, and what is done to the one it
    // is in: "insert", "rowAbove", "rowBelow", "columnBefore",
    // "columnAfter", "deleteRows", "deleteColumns", "text". The Editor
    // says where the selection goes after.
    function table(what) {
        if (!window.editable)
            return;
        let to = {};
        switch (what) {
        case "insert": to = hands.insertTable(); break;
        case "rowAbove": to = hands.addRow(false); break;
        case "rowBelow": to = hands.addRow(true); break;
        case "columnBefore": to = hands.addColumn(false); break;
        case "columnAfter": to = hands.addColumn(true); break;
        case "deleteRows": to = hands.deleteRows(); break;
        case "deleteColumns": to = hands.deleteColumns(); break;
        case "text": to = hands.tableToText(); break;
        }
        window.focusNote();
        pane.go(to);
    }
    function clip(what) {
        if (window.open === null)
            return;
        if (what === "copy")
            hands.copy();
        else if (what === "cut" && window.editable)
            hands.cut();
        else if (what === "paste" && window.editable)
            paste();
        else if (what === "pastePlain" && window.editable)
            pastePlain();
    }
    // (What the Editor puts in moves the insertion point without the
    // TextEdit saying so: it is brought in sight by hand.)
    function paste() {
        hands.paste();
        pane.redraw();
        Qt.callLater(pane.reveal, true);
    }
    function pastePlain() {
        hands.pastePlain();
        pane.redraw();
        Qt.callLater(pane.reveal, true);
    }

    // Finding in the note: the bar over it, with the second row for
    // replacing when asked.
    function find(replacing) {
        if (window.open === null)
            return;
        window.formatShown = false;
        window.finding = true;
        if (replacing === true && window.editable)
            pane.findBar.replacing = true;
        pane.findBar.focusField();
    }
    function findNext(direction) {
        if (window.open === null)
            return;
        if (pane.findBar.text === "") {
            find(false);
            return;
        }
        pane.findNext(direction);
    }
    function endFind() {
        window.finding = false;
        window.takeKeys();
    }
    // What is selected is what to look for.
    function findSelection() {
        const chosen = window.open !== null ? pane.edit.selectedText : "";
        if (chosen === "" || chosen.includes(" "))
            return;
        pane.findBar.text = chosen;
    }
    function jump() {
        pane.reveal(true);
    }
    function checkSpelling() {
        if (window.open !== null)
            pane.checkSpelling();
    }
    function changeCase(how) {
        if (window.open !== null)
            pane.changeCase(how);
    }
    function startSpeaking() {
        if (window.open === null || window.isChosenLocked || !pane.edit)
            return;
        const text = pane.edit.selectedText !== "" ? pane.edit.selectedText : pane.edit.getText(0, pane.edit.length);
        App.speak(text);
    }
    function stopSpeaking() {
        App.stopSpeaking();
    }
    function insertDateTime() {
        if (window.open === null || !window.editable || !pane.edit)
            return;
        const now = new Date();
        const loc = Qt.locale();
        const name = String(loc.name || "");
        const stamp = /^ko(?:$|[_-])/i.test(name)
            ? loc.toString(now, App.hour24 ? "yyyy년 M월 d일 HH:mm" : "yyyy년 M월 d일 AP h:mm")
            : /^ar(?:$|[_-])/i.test(name)
                ? loc.toString(now, App.hour24 ? "d MMM yyyy، HH:mm" : "d MMM yyyy، h:mm\u202FAP")
                : loc.toString(now, App.hour24 ? "MMM d, yyyy 'at' HH:mm" : "MMM d, yyyy 'at' h:mm\u202FAP");
        pane.edit.remove(pane.edit.selectionStart, pane.edit.selectionEnd);
        pane.edit.insert(pane.edit.cursorPosition, stamp);
    }

    function exportPdf() {
        if (window.open === null || window.isChosenLocked)
            return;
        const title = Logic.titleOf(window.open);
        Saving.show({
            name: title.replace(/\//g, "-").slice(0, 80),
            extension: ".pdf",
            filter: "PDF (*.pdf)",
            save: (path) => hands.exportPdf(Places.url(path), title),
        }, window);
    }
    function exportMarkdown() {
        if (window.open === null || window.isChosenLocked)
            return;
        const title = Logic.titleOf(window.open);
        const md = Logic.serialize(Object.assign({}, window.open, { paragraphs: hands.paragraphs() }));
        Saving.show({
            name: title.replace(/\//g, "-").slice(0, 80),
            extension: ".md",
            filter: "Markdown (*.md)",
            save: (path) => Store.writeExternalFile(Places.url(path), md),
        }, window);
    }
    function shareNote(target) {
        if (window.open === null || window.isChosenLocked)
            return;
        const title = Logic.titleOf(window.open);
        const body = Logic.plainOf({ paragraphs: hands.paragraphs() });
        App.shareText(target, title, body);
    }
    // The Print panel, over the window (kit/Printing.qml): the note as a
    // PDF made for the paper chosen there, with Notes' PrintAccessoryView options.
    property Component notesPrintAccessory: Component {
        PrintAccessoryView {
            property var printPanel: null
            dark: printPanel ? printPanel.dark : Theme.dark
            hosted: true
            printHeaderFooter: printPanel ? Boolean(printPanel.printHeaderFooter) : true
            rewrapToFit: printPanel && printPanel.appOptions && printPanel.appOptions.rewrapToFit !== undefined
                ? Boolean(printPanel.appOptions.rewrapToFit)
                : true
            onPrintHeaderFooterRequested: (checked) => {
                if (printPanel)
                    printPanel.setAppOption("printHeaderFooter", checked);
            }
            onRewrapToFitRequested: (checked) => {
                if (printPanel)
                    printPanel.setAppOption("rewrapToFit", checked);
            }
        }
    }
    function printOut() {
        if (window.open === null || window.isChosenLocked)
            return;
        const title = Logic.titleOf(window.open);
        Printing.show({
            title: title,
            accessoryTitle: qsTr("Notes"),
            accessory: notesPrintAccessory,
            initialOptions: { printHeaderFooter: true, rewrapToFit: true },
            make: (file, size, opts) => hands.exportPdf(file, title, size, opts || ({})),
            save: () => editing.exportPdf(),
        }, window);
    }

    // Edit ▸ Add Link…: the selection made a link, the link the cursor is
    // in changed or taken away, or a new one put in where the cursor is.
    function addLink() {
        if (!window.editable || linkCard.visible || alert.visible)
            return;
        window.formatShown = false;
        let start = pane.edit.selectionStart, end = pane.edit.selectionEnd, link = "", name = pane.edit.selectedText;
        let found = hands.linkAt(start);
        if (found.link === undefined && start === end && start > 0)
            found = hands.linkAt(start - 1);
        if (found.link !== undefined && (start === end || (start >= found.start && end <= found.end))) {
            start = found.start;
            end = found.end;
            link = found.link;
            name = found.text;
        }
        // (More than a line's worth keeps its words; an address chosen is
        // where its link goes.)
        if (name.includes(" ") || name.includes(" ") || name.includes(Logic.pictureChar))
            name = "";
        if (link === "" && Logic.addressOf(name) !== "" && /^(https?:\/\/|www\.)/i.test(name.trim()))
            link = Logic.addressOf(name);
        linkCard.ask(link, name, (answer) => {
            if (answer.remove)
                hands.setLink(start, end, "", "");
            else
                hands.setLink(start, end, answer.link, answer.name);
        });
    }
    function removeLink(found) {
        if (window.editable && found.link !== undefined)
            hands.setLink(found.start, found.end, "", "");
    }

    // Edit ▸ Attach File…: pictures chosen, put in where the cursor is
    // (App says which window asked).
    function attach() {
        if (window.editable)
            App.choosePictures(window);
    }
    function addPictures(files) {
        if (!window.editable)
            return;
        if (hands.insertPictures(files) > 0) {
            pane.redraw();
            Qt.callLater(pane.reveal, true);
            return;
        }
        alert.ask(qsTr("Your Attachment Wasn’t Added"), qsTr("This file couldn’t be attached. Folders and files larger than 64 MB aren’t supported."), [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    property Connections chooser: Connections {
        target: App
        function onPicturesChosen(files, asker) {
            if (asker === editing.window)
                editing.addPictures(files);
        }
    }

    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const stamp = Date.now();
        if (lastAct.name === name && stamp - lastAct.at < 150)
            return;
        lastAct = { name: name, at: stamp };
        run();
    }
}
