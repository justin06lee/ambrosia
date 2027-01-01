import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// The list of notes, 280 wide: under each heading (Pinned, Today, … from
// notes.mjs sections()) a row for each note, its name over its date and the
// line after its name. The heading at the top stays there, on the bar's
// color, while its notes pass under it. The chosen note stands on a rounded
// fill: Notes' yellow while the list has the keys, gray otherwise.
Item {
    id: list

    function localizeHeading(title) {
        switch (String(title ?? "")) {
        case "Pinned": return qsTr("Pinned");
        case "Notes": return qsTr("Notes");
        case "Today": return qsTr("Today");
        case "Yesterday": return qsTr("Yesterday");
        case "Previous 7 Days": return qsTr("Previous 7 Days");
        case "Previous 30 Days": return qsTr("Previous 30 Days");
        case "Earlier": return qsTr("Earlier");
        case "January": return qsTr("January");
        case "February": return qsTr("February");
        case "March": return qsTr("March");
        case "April": return qsTr("April");
        case "May": return qsTr("May");
        case "June": return qsTr("June");
        case "July": return qsTr("July");
        case "August": return qsTr("August");
        case "September": return qsTr("September");
        case "October": return qsTr("October");
        case "November": return qsTr("November");
        case "December": return qsTr("December");
        default: return String(title ?? "");
        }
    }
    function localizeTitle(title) {
        if (title === "New Note") return qsTr("New Note");
        if (title === "Locked Note") return qsTr("Locked Note");
        return String(title ?? "");
    }
    function localizeSnippet(snippet) {
        if (snippet === "No additional text") return qsTr("No additional text");
        if (snippet === "Locked") return qsTr("Locked");
        return String(snippet ?? "");
    }

    required property var window
    readonly property bool front: window.looksActive
    readonly property bool keyed: view.activeFocus
    // Headings and rows in one run, each knowing how far down it stands.
    readonly property var flat: {
        const made = [];
        let y = Look.listTop;
        const parts = window.parts;
        for (let at = 0; at < parts.length; ++at) {
            const part = parts[at];
            if (part.title !== "") {
                if (at > 0)
                    y += Look.listSectionGap;
                made.push({ heading: true, title: part.title, key: part.key, top: y, tall: Look.listHeading, gap: at > 0 ? Look.listSectionGap : 0, shut: part.key === "pinned" && window.pinnedShut });
                y += Look.listHeading;
                if (part.key === "pinned" && window.pinnedShut)
                    continue;
            }
            for (let k = 0; k < part.rows.length; ++k) {
                made.push({ heading: false, row: part.rows[k], key: part.rows[k].key, top: y, tall: Look.listRow, gap: 0, last: k === part.rows.length - 1 });
                y += Look.listRow;
            }
        }
        return made;
    }
    readonly property real tall: flat.length > 0 ? flat[flat.length - 1].top + flat[flat.length - 1].tall + 12 : 0
    // Precomputed section headings (typically <= 20 items) so sticky-header lookup
    // during scrolling is O(headings) instead of scanning all 5,000+ rows.
    readonly property var headings: {
        const out = [];
        let y = Look.listTop;
        const parts = window.parts;
        for (let at = 0; at < parts.length; ++at) {
            const part = parts[at];
            if (part.title !== "") {
                if (at > 0)
                    y += Look.listSectionGap;
                out.push({ heading: true, title: part.title, key: part.key, top: y, tall: Look.listHeading, gap: at > 0 ? Look.listSectionGap : 0, shut: part.key === "pinned" && window.pinnedShut });
                y += Look.listHeading;
                if (part.key === "pinned" && window.pinnedShut)
                    continue;
            }
            y += part.rows.length * Look.listRow;
        }
        return out;
    }
    // Only what is in sight is drawn, and a few rows either side: the
    // stretch moves eight rows at a time, located in O(log N) via binary search.
    readonly property var seen: {
        const n = flat.length;
        if (n === 0)
            return "0:0";
        const top = view.contentY - 12 * Look.listRow, bottom = view.contentY + view.height + 12 * Look.listRow;
        // Binary search for first index with top + tall >= top
        let lo = 0, hi = n;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (flat[mid].top + flat[mid].tall < top)
                lo = mid + 1;
            else
                hi = mid;
        }
        let first = lo;
        // Binary search for first index with entry.top > bottom
        lo = first;
        hi = n;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (flat[mid].top <= bottom)
                lo = mid + 1;
            else
                hi = mid;
        }
        let last = lo;
        // (In steps of eight, so that a scroll doesn't build the rows anew
        // at every one of them.)
        first = Math.floor(first / 8) * 8;
        last = Math.min(n, Math.ceil(last / 8) * 8);
        return first + ":" + last;
    }
    readonly property var drawn: {
        const ends = seen.split(":");
        return flat.slice(Number(ends[0]), Number(ends[1]));
    }
    readonly property bool headed: headings.length > 0
    // The heading held at the top: the last one the list has reached.
    readonly property var held: {
        const hs = headings;
        if (hs.length === 0)
            return null;
        const limit = view.contentY + Look.listTop;
        let found = hs[0];
        for (let i = 1; i < hs.length; ++i) {
            if (hs[i].top <= limit)
                found = hs[i];
            else
                break;
        }
        return found;
    }

    property string _anchorKey: ""
    property real _anchorOffset: 0
    property string _anchorScope: ""
    property bool _anchoring: false

    function _scopeNow() {
        return String(window.folder || "") + "|" + String(window.query || "");
    }
    function _captureAnchor() {
        if (_anchoring || view.height <= 0 || flat.length === 0)
            return;
        _anchorScope = _scopeNow();
        if (view.contentY <= 0.5) {
            _anchorKey = "";
            _anchorOffset = 0;
            return;
        }
        const target = view.contentY + 1;
        let lo = 0, hi = flat.length;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (flat[mid].top + flat[mid].tall <= target)
                lo = mid + 1;
            else
                hi = mid;
        }
        if (lo < flat.length) {
            const e = flat[lo];
            _anchorKey = String(e.key || "");
            _anchorOffset = view.contentY - e.top;
        }
    }
    function take() {
        view.forceActiveFocus();
    }
    onFlatChanged: {
        const sc = _scopeNow();
        if (sc !== _anchorScope) {
            _anchorScope = sc;
            _anchorKey = "";
            _anchorOffset = 0;
            Qt.callLater(list.reveal);
            return;
        }
        if (_anchorKey !== "" && view.height > 0) {
            const hit = flat.find(entry => String(entry.key || "") === _anchorKey);
            if (hit) {
                const most = Math.max(0, list.tall - view.height);
                _anchoring = true;
                view.contentY = Math.max(0, Math.min(most, hit.top + _anchorOffset));
                _anchoring = false;
                return;
            }
        }
        Qt.callLater(list.reveal);
    }
    function reveal() {
        const item = flat.find(entry => entry.key === window.chosen);
        // (Not before the list has its height: everything is out of sight
        // of a list none tall.)
        if (!item || view.height <= 0)
            return;
        const over = list.headed ? Look.listHeading : 0;
        const most = Math.max(0, list.tall - view.height);
        _anchoring = true;
        if (item.top - over < view.contentY)
            view.contentY = Math.max(0, Math.min(most, item.top - over - Look.listTop));
        else if (item.top + item.tall > view.contentY + view.height)
            view.contentY = Math.min(most, item.top + item.tall - view.height + 6);
        else if (view.contentY > most)
            view.contentY = most;
        _anchoring = false;
        _captureAnchor();
    }
    Connections {
        target: view
        function onContentYChanged() { list._captureAnchor(); }
    }
    Connections {
        target: list.window
        function onChosenChanged() {
            Qt.callLater(list.reveal);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Look.listFill
    }

    RecentlyDeletedHeader {
        id: deletedBanner
        objectName: "recentlyDeletedListHeader"
        visible: list.window.folder === Logic.deleted
        width: parent.width
        embedded: true
        dark: Look.dark
        color: Look.listBar
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 0.5
            color: Look.rule
        }
    }

    Flickable {
        id: view
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: deletedBanner.visible ? deletedBanner.bottom : parent.top
        anchors.bottom: parent.bottom
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: list.tall
        onHeightChanged: Qt.callLater(list.reveal)
        Controls.ScrollBar.vertical: ScrollThumb {}
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Notes")
        activeFocusOnTab: true

        Keys.onPressed: (event) => {
            if (event.modifiers & Qt.AltModifier)
                return;
            const command = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
            switch (event.key) {
            case Qt.Key_Up: list.window.step(-1); break;
            case Qt.Key_Down: list.window.step(1); break;
            case Qt.Key_Home: list.window.step(-100000); break;
            case Qt.Key_End: list.window.step(100000); break;
            case Qt.Key_Left: list.window.focusSidebar(); break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Tab:
            case Qt.Key_Right:
                if (command)
                    return;
                list.window.focusNote();
                break;
            case Qt.Key_Backspace:
            case Qt.Key_Delete:
                list.window.deleteNote(list.window.chosen);
                break;
            default:
                return;
            }
            event.accepted = true;
        }

        // A click on nothing: the keys are the list's.
        MouseArea {
            width: view.width
            height: Math.max(view.height, list.tall)
            onPressed: list.take()
        }

        Repeater {
            model: list.drawn

            Item {
            id: cell
            required property var modelData
            readonly property bool chosen: !modelData.heading && modelData.key === list.window.chosen

            y: modelData.top
            width: view.width
            height: modelData.tall

            // A heading (the held one is drawn over the list instead).
            Item {
                visible: cell.modelData.heading
                width: parent.width
                height: Look.listHeading
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listHeadingX
                    y: Look.listHeadingBase - baselineOffset
                    text: cell.modelData.heading ? list.localizeHeading(cell.modelData.title) : ""
                    font.pixelSize: 15
                    font.weight: 700
                    color: Look.text
                }
            }

            // A note.
            Item {
                visible: !cell.modelData.heading
                anchors.fill: parent
                Accessible.role: Accessible.ListItem
                Accessible.name: cell.modelData.heading ? "" : list.localizeTitle(cell.modelData.row.title)

                Rectangle {
                    visible: cell.chosen
                    x: Look.listInset
                    width: parent.width - 2 * Look.listInset
                    height: parent.height
                    radius: 8
                    color: !list.front ? Look.chosenNoteInactive : Look.chosenNote
                }
                // A note with pictures shows its first, small, at the
                // row's end.
                Item {
                    id: thumb
                    readonly property string name: cell.modelData.heading ? "" : Logic.firstImageOf(cell.modelData.row.pictures)
                    visible: name !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: Look.listInset + 10
                    y: (parent.height - height) / 2
                    width: 40
                    height: 40
                    Image {
                        id: thumbPicture
                        anchors.fill: parent
                        visible: false
                        source: thumb.name !== "" ? Places.url(Store.attachments + "/" + thumb.name) : ""
                        sourceSize: Qt.size(120, 120)
                        fillMode: Image.PreserveAspectCrop
                        autoTransform: true
                        asynchronous: true
                    }
                    Rectangle {
                        id: thumbShape
                        anchors.fill: parent
                        radius: 5
                        visible: false
                        layer.enabled: true
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: thumbPicture
                        maskEnabled: true
                        maskSource: thumbShape
                    }
                }
                Glyph {
                    id: lockGlyph
                    readonly property bool locked: !cell.modelData.heading && !!cell.modelData.row.locked
                    visible: locked
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX
                    y: Look.listNameBase - 11
                    name: locked && !!list.window.unlockedPasswords[cell.modelData.key] ? "unlock" : "lock"
                    size: 12
                    color: cell.chosen && list.front ? Look.text : Look.tint
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX + (lockGlyph.visible ? 16 : 0)
                    anchors.right: parent.right
                    anchors.rightMargin: Look.listInset + 12 + (thumb.visible ? 46 : 0)
                    horizontalAlignment: Text.AlignLeft
                    y: Look.listNameBase - baselineOffset
                    elide: Text.ElideRight
                    text: cell.modelData.heading ? "" : list.localizeTitle(cell.modelData.row.title)
                    font.pixelSize: 13
                    font.weight: 700
                    color: Look.text
                }
                Label {
                    id: date
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX
                    y: Look.listLineBase - baselineOffset
                    text: cell.modelData.heading ? "" : Logic.rowDate(list.window.dateOf(cell.modelData.row), list.window.now, App.hour24)
                    style: Theme.text.callout
                    color: Look.text
                }
                Label {
                    anchors.left: date.right
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: Look.listInset + 12 + (thumb.visible ? 46 : 0)
                    horizontalAlignment: Text.AlignLeft
                    y: Look.listLineBase - baselineOffset
                    elide: Text.ElideRight
                    text: cell.modelData.heading ? "" : list.localizeSnippet(cell.modelData.row.snippet)
                    style: Theme.text.callout
                    color: cell.chosen && list.front ? (Look.dark ? Qt.rgba(1, 1, 1, 0.80) : Qt.rgba(0, 0, 0, 0.56)) : Look.note
                }
                // The rule under a row: not under the chosen one, nor the
                // one over it, nor a section's last.
                Rectangle {
                    visible: !cell.modelData.heading && !cell.modelData.last && !cell.chosen && cell.modelData.key !== list.window.before
                    anchors.left: parent.left
                    anchors.leftMargin: Look.listTextX
                    anchors.right: parent.right
                    anchors.rightMargin: Look.listRuleEnd
                    y: parent.height - 0.5
                    height: 0.5
                    color: Look.rule
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    // A note is dragged by its row (onto a folder in the
                    // sidebar): the list doesn't move under the pointer.
                    preventStealing: true
                    property point from: Qt.point(0, 0)
                    onPressed: (mouse) => {
                        from = Qt.point(mouse.x, mouse.y);
                        list.window.choose(cell.modelData.key);
                        list.take();
                        if (mouse.button === Qt.RightButton) {
                            noteMenu.about = cell.modelData.key;
                            noteMenu.open();
                        }
                    }
                    onPositionChanged: (mouse) => {
                        if (!(mouse.buttons & Qt.LeftButton))
                            return;
                        if (list.window.dragged === "" && Math.abs(mouse.x - from.x) + Math.abs(mouse.y - from.y) < 8)
                            return;
                        list.window.dragAt = mapToItem(null, mouse.x, mouse.y);
                        list.window.dragged = cell.modelData.key;
                    }
                    onReleased: list.window.dropDragged()
                    onCanceled: list.window.dragged = ""
                    // (The rows are made anew when the list changes: a
                    // drag from one that goes is over.)
                    Component.onDestruction: {
                        if (pressed && list.window.dragged !== "")
                            list.window.dragged = "";
                    }
                    // Two clicks: the note in a window of its own.
                    onDoubleClicked: (mouse) => {
                        if (mouse.button === Qt.LeftButton)
                            list.window.openWindow(cell.modelData.key);
                    }
                }
            }
            }
        }
    }

    // The heading held at the top.
    Rectangle {
        visible: list.headed && list.held !== null
        y: deletedBanner.visible ? deletedBanner.height : 0
        width: parent.width
        height: Look.listHeading
        color: Look.listBar
        Label {
            x: Look.listHeadingX
            y: Look.listHeadingBase - baselineOffset
            width: Math.max(0, parent.width - Look.listHeadingX - 44)
            elide: Text.ElideRight
            text: list.held ? list.localizeHeading(list.held.title) : ""
            font.pixelSize: 15
            font.weight: 700
            color: Look.text
        }
        // Pinned notes can be shut away.
        Glyph {
            visible: list.held?.key === "pinned"
            anchors.right: parent.right
            anchors.rightMargin: 23.5
            y: (parent.height - height) / 2
            name: list.window.pinnedShut ? "chevronRight" : "chevronDown"
            size: 13.5
            color: Look.chevron
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (list.held?.key === "pinned")
                    list.window.pinnedShut = !list.window.pinnedShut;
                list.take();
            }
        }
        Rectangle {
            y: parent.height - 0.5
            width: parent.width
            height: 0.5
            color: Look.rule
        }
    }

    // Nothing to list.
    Label {
        visible: list.flat.length === 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.4)
        text: list.window.query.trim() !== "" ? qsTr("No Results") : qsTr("No Notes")
        style: Theme.text.title3
        font.weight: 700
        color: Look.faint
    }

    Platform.Menu {
        // (Not `menu`: inside an item of its submenu that is the item's own
        // property, the menu it is in.)
        id: noteMenu
        onAboutToShow: list.window.menusOpen += 1
        onAboutToHide: list.window.menusOpen = Math.max(0, list.window.menusOpen - 1)
        property string about: ""
        readonly property var row: list.window.rowOf(about)
        readonly property bool gone: row?.folder === Logic.deleted
        readonly property bool locked: !!row?.locked
        Platform.MenuItem { text: qsTr("Open Note in New Window"); onTriggered: list.window.openWindow(noteMenu.about) }
        Platform.MenuSeparator {}
        Platform.MenuItem { visible: !noteMenu.gone; text: noteMenu.row?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note"); onTriggered: list.window.togglePin(noteMenu.about) }
        Platform.MenuItem { visible: !noteMenu.gone && !noteMenu.locked; text: qsTr("Duplicate Note"); onTriggered: list.window.duplicateNote(noteMenu.about) }
        Platform.MenuItem {
            visible: !noteMenu.gone
            text: noteMenu.locked ? qsTr("Remove Lock…") : qsTr("Lock Note…")
            onTriggered: noteMenu.locked ? list.window.removeLock(noteMenu.about) : list.window.lockNote(noteMenu.about)
        }
        Platform.MenuItem { visible: noteMenu.gone; text: qsTr("Recover"); onTriggered: list.window.recover(noteMenu.about) }
        Platform.Menu {
            id: moveMenu
            title: qsTr("Move to")
            visible: !noteMenu.gone
            Instantiator {
                model: list.window.side.filter(folder => folder.key !== Logic.everything && folder.key !== Logic.deleted)
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    enabled: !noteMenu.row || modelData.key !== noteMenu.row.folder
                    onTriggered: list.window.moveNote(noteMenu.about, modelData.key)
                }
                onObjectAdded: (index, object) => moveMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => moveMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator { visible: !noteMenu.gone }
        Platform.MenuItem { visible: !noteMenu.gone && !noteMenu.locked; text: qsTr("Export as Markdown…"); onTriggered: list.window.exportMarkdown() }
        Platform.MenuItem { visible: !noteMenu.gone; text: qsTr("Export as PDF…"); onTriggered: list.window.exportPdf() }
        Platform.Menu {
            title: qsTr("Share")
            visible: !noteMenu.gone && !noteMenu.locked
            Platform.MenuItem { text: qsTr("Mail"); onTriggered: list.window.shareNote("mail") }
            Platform.MenuItem { text: qsTr("Messages"); onTriggered: list.window.shareNote("messages") }
        }
        Platform.MenuItem { visible: !noteMenu.gone; text: qsTr("Print…"); onTriggered: list.window.printOut() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: noteMenu.gone ? qsTr("Delete Permanently…") : qsTr("Delete"); onTriggered: list.window.deleteNote(noteMenu.about) }
    }
}
