import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// The note: when it was last changed, small and centered, over its text.
// The TextEdit shows the document; the window's Editor (`hands`) keeps it a
// note and says where the marks go, which are drawn here beside the text:
// a list's bullets, dashes and numbers, a checklist's rings (a click ticks
// one) and the bar beside quoted paragraphs. While the window is finding,
// the Find bar stands over it.
Item {
    id: pane

    required property var window
    required property var hands
    readonly property alias edit: edit
    readonly property alias findBar: findBar
    // How far down the note is scrolled.
    property alias scrolled: flick.contentY
    readonly property bool front: window.looksActive
    // Counts up whenever the text is laid out anew: the marks follow.
    property int laid: 0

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
        const dot = file.lastIndexOf(".");
        Saving.show({
            name: "Attachment",
            extension: file.slice(dot),
            filter: "Pictures (*" + file.slice(dot) + ")",
            save: (path) => pane.hands.savePicture(file, Places.url(path)),
        }, pane.window);
    }

    // Pictures dragged in from elsewhere land where they are let go.
    DropArea {
        anchors.fill: flick
        enabled: pane.window.editable
        onEntered: (drag) => drag.accepted = drag.hasUrls
        onDropped: (drop) => {
            if (!drop.hasUrls)
                return;
            const at = edit.mapFromItem(pane, drop.x + flick.x, drop.y + flick.y);
            edit.cursorPosition = edit.positionAt(at.x, at.y);
            edit.forceActiveFocus();
            pane.window.addPictures(drop.urls.map(url => url.toString()));
            drop.accept();
        }
    }

    // What was found, chosen and brought in sight. False: it isn't there.
    function show(found) {
        if (found.start === undefined)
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

        TextEdit {
            id: edit
            y: Look.noteTextY
            width: flick.width
            height: Math.max(implicitHeight, flick.height - y)
            textFormat: TextEdit.RichText
            font.family: Theme.uiFont
            font.pixelSize: 13
            leftPadding: Look.noteInset
            rightPadding: Look.noteInset
            bottomPadding: 24
            wrapMode: TextEdit.Wrap
            tabStopDistance: 28
            color: Look.noteText
            selectionColor: pane.front ? Look.selection : Look.selectionInactive
            selectedTextColor: Look.noteText
            selectByMouse: true
            persistentSelection: true
            readOnly: !pane.window.editable
            cursorDelegate: caret
            Accessible.name: "Note"
            onLinkActivated: (link) => Qt.openUrlExternally(link)
            // (Asked for, so that hoveredLink is kept: the pointer is a
            // hand over a link.)
            onLinkHovered: (link) => {}
            onCursorRectangleChanged: pane.reveal()
            onContentSizeChanged: pane.laid += 1
            onWidthChanged: pane.laid += 1
            onTextChanged: pane.laid += 1

            // Two clicks on a picture open it (in Preview).
            TapHandler {
                acceptedButtons: Qt.LeftButton
                onPressedChanged: if (pressed) pane.fresh = false
                onDoubleTapped: (point) => pane.openPicture(pane.hands.pictureAt(pane.charAt(point.position.x, point.position.y)))
            }

            Keys.onPressed: (event) => {
                pane.fresh = false;
                // Escape puts the Find bar away from here too.
                if (event.key === Qt.Key_Escape && pane.window.finding) {
                    pane.window.endFind();
                    event.accepted = true;
                    return;
                }
                const command = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                const bare = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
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
                if (event.text !== "")
                    pane.hands.keyed();
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !(event.modifiers & Qt.ShiftModifier))
                    event.accepted = pane.hands.returnKey();
                else if (event.key === Qt.Key_Tab)
                    event.accepted = pane.hands.indent(1);
                else if (event.key === Qt.Key_Backtab)
                    event.accepted = pane.hands.indent(-1);
                else if (event.key === Qt.Key_Backspace)
                    event.accepted = pane.hands.backspaceKey();
                else if (pane.window.currentKind !== "mono" && (Prefs.smartQuotes || Prefs.smartDashes))
                    // Edit ▸ Substitutions: curly quotes, a long dash
                    // (kit/typing.h); monostyled text is left as typed.
                    event.accepted = typing.typed(edit, event.text, Prefs.smartQuotes, Prefs.smartDashes);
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
                    Accessible.name: mark.modelData.checked ? "Checked" : "Unchecked"
                    Glyph {
                        visible: mark.modelData.checked
                        anchors.centerIn: parent
                        name: "check"
                        size: 12
                        weight: 2.6
                        color: Look.dark ? "#1c1c1c" : "#ffffff"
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
                context.open();
            }
        }
    }
    Typing { id: typing }
    // Edit ▸ Transformations. (Not `transform`: an Item has a property
    // of that name, which a function here would never be reached past.)
    function changeCase(how) {
        if (pane.window.editable)
            typing.transform(edit, edit.textDocument, how);
    }
    // Check Document Now: the next word no dictionary has, selected.
    function checkSpelling() {
        const found = spelling.next(edit.selectionEnd);
        if (found.start === undefined)
            return;
        edit.select(found.start, found.start + found.length);
        pane.reveal(true);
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
            visible: edit.activeFocus && !edit.readOnly && edit.selectionStart === edit.selectionEnd
            SequentialAnimation on opacity {
                running: point.visible
                loops: Animation.Infinite
                PauseAnimation { duration: 500 }
                NumberAnimation { to: 0; duration: 120 }
                PauseAnimation { duration: 380 }
                NumberAnimation { to: 1; duration: 120 }
            }
        }
    }

    Platform.Menu {
        id: context
        // The misspelled word it was opened on ("" for none), where, and
        // what it may have been (five at most).
        property string word: ""
        property int at: 0
        property int length: 0
        property var guesses: []
        // The link it was opened on ({ start, end, link, text }, or
        // nothing), and the picture's file ("" for none).
        property var link: ({})
        property string picture: ""
        readonly property bool linked: link.link !== undefined
        component Guess: Platform.MenuItem {
            property int nth
            visible: context.word !== "" && nth < context.guesses.length
            text: context.guesses[nth] ?? ""
            onTriggered: spelling.replace(context.at, context.length, text)
        }
        Guess { nth: 0 }
        Guess { nth: 1 }
        Guess { nth: 2 }
        Guess { nth: 3 }
        Guess { nth: 4 }
        Platform.MenuItem { text: "No Guesses Found"; enabled: false; visible: context.word !== "" && context.guesses.length === 0 }
        Platform.MenuSeparator { visible: context.word !== "" }
        Platform.MenuItem { text: "Ignore Spelling"; visible: context.word !== ""; onTriggered: spelling.ignore(context.word) }
        Platform.MenuItem { text: "Learn Spelling"; visible: context.word !== ""; onTriggered: spelling.learn(context.word) }
        Platform.MenuSeparator { visible: context.word !== "" }
        Platform.MenuItem { text: "Open Link"; visible: context.linked; onTriggered: Qt.openUrlExternally(context.link.link) }
        Platform.MenuItem { text: "Copy Link"; visible: context.linked; onTriggered: pane.hands.copyText(context.link.link) }
        Platform.MenuItem {
            text: "Edit Link…"
            visible: context.linked && pane.window.editable
            onTriggered: {
                edit.cursorPosition = context.link.start;
                pane.window.addLink();
            }
        }
        Platform.MenuItem { text: "Remove Link"; visible: context.linked && pane.window.editable; onTriggered: pane.window.removeLink(context.link) }
        Platform.MenuSeparator { visible: context.linked }
        Platform.MenuItem { text: "Open Attachment"; visible: context.picture !== ""; onTriggered: pane.openPicture(context.picture) }
        Platform.MenuItem { text: "Save Attachment…"; visible: context.picture !== ""; onTriggered: pane.savePicture(context.picture) }
        Platform.MenuSeparator { visible: context.picture !== "" }
        Platform.MenuItem { text: "Cut"; enabled: pane.window.editable && edit.selectedText !== ""; onTriggered: pane.hands.cut() }
        Platform.MenuItem { text: "Copy"; enabled: edit.selectedText !== ""; onTriggered: pane.hands.copy() }
        Platform.MenuItem { text: "Paste"; enabled: pane.window.editable; onTriggered: pane.window.paste() }
    }
}
