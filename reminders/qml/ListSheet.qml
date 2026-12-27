import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// A list's name and color, on a card over the dimmed window: for a new
// list (Add List) and for one there is (Show List Info). Return keeps
// what it says, Escape leaves the list as it was. (Ours, in a Mac's
// manner; a Mac's also offers a glyph for the list.)
Rectangle {
    id: sheet
    objectName: "remListSheet"

    required property var window
    // The list it is about; none: one to be made.
    property string about: ""
    property string tint: Logic.blue
    property bool smartMode: false
    property string editingSmartId: ""
    property string matchMode: "all"
    property string dateFilter: "any"
    property string priorityFilter: "any"
    property bool flaggedOnly: false

    readonly property var dateChoices: [
        { key: "any", label: "Any Date" },
        { key: "today", label: "Today" },
        { key: "scheduled", label: "Scheduled" },
        { key: "overdue", label: "Overdue" },
        { key: "noDate", label: "No Date" },
    ]
    readonly property var priorityChoices: [
        { key: "any", label: "Any Priority" },
        { key: "high", label: "High" },
        { key: "medium", label: "Medium" },
        { key: "low", label: "Low" },
        { key: "none", label: "None" },
    ]
    function labelOf(list, key) {
        const hit = list.find(e => e.key === key);
        return hit ? hit.label : list[0].label;
    }
    function cycleChoice(list, current) {
        const i = list.findIndex(e => e.key === current);
        return list[(i + 1) % list.length].key;
    }

    function make() {
        about = "";
        editingSmartId = "";
        smartMode = false;
        tint = Logic.blue;
        matchMode = "all";
        dateFilter = "any";
        priorityFilter = "any";
        flaggedOnly = false;
        name.text = "New List";
        tagsField.text = "";
        textField.text = "";
        open();
    }
    function makeSmart() {
        make();
        smartMode = true;
        name.text = "New Smart List";
        open();
    }
    function makeSmartFromTags(tagList) {
        const clean = Logic.cleanTags(Array.isArray(tagList) ? tagList : [tagList]);
        make();
        smartMode = true;
        name.text = clean.length > 0 ? clean.map(t => t.charAt(0).toUpperCase() + t.slice(1)).join(" & ") : "New Smart List";
        tagsField.text = clean.map(t => "#" + t).join(" ");
        open();
    }
    function edit(id) {
        const list = window.listOf(id);
        if (list === null)
            return;
        about = id;
        editingSmartId = "";
        smartMode = false;
        tint = list.color;
        name.text = list.name;
        tagsField.text = "";
        textField.text = "";
        open();
    }
    function editSmart(def) {
        if (!def) return;
        about = "";
        editingSmartId = def.id;
        smartMode = true;
        tint = def.color || Logic.blue;
        matchMode = def.matchMode === "any" ? "any" : "all";
        dateFilter = def.dateFilter || "any";
        priorityFilter = def.priority || "any";
        flaggedOnly = Boolean(def.flaggedOnly);
        name.text = def.name || "Smart List";
        tagsField.text = (def.tags ?? []).map(t => "#" + t).join(" ");
        textField.text = def.text || "";
        open();
    }
    function open() {
        smartFilterPane.menuOpen = false;
        visible = true;
        name.forceActiveFocus();
        name.selectAll();
    }
    function finish(keep) {
        if (!visible)
            return;
        visible = false;
        const wanted = name.text.trim();
        if (keep && wanted !== "") {
            if (smartMode) {
                const spec = {
                    name: wanted,
                    color: tint,
                    matchMode: matchMode,
                    tags: Logic.readTags(tagsField.text),
                    dateFilter: dateFilter,
                    priority: priorityFilter,
                    flaggedOnly: flaggedOnly,
                    text: textField.text.trim(),
                };
                if (editingSmartId !== "")
                    window.updateCustomSmartList(editingSmartId, spec);
                else
                    window.addCustomSmartList(spec);
            } else if (about === "") {
                window.addList(wanted, tint);
            } else {
                window.updateList(about, wanted, tint);
            }
        }
        window.takeKeys();
    }

    visible: false
    radius: window.corner
    color: Look.dim
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: sheet.smartMode ? 464 : 420
        height: sheet.smartMode ? 378 : (sheet.about === "" ? 204 : 176)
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
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onEscapePressed: {
            if (smartFilterPane.menuOpen)
                smartFilterPane.menuOpen = false;
            else
                sheet.finish(false);
        }
        Keys.onReturnPressed: sheet.finish(true)
        Keys.onEnterPressed: sheet.finish(true)

        Label {
            x: 22
            y: 18
            width: parent.width - 44
            elide: Text.ElideRight
            text: sheet.editingSmartId !== "" ? "Edit Smart List"
                : sheet.smartMode ? "New Smart List"
                : sheet.about === "" ? "New List" : "“" + (sheet.window.listOf(sheet.about)?.name ?? "") + "” Info"
            style: Theme.text.headline
        }
        Label {
            x: 84 - width
            y: 59 - height / 2
            text: "Name:"
        }
        Rectangle {
            id: nameBox
            x: 92
            y: 47
            width: parent.width - x - 22
            height: 24
            radius: 6
            color: Look.field
            border.width: 1
            border.color: name.activeFocus ? "transparent" : Look.fieldRim
            Rectangle {
                visible: name.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: nameBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextInput {
                id: name
                x: 7
                width: parent.width - 14
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Name"
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            name.forceActiveFocus();
                            remNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: remNameCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: "Undo"; enabled: name.canUndo; onTriggered: name.undo() }
                    Platform.MenuItem { text: "Redo"; enabled: name.canRedo; onTriggered: name.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Cut"; enabled: name.selectedText.length > 0; onTriggered: name.cut() }
                    Platform.MenuItem { text: "Copy"; enabled: name.selectedText.length > 0; onTriggered: name.copy() }
                    Platform.MenuItem { text: "Paste"; enabled: name.canPaste; onTriggered: name.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: "Select All"; enabled: name.text.length > 0; onTriggered: name.selectAll() }
                }
            }
        }
        Label {
            x: 84 - width
            y: 96 - height / 2
            text: "Color:"
        }
        Row {
            x: 92
            y: 85
            spacing: 4
            Repeater {
                model: Logic.colors
                Item {
                    id: dot
                    required property var modelData
                    readonly property bool chosen: modelData.value === sheet.tint
                    width: 22
                    height: 22
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: chosen
                    // The chosen one stands in a ring of its color.
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: "transparent"
                        border.width: 2
                        border.color: Look.shown(dot.modelData.value)
                        visible: dot.chosen
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: dot.chosen ? 14 : 18
                        height: width
                        radius: width / 2
                        color: Look.shown(dot.modelData.value)
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.tint = dot.modelData.value }
                }
            }
        }
        // "Make into Smart List" toggle (shown when creating a new list).
        Row {
            visible: sheet.about === "" && sheet.editingSmartId === ""
            x: 92
            y: 118
            spacing: 7
            Rectangle {
                width: 16; height: 16; radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: sheet.smartMode ? Theme.accent.bg : Look.field
                border.width: sheet.smartMode ? 0 : 1
                border.color: Look.fieldRim
                Glyph { visible: sheet.smartMode; anchors.centerIn: parent; name: "check"; size: 11; color: "#ffffff" }
            }
            Label { anchors.verticalCenter: parent.verticalCenter; text: "Make into Smart List" }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: sheet.smartMode = !sheet.smartMode
            }
        }
        // Smart List filter rules section
        Column {
            visible: sheet.smartMode
            x: 22
            y: sheet.editingSmartId !== "" ? 120 : 146
            width: parent.width - 44
            spacing: 10

            SmartListFilterPane {
                id: smartFilterPane
                objectName: "smartListFilterPane"
                embedded: true
                dark: Theme.dark
                width: parent.width
                height: 36
                z: 10
                matchIndex: sheet.matchMode === "any" ? 1 : 0
                onMatchModeChanged: (mode) => sheet.matchMode = mode
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Tags:" }
                Rectangle {
                    width: parent.width - 70; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: tagsField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: tagsField
                        objectName: "remListTagsInput"
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                        verticalAlignment: Text.AlignVCenter; clip: true
                        font.family: Theme.uiFont; font.pixelSize: 13; color: Look.text
                        selectionColor: Look.selection; selectedTextColor: Look.text; selectByMouse: true
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    tagsField.forceActiveFocus();
                                    tagsCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: tagsCtxMenu
                            onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                            onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                            Platform.MenuItem { text: "Undo"; enabled: tagsField.canUndo; onTriggered: tagsField.undo() }
                            Platform.MenuItem { text: "Redo"; enabled: tagsField.canRedo; onTriggered: tagsField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Cut"; enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.cut() }
                            Platform.MenuItem { text: "Copy"; enabled: tagsField.selectedText.length > 0; onTriggered: tagsField.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: tagsField.canPaste; onTriggered: tagsField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: tagsField.text.length > 0; onTriggered: tagsField.selectAll() }
                        }
                    }
                    Label { visible: tagsField.text === ""; x: 7; anchors.verticalCenter: parent.verticalCenter; text: "#work #urgent"; color: Look.second; opacity: 0.6 }
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Date:" }
                Rectangle {
                    width: 132; height: 24; radius: 6
                    color: Look.pill; border.width: 0.5; border.color: Look.fieldRim
                    Label { anchors.centerIn: parent; text: sheet.labelOf(sheet.dateChoices, sheet.dateFilter) }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.dateFilter = sheet.cycleChoice(sheet.dateChoices, sheet.dateFilter) }
                }
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Priority:" }
                Rectangle {
                    width: 108; height: 24; radius: 6
                    color: Look.pill; border.width: 0.5; border.color: Look.fieldRim
                    Label { anchors.centerIn: parent; text: sheet.labelOf(sheet.priorityChoices, sheet.priorityFilter) }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.priorityFilter = sheet.cycleChoice(sheet.priorityChoices, sheet.priorityFilter) }
                }
            }
            Row {
                width: parent.width; spacing: 8
                Label { width: 62; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Keyword:" }
                Rectangle {
                    width: parent.width - 156; height: 24; radius: 6
                    color: Look.field; border.width: 1; border.color: textField.activeFocus ? Theme.accent.bg : Look.fieldRim
                    TextInput {
                        id: textField
                        anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                        verticalAlignment: Text.AlignVCenter; clip: true
                        font.family: Theme.uiFont; font.pixelSize: 13; color: Look.text
                        selectionColor: Look.selection; selectedTextColor: Look.text; selectByMouse: true
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    textField.forceActiveFocus();
                                    kwCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: kwCtxMenu
                            onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                            onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                            Platform.MenuItem { text: "Undo"; enabled: textField.canUndo; onTriggered: textField.undo() }
                            Platform.MenuItem { text: "Redo"; enabled: textField.canRedo; onTriggered: textField.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Cut"; enabled: textField.selectedText.length > 0; onTriggered: textField.cut() }
                            Platform.MenuItem { text: "Copy"; enabled: textField.selectedText.length > 0; onTriggered: textField.copy() }
                            Platform.MenuItem { text: "Paste"; enabled: textField.canPaste; onTriggered: textField.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: "Select All"; enabled: textField.text.length > 0; onTriggered: textField.selectAll() }
                        }
                    }
                    Label { visible: textField.text === ""; x: 7; anchors.verticalCenter: parent.verticalCenter; text: "Optional text"; color: Look.second; opacity: 0.6 }
                }
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: flaggedRow.implicitWidth
                    height: 24
                    Row {
                        id: flaggedRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Rectangle {
                            width: 15; height: 15; radius: 3.5; anchors.verticalCenter: parent.verticalCenter
                            color: sheet.flaggedOnly ? "#ff9500" : Look.field
                            border.width: sheet.flaggedOnly ? 0 : 1; border.color: Look.fieldRim
                            Glyph { visible: sheet.flaggedOnly; anchors.centerIn: parent; name: "check"; size: 10; color: "#ffffff" }
                        }
                        Label { anchors.verticalCenter: parent.verticalCenter; text: "Flagged" }
                    }
                    MouseArea { objectName: "remListFlaggedCheck"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.flaggedOnly = !sheet.flaggedOnly }
                }
            }
        }
        Row {
            x: parent.width - width - 22
            y: parent.height - 24 - 20
            spacing: 10
            PushButton { objectName: "remListCancelBtn"; text: "Cancel"; implicitWidth: 72; onClicked: sheet.finish(false) }
            PushButton { objectName: "remListOkBtn"; text: "OK"; implicitWidth: 72; primary: true; onClicked: sheet.finish(true) }
        }
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: {
            if (smartFilterPane.menuOpen)
                smartFilterPane.menuOpen = false;
            else
                sheet.finish(false);
        }
    }

}
