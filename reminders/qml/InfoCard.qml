import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// What else there is to a reminder, on a card beside its row (from the
// row's info button, or File ▸ Show Info): its title and notes, its tags
// (words, a # before each or not), its flag, the day and the time it is
// due, its priority and its list. Each change
// is made as it is set; the words when the keys leave their field. A
// click anywhere else, or Escape, puts the card away. (Ours, in a Mac's
// manner: a Mac's own card could not be looked at.)
Item {
    id: card
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    // The list pane: it says where the row is.
    required property var rows
    readonly property string key: window.info
    readonly property var at: {
        window.revision;
        return key === "" ? null : window.find(key);
    }
    readonly property var reminder: at?.reminder ?? null
    // (Each asks again with every change: the reminder is changed in
    // place, so it is the same one before and after.)
    readonly property var due: {
        window.revision;
        return reminder?.due ?? null;
    }
    readonly property string repeat: {
        window.revision;
        return reminder?.repeat ?? "none";
    }
    readonly property string rule: {
        window.revision;
        return reminder?.rule ?? "";
    }
    readonly property bool weeklyRepeat: due !== null && (repeat === "weekly" || repeat === "weekdays" || repeat === "weekends"
        || (repeat === "custom" && rule.indexOf("FREQ=WEEKLY") >= 0))
    readonly property var weeklyDays: {
        window.revision;
        return Logic.weeklyDaysOf(reminder);
    }
    readonly property string early: {
        window.revision;
        return reminder?.early ?? "";
    }
    readonly property bool flagged: {
        window.revision;
        return reminder?.flagged ?? false;
    }
    readonly property string priority: {
        window.revision;
        return Logic.priorityName(reminder?.priority ?? 0);
    }
    // The reminder the fields were filled for.
    property string filled: ""

    visible: key !== "" && reminder !== null

    // (Asked of the window, not `reminder`: this runs as the key changes,
    // before what hangs on the key has.)
    function fill() {
        const there = key === "" ? null : window.find(key);
        titleField.text = there?.reminder.title ?? "";
        notesField.text = there?.reminder.notes ?? "";
        tagsField.text = Logic.tagText(there?.reminder.tags ?? []);
        urlField.text = there?.reminder.url ?? "";
    }
    // The keys to the tags (Edit ▸ Tags ▸ Add Tag…).
    function toTags() {
        if (visible) {
            tagsField.forceActiveFocus();
            tagsField.cursorPosition = tagsField.text.length;
        }
    }
    // The words typed are the reminder's (a title can't be none).
    function commit() {
        const there = filled === "" ? null : window.find(filled);
        if (there === null)
            return;
        const title = titleField.text.trim(), notes = notesField.text.trim(), tags = Logic.readTags(tagsField.text), url = urlField.text.trim();
        const had = there.reminder.tags;
        const sameTags = tags.length === had.length && tags.every((each, index) => each === had[index]);
        if (title !== "" && (title !== there.reminder.title || notes !== there.reminder.notes || !sameTags || url !== (there.reminder.url ?? ""))) {
            window.alter(filled, (reminder) => {
                reminder.title = title;
                reminder.notes = notes;
                reminder.tags = tags;
                reminder.url = url;
            });
        }
    }
    function close() {
        window.info = "";
        window.takeKeys();
    }
    onKeyChanged: {
        commit();
        filled = key;
        if (key !== "") {
            fill();
            box.forceActiveFocus();
        }
    }
    Connections {
        target: card.window
        // Changed from elsewhere (Undo, another program): shown as it is
        // now, unless being typed.
        function onRevisionChanged() {
            if (card.visible && !titleField.activeFocus && !notesField.activeFocus && !tagsField.activeFocus && !urlField.activeFocus)
                card.fill();
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: card.close()
        onWheel: (wheel) => wheel.accepted = true
    }

    Platform.Menu {
        id: infoEditMenu
        property var field: null
        onAboutToShow: card.window.menusOpen++
        onAboutToHide: card.window.menusOpen = Math.max(0, card.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: infoEditMenu.field !== null && infoEditMenu.field.selectedText.length > 0; onTriggered: if (infoEditMenu.field) infoEditMenu.field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: infoEditMenu.field !== null && infoEditMenu.field.selectedText.length > 0; onTriggered: if (infoEditMenu.field) infoEditMenu.field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: infoEditMenu.field !== null && infoEditMenu.field.canPaste; onTriggered: if (infoEditMenu.field) infoEditMenu.field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: infoEditMenu.field !== null && infoEditMenu.field.text.length > 0; onTriggered: if (infoEditMenu.field) infoEditMenu.field.selectAll() }
        Platform.MenuSeparator { visible: infoEditMenu.field === urlField && urlField.text.trim() !== "" }
        Platform.MenuItem {
            text: qsTr("Open URL")
            visible: infoEditMenu.field === urlField && urlField.text.trim() !== ""
            onTriggered: { card.commit(); App.openUrl(urlField.text); }
        }
    }

    FocusScope {
        id: box

        // Where the row's button is, down the card.
        readonly property real arrowY: card.rows.rowTop(card.key) + Look.boxMid - y
        readonly property bool arrowed: arrowY > 18 && arrowY < height - 18
        x: Theme.isRtl
            ? Math.min(card.width - width - 8, card.window.paneX + Look.rowEnd + Look.rowButton + 10)
            : Math.max(8, card.window.paneX + card.rows.width - Look.rowEnd - Look.rowButton - 10 - width)
        y: Math.max(Look.toolbar + 6, Math.min(card.height - height - 12, card.rows.rowTop(card.key) + Look.boxMid - 38))
        width: 300
        height: column.height + 26

        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } card.close(); }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                card.close();
                event.accepted = true;
            }
        }

        // The arrow, at the row's button.
        Rectangle {
            visible: box.arrowed
            anchors.right: parent.right
            anchors.rightMargin: -5
            y: box.arrowY - 6
            width: 12
            height: 12
            rotation: 45
            color: Look.cardFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : Look.rim
        }
        Rectangle {
            id: face
            anchors.fill: parent
            radius: 16
            color: Look.cardFill
            border.width: 1
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : Look.formRim
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.28
                shadowBlur: 1
                shadowVerticalOffset: 6
                blurMax: 40
            }
        }
        // (The arrow's foot, over the card's rim.)
        Rectangle {
            visible: box.arrowed
            anchors.right: parent.right
            y: box.arrowY - 7.5
            width: 1.5
            height: 15
            color: Look.cardFill
        }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: box.forceActiveFocus() }

        component Rule: Item {
            width: column.width
            height: 13
            Rectangle { y: 6; width: parent.width; height: 0.5; color: Look.divider }
        }
        component Name: Label {
            anchors.left: parent.left
            width: 68
            horizontalAlignment: Text.AlignRight
            font.pixelSize: 11
            color: Look.second
        }

        Column {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            y: 13
            spacing: 3

            Item {
                width: parent.width
                height: 20
                TextInput {
                    id: titleField
                    anchors.left: parent.left
                    width: parent.width - 28
                    height: parent.height
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 600
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Title")
                    // (A focus scope gives the keys straight back to its
                    // field unless the field lets go first.)
                    function done() {
                        focus = false;
                        box.forceActiveFocus();
                    }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                    onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; infoEditMenu.field = titleField; infoEditMenu.open(); }
                    }
                }
                Item {
                    anchors.right: parent.right
                    width: 22
                    height: 20
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Flag")
                    Glyph {
                        anchors.centerIn: parent
                        name: "flag"
                        size: 16
                        color: card.flagged ? Look.orange : Look.faint
                    }
                    MouseArea { anchors.fill: parent; onClicked: card.window.toggleFlag(card.key) }
                }
            }
            TextEdit {
                id: notesField
                width: parent.width
                horizontalAlignment: TextEdit.AlignLeft
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: Look.second
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Notes")
                onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; infoEditMenu.field = notesField; infoEditMenu.open(); }
                }
                Label {
                    visible: notesField.text === ""
                    anchors.left: parent.left
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Notes")
                    font.pixelSize: 12
                    color: Look.faint
                }
            }
            TextInput {
                id: tagsField
                width: parent.width
                height: 18
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: Look.tag
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Tags")
                function done() {
                    focus = false;
                    box.forceActiveFocus();
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; infoEditMenu.field = tagsField; infoEditMenu.open(); }
                }
                Label {
                    visible: tagsField.text === ""
                    anchors.left: parent.left
                    width: parent.width
                    height: parent.height
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("Add Tags")
                    font.pixelSize: 12
                    color: Look.faint
                }
            }
            Item {
                width: parent.width
                height: 18
                TextInput {
                    id: urlField
                    anchors.left: parent.left
                    width: parent.width - (text.trim() !== "" ? 22 : 0)
                    height: parent.height
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Theme.accent.bg
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("URL")
                    function done() {
                        focus = false;
                        box.forceActiveFocus();
                    }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } done(); }
                    onActiveFocusChanged: if (!activeFocus && card.window.active) card.commit()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; infoEditMenu.field = urlField; infoEditMenu.open(); }
                    }
                    Label {
                        visible: urlField.text === ""
                        anchors.left: parent.left
                        width: parent.width
                        height: parent.height
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        text: qsTr("Add URL")
                        font.pixelSize: 12
                        color: Look.faint
                    }
                }
                Rectangle {
                    visible: urlField.text.trim() !== ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    radius: 4.5
                    color: openLinkMa.containsMouse ? (Look.dark ? "#4a4948" : "#e5e5e5") : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: "↗"
                        font.pixelSize: 11
                        font.weight: 600
                        color: Theme.accent.bg
                    }
                    MouseArea {
                        id: openLinkMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: App.openUrl(urlField.text)
                    }
                }
            }
            Rule {}
            Item {
                width: parent.width
                height: 22
                Name { text: qsTr("remind me"); anchors.verticalCenter: parent.verticalCenter }
                PrefCheck {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    box: 14
                    size: 12
                    text: qsTr("On a Day")
                    checked: card.due !== null
                    onToggled: card.window.setDue(card.key, card.due !== null ? null : { date: Logic.dayOf(Date.now()), time: "" })
                }
                StepField {
                    visible: card.due !== null
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "date"
                    value: card.due?.date ?? ""
                    onEdited: (value) => card.window.setDue(card.key, { date: value, time: card.due?.time ?? "" })
                }
            }
            Item {
                width: parent.width
                height: 22
                PrefCheck {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    box: 14
                    size: 12
                    text: qsTr("At a Time")
                    checked: card.due !== null && card.due.time !== ""
                    onToggled: {
                        const now = Date.now();
                        // The coming hour, on the day it has (today with none).
                        const next = String(Math.min(23, new Date(now).getHours() + 1)).padStart(2, "0") + ":00";
                        if (card.due === null)
                            card.window.setDue(card.key, { date: Logic.dayOf(now), time: next });
                        else
                            card.window.setDue(card.key, { date: card.due.date, time: card.due.time !== "" ? "" : next });
                    }
                }
                StepField {
                    visible: card.due !== null && card.due.time !== ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "time"
                    value: card.due?.time ?? ""
                    onEdited: (value) => card.window.setDue(card.key, { date: card.due.date, time: value })
                }
            }
            Item {
                visible: card.due !== null
                width: parent.width
                height: 24
                Name { text: qsTr("repeat"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: {
                        const base = Logic.repeats.map(it => {
                            if (!it || it.text === undefined) return it;
                            let lbl = it.text;
                            switch (it.text) {
                            case "Never": lbl = qsTr("Never"); break;
                            case "Hourly": lbl = qsTr("Hourly"); break;
                            case "Daily": lbl = qsTr("Daily"); break;
                            case "Weekdays": lbl = qsTr("Weekdays"); break;
                            case "Weekends": lbl = qsTr("Weekends"); break;
                            case "Weekly": lbl = qsTr("Weekly"); break;
                            case "Biweekly": lbl = qsTr("Biweekly"); break;
                            case "Monthly": lbl = qsTr("Monthly"); break;
                            case "Every 3 Months": lbl = qsTr("Every 3 Months"); break;
                            case "Every 6 Months": lbl = qsTr("Every 6 Months"); break;
                            case "Yearly": lbl = qsTr("Yearly"); break;
                            }
                            return { text: lbl, value: it.value };
                        });
                        return card.repeat === "custom" ? base.concat([{}, { text: qsTr("Custom"), value: "custom" }]) : base;
                    }
                    current: card.repeat
                    onChosen: (value) => {
                        if (value !== "custom" && value !== card.repeat)
                            card.window.setRepeat(card.key, value);
                    }
                }
            }
            Item {
                visible: card.weeklyRepeat
                width: parent.width
                height: 26
                Name { text: qsTr("on"); anchors.verticalCenter: parent.verticalCenter }
                RepeatWeekdaysPickerBar {
                    objectName: "repeatWeekdaysPicker"
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.verticalCenter: parent.verticalCenter
                    width: 169
                    height: 23
                    embedded: true
                    matchNib: false
                    dark: Look.dark
                    selectedDays: card.weeklyDays
                    onDayToggled: (dayIndex) => card.window.toggleRepeatWeekday(card.key, dayIndex)
                }
            }
            Item {
                visible: card.due !== null
                width: parent.width
                height: 24
                Name { text: qsTr("early"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: Logic.earlyOptions.map(it => {
                        if (!it || it.text === undefined) return it;
                        let lbl = it.text;
                        switch (it.text) {
                        case "None": lbl = qsTr("None"); break;
                        case "5 minutes before": lbl = qsTr("5 minutes before"); break;
                        case "15 minutes before": lbl = qsTr("15 minutes before"); break;
                        case "30 minutes before": lbl = qsTr("30 minutes before"); break;
                        case "1 hour before": lbl = qsTr("1 hour before"); break;
                        case "2 hours before": lbl = qsTr("2 hours before"); break;
                        case "1 day before": lbl = qsTr("1 day before"); break;
                        case "2 days before": lbl = qsTr("2 days before"); break;
                        case "1 week before": lbl = qsTr("1 week before"); break;
                        case "1 month before": lbl = qsTr("1 month before"); break;
                        }
                        return { text: lbl, value: it.value };
                    })
                    current: card.early
                    onChosen: (value) => {
                        if (value !== card.early)
                            card.window.setEarly(card.key, value);
                    }
                }
            }
            Rule {}
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("priority"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: [{ text: qsTr("None"), value: "none" }, {}, { text: qsTr("Low"), value: "low" }, { text: qsTr("Medium"), value: "medium" }, { text: qsTr("High"), value: "high" }]
                    current: card.priority
                    onChosen: (value) => card.window.setPriority(card.key, value)
                }
            }
            Item {
                width: parent.width
                height: 24
                Name { text: qsTr("list"); anchors.verticalCenter: parent.verticalCenter }
                PrefPopup {
                    anchors.left: parent.left
                    anchors.leftMargin: 78
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    small: true
                    items: card.window.order.map(list => ({ text: list.name, value: list.id }))
                    current: card.at?.list.id ?? ""
                    onChosen: (value) => card.window.moveTo(card.key, value)
                }
            }
        }
    }
    FocusTrap {
        active: card.visible
        target: card
    }
}
