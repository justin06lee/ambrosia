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
// again with every change), with the notes under it. A click with Command
// chooses one more, with Shift all from the last to here. A subtask
// stands in under its parent, which has a button at its end that puts
// them away. Rows drag: between two (a line says where: the list's order,
// which is its file's), onto one (under it), onto a list in the sidebar.
Item {
    id: pane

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
    function localizeHeading(title) {
        const s = String(title ?? "");
        if (s.startsWith("Rest of "))
            return qsTr("Rest of %1").arg(qsTr(s.slice(8)));
        return qsTr(s);
    }

    required property var window
    readonly property bool front: window.looksActive
    property var stableHeadings: []
    property var allRows: []
    // Quantize scroll bucket by 200 px so smooth scrolling reuses instantiated delegates.
    readonly property int viewBucket: Math.floor(Math.max(0, flick.contentY) / 200)
    readonly property var visibleRows: {
        const rows = allRows;
        const n = rows.length;
        if (n <= 80)
            return rows;
        const top = Math.max(0, viewBucket * 200 - 360);
        const bot = (viewBucket + 1) * 200 + Math.max(600, flick.height) + 360;
        let lo = 0, hi = n;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (rows[mid].y + rows[mid].height < top)
                lo = mid + 1;
            else
                hi = mid;
        }
        const first = lo;
        lo = first;
        hi = n;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (rows[mid].y <= bot)
                lo = mid + 1;
            else
                hi = mid;
        }
        const out = rows.slice(first, lo);
        // Always include the actively edited or dragged row if scrolled offscreen.
        const editKey = window ? window.editing : "";
        if (editKey !== "" && !out.some(r => r.key === editKey)) {
            const hit = rows.find(r => r.key === editKey);
            if (hit)
                out.push(hit);
        }
        return out;
    }
    function syncStableHeadings() {
        const flat = window ? (window.flat || []) : [];
        allRows = flat.filter(each => each.kind === "row");
        if (window && window.editingSection === "")
            stableHeadings = flat.filter(each => each.kind === "heading");
    }
    Connections {
        target: pane.window
        function onFlatChanged() { pane.syncStableHeadings(); }
        function onEditingSectionChanged() { pane.syncStableHeadings(); }
    }
    Component.onCompleted: syncStableHeadings()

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

    // ---- dragging rows ----

    // The rows carried (keys, in the order shown), where the pointer is
    // down this pane, and where they would land: { kind: "gap" (y, inset),
    // "onto" (key) or "list", list, parent, before }; null: nowhere.
    property bool dragging: false
    property var dragKeys: []
    property real dragX: 0
    property real dragY: 0
    property var drop: null
    // The press now ending carried rows: its click is none.
    property bool dragged: false

    function startDrag(key) {
        const window = pane.window;
        if (!window.picked.includes(key))
            window.choose(key);
        const keys = window.targets.slice();
        if (keys.length === 0)
            return;
        dragKeys = keys;
        dragged = true;
        dragging = true;
        window.dragging = true;
    }
    // Native Wayland/X11 drag carrier when dragging rows outside the Reminders window.
    Item {
        id: externalDrag
        width: 1; height: 1
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.CopyAction
        Drag.mimeData: ({ "text/plain": "" })
        Drag.onDragFinished: Drag.active = false
    }

    function dragTo(x, y) {
        dragX = x;
        dragY = y;
        const wx = x + window.paneX;
        if (dragging && dragKeys.length > 0 && (wx < -8 || wx > window.width + 8 || y < -8 || y > window.height + 8)) {
            const payload = window.textForKeys(dragKeys);
            endDrag(false);
            if (payload !== "") {
                externalDrag.Drag.mimeData = { "text/plain": payload };
                externalDrag.Drag.active = true;
            }
            return;
        }
        drop = dropAt(x, y);
        window.dropList = drop !== null && drop.kind === "list" ? drop.list : "";
        window.dropSmart = drop !== null && drop.kind === "smart" ? drop.smart : "";
    }
    // (The whole of it here: the row that was pressed is gone by the end.)
    function endDrag(done) {
        const window = pane.window;
        const keys = dragKeys, to = drop;
        dragging = false;
        drop = null;
        dragKeys = [];
        window.dropList = "";
        window.dropSmart = "";
        if (done && to !== null) {
            if (to.kind === "smart")
                window.dropOnSmart(keys, to.smart);
            else
                window.dropRows(keys, { list: to.list, parent: to.parent, before: to.before });
        }
        window.dragging = false;
    }
    function dropAt(x, y) {
        const window = pane.window;
        if (x < 0 || x >= pane.width) {
            const winX = (pane.parent ? pane.parent.x : window.paneX) + x;
            const smart = window.smartUnder(winX, y);
            if (smart !== "")
                return { kind: "smart", smart: smart };
            const id = window.listUnder(winX, y);
            return id !== "" && dragKeys.some(key => !key.startsWith(id + "/")) ? { kind: "list", list: id, parent: "", before: "" } : null;
        }
        const flat = window.flat;
        if (!window.tree || y < flick.y || flat.length === 0)
            return null;
        const down = y - flick.y + flick.contentY;
        // Going: a carried row, or one under a carried row.
        const going = (entry) => entry.kind === "row" && (dragKeys.includes(entry.key) || (entry.depth === 1 && dragKeys.includes(entry.list + "/" + entry.parent)));
        // The gap the pointer is nearest: before flat[gap].
        let gap = flat.length;
        const at = flat.findIndex(entry => down < entry.y + entry.height);
        if (at >= 0) {
            const entry = flat[at];
            const part = (down - entry.y) / Math.max(1, entry.height);
            // Over a row's middle: onto it.
            if (entry.kind === "row" && !going(entry) && part > 0.3 && part < 0.7)
                return { kind: "onto", key: entry.key, list: entry.list, parent: entry.depth === 1 ? entry.parent : entry.uid, before: "" };
            gap = part < 0.5 ? at : at + 1;
        }
        // Between two: only where the order is the user's.
        if (Prefs.sortBy !== "manual")
            return null;
        let above = gap - 1, below = gap;
        while (above >= 0 && going(flat[above]))
            --above;
        while (below < flat.length && going(flat[below]))
            ++below;
        const over = above >= 0 ? flat[above] : null;
        const list = over === null ? (window.currentList?.id ?? "") : over.kind === "row" ? over.list : over.key.slice(7);
        if (list === "")
            return null;
        const under = below < flat.length && flat[below].kind === "row" && flat[below].list === list ? flat[below] : null;
        const line = gap > 0 ? flat[gap - 1].y + flat[gap - 1].height : 0;
        // Before a subtask: one of them. After the last of them: one of
        // them too with the pointer in under the titles, else after them.
        if (under !== null && under.depth === 1)
            return { kind: "gap", list: list, parent: under.parent, before: under.uid, y: line, inset: 1 };
        if (over !== null && over.kind === "row" && over.depth === 1 && x > Look.rowTextX + Look.indent)
            return { kind: "gap", list: list, parent: over.parent, before: "", y: line, inset: 1 };
        return { kind: "gap", list: list, parent: "", before: under === null ? "" : under.uid, y: line, inset: 0 };
    }
    // Held near the top or the bottom, the rows move under the pointer.
    Timer {
        interval: 30
        repeat: true
        running: pane.dragging && pane.dragX >= 0 && (pane.dragY < flick.y + 22 || pane.dragY > pane.height - 22)
        onTriggered: {
            const by = pane.dragY < flick.y + 22 ? -12 : 12;
            flick.contentY = Math.max(0, Math.min(Math.max(0, flick.contentHeight - flick.height), flick.contentY + by));
            pane.drop = pane.dropAt(pane.dragX, pane.dragY);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Look.pageFill
    }

    Label {
        anchors.left: parent.left
        anchors.leftMargin: Look.titleX
        anchors.right: tagMatchToggle.visible ? tagMatchToggle.left : viewModeToggle.left
        anchors.rightMargin: 12
        y: Look.toolbar
        height: Look.titleHeight
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: qsTr(pane.window.viewTitle)
        font.pixelSize: Look.titleSize
        font.weight: 700
        color: Look.shown(pane.window.viewColor)
        opacity: pane.front ? 1 : 0.7
    }

    // List / Columns switcher pill matching ColumnsPane
    Rectangle {
        id: viewModeToggle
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
                    required property var modelData
                    readonly property bool active: Prefs.columnsView === modelData.key
                    width: 59
                    height: 20
                    radius: 4
                    color: active ? (Look.dark ? "#545352" : "#ffffff") : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: parent.modelData.label
                        font.pixelSize: 11
                        font.weight: parent.active ? 600 : 500
                        color: parent.active ? Look.text : Look.second
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Prefs.columnsView = parent.modelData.key
                    }
                }
            }
        }
    }

    // Multi-tag Match mode toggle (All Selected Tags vs Any Selected Tag)
    Row {
        id: tagMatchToggle
        visible: !pane.window.searching && pane.window.selectedTags.length >= 2
        anchors.right: viewModeToggle.left
        anchors.rightMargin: 10
        y: Look.toolbar + Math.round((Look.titleHeight - height) / 2)
        spacing: 6
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Match:")
            font.pixelSize: 12
            color: Look.second
        }
        Rectangle {
            width: 92
            height: 22
            radius: 6
            color: Look.pill
            Row {
                anchors.fill: parent
                anchors.margins: 2
                spacing: 2
                Repeater {
                    model: [{ key: "all", label: qsTr("All") }, { key: "any", label: qsTr("Any") }]
                    Rectangle {
                        required property var modelData
                        readonly property bool active: pane.window.tagMatchMode === modelData.key
                        width: 43
                        height: 18
                        radius: 4.5
                        color: active ? (Look.dark ? "#545352" : "#ffffff") : "transparent"
                        Label {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            font.pixelSize: 11
                            font.weight: parent.active ? 600 : 500
                            color: parent.active ? Look.text : Look.second
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pane.window.setTagMatchMode(parent.modelData.key)
                        }
                    }
                }
            }
        }
    }

    Item {
        id: keys
        Keys.onPressed: (event) => {
            const window = pane.window;
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                if (pane.dragging)
                    pane.endDrag(false);
                else
                    window.choose("");
                event.accepted = true;
                return;
            }
            if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
                return;
            const extend = (event.modifiers & Qt.ShiftModifier) !== 0;
            switch (event.key) {
            case Qt.Key_Up: window.step(-1, extend); break;
            case Qt.Key_Down: window.step(1, extend); break;
            case Qt.Key_Home: window.step(-100000, extend); break;
            case Qt.Key_End: window.step(100000, extend); break;
            // A parent's subtasks put away and brought out.
            case Qt.Key_Left:
            case Qt.Key_Right: {
                const row = window.chosenRow;
                if (row === null || row.kids === 0 || row.folded === (event.key === Qt.Key_Left))
                    return;
                window.toggleFold(row.key);
                break;
            }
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
                if (pane.dragging)
                    pane.endDrag(false);
                else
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
        text: pane.window.searching ? qsTr("No Results") : qsTr("No Reminders")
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
            model: pane.stableHeadings
            Item {
                id: heading
                required property var modelData
                readonly property bool userSection: (modelData.sectionId ?? "") !== ""
                readonly property bool renaming: userSection && pane.window.editingSection === modelData.sectionId
                y: modelData.y
                width: flick.width
                height: modelData.height
                HoverHandler { id: headHover }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    enabled: heading.userSection
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            sectionMenu.sectionId = heading.modelData.sectionId;
                            sectionMenu.open();
                        } else if ((Theme.isRtl ? (parent.width - mouse.x) : mouse.x) < Look.sectionX + 18) {
                            pane.window.toggleSection(heading.modelData.sectionId);
                        }
                    }
                    onDoubleClicked: {
                        if (heading.userSection)
                            pane.window.editingSection = heading.modelData.sectionId;
                    }
                }
                Label {
                    visible: heading.userSection
                    anchors.left: parent.left
                    anchors.leftMargin: Look.sectionX
                    y: 7
                    text: heading.modelData.collapsed ? (Theme.isRtl ? "◂" : "▸") : "▾"
                    font.pixelSize: 12
                    color: Look.second
                }
                Label {
                    visible: !heading.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: heading.userSection ? Look.sectionX + 14 : Look.sectionX
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sectionX + (heading.userSection ? 48 : 0)
                    horizontalAlignment: Text.AlignLeft
                    y: 7
                    elide: Text.ElideRight
                    text: (heading.userSection ? (heading.modelData.title || "") : pane.localizeHeading(heading.modelData.title || "")) + (heading.userSection && heading.modelData.collapsed && heading.modelData.count > 0 ? "  (" + heading.modelData.count + ")" : "")
                    font.pixelSize: 13
                    font.weight: 700
                    color: heading.modelData.color !== "" ? Look.shown(heading.modelData.color) : Look.second
                }
                TextInput {
                    visible: heading.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: Look.sectionX + 14
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sectionX + 48
                    y: 5
                    height: 20
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 700
                    color: Look.text
                    selectionColor: Look.selection
                    selectedTextColor: Look.text
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    text: heading.modelData.title
                    onVisibleChanged: {
                        if (visible) {
                            text = heading.modelData.title;
                            forceActiveFocus();
                            selectAll();
                        }
                    }
                    onAccepted: pane.window.renameSection(heading.modelData.sectionId, text)
                    onActiveFocusChanged: if (!activeFocus && heading.renaming) pane.window.renameSection(heading.modelData.sectionId, text)
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } pane.window.editingSection = ""; }
                }
                // Quick "+" button to add a reminder straight into this section.
                Rectangle {
                    visible: heading.userSection && headHover.hovered && !heading.renaming
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sectionX
                    y: 5
                    width: 20; height: 20; radius: 10
                    color: addSecMa.pressed ? Look.selection : addSecMa.containsMouse ? Look.divider : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: "+"
                        font.pixelSize: 14
                        font.weight: 600
                        color: Look.second
                    }
                    MouseArea {
                        id: addSecMa
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (heading.modelData.collapsed)
                                pane.window.toggleSection(heading.modelData.sectionId);
                            pane.window.newReminder("", heading.modelData.sectionId);
                        }
                    }
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.sectionX
                    anchors.right: parent.right
                    anchors.rightMargin: Look.sectionX
                    y: parent.height - 0.5
                    height: 0.5
                    color: Look.divider
                }
            }
        }

        Repeater {
            model: pane.visibleRows
            Item {
                id: row
                required property var modelData
                readonly property string key: modelData.key
                readonly property bool chosen: pane.window.picked.includes(key)
                readonly property bool edited: key === pane.window.editing
                readonly property color tint: Look.shown(modelData.color)
                // A subtask stands in; a parent has its fold button at
                // the end (and, put away, how many it has before it).
                readonly property real inset: modelData.depth * Look.indent
                readonly property bool parental: modelData.kids > 0
                readonly property real foldX: width - Look.rowEnd - Look.fold
                readonly property real end: width - Look.rowEnd - Look.rowButton - (parental ? Look.fold + 4 + (modelData.folded ? 20 : 0) : 0)
                readonly property string marks: Logic.priorityMarks(modelData.priority)

                y: modelData.y
                width: flick.width
                height: modelData.height
                opacity: pane.dragging && pane.dragKeys.includes(key) ? 0.45 : 1
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.title

                Rectangle {
                    visible: row.chosen && !row.edited
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    height: parent.height
                    radius: 8
                    color: pane.front ? Look.rowChosen : Look.rowChosenInactive
                }
                // Rows carried over it: they would go under it.
                Rectangle {
                    visible: pane.drop !== null && pane.drop.kind === "onto" && pane.drop.key === row.key
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    height: parent.height
                    radius: 8
                    color: Qt.alpha(Theme.accent.bg, 0.16)
                    border.width: 1.5
                    border.color: Theme.accent.bg
                }
                HoverHandler { id: hover }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    // (The rows don't scroll under a held button: it carries them.)
                    preventStealing: true
                    property bool held: false
                    property real fromX: 0
                    property real fromY: 0
                    onPressed: (mouse) => {
                        pane.dragged = false;
                        // (Not while a title is typed: ending that makes the rows again.)
                        held = mouse.button === Qt.LeftButton && pane.window.editing === ""
                               && !(mouse.modifiers & (Qt.ShiftModifier | Qt.ControlModifier | Qt.MetaModifier));
                        fromX = mouse.x;
                        fromY = mouse.y;
                    }
                    onPositionChanged: (mouse) => {
                        if (!held)
                            return;
                        if (!pane.dragging) {
                            if (Math.abs(mouse.x - fromX) + Math.abs(mouse.y - fromY) < 8)
                                return;
                            pane.startDrag(row.key);
                        }
                        const at = mapToItem(pane, mouse.x, mouse.y);
                        pane.dragTo(at.x, at.y);
                    }
                    onReleased: {
                        held = false;
                        if (pane.dragging)
                            pane.endDrag(true);
                    }
                    onCanceled: {
                        held = false;
                        if (pane.dragging)
                            pane.endDrag(false);
                    }
                    onClicked: (mouse) => {
                        const window = pane.window;
                        if (pane.dragged) {
                            return;
                        } else if (mouse.button === Qt.RightButton) {
                            if (!window.picked.includes(row.key))
                                window.choose(row.key);
                            pane.take();
                            rowMenu.open();
                        } else if (mouse.modifiers & Qt.ShiftModifier) {
                            window.pick(row.key, "range");
                            pane.take();
                        } else if (mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) {
                            window.pick(row.key, "toggle");
                            pane.take();
                        } else if (mouse.y <= Look.rowLineY + 2 && (Theme.isRtl
                                   ? (mouse.x >= title.x + title.width - Math.min(title.width, title.contentWidth) - 14 && mouse.x <= title.x + title.width + 4)
                                   : (mouse.x >= title.x - 4 && mouse.x <= title.x + Math.min(title.width, title.contentWidth) + 14))) {
                            window.startEdit(row.key);
                        } else {
                            window.choose(row.key);
                            pane.take();
                        }
                    }
                    onDoubleClicked: (mouse) => {
                        if (!pane.dragged && !(mouse.modifiers & (Qt.ShiftModifier | Qt.ControlModifier | Qt.MetaModifier)))
                            pane.window.startEdit(row.key);
                    }
                }

                // The round box: a ring; ticked, the list's color in it.
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxX + row.inset
                    y: Look.boxMid - Look.box / 2
                    width: Look.box
                    height: Look.box
                    radius: Look.box / 2
                    color: "transparent"
                    border.width: 1.5
                    border.color: row.modelData.completed ? row.tint : Look.ring
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: row.modelData.completed ? qsTr("Completed") : qsTr("Not completed")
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
                    anchors.left: parent.left
                    anchors.leftMargin: Look.rowTextX + row.inset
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
                    anchors.left: parent.left
                    anchors.leftMargin: Look.rowTextX + row.inset + (row.marks !== "" ? bangs.implicitWidth + 4 : 0)
                    anchors.right: parent.right
                    anchors.rightMargin: Math.max(6, row.width - (row.modelData.flagged ? row.end - 22 : row.end) + 6)
                    horizontalAlignment: Text.AlignLeft
                    y: Look.rowTitleY
                    height: 18
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: row.modelData.title
                    color: row.modelData.completed ? Look.faint : Look.text
                }
                Label {
                    visible: !row.edited && row.modelData.note !== ""
                    anchors.left: parent.left
                    anchors.leftMargin: Look.rowTextX + row.inset
                    anchors.right: parent.right
                    anchors.rightMargin: Math.max(6, row.width - row.end + 6)
                    horizontalAlignment: Text.AlignLeft
                    y: Look.rowLineY
                    height: Look.rowLine
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: row.modelData.note
                    font.pixelSize: 12
                    color: row.modelData.completed ? Look.faint : Look.second
                }
                // Where and when, its tags, and its URL chip after.
                Item {
                    id: last
                    readonly property real room: Math.max(0, row.end - (Look.rowTextX + row.inset) - 6)
                    visible: row.modelData.info !== "" || row.modelData.tags !== "" || row.modelData.url !== ""
                    anchors.left: parent.left
                    anchors.leftMargin: Look.rowTextX + row.inset
                    y: Look.rowLineY + (row.edited || row.modelData.note !== "" ? Look.rowLine : 0)
                    width: room
                    height: Look.rowLine
                    Label {
                        id: due
                        visible: row.modelData.info !== ""
                        anchors.left: parent.left
                        width: Math.min(implicitWidth, last.room)
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: pane.localizeInfo(row.modelData.info)
                        font.pixelSize: 12
                        color: row.modelData.late ? Look.red : row.modelData.completed ? Look.faint : Look.second
                    }
                    Label {
                        id: tagsLbl
                        visible: row.modelData.tags !== ""
                        anchors.left: due.visible ? due.right : parent.left
                        anchors.leftMargin: due.visible ? 7 : 0
                        width: Math.min(implicitWidth, Math.max(0, last.room - (due.visible ? due.width + 7 : 0)))
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: row.modelData.tags
                        font.pixelSize: 12
                        color: row.modelData.completed ? Look.faint : Look.tag
                    }
                    Rectangle {
                        id: urlChip
                        readonly property real usedW: (due.visible ? due.width + 7 : 0) + (tagsLbl.visible ? tagsLbl.width + 7 : 0)
                        visible: row.modelData.url !== "" && usedW + 28 <= last.room
                        anchors.left: tagsLbl.visible ? tagsLbl.right : (due.visible ? due.right : parent.left)
                        anchors.leftMargin: (tagsLbl.visible || due.visible) ? 7 : 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(urlChipLbl.implicitWidth + 12, Math.max(0, last.room - usedW))
                        height: 16
                        radius: 4
                        color: urlChipMa.containsMouse ? (Look.dark ? "#3d3c3b" : "#e5e5ea") : (Look.dark ? "#2e2d2c" : "#f2f2f7")
                        Label {
                            id: urlChipLbl
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            height: parent.height
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            text: row.modelData.urlLabel || row.modelData.url
                            font.pixelSize: 11
                            color: row.modelData.completed ? Look.faint : Theme.accent.bg
                        }
                        MouseArea {
                            id: urlChipMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (row.modelData.url) App.openUrl(row.modelData.url)
                        }
                    }
                }
                Glyph {
                    visible: row.modelData.flagged
                    anchors.right: parent.right
                    anchors.rightMargin: Look.rowEnd + Look.rowButton + 6 + (row.parental ? Look.fold + 4 + (row.modelData.folded ? 20 : 0) : 0)
                    y: Look.boxMid - 7
                    name: "flag"
                    size: 14
                    color: Look.orange
                }
                // What else there is to a reminder: its card.
                Item {
                    // (Not on each of several chosen.)
                    visible: !pane.dragging && (hover.hovered || (row.chosen && pane.window.picked.length === 1) || row.edited || pane.window.info === row.key)
                    anchors.right: parent.right
                    anchors.rightMargin: Look.rowEnd + (row.parental ? Look.fold + 4 + (row.modelData.folded ? 20 : 0) : 0)
                    y: Look.boxMid - Look.rowButton / 2
                    width: Look.rowButton
                    height: Look.rowButton
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Info")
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
                // A parent's subtasks put away and brought out; put
                // away, how many there are.
                Label {
                    visible: row.parental && row.modelData.folded
                    anchors.right: parent.right
                    anchors.rightMargin: Look.rowEnd + Look.fold + 2
                    y: Look.boxMid - height / 2
                    text: row.modelData.kids
                    font.pixelSize: 12
                    color: Look.second
                }
                Item {
                    visible: row.parental
                    anchors.right: parent.right
                    anchors.rightMargin: Look.rowEnd
                    y: Look.boxMid - Look.fold / 2
                    width: Look.fold
                    height: Look.fold
                    Accessible.role: Accessible.Button
                    Accessible.name: row.modelData.folded ? qsTr("Show Subtasks") : qsTr("Hide Subtasks")
                    Glyph {
                        anchors.centerIn: parent
                        name: row.modelData.folded ? "chevronRight" : "chevronDown"
                        size: 14
                        color: Look.second
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -3
                        onClicked: pane.window.toggleFold(row.key)
                    }
                }
            }
        }

        // Where carried rows would land between two.
        Item {
            visible: pane.drop !== null && pane.drop.kind === "gap"
            anchors.left: parent.left
            anchors.leftMargin: Look.boxX + (pane.drop?.inset ?? 0) * Look.indent
            anchors.right: parent.right
            anchors.rightMargin: Look.sectionX
            y: (pane.drop?.y ?? 0) - 1
            height: 2
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                height: 2
                radius: 1
                color: Theme.accent.bg
            }
            Rectangle {
                anchors.left: parent.left
                y: -2
                width: 6
                height: 6
                radius: 3
                color: "transparent"
                border.width: 1.5
                border.color: Theme.accent.bg
            }
        }

        // The title being typed, and the notes under it.
        FocusScope {
            id: editor

            readonly property var entry: pane.window.rowOf(pane.window.editing)
            // Notes of several lines are the card's to change.
            property bool plainNotes: true
            // Live macOS 27 natural-language date/time/recurrence preview pill while typing.
            readonly property var detectedDate: {
                if (!editor.visible || pane.window.skipAutoDate || (entry?.due ?? null) !== null)
                    return null;
                const typed = Logic.takeTags(pane.window.draft);
                const parsed = Logic.takeDate(typed.title, pane.window.now);
                return parsed && parsed.due !== null ? parsed : null;
            }
            readonly property string detectedLabel: {
                if (!detectedDate || !detectedDate.due) return "";
                const base = Logic.dueText(detectedDate.due, pane.window.now, pane.window.hour24, pane.window.shortDate);
                return detectedDate.repeat ? (base + " · ↻ " + pane.localizeRepeatText(Logic.repeatName(detectedDate.repeat))) : base;
            }

            function next() {
                const key = pane.window.commitEdit();
                if (pane.window.editSaveFailed)
                    return;
                if (key !== "")
                    pane.window.newReminder(key);
                else
                    pane.take();
            }
            function done() {
                pane.window.commitEdit();
                if (pane.window.editSaveFailed) {
                    pane.window.askDiscardEditChanges(() => pane.take());
                    return;
                }
                pane.take();
            }

            visible: false
            anchors.left: parent.left
            anchors.leftMargin: Look.rowTextX + (entry?.depth ?? 0) * Look.indent
            anchors.right: parent.right
            anchors.rightMargin: Look.rowEnd + Look.rowButton + 8 + ((entry?.kids ?? 0) > 0 ? Look.fold + 24 : 0)
            y: entry?.y ?? 0
            height: entry?.height ?? 0
            // The keys went elsewhere in the window: what was typed is
            // kept. (Not when the whole window lost them: a menu is open.)
            onActiveFocusChanged: {
                if (!activeFocus && pane.window.active && pane.window.editing !== "" && !pane.window.editSaveFailed && !pane.window.alertOpen)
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
                Accessible.name: qsTr("Title")
                onTextEdited: { pane.window.draft = text; pane.window.editSaveFailed = false; }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.next(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.next(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.done(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        editor.done();
                        event.accepted = true;
                    }
                }
                Keys.onTabPressed: (event) => {
                    if (editor.plainNotes)
                        notesInput.forceActiveFocus();
                    else
                        event.accepted = true;
                }
                Keys.onDownPressed: if (editor.plainNotes) notesInput.forceActiveFocus()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        mouse.accepted = true;
                        editMenu.field = titleInput;
                        editMenu.open();
                    }
                }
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
                Accessible.name: qsTr("Notes")
                onTextEdited: { pane.window.draftNotes = text; pane.window.editSaveFailed = false; }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.next(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.next(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } editor.done(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        editor.done();
                        event.accepted = true;
                    }
                }
                Keys.onBacktabPressed: titleInput.forceActiveFocus()
                Keys.onUpPressed: titleInput.forceActiveFocus()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        mouse.accepted = true;
                        editMenu.field = notesInput;
                        editMenu.open();
                    }
                }
                Label {
                    visible: notesInput.text === ""
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("Notes")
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

            // Live macOS 27 natural-language schedule suggestion chip (0 px when inactive).
            Rectangle {
                id: dateChip
                visible: editor.visible && editor.detectedLabel !== ""
                z: 40
                anchors.left: parent.left
                y: parent.height + 2
                width: dateChipRow.implicitWidth + 16
                height: 22
                radius: 11
                color: Look.dark ? Qt.rgba(0.10, 0.45, 0.96, 0.24) : Qt.rgba(0.0, 0.48, 1.0, 0.13)
                border.width: 0.5
                border.color: Look.dark ? Qt.rgba(0.32, 0.65, 1.0, 0.42) : Qt.rgba(0.0, 0.48, 1.0, 0.30)
                Row {
                    id: dateChipRow
                    anchors.centerIn: parent
                    spacing: 6
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "scheduled"
                        size: 11
                        color: Theme.accent.bg
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: editor.detectedLabel
                        font.pixelSize: 11
                        font.weight: 500
                        color: Theme.accent.bg
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "×"
                        font.pixelSize: 12
                        font.weight: 600
                        color: Look.second
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                pane.window.skipAutoDate = true;
                                titleInput.forceActiveFocus();
                            }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 18
                    cursorShape: Qt.PointingHandCursor
                    onClicked: editor.done()
                }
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
        id: editMenu
        property var field: null
        onAboutToShow: pane.window.menusOpen += 1
        onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
        function syncField() {
            if (field === titleInput)
                pane.window.draft = titleInput.text;
            else if (field === notesInput)
                pane.window.draftNotes = notesInput.text;
        }
        function transformSelection(mode) {
            if (!field || field.selectedText.length === 0)
                return;
            const s = field.selectionStart, e = field.selectionEnd;
            const raw = field.selectedText;
            const out = mode === "upper" ? raw.toUpperCase()
                : mode === "lower" ? raw.toLowerCase()
                : raw.replace(/\b\w/g, (ch) => ch.toUpperCase());
            field.remove(s, e);
            field.insert(s, out);
            field.select(s, s + out.length);
            syncField();
        }
        Platform.MenuItem {
            text: qsTr("Cut")
            enabled: editMenu.field !== null && editMenu.field.selectedText.length > 0
            onTriggered: if (editMenu.field) { editMenu.field.cut(); editMenu.syncField(); }
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: editMenu.field !== null && editMenu.field.selectedText.length > 0
            onTriggered: if (editMenu.field) editMenu.field.copy()
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            enabled: editMenu.field !== null && editMenu.field.canPaste
            onTriggered: if (editMenu.field) { editMenu.field.paste(); editMenu.syncField(); }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Select All")
            enabled: editMenu.field !== null && editMenu.field.text.length > 0
            onTriggered: if (editMenu.field) editMenu.field.selectAll()
        }
        Platform.Menu {
            title: qsTr("Transformations")
            enabled: editMenu.field !== null && editMenu.field.selectedText.length > 0
            Platform.MenuItem { text: qsTr("Make Upper Case"); onTriggered: editMenu.transformSelection("upper") }
            Platform.MenuItem { text: qsTr("Make Lower Case"); onTriggered: editMenu.transformSelection("lower") }
            Platform.MenuItem { text: qsTr("Capitalize"); onTriggered: editMenu.transformSelection("cap") }
        }
    }
    Platform.Menu {
        id: blankMenu
        onAboutToShow: pane.window.menusOpen += 1
        onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("New Reminder"); enabled: pane.window.canAdd; onTriggered: pane.window.newReminder() }
        Platform.MenuItem { text: qsTr("New Section"); enabled: pane.window.currentList !== null; onTriggered: pane.window.newSection() }
    }
    Platform.Menu {
        id: sectionMenu
        property string sectionId: ""
        onAboutToShow: pane.window.menusOpen += 1
        onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("New Reminder in Section")
            onTriggered: if (sectionMenu.sectionId !== "") pane.window.newReminder("", sectionMenu.sectionId)
        }
        Platform.MenuItem {
            text: qsTr("Rename Section")
            onTriggered: if (sectionMenu.sectionId !== "") pane.window.editingSection = sectionMenu.sectionId
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Delete Section")
            onTriggered: if (sectionMenu.sectionId !== "") pane.window.deleteSection(sectionMenu.sectionId)
        }
    }
    // What can be done with the chosen reminders.
    Platform.Menu {
        id: rowMenu
        readonly property var about: pane.window.chosenRow
        readonly property bool several: pane.window.picked.length > 1
        onAboutToShow: pane.window.menusOpen += 1
        onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
        Platform.MenuItem {
            text: rowMenu.about?.completed ? qsTr("Mark as Incomplete") : qsTr("Mark as Completed")
            onTriggered: pane.window.markDone()
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Due Date")
            Platform.MenuItem { text: qsTr("Today"); onTriggered: pane.window.postpone("today") }
            Platform.MenuItem { text: qsTr("Tomorrow"); onTriggered: pane.window.postpone("tomorrow") }
            Platform.MenuItem { text: qsTr("This Weekend"); onTriggered: pane.window.postpone("weekend") }
            Platform.MenuItem { text: qsTr("Next Week"); onTriggered: pane.window.postpone("nextWeek") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("None"); enabled: rowMenu.several || !!rowMenu.about?.due; onTriggered: pane.window.postpone("none") }
        }
        Tick { text: qsTr("Flag"); checked: !!rowMenu.about?.flagged; onTriggered: pane.window.flagPicked() }
        Platform.Menu {
            title: qsTr("Priority")
            Tick { text: qsTr("None"); checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "none"; onTriggered: pane.window.priorityPicked("none") }
            Platform.MenuSeparator {}
            Tick { text: qsTr("Low"); checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "low"; onTriggered: pane.window.priorityPicked("low") }
            Tick { text: qsTr("Medium"); checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "medium"; onTriggered: pane.window.priorityPicked("medium") }
            Tick { text: qsTr("High"); checked: Logic.priorityName(rowMenu.about?.priority ?? 0) === "high"; onTriggered: pane.window.priorityPicked("high") }
        }
        Platform.Menu {
            id: moveMenu
            title: qsTr("Move to List")
            Instantiator {
                model: pane.window.order
                delegate: Tick {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checked: !rowMenu.several && rowMenu.about?.list === modelData.id
                    onTriggered: pane.window.movePicked(modelData.id)
                }
                onObjectAdded: (index, object) => moveMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => moveMenu.removeItem(object)
            }
        }
        Platform.Menu {
            id: moveSecMenu
            title: qsTr("Move to Section")
            visible: pane.window.currentList !== null && (pane.window.currentList.sections?.length ?? 0) > 0
            Tick {
                text: qsTr("None")
                checked: !rowMenu.several && (rowMenu.about?.section ?? "") === ""
                onTriggered: pane.window.moveToSection("")
            }
            Platform.MenuSeparator {}
            Instantiator {
                model: pane.window.currentList ? (pane.window.currentList.sections ?? []) : []
                delegate: Tick {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checked: !rowMenu.several && (rowMenu.about?.section ?? "") === modelData.id
                    onTriggered: pane.window.moveToSection(modelData.id)
                }
                onObjectAdded: (index, object) => moveSecMenu.insertItem(index + 2, object)
                onObjectRemoved: (index, object) => moveSecMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            visible: pane.window.tree
            text: rowMenu.several ? qsTr("Indent %1 Reminders").arg(pane.window.picked.length) : qsTr("Indent Reminder")
            enabled: pane.window.canIndent
            onTriggered: pane.window.indent()
        }
        Platform.MenuItem {
            visible: pane.window.tree
            text: rowMenu.several ? qsTr("Outdent %1 Reminders").arg(pane.window.picked.length) : qsTr("Outdent Reminder")
            enabled: pane.window.canOutdent
            onTriggered: pane.window.outdent()
        }
        Platform.MenuItem {
            readonly property int kids: rowMenu.about?.kids ?? 0
            visible: !rowMenu.several && kids > 0
            text: rowMenu.about?.folded
                ? (kids === 1 ? qsTr("Show Subtask") : qsTr("Show %1 Subtasks").arg(kids))
                : (kids === 1 ? qsTr("Hide Subtask") : qsTr("Hide %1 Subtasks").arg(kids))
            onTriggered: pane.window.toggleFold(pane.window.chosen)
        }
        Platform.MenuSeparator { visible: pane.window.tree }
        Platform.MenuItem { text: qsTr("Add Tag…"); enabled: !rowMenu.several; onTriggered: pane.window.addTag() }
        Platform.MenuItem { text: qsTr("Show Info"); enabled: !rowMenu.several; onTriggered: pane.window.showInfo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Copy"); onTriggered: pane.window.copyPicked() }
        Platform.MenuItem {
            text: rowMenu.several ? qsTr("Duplicate %1 Reminders").arg(pane.window.picked.length) : qsTr("Duplicate")
            onTriggered: pane.window.duplicatePicked()
        }
        Platform.Menu {
            title: qsTr("Share")
            Platform.MenuItem { text: qsTr("Mail"); onTriggered: pane.window.sharePicked("mail") }
            Platform.MenuItem { text: qsTr("Messages"); onTriggered: pane.window.sharePicked("messages") }
            Platform.MenuItem { text: qsTr("Notes"); onTriggered: pane.window.sharePicked("notes") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Delete"); onTriggered: pane.window.deleteChosen() }
    }
}
