import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Reminders
import "reminders.mjs" as Logic

// Kanban Columns view (View ▸ as Columns, ⌥⌘2): displays each section (or
// time slot / list group) side-by-side in horizontally scrollable macOS 27.3
// columns with per-column quick add, inline title/notes editing, completion
// rings, flags, tags, URL pills, and "+ New Section" creation.
Item {
    id: columnsPane

    function localizeRepeatText(text) {
        const s = String(text ?? "");
        switch (s) {
        case "Never": return qsTr("Never");
        case "Hourly": return qsTr("Hourly");
        case "Daily": return qsTr("Daily");
        case "Weekdays": return qsTr("Weekdays");
        case "Weekends": return qsTr("Weekends");
        case "Weekly": return qsTr("Weekly");
        case "Biweekly": return qsTr("Biweekly");
        case "Monthly": return qsTr("Monthly");
        case "Every 3 Months": return qsTr("Every 3 Months");
        case "Every 6 Months": return qsTr("Every 6 Months");
        case "Yearly": return qsTr("Yearly");
        case "Monthly (Last Day)": return qsTr("Monthly (Last Day)");
        case "Custom": return qsTr("Custom");
        default: break;
        }
        const m = /^Every (\d+) (Hours|Days|Weeks|Months|Years)$/.exec(s);
        if (m) {
            if (m[2] === "Hours") return qsTr("Every %1 Hours").arg(m[1]);
            if (m[2] === "Days") return qsTr("Every %1 Days").arg(m[1]);
            if (m[2] === "Weeks") return qsTr("Every %1 Weeks").arg(m[1]);
            if (m[2] === "Months") return qsTr("Every %1 Months").arg(m[1]);
            return qsTr("Every %1 Years").arg(m[1]);
        }
        if (s.startsWith("Every ")) {
            const dayMap = {
                "Sun": qsTr("Sun"),
                "Mon": qsTr("Mon"),
                "Tue": qsTr("Tue"),
                "Wed": qsTr("Wed"),
                "Thu": qsTr("Thu"),
                "Fri": qsTr("Fri"),
                "Sat": qsTr("Sat"),
            };
            const localized = s.slice(6).split(", ").map(tok => dayMap[tok] ?? tok).join(", ");
            return qsTr("Every %1").arg(localized);
        }
        return s;
    }
    function localizeInfo(info) {
        const s = String(info ?? "");
        const idx = s.indexOf(", ↻ ");
        if (idx < 0) return s;
        return s.slice(0, idx + 4) + localizeRepeatText(s.slice(idx + 4));
    }

    required property var window
    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("%1 columns").arg(window.viewTitle ? qsTr(window.viewTitle) : qsTr("Reminders"))
    readonly property bool front: window.looksActive
    readonly property bool dragging: false
    readonly property real rowsTop: Look.toolbar + Look.rowsTop
    property var stableParts: []
    function syncStableParts() {
        if (!visible) {
            if (stableParts.length > 0)
                stableParts = [];
            return;
        }
        if (window && window.editing === "" && window.editingSection === "")
            stableParts = window.parts || [];
    }
    onVisibleChanged: syncStableParts()
    Connections {
        target: columnsPane.window
        function onPartsChanged() { columnsPane.syncStableParts(); }
        function onEditingChanged() { columnsPane.syncStableParts(); }
        function onEditingSectionChanged() { columnsPane.syncStableParts(); }
    }
    Component.onCompleted: syncStableParts()

    function take() {
        keys.forceActiveFocus();
    }
    function reveal(key) {
        if (!key || !window.parts)
            return;
        const colW = 268;
        for (let i = 0; i < window.parts.length; ++i) {
            const part = window.parts[i];
            if ((part.rows ?? []).some(r => r.key === key)) {
                const targetX = i * colW;
                if (targetX < boardFlick.contentX)
                    boardFlick.contentX = targetX;
                else if (targetX + 256 > boardFlick.contentX + boardFlick.width)
                    boardFlick.contentX = Math.max(0, targetX + 256 - boardFlick.width + 16);
                break;
            }
        }
    }
    function rowTop(key) {
        return rowsTop + 44;
    }

    Rectangle {
        anchors.fill: parent
        color: Look.pageFill
    }

    Label {
        anchors.left: parent.left
        anchors.leftMargin: Look.titleX
        anchors.right: viewToggle.left
        anchors.rightMargin: 12
        y: Look.toolbar
        height: Look.titleHeight
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: qsTr(columnsPane.window.viewTitle)
        font.pixelSize: Look.titleSize
        font.weight: 700
        color: Look.shown(columnsPane.window.viewColor)
        opacity: columnsPane.front ? 1 : 0.7
    }

    // Compact List / Columns switcher pill in the header
    Rectangle {
        id: viewToggle
        anchors.right: parent.right
        anchors.rightMargin: Look.titleX
        y: Look.toolbar + Math.round((Look.titleHeight - height) / 2)
        width: 124
        height: 24
        radius: 6
        color: Look.pill
        Row {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 2
            Repeater {
                model: [{ key: false, label: qsTr("List") }, { key: true, label: qsTr("Columns") }]
                Rectangle {
                    id: modePill
                    required property var modelData
                    readonly property bool active: Prefs.columnsView === modelData.key
                    width: 59
                    height: 20
                    radius: 4
                    color: active ? (Look.dark ? "#545352" : "#ffffff") : "transparent"
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: qsTr("%1 view").arg(modelData.label)
                    Accessible.checked: active
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            Prefs.columnsView = modePill.modelData.key;
                            event.accepted = true;
                        }
                    }
                    Rectangle {
                        visible: modePill.activeFocus && modePill.focusReason === Qt.TabFocusReason
                        anchors.fill: parent; anchors.margins: -2
                        radius: 6; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                    }
                    Label {
                        anchors.centerIn: parent
                        text: modePill.modelData.label
                        font.pixelSize: 11
                        font.weight: modePill.active ? 600 : 500
                        color: modePill.active ? Look.text : Look.second
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Prefs.columnsView = modePill.modelData.key
                    }
                }
            }
        }
    }

    Item {
        id: keys
        Keys.onPressed: (event) => {
            if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
                return;
            const win = columnsPane.window;
            const extend = (event.modifiers & Qt.ShiftModifier) !== 0;
            switch (event.key) {
            case Qt.Key_Up: win.step(-1, extend); break;
            case Qt.Key_Down: win.step(1, extend); break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (win.chosen !== "")
                    win.startEdit(win.chosen);
                else
                    win.newReminder();
                break;
            case Qt.Key_Backspace:
            case Qt.Key_Delete:
                if (win.chosen !== "")
                    win.deleteChosen();
                break;
            case Qt.Key_Escape:
                win.choose("");
                break;
            default:
                return;
            }
            event.accepted = true;
        }
    }

    Flickable {
        id: boardFlick
        anchors.left: parent.left
        anchors.right: parent.right
        y: Look.toolbar + Look.rowsTop
        height: parent.height - y
        contentWidth: boardRow.width + 32
        contentHeight: height
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Row {
            id: boardRow
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 0
            height: boardFlick.height - 14
            spacing: 12

            Repeater {
                model: columnsPane.stableParts
                delegate: Rectangle {
                    id: colBox
                    required property var modelData
                    required property int index
                    readonly property string secId: modelData.sectionId ?? ""
                    readonly property string colTitle: modelData.title !== ""
                        ? (secId !== "" ? modelData.title : qsTr(modelData.title))
                        : (columnsPane.window.parts.length > 1 ? qsTr("Others") : qsTr(columnsPane.window.viewTitle))
                    readonly property var colRows: modelData.rows ?? []
                    readonly property bool renamingThis: secId !== "" && columnsPane.window.editingSection === secId

                    width: 256
                    height: boardRow.height
                    radius: 12
                    color: Look.dark ? "#252423" : "#f7f6f5"
                    border.width: 0.5
                    border.color: Look.hairline

                    // Column header
                    Item {
                        id: colHeader
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        y: 8
                        height: 28

                        TextInput {
                            id: secRenameInput
                            visible: colBox.renamingThis
                            anchors.left: parent.left
                            anchors.right: colCount.left
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.weight: 700
                            color: Look.text
                            selectionColor: Look.selection
                            selectByMouse: true
                            clip: true
                            text: colBox.colTitle
                            onVisibleChanged: {
                                if (visible) {
                                    text = colBox.colTitle;
                                    forceActiveFocus();
                                    selectAll();
                                }
                            }
                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } columnsPane.window.renameSection(colBox.secId, text); }
                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } columnsPane.window.renameSection(colBox.secId, text); }
                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } columnsPane.window.editingSection = ""; }
                            onActiveFocusChanged: if (!activeFocus && visible) columnsPane.window.renameSection(colBox.secId, text)
                        }

                        Label {
                            visible: !colBox.renamingThis
                            anchors.left: parent.left
                            anchors.right: colCount.left
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: colBox.colTitle
                            font.pixelSize: 13
                            font.weight: 700
                            color: colBox.modelData.color ? Look.shown(colBox.modelData.color) : Look.text
                            MouseArea {
                                anchors.fill: parent
                                enabled: colBox.secId !== ""
                                onDoubleClicked: columnsPane.window.editingSection = colBox.secId
                            }
                        }

                        Label {
                            id: colCount
                            anchors.right: colAddBtn.visible ? colAddBtn.left : parent.right
                            anchors.rightMargin: colAddBtn.visible ? 6 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            text: String(colBox.colRows.length)
                            font.pixelSize: 12
                            font.weight: 600
                            color: Look.second
                        }

                        Rectangle {
                            id: colAddBtn
                            visible: columnsPane.window.canAdd
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 22
                            height: 22
                            radius: 6
                            color: colAddMouse.containsMouse ? Look.pressed : "transparent"
                            Glyph {
                                anchors.centerIn: parent
                                name: "plus"
                                size: 12
                                color: Look.second
                            }
                            MouseArea {
                                id: colAddMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: columnsPane.window.newReminder("", colBox.secId)
                            }
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        y: 38
                        height: 0.5
                        color: Look.hairline
                    }

                    // Cards list inside this column
                    Flickable {
                        id: colFlick
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        y: 44
                        height: parent.height - y - (colFooter.visible ? 36 : 8)
                        contentWidth: width
                        contentHeight: cardsCol.height + 4
                        boundsBehavior: Flickable.StopAtBounds
                        clip: true

                        Column {
                            id: cardsCol
                            width: colFlick.width
                            spacing: 6

                            Repeater {
                                model: colBox.colRows
                                delegate: Rectangle {
                                    id: cardItem
                                    required property var modelData
                                    readonly property bool selected: columnsPane.window.picked.includes(modelData.key)
                                    readonly property bool editingThis: columnsPane.window.editing === modelData.key
                                    readonly property color ringColor: modelData.color ? Look.shown(modelData.color) : Look.shown(columnsPane.window.viewColor)
                                    readonly property string bangs: modelData.priority === 1 ? "!!! " : modelData.priority === 5 ? "!! " : modelData.priority === 9 ? "! " : ""

                                    anchors.left: parent.left
                                    anchors.leftMargin: modelData.depth > 0 ? 12 : 0
                                    anchors.right: parent.right
                                    height: cardBody.height + 16
                                    radius: 8
                                    color: selected
                                        ? (columnsPane.front ? Look.rowChosen : Look.rowChosenInactive)
                                        : (Look.dark ? "#2f2e2d" : "#ffffff")
                                    border.width: 0.5
                                    border.color: selected ? Look.focusRing : Look.rim

                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.RightButton) {
                                                if (!columnsPane.window.picked.includes(cardItem.modelData.key))
                                                    columnsPane.window.choose(cardItem.modelData.key);
                                                cardMenu.open();
                                                return;
                                            }
                                            if (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
                                                columnsPane.window.pick(cardItem.modelData.key, "toggle");
                                            else if (mouse.modifiers & Qt.ShiftModifier)
                                                columnsPane.window.pick(cardItem.modelData.key, "range");
                                            else
                                                columnsPane.window.choose(cardItem.modelData.key);
                                            columnsPane.take();
                                        }
                                        onDoubleClicked: columnsPane.window.startEdit(cardItem.modelData.key)
                                    }

                                    Platform.Menu {
                                        id: cardMenu
                                        onAboutToShow: columnsPane.window.menusOpen += 1
                                        onAboutToHide: columnsPane.window.menusOpen = Math.max(0, columnsPane.window.menusOpen - 1)
                                        Platform.MenuItem {
                                            text: cardItem.modelData.completed ? qsTr("Mark as Incomplete") : qsTr("Mark as Completed")
                                            onTriggered: columnsPane.window.toggleDone(cardItem.modelData.key)
                                        }
                                        Platform.MenuItem {
                                            text: qsTr("Show Info")
                                            onTriggered: columnsPane.window.showInfo()
                                        }
                                        Platform.MenuItem {
                                            text: cardItem.modelData.flagged ? qsTr("Unflag") : qsTr("Flag")
                                            onTriggered: columnsPane.window.toggleFlag(cardItem.modelData.key)
                                        }
                                        Platform.Menu {
                                            id: moveSecMenu
                                            title: qsTr("Move to Section")
                                            visible: columnsPane.window.currentList !== null && (columnsPane.window.currentList.sections ?? []).length > 0
                                            Platform.MenuItem {
                                                text: qsTr("None")
                                                onTriggered: columnsPane.window.moveToSection("")
                                            }
                                            Instantiator {
                                                model: columnsPane.window.currentList ? (columnsPane.window.currentList.sections ?? []) : []
                                                delegate: Platform.MenuItem {
                                                    required property var modelData
                                                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                                                    onTriggered: columnsPane.window.moveToSection(modelData.id)
                                                }
                                                onObjectAdded: (idx, obj) => moveSecMenu.insertItem(idx + 1, obj)
                                                onObjectRemoved: (idx, obj) => moveSecMenu.removeItem(obj)
                                            }
                                        }
                                        Platform.MenuSeparator {}
                                        Platform.MenuItem {
                                            text: qsTr("Delete")
                                            onTriggered: columnsPane.window.deleteChosen()
                                        }
                                    }

                                    // Completion circle
                                    Rectangle {
                                        id: checkRing
                                        anchors.left: parent.left
                                        anchors.leftMargin: 8
                                        y: 9
                                        width: 18
                                        height: 18
                                        radius: 9
                                        color: cardItem.modelData.completed ? cardItem.ringColor : "transparent"
                                        border.width: 1.5
                                        border.color: cardItem.modelData.completed ? cardItem.ringColor : Look.ring

                                        Glyph {
                                            visible: cardItem.modelData.completed
                                            anchors.centerIn: parent
                                            name: "check"
                                            size: 11
                                            color: "#ffffff"
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            anchors.margins: -3
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: columnsPane.window.toggleDone(cardItem.modelData.key)
                                        }
                                    }

                                    // Card content column
                                    Column {
                                        id: cardBody
                                        anchors.left: parent.left
                                        anchors.leftMargin: 32
                                        anchors.right: parent.right
                                        anchors.rightMargin: 26
                                        y: 8
                                        spacing: 3

                                        // Static title or inline editor
                                        Label {
                                            visible: !cardItem.editingThis
                                            width: parent.width
                                            wrapMode: Text.Wrap
                                            text: (cardItem.bangs || "") + (cardItem.modelData.title || "")
                                            font.pixelSize: 13
                                            font.strikeout: cardItem.modelData.completed
                                            color: cardItem.modelData.completed ? Look.second : Look.text
                                        }

                                        TextInput {
                                            id: cardTitleEdit
                                            visible: cardItem.editingThis
                                            width: parent.width
                                            font.family: Theme.uiFont
                                            font.pixelSize: 13
                                            color: Look.text
                                            selectionColor: Look.selection
                                            selectByMouse: true
                                            clip: true
                                            text: columnsPane.window.draft
                                            onTextEdited: { columnsPane.window.draft = text; columnsPane.window.editSaveFailed = false; }
                                            onVisibleChanged: {
                                                if (visible) {
                                                    text = columnsPane.window.draft;
                                                    forceActiveFocus();
                                                    cursorPosition = text.length;
                                                }
                                            }
                                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                                const key = columnsPane.window.commitEdit();
                                                if (!columnsPane.window.editSaveFailed && key !== "")
                                                    columnsPane.window.newReminder(key, colBox.secId);
                                            }
                                            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                                const key = columnsPane.window.commitEdit();
                                                if (!columnsPane.window.editSaveFailed && key !== "")
                                                    columnsPane.window.newReminder(key, colBox.secId);
                                            }
                                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                                columnsPane.window.commitEdit();
                                                if (columnsPane.window.editSaveFailed)
                                                    columnsPane.window.askDiscardEditChanges(() => columnsPane.take());
                                                else
                                                    columnsPane.take();
                                            }
                                        }

                                        TextInput {
                                            visible: cardItem.editingThis
                                            width: parent.width
                                            font.family: Theme.uiFont
                                            font.pixelSize: 11
                                            color: Look.second
                                            selectionColor: Look.selection
                                            selectByMouse: true
                                            clip: true
                                            text: columnsPane.window.draftNotes
                                            onTextEdited: { columnsPane.window.draftNotes = text; columnsPane.window.editSaveFailed = false; }
                                            Label {
                                                visible: parent.text === ""
                                                text: qsTr("Notes")
                                                font.pixelSize: 11
                                                color: Look.faint
                                            }
                                            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                                columnsPane.window.commitEdit();
                                                if (!columnsPane.window.editSaveFailed)
                                                    columnsPane.take();
                                            }
                                            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                                                columnsPane.window.commitEdit();
                                                if (columnsPane.window.editSaveFailed)
                                                    columnsPane.window.askDiscardEditChanges(() => columnsPane.take());
                                                else
                                                    columnsPane.take();
                                            }
                                        }

                                        Label {
                                            visible: !cardItem.editingThis && cardItem.modelData.note !== ""
                                            width: parent.width
                                            wrapMode: Text.Wrap
                                            maximumLineCount: 2
                                            elide: Text.ElideRight
                                            text: cardItem.modelData.note
                                            font.pixelSize: 11
                                            color: Look.second
                                        }

                                        Flow {
                                            visible: cardItem.modelData.info !== "" || cardItem.modelData.tags !== "" || cardItem.modelData.url !== ""
                                            width: parent.width
                                            spacing: 5

                                            Label {
                                                visible: cardItem.modelData.info !== ""
                                                text: columnsPane.localizeInfo(cardItem.modelData.info)
                                                font.pixelSize: 11
                                                color: cardItem.modelData.late ? Look.red : Look.second
                                            }
                                            Rectangle {
                                                visible: cardItem.modelData.url !== ""
                                                width: Math.min(parent.width, urlLbl.implicitWidth + 10)
                                                height: 16
                                                radius: 4
                                                color: Look.pill
                                                Label {
                                                    id: urlLbl
                                                    anchors.centerIn: parent
                                                    width: Math.min(implicitWidth, parent.width - 8)
                                                    elide: Text.ElideRight
                                                    text: cardItem.modelData.url.replace(/^https?:\/\//i, "")
                                                    font.pixelSize: 10
                                                    color: Look.shown(Logic.blue)
                                                }
                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: App.openUrl(cardItem.modelData.url)
                                                }
                                            }
                                            Label {
                                                visible: cardItem.modelData.tags !== ""
                                                text: cardItem.modelData.tags
                                                font.pixelSize: 11
                                                color: Look.tag
                                            }
                                        }
                                    }

                                    // Flag / info icons on the right edge
                                    Column {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 6
                                        y: 8
                                        spacing: 4

                                        Glyph {
                                            visible: cardItem.modelData.flagged
                                            name: "flag"
                                            size: 12
                                            color: Look.orange
                                            MouseArea {
                                                anchors.fill: parent
                                                anchors.margins: -3
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: columnsPane.window.toggleFlag(cardItem.modelData.key)
                                            }
                                        }
                                        Glyph {
                                            visible: cardItem.selected
                                            name: "info"
                                            size: 13
                                            color: Look.shown(Logic.blue)
                                            MouseArea {
                                                anchors.fill: parent
                                                anchors.margins: -3
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    columnsPane.window.choose(cardItem.modelData.key);
                                                    columnsPane.window.showInfo();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Bottom quick-add row per column
                    Item {
                        id: colFooter
                        visible: columnsPane.window.canAdd
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 8
                        height: 24

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: footerMouse.containsMouse ? Look.pressed : "transparent"
                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 5
                                Glyph {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "plus"
                                    size: 11
                                    color: Look.second
                                }
                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: qsTr("New Reminder")
                                    font.pixelSize: 12
                                    color: Look.second
                                }
                            }
                            MouseArea {
                                id: footerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: columnsPane.window.newReminder("", colBox.secId)
                            }
                        }
                    }
                }
            }

            // Ghost "+ New Section" column at the right end of a user list
            Rectangle {
                visible: columnsPane.window.currentList !== null
                width: 220
                height: 44
                radius: 12
                color: newSecMouse.containsMouse
                    ? (Look.dark ? "#2e2d2c" : "#efefee")
                    : (Look.dark ? "#222120" : "#f9f8f7")
                border.width: 0.5
                border.color: Look.hairline

                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "plus"
                        size: 12
                        color: Look.second
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("New Section")
                        font.pixelSize: 13
                        font.weight: 600
                        color: Look.second
                    }
                }
                MouseArea {
                    id: newSecMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: columnsPane.window.newSection()
                }
            }
        }
    }
}
