import QtQuick
import QtQml
import Qt.labs.platform as Platform
import Calculator

// Calculator's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the
// window's own shortcuts take the keys, and CalculatorWindow.act runs each
// once.
Platform.MenuBar {
    id: bar

    required property var calculator

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.calculator.shellOpen = true
        onAboutToHide: bar.calculator.shellOpen = false
        title: qsTr("Calculator")
        Platform.MenuItem { text: qsTr("About Calculator"); onTriggered: About.show("Calculator", "accessories-calculator") }
    }

    Platform.Menu {
        onAboutToShow: bar.calculator.menusOpen += 1
        onAboutToHide: bar.calculator.menusOpen = Math.max(0, bar.calculator.menusOpen - 1)
        title: qsTr("File")
        Platform.MenuItem {
            text: bar.calculator.mathNotes ? qsTr("Save Math Notes As…") : qsTr("Save History As…")
            shortcut: "Ctrl+Shift+S"
            enabled: bar.calculator.mathNotes ? (bar.calculator.mathNotesText.trim().length > 0) : (!bar.calculator.programmer && !bar.calculator.rpn && bar.calculator.history.length > 0)
            onTriggered: bar.calculator.act("saveHistory", bar.calculator.mathNotes ? bar.calculator.saveMathNotesAs : bar.calculator.saveHistoryAs)
        }
        Platform.MenuItem {
            text: bar.calculator.mathNotes ? qsTr("Print Math Notes…") : qsTr("Print Tape…")
            shortcut: "Ctrl+P"
            enabled: bar.calculator.mathNotes ? (bar.calculator.mathNotesText.trim().length > 0) : (!bar.calculator.programmer && !bar.calculator.rpn && bar.calculator.history.length > 0)
            onTriggered: bar.calculator.act("print", bar.calculator.printDocument)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.calculator.act("close", bar.calculator.close) }
    }
    Platform.Menu {
        id: editMenu
        onAboutToShow: bar.calculator.menusOpen += 1
        onAboutToHide: bar.calculator.menusOpen = Math.max(0, bar.calculator.menusOpen - 1)
        title: qsTr("Edit")
        readonly property var field: (bar.calculator.activeFocusItem, bar.calculator.activeTextField())
        readonly property bool secret: bar.calculator.isSecretField(field)
        Platform.MenuItem {
            text: editMenu.field === null && bar.calculator.canUndoHistory ? qsTr("Undo Delete History") : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.calculator.canUndoHistory
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.calculator.act("undo", bar.calculator.undoHistory);
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.calculator.canRedoHistory ? qsTr("Redo Delete History") : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.calculator.canRedoHistory
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.calculator.act("redo", bar.calculator.redoHistory);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.calculator.activeTextField(); if (f && !bar.calculator.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0) : true
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f !== null) {
                    if (!bar.calculator.isSecretField(f)) f.copy();
                } else {
                    bar.calculator.act("copy", bar.calculator.copy);
                }
            }
        }
        Platform.MenuItem { text: qsTr("Copy Expression"); shortcut: "Ctrl+Shift+C"; enabled: bar.calculator.hasExpression; onTriggered: bar.calculator.act("copyExpr", bar.calculator.copyExpression) }
        Platform.MenuItem {
            text: bar.calculator.mathNotes ? qsTr("Copy Math Notes Results") : qsTr("Copy All History")
            enabled: bar.calculator.mathNotes ? (bar.calculator.mathNotesText.trim().length > 0) : (!bar.calculator.programmer && !bar.calculator.rpn && bar.calculator.history.length > 0)
            onTriggered: bar.calculator.mathNotes ? bar.calculator.copyMathNotesResults() : bar.calculator.copyAllHistory()
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null ? (!editMenu.field.readOnly && Boolean(editMenu.field.canPaste)) : true
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f !== null) {
                    if (!f.readOnly) f.paste();
                } else {
                    bar.calculator.act("paste", bar.calculator.paste);
                }
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Clear")
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f !== null && !f.readOnly) {
                    if (f.selectionStart !== f.selectionEnd && typeof f.remove === "function")
                        f.remove(Math.min(f.selectionStart, f.selectionEnd), Math.max(f.selectionStart, f.selectionEnd));
                    else
                        f.text = "";
                } else {
                    bar.calculator.press("ac");
                }
            }
        }
        // The sum chosen in the history (asked first).
        Platform.MenuItem { text: qsTr("Delete"); enabled: bar.calculator.sidebar && bar.calculator.chosenEntry >= 0; onTriggered: bar.calculator.askDelete() }
        Platform.MenuItem { text: qsTr("Clear History…"); enabled: !bar.calculator.programmer && !bar.calculator.rpn && bar.calculator.history.length > 0; onTriggered: bar.calculator.askClearHistory() }
        // Every sum of the history, or the focused field's text.
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null || (bar.calculator.sidebar && bar.calculator.history.length > 0)
            onTriggered: {
                const f = bar.calculator.activeTextField();
                if (f !== null) f.selectAll();
                else bar.calculator.act("all", bar.calculator.chooseAll);
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find in History…"); shortcut: "Ctrl+F"; enabled: !bar.calculator.programmer && !bar.calculator.rpn; onTriggered: bar.calculator.act("find", bar.calculator.openHistorySearch) }
    }
    Platform.Menu {
        onAboutToShow: bar.calculator.menusOpen += 1
        onAboutToHide: bar.calculator.menusOpen = Math.max(0, bar.calculator.menusOpen - 1)
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Basic"); shortcut: "Ctrl+1"; checkable: true; checked: bar.calculator.mode === "basic"; onTriggered: bar.calculator.act("basic", () => bar.calculator.setMode("basic")) }
        Platform.MenuItem { text: qsTr("Scientific"); shortcut: "Ctrl+2"; checkable: true; checked: bar.calculator.mode === "scientific"; onTriggered: bar.calculator.act("scientific", () => bar.calculator.setMode("scientific")) }
        Platform.MenuItem { text: qsTr("Programmer"); shortcut: "Ctrl+3"; checkable: true; checked: bar.calculator.mode === "programmer"; onTriggered: bar.calculator.act("programmer", () => bar.calculator.setMode("programmer")) }
        Platform.MenuItem { text: qsTr("Math Notes"); shortcut: "Ctrl+4"; checkable: true; checked: bar.calculator.mode === "mathnotes"; onTriggered: bar.calculator.act("mathnotes", () => bar.calculator.setMode("mathnotes")) }
        Platform.MenuSeparator {}
        // A second line that says the sum in another unit (Basic & Scientific, with or without RPN).
        Platform.MenuItem { text: qsTr("Convert"); shortcut: "Ctrl+Alt+C"; checkable: true; checked: bar.calculator.convert; enabled: !bar.calculator.programmer && !bar.calculator.mathNotes; onTriggered: bar.calculator.act("convert", () => bar.calculator.setConverting(!bar.calculator.converting)) }
        // Basic, Scientific, and Programmer views work on an RPN stack.
        Platform.MenuItem { text: qsTr("RPN Mode"); shortcut: "Ctrl+R"; checkable: true; checked: bar.calculator.rpn; enabled: !bar.calculator.mathNotes; onTriggered: bar.calculator.act("rpn", () => bar.calculator.setReverse(!bar.calculator.reverse)) }
        Platform.MenuSeparator {}
        // How numbers are written, in the Basic and Scientific views.
        Platform.MenuItem { text: bar.calculator.grouped ? qsTr("Hide Thousands Separator") : qsTr("Show Thousands Separator"); onTriggered: bar.calculator.grouped = !bar.calculator.grouped }
        Platform.Menu {
            id: placesMenu
            title: qsTr("Decimal Places")
            Instantiator {
                model: 16
                delegate: Platform.MenuItem {
                    required property int index
                    text: String(index)
                    checkable: true
                    checked: bar.calculator.places === index
                    onTriggered: bar.calculator.places = index
                }
                onObjectAdded: (index, object) => placesMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => placesMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.calculator.sidebar ? qsTr("Hide History") : qsTr("Show History"); shortcut: "Meta+Ctrl+S"; enabled: !bar.calculator.programmer && !bar.calculator.rpn && !bar.calculator.mathNotes; onTriggered: bar.calculator.act("history", () => bar.calculator.historyShown = !bar.calculator.historyShown) }
    }
    Platform.Menu {
        onAboutToShow: bar.calculator.menusOpen += 1
        onAboutToHide: bar.calculator.menusOpen = Math.max(0, bar.calculator.menusOpen - 1)
        title: qsTr("Speech")
        Platform.MenuItem { text: qsTr("Speak Button Pressed"); checkable: true; checked: bar.calculator.speakButtonPressed; onTriggered: bar.calculator.speakButtonPressed = !bar.calculator.speakButtonPressed }
        Platform.MenuItem { text: qsTr("Speak Result"); checkable: true; checked: bar.calculator.speakResult; onTriggered: bar.calculator.speakResult = !bar.calculator.speakResult }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Speak Current Value"); onTriggered: bar.calculator.speakCurrentValue() }
        Platform.MenuItem { text: qsTr("Stop Speaking"); onTriggered: App.stopSpeaking() }
    }
    Platform.Menu {
        onAboutToShow: bar.calculator.menusOpen += 1
        onAboutToHide: bar.calculator.menusOpen = Math.max(0, bar.calculator.menusOpen - 1)
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.calculator.act("minimize", bar.calculator.showMinimized) }
    }
}
