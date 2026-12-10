import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// The chosen list: its name, large and in its color, 16 in under the bar,
// and its reminders from 57 under the name's top (RemindersWindow.flat:
// the headings and rows, each with its place). A row is a round box, the
// title, and under it the notes' first line and where and when; a click
// on the box ticks it, on the title types there, elsewhere chooses the
// row; a click on nothing starts a new reminder at the end. The title
// being typed is one field over the rows (not in them: the rows are made
// again with every change), with the notes under it.
Item {
    id: pane

    required property var window
    readonly property bool front: window.looksActive

    function take() {
        keys.forceActiveFocus();
    }
    // A row brought into view.
    function reveal(key) {
        const row = window.rowOf(key);
        if (row === null || flick.height <= 0)
            return;
        if (row.y < flick.contentY)
            flick.contentY = row.y;
        else if (row.y + row.height > flick.contentY + flick.height)
            flick.contentY = row.y + row.height - flick.height;
    }
    // Where a row's top is, down this pane.
    function rowTop(key) {
        const row = window.rowOf(key);
        return row === null ? 0 : flick.y + row.y - flick.contentY;
    }
    readonly property real rowsTop: flick.y

    Rectangle {
        anchors.fill: parent
        color: Look.pageFill
    }

    Label {
        x: Look.titleX
        y: Look.toolbar
        width: parent.width - 2 * Look.titleX
        height: Look.titleHeight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: pane.window.viewTitle
        font.pixelSize: Look.titleSize
        font.weight: 700
        color: Look.shown(pane.window.viewColor)
        opacity: pane.front ? 1 : 0.7
    }

    Item {
        id: keys
        Keys.onPressed: (event) => {
            if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
                return;
            const window = pane.window;
            switch (event.key) {
            case Qt.Key_Up: window.step(-1); break;
            case Qt.Key_Down: window.step(1); break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (window.chosen !== "")
                    window.startEdit(window.chosen);
                else
                    window.newReminder();
                break;
            case Qt.Key_Backspace:
            case Qt.Key_Delete:
                window.deleteChosen();
                break;
            case Qt.Key_Escape:
                window.choose("");
                break;
            default:
                return;
            }
            event.accepted = true;
        }
    }

    Label {
        anchors.centerIn: flick
        visible: pane.window.flat.length === 0
        text: pane.window.searching ? "No Results" : "No Reminders"
        font.pixelSize: 17
        color: Look.faint
    }

    Flickable {
        id: flick
        y: Look.toolbar + Look.rowsTop
        width: parent.width
        height: parent.height - y
        contentHeight: Math.max(height, pane.window.flatHeight + 48)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        // A click on nothing: what was being typed is kept; else a new
        // reminder starts at the end.
        MouseArea {
            width: flick.width
            height: flick.contentHeight
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                const window = pane.window;
                if (mouse.button === Qt.RightButton) {
                    window.choose("");
                    pane.take();
                    blankMenu.open();
                } else if (window.editing !== "" || window.info !== "" || !window.canAdd) {
                    window.commitEdit();
                    window.choose("");
                    pane.take();
                } else {
                    window.choose("");
                    window.newReminder();
                }
            }
        }

        Repeater {
            model: pane.window.flat.filter(each => each.kind === "heading")
            Item {
                id: heading
                required property var modelData
                y: modelData.y
                width: flick.width
                height: modelData.height
                Label {
                    x: Look.sectionX
                    y: 7
                    width: parent.width - 2 * Look.sectionX
                    elide: Text.ElideRight
                    text: heading.modelData.title
                    font.pixelSize: 13
                    font.weight: 700
                    color: heading.modelData.color !== "" ? Look.shown(heading.modelData.color) : Look.second
                }
                Rectangle {
                    x: Look.sectionX
                    y: parent.height - 0.5
                    width: parent.width - 2 * Look.sectionX
                    height: 0.5
                    color: Look.divider
                }
            }
        }

        Repeater {
            model: pane.window.flat.filter(each => each.kind === "row")
            Item {
                id: row
                required property var modelData
                readonly property string key: modelData.key
                readonly property bool chosen: key === pane.window.chosen
                readonly property bool edited: key === pane.window.editing
                readonly property color tint: Look.shown(modelData.color)
                readonly property real end: width - Look.rowEnd - Look.rowButton
                readonly property string marks: Logic.priorityMarks(modelData.priority)

                y: modelData.y
                width: flick.width
                height: modelData.height
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.title

                Rectangle {
                    visible: row.chosen && !row.edited
                    x: 6
                    width: parent.width - 12
                    height: parent.height
                    radius: 8
                    color: pane.front ? Look.rowChosen : Look.rowChosenInactive
                }
                HoverHandler { id: hover }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        const window = pane.window;
                        if (mouse.button === Qt.RightButton) {
                            window.choose(row.key);
                            pane.take();
                            rowMenu.open();
                        } else if (mouse.x >= Look.rowTextX - 4 && mouse.x <= title.x + title.contentWidth + 14 && mouse.y <= Look.rowLineY + 2) {
                            window.startEdit(row.key);
                        } else {
                            window.choose(row.key);
                            pane.take();
                        }
                    }
                    onDoubleClicked: pane.window.startEdit(row.key)
                }

                // The round box: a ring; ticked, the list's color in it.
                Rectangle {
                    x: Look.boxX
                    y: Look.boxMid - Look.box / 2
                    width: Look.box
                    height: Look.box
                    radius: Look.box / 2
                    color: "transparent"
                    border.width: 1.5
                    border.color: row.modelData.completed ? row.tint : Look.ring
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: row.modelData.completed ? "Completed" : "Not completed"
                    Rectangle {
                        anchors.centerIn: parent
                        width: Look.box - 7
                        height: width
                        radius: width / 2
                        color: row.tint
                        visible: row.modelData.completed
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5
                        onClicked: pane.window.toggleDone(row.key)
                    }
                }

                Label {
                    id: bangs
                    visible: !row.edited && row.marks !== ""
                    x: Look.rowTextX
                    y: Look.rowTitleY
                    height: 18
                    verticalAlignment: Text.AlignVCenter
                    text: row.marks
                    font.weight: 700
                    color: row.tint
                }
                Label {
                    id: title
                    visible: !row.edited
                    x: Look.rowTextX + (row.marks !== "" ? bangs.implicitWidth + 4 : 0)
                    y: Look.rowTitleY
                    width: (row.modelData.flagged ? row.end - 22 : row.end) - x - 6
                    height: 18
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: row.modelData.title
                    color: row.modelData.completed ? Look.faint : Look.text
                }
                Label {
                    visible: !row.edited && row.modelData.note !== ""
                    x: Look.rowTextX
                    y: Look.rowLineY
                    width: row.end - x - 6
                    height: Look.rowLine
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: row.modelData.note
                    font.pixelSize: 12
                    color: row.modelData.completed ? Look.faint : Look.second
                }
                Label {
                    visible: row.modelData.info !== ""
                    x: Look.rowTextX
                    y: Look.rowLineY + (row.edited || row.modelData.note !== "" ? Look.rowLine : 0)
                    width: row.end - x - 6
                    height: Look.rowLine
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: row.modelData.info
                    font.pixelSize: 12
                    color: row.modelData.late ? Look.red : row.modelData.completed ? Look.faint : Look.second
                }
                Glyph {
                    visible: row.modelData.flagged
                    x: row.end - 20
                    y: Look.boxMid - 7
                    name: "flag"
                    size: 14
                    color: Look.orange
                }
                // What else there is to a reminder: its card.
                Item {
                    visible: hover.hovered || row.chosen || row.edited || pane.window.info === row.key
                    x: row.end
                    y: Look.boxMid - Look.rowButton / 2
                    width: Look.rowButton
                    height: Look.rowButton
                    Accessible.role: Accessible.Button
                    Accessible.name: "Info"
                    Glyph {
                        anchors.centerIn: parent
                        name: "info"
                        size: 20
                        color: row.tint
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            const window = pane.window;
                            const open = window.info === row.key;
                            window.choose(row.key);
                            if (!open)
                                window.showInfo();
                            else
                                window.info = "";
                        }
                    }
                }
            }
        }

        // The title being typed, and the notes under it.
        FocusScope {
            id: editor

            readonly property var entry: pane.window.rowOf(pane.window.editing)
            // Notes of several lines are the card's to change.
            property bool plainNotes: true

            function next() {
                const key = pane.window.commitEdit();
                if (key !== "")
                    pane.window.newReminder(key);
                else
                    pane.take();
            }
            function done() {
                pane.window.commitEdit();
                pane.take();
            }

            visible: false
            x: Look.rowTextX
            y: entry?.y ?? 0
            width: flick.width - Look.rowTextX - Look.rowEnd - Look.rowButton - 8
            height: entry?.height ?? 0
            // The keys went elsewhere in the window: what was typed is
            // kept. (Not when the whole window lost them: a menu is open.)
            onActiveFocusChanged: {
                if (!activeFocus && pane.window.active && pane.window.editing !== "")
                    pane.window.commitEdit();
            }

            TextInput {
                id: titleInput
                focus: true
                y: Look.rowTitleY
                width: parent.width
                height: 18
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Title"
                onTextEdited: pane.window.draft = text
                Keys.onReturnPressed: editor.next()
                Keys.onEnterPressed: editor.next()
                Keys.onEscapePressed: editor.done()
                Keys.onTabPressed: (event) => {
                    if (editor.plainNotes)
                        notesInput.forceActiveFocus();
                    else
                        event.accepted = true;
                }
                Keys.onDownPressed: if (editor.plainNotes) notesInput.forceActiveFocus()
            }
            TextInput {
                id: notesInput
                visible: editor.plainNotes
                y: Look.rowLineY
                width: parent.width
                height: Look.rowLine
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: Look.second
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Notes"
                onTextEdited: pane.window.draftNotes = text
                Keys.onReturnPressed: editor.next()
                Keys.onEnterPressed: editor.next()
                Keys.onEscapePressed: editor.done()
                Keys.onBacktabPressed: titleInput.forceActiveFocus()
                Keys.onUpPressed: titleInput.forceActiveFocus()
                Label {
                    visible: notesInput.text === ""
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: "Notes"
                    font.pixelSize: 12
                    color: Look.faint
                }
            }
            Label {
                visible: !editor.plainNotes
                y: Look.rowLineY
                width: parent.width
                height: Look.rowLine
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: editor.entry?.note ?? ""
                font.pixelSize: 12
                color: Look.second
            }

            Connections {
                target: pane.window
                function onEditingChanged() {
                    if (pane.window.editing === "") {
                        editor.visible = false;
                        return;
                    }
                    editor.plainNotes = !pane.window.draftNotes.includes("\n");
                    titleInput.text = pane.window.draft;
                    notesInput.text = editor.plainNotes ? pane.window.draftNotes : "";
                    editor.visible = true;
                    titleInput.forceActiveFocus();
                    titleInput.cursorPosition = titleInput.text.length;
                }
            }
        }
    }

    component Tick: Platform.MenuItem {
        checkable: true
    }
    Platform.Menu {
        id: blankMenu
        Platform.MenuItem { text: "New Reminder"; enabled: pane.window.canAdd; onTriggered: pane.window.newReminder() }
    }
    // What can be done with the chosen reminder.
    Platform.Menu {
        id: rowMenu
        readonly property var about: pane.window.chosenRow
        Platform.MenuItem {
            text: rowMenu.about?.completed ? "Mark as Incomplete" : "Mark as Completed"
            onTriggered: pane.window.toggleDone(pane.window.chosen)
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: "Due Date"
            Platform.MenuItem { text: "Today"; onTriggered: pane.window.postpone("today") }
            Platform.MenuItem { text: "Tomorrow"; onTriggered: pane.window.postpone("tomorrow") }
            Platform.MenuItem { text: "This Weekend"; onTriggered: pane.window.postpone("weekend") }
            Platform.MenuItem { text: "Next Week"; onTriggered: pane.window.postpone("nextWeek") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "None"; enabled: !!rowMenu.about?.due; onTriggered: pane.window.postpone("none") }
        }
        Tick { text: "Flag"; checked: !!rowMenu.about?.flagged; onTriggered: pane.window.toggleFlag(pane.window.chosen) }
        Platform.Menu {
            title: "Priority"
            Tick { text: "None"; checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "none"; onTriggered: pane.window.setPriority(pane.window.chosen, "none") }
            Platform.MenuSeparator {}
            Tick { text: "Low"; checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "low"; onTriggered: pane.window.setPriority(pane.window.chosen, "low") }
            Tick { text: "Medium"; checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "medium"; onTriggered: pane.window.setPriority(pane.window.chosen, "medium") }
            Tick { text: "High"; checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "high"; onTriggered: pane.window.setPriority(pane.window.chosen, "high") }
        }
        Platform.Menu {
            id: moveMenu
            title: "Move to List"
            Instantiator {
                model: pane.window.order
                delegate: Tick {
                    required property var modelData
                    text: modelData.name
                    checked: rowMenu.about?.list === modelData.id
                    onTriggered: pane.window.moveTo(pane.window.chosen, modelData.id)
                }
                onObjectAdded: (index, object) => moveMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => moveMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Show Info"; onTriggered: pane.window.showInfo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Delete"; onTriggered: pane.window.deleteChosen() }
    }
}
