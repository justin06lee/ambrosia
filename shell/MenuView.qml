import Quickshell
import QtQuick
import Ambrosia

// One open menu: rows on thick glass. Items come either as `entries`, plain
// objects
//   { text, shortcut, enabled, checked, separator, submenu, action }
// (`submenu` a function returning the rows of the menu beside it: a list
// set inside a row doesn't come through the repeater as one)
// or as `handle`, an app's own menu (QsMenuHandle), whose entries carry
// text, enabled, isSeparator, checkState, hasChildren, shortcut (our
// Quickshell build's DBusMenuItem) and triggered(). With `compose` beside a
// handle the rows are what it makes of the app's own (rows of ours among
// them, as a Mac's Window menu has the system's and the app's). A row of
// ours may carry `mark`, a sign where the check mark goes, or be a `heading`
// over the rows after it. With `search` a field tops the rows, as a Mac's
// Help menu: what is typed is Popups.query, and whoever makes the rows reads
// it. The field holds the keyboard; `keysTo` is handed the keys first (the
// Overlay's, which moves along the rows).
Item {
    id: menu
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    property int depth: 0
    property var entries: []
    property QsMenuHandle handle: null
    property var compose: null
    property bool search: false
    property real maxHeight: 0
    property Item keysTo: null
    // Rows of an app's menu that are not drawn here: the menu bar has them
    // in its app menu ({ about, settings, quit }, MenuBar.lifted).
    property var lifted: ({})
    // The highlighted row, by mouse or keyboard; -1 for none.
    property int current: -1
    // Incremental type-to-select buffer for non-search menus (macOS NSMenu parity).
    property string typed: ""
    onVisibleChanged: {
        if (!visible) {
            typed = "";
            scroller.contentY = 0;
        }
    }
    onHandleChanged: scroller.contentY = 0
    Timer {
        id: clearTyped
        interval: 800
        onTriggered: menu.typed = ""
    }
    // Highlighted row name when this menu is opened as a Help search preview.
    property string spotlightText: ""
    property real spotlightY: -1
    onSpotlightTextChanged: rows.measure()
    function ensureVisible(index) {
        if (!overflow || index < 0) return;
        const r = repeater.itemAt(index);
        if (!r || r.lifted || r.collapsed) return;
        const top = r.y;
        const bottom = r.y + r.height;
        if (top < scroller.contentY) scroller.contentY = top;
        else if (bottom > scroller.contentY + scroller.height) scroller.contentY = Math.max(0, bottom - scroller.height);
    }
    onCurrentChanged: {
        ensureVisible(current);
        if (!search) return;
        const row = current >= 0 ? repeater.itemAt(current) : null;
        const data = row?.modelData;
        if (data && Array.isArray(data.menuPath) && data.menuPath.length > 0)
            Popups.helpHover(data.menuPath, String(data.text ?? ""));
        else
            Popups.clearHelpPreview();
    }

    // macOS 27.3 measured menu geometry: 5pt inset, 242pt min width, 24pt row height,
    // 11pt separator height, 9pt continuous corner (13.7pt turn-in), 8pt highlight pill.
    readonly property int padding: 5
    readonly property int minWidth: 242
    readonly property int rowHeight: 24
    readonly property int separatorHeight: 11
    // Reserve a shared leading gutter when rows have checkmarks or marks
    // (icons in macOS 27 menus indent only their own row).
    readonly property bool hasGutter: rows.anyCheck

    // The field: exact macOS 27.3 Help search capsule (9pt top inset, 26pt tall, 360pt menu width, 3.5pt gap to first row).
    readonly property int fieldHeight: 26
    readonly property real fieldRoom: !search ? 0 : (4 + fieldHeight + (rows.implicitHeight > 0 ? 3.5 : 4))
    readonly property real naturalHeight: rows.implicitHeight + 2 * padding + fieldRoom
    readonly property bool overflow: maxHeight > 0 && naturalHeight > maxHeight

    implicitWidth: Math.max(search ? 360 : minWidth, rows.widest + 2 * padding)
    implicitHeight: overflow ? maxHeight : naturalHeight
    width: implicitWidth
    height: implicitHeight
    Accessible.role: Accessible.PopupMenu
    Accessible.name: Tr.t("Menu")

    // A shortcut as a Mac menu shows it. Ours come as text; an app's as its
    // DBusMenu key names, a list per key of the sequence, modifiers first
    // ([["Control", "Shift", "S"]]): modifiers as ⌃⌥⇧⌘ in that order, then
    // the key, arrows and editing keys as their symbols. On the Mac-first
    // keyboard (design/DECISIONS.md) Super is Command and keyd hands apps
    // Ctrl, so an app's Control is the ⌘ key, and its Super or Meta ⌃.
    // A terminal is handed Ctrl+Shift for ⌘, with or without ⇧ held
    // (docs/keyboard.md): its Ctrl+Shift+N is ⌘N, and a Ctrl of its own
    // without Shift is the Control key, but for ⌘- (keyd sends Ctrl+-).
    readonly property var modifierGlyphs: ({ Super: "⌃", Meta: "⌃", Alt: "⌥", Shift: "⇧", Control: "⌘" })
    readonly property bool terminal: Apps.keyLayer === "terminal"
    // Qt names keys as they print ("[", "Up"); others use X keysym names.
    readonly property var keyGlyphs: ({
        Up: "↑", Down: "↓", Left: "←", Right: "→", Return: "↩", Enter: "⌤", KP_Enter: "⌤", Tab: "⇥",
        Backtab: "⇤", ISO_Left_Tab: "⇤", Backspace: "⌫", BackSpace: "⌫", Del: "⌦", Delete: "⌦",
        Esc: "⎋", Escape: "⎋", PgUp: "⇞", PgDown: "⇟", Page_Up: "⇞", Page_Down: "⇟", Home: "↖", End: "↘",
        space: "Space", Space: "Space", plus: "+", KP_Add: "+", minus: "-", KP_Subtract: "-",
        KP_Multiply: "*", KP_Divide: "/", equal: "=", bracketleft: "[", bracketright: "]",
        period: ".", comma: ",", slash: "/", backslash: "\\", semicolon: ";", apostrophe: "'",
        grave: "`", bar: "|"
    })
    function shortcutText(shortcut) {
        if (!shortcut || typeof shortcut === "string") return shortcut ?? "";
        const hasMod = name => Object.prototype.hasOwnProperty.call(modifierGlyphs, name);
        const keys = [];
        for (let i = 0; i < shortcut.length; i++) {
            const names = Array.from(shortcut[i] ?? []);
            const key = names.filter(name => !hasMod(name) && name !== "Num").pop() ?? "";
            let mods = ["⌃", "⌥", "⇧", "⌘"].filter(glyph => names.some(name => hasMod(name) && modifierGlyphs[name] === glyph));
            if (terminal && mods.includes("⌘")) {
                if (mods.includes("⇧")) mods = mods.filter(glyph => glyph !== "⇧");
                else if (key !== "minus" && key !== "-") mods = ["⌃"].concat(mods.filter(glyph => glyph !== "⌘" && glyph !== "⌃"));
            }
            const glyph = Object.prototype.hasOwnProperty.call(keyGlyphs, key)
                ? keyGlyphs[key]
                : (key.length === 1 ? key.toUpperCase() : key);
            keys.push(mods.join("") + glyph);
        }
        return keys.join(" ");
    }
    // Split a rendered shortcut string (e.g. "⌥⌘⎋", "⌃⌘Q", "⇧⌘Space") into
    // fixed-column cells (one per modifier glyph + trailing key token) matching
    // macOS 27.3 NSMenu's aligned shortcut columns.
    function shortcutTokens(shortcut) {
        const text = shortcutText(shortcut);
        if (!text) return [];
        const mods = "⌃⌥⇧⌘";
        const tokens = [];
        let i = 0;
        while (i < text.length && mods.indexOf(text[i]) !== -1) {
            tokens.push(text[i]);
            i++;
        }
        const rest = text.slice(i);
        if (rest.length > 0) tokens.push(rest);
        return tokens;
    }

    // Keyboard: the Overlay forwards keys to the innermost menu.
    function move(step) {
        const count = repeater.count;
        if (count <= 0) return;
        const base = current < 0 ? (step > 0 ? -1 : count) : current;
        for (let i = 1; i <= count; i++) {
            const next = (base + step * i + count * 2) % count;
            const row = repeater.itemAt(next);
            if (row && !row.separator && !row.heading && !row.lifted && row.enabled) {
                current = next;
                return;
            }
        }
    }
    function jump(first) {
        const count = repeater.count;
        for (let i = 0; i < count; i++) {
            const idx = first ? i : (count - 1 - i);
            const row = repeater.itemAt(idx);
            if (row && !row.separator && !row.heading && !row.lifted && row.enabled) {
                current = idx;
                return;
            }
        }
    }
    function typeAhead(ch) {
        const c = String(ch ?? "").trim().toLowerCase();
        if (!c || search) return false;
        typed += c;
        clearTyped.restart();
        const findPrefix = (prefix) => {
            for (let i = 0; i < repeater.count; i++) {
                const row = repeater.itemAt(i);
                if (!row || row.separator || row.heading || row.lifted || !row.enabled) continue;
                const label = String(row.modelData?.text ?? "").trim().toLowerCase();
                if (label.startsWith(prefix)) return i;
            }
            return -1;
        };
        let idx = findPrefix(typed);
        if (idx < 0 && typed.length > 1) {
            typed = c;
            idx = findPrefix(typed);
        }
        if (idx >= 0) {
            current = idx;
            return true;
        }
        return false;
    }
    function activateCurrent() {
        if (current >= 0 && current < repeater.count)
            repeater.itemAt(current)?.activate();
    }
    function openCurrent() {
        if (current < 0 || current >= repeater.count) return false;
        const row = repeater.itemAt(current);
        if (row?.hasSubmenu) row.openSubmenu(true);
        return !!row?.hasSubmenu;
    }

    QsMenuOpener {
        id: opener
        menu: menu.handle
    }

    Glass {
        anchors.fill: parent
        material: "regular"
        // Readable non-compositor fallback tint (used only when ambrosia_glass.so is absent;
        // high opacity prevents busy unblurred windows behind from competing with menu labels).
        tint: Theme.dark ? Qt.rgba(0.15, 0.15, 0.16, 0.96) : Qt.rgba(0.96, 0.96, 0.97, 0.97)
        rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.18 : 0.34)
        edgeColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.44 : 0.26)
        radius: 14
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Clicks between rows land on the menu, not on the Overlay behind it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // The field of a menu that searches.
    readonly property bool searching: search && visible
    onSearchingChanged: {
        if (!searching) return;
        field.text = "";
        field.forceActiveFocus();
    }
    Connections {
        target: Popups
        enabled: menu.search
        function onQueryChanged() {
            menu.current = -1;
            if (field.text !== Popups.query) field.text = Popups.query;
        }
    }
    Rectangle {
        id: well
        visible: menu.search
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 9
        height: menu.fieldHeight
        radius: height / 2
        color: Theme.dark ? "#202020" : "#fcfcfc"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? "#9a9a9a" : "#767676")
            : (Theme.dark ? "#343434" : "#dddddd")

        Icon {
            id: magnifier
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 14
            weight: 2.1
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.58) : Qt.rgba(0, 0, 0, 0.50)
        }
        TextInput {
            id: field
            anchors { left: magnifier.right; right: clearBtn.visible ? clearBtn.left : parent.right; leftMargin: 4; rightMargin: 6; verticalCenter: parent.verticalCenter }
            Accessible.role: Accessible.EditableText
            Accessible.name: Tr.t("Search Help")
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            font.weight: 400
            font.variableAxes: ({ "opsz": Theme.text.body.size })
            renderType: Text.NativeRendering
            color: Theme.dark ? "#ffffff" : "#1c1c1e"
            selectionColor: Theme.textHighlight
            selectedTextColor: Theme.dark ? "#ffffff" : "#1c1c1e"
            selectByMouse: true
            clip: true
            focus: menu.searching
            onTextChanged: if (menu.searching) Popups.query = text
            Keys.forwardTo: menu.keysTo ? [menu.keysTo] : []
            cursorDelegate: Rectangle {
                width: 1.75
                radius: 0.875
                color: Theme.accent.bg
                visible: field.activeFocus && field.cursorVisible
            }
            // Keep macOS focus caret visible when Help search opens before platform focus settles.
            Rectangle {
                visible: menu.searching && !field.activeFocus && field.text === ""
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 1.75
                height: 15.5
                radius: 0.875
                color: Theme.accent.bg
            }

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                visible: field.text === ""
                text: Tr.t("Search")
                font.weight: 400
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.50) : Qt.rgba(0, 0, 0, 0.44)
            }
        }
        Rectangle {
            id: clearBtn
            visible: field.text !== ""
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Clear search")
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: Theme.dark ? "#9f9b99" : "#7f7d78"
            Label {
                anchors.centerIn: parent
                text: "×"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: Theme.dark ? "#1c1a19" : "#ffffff"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: field.text = ""
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: clearBtn.visible ? 22 : 0
            cursorShape: Qt.IBeamCursor
            onPressed: mouse => {
                field.forceActiveFocus();
                mouse.accepted = false;
            }
        }
    }

    Flickable {
        id: scroller
        x: menu.padding
        y: menu.padding + menu.fieldRoom
        width: menu.width - 2 * menu.padding
        height: menu.overflow ? Math.max(menu.rowHeight, menu.implicitHeight - 2 * menu.padding - menu.fieldRoom) : rows.implicitHeight
        contentWidth: width
        contentHeight: rows.implicitHeight
        clip: menu.overflow
        interactive: menu.overflow
        boundsBehavior: Flickable.StopAtBounds

    Column {
        id: rows
        property real widest: 0
        property bool anyCheck: false
        width: scroller.width

        Repeater {
            id: repeater
            model: !menu.handle ? menu.entries : menu.compose ? menu.compose(opener.children.values) : opener.children
            onItemAdded: rows.measure()
            onItemRemoved: rows.measure()

            MenuRow {}
        }

        function measure() {
            let widest = 0;
            let check = false;
            for (let i = 0; i < repeater.count; i++) {
                const r = repeater.itemAt(i);
                if (!r || r.lifted) continue;
                widest = Math.max(widest, r.implicitWidth ?? 0);
                if (r.checked || r.hasMark) check = true;
            }
            rows.anyCheck = check;
            rows.widest = widest;
            Qt.callLater(rows.tidy);
        }
        // Apps' menus can start or end on a separator, or have two in a row;
        // a menu only draws the ones between items.
        function tidy() {
            let afterItem = false;
            let pending = null;
            for (let i = 0; i < repeater.count; i++) {
                const row = repeater.itemAt(i);
                if (!row || row.lifted) continue;
                if (row.separator) {
                    row.collapsed = true;
                    if (afterItem && !pending) pending = row;
                } else {
                    if (pending) pending.collapsed = false;
                    pending = null;
                    afterItem = true;
                }
            }
            let cy = 0;
            let spotY = -1;
            for (let i = 0; i < repeater.count; i++) {
                const r = repeater.itemAt(i);
                if (!r || r.lifted || r.collapsed) continue;
                if (spotY < 0 && menu.spotlightText !== "" && !r.separator
                        && String(r.modelData.text ?? "").trim() === menu.spotlightText)
                    spotY = scroller.y + cy + r.height / 2 - scroller.contentY;
                cy += r.height;
            }
            menu.spotlightY = spotY;
        }
    }
    }

    // Subtle macOS overflow scroll indicators for tall menus (e.g. Settings -> View).
    Rectangle {
        visible: menu.overflow && scroller.contentY > 2
        x: menu.padding
        y: scroller.y
        width: scroller.width
        height: 16
        radius: 6
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.88) : Qt.rgba(0.96, 0.96, 0.97, 0.90) }
            GradientStop { position: 1.0; color: "transparent" }
        }
        Icon {
            anchors.centerIn: parent
            name: "right"
            rotation: -90
            size: 11
            color: Theme.color.label.secondary
        }
    }
    Rectangle {
        visible: menu.overflow && scroller.contentY < scroller.contentHeight - scroller.height - 2
        x: menu.padding
        y: scroller.y + scroller.height - height
        width: scroller.width
        height: 16
        radius: 6
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.88) : Qt.rgba(0.96, 0.96, 0.97, 0.90) }
        }
        Icon {
            anchors.centerIn: parent
            name: "right"
            rotation: 90
            size: 11
            color: Theme.color.label.secondary
        }
    }

    component MenuRow: Item {
        id: row

        required property var modelData
        required property int index

        readonly property bool separator: modelData.isSeparator === true || modelData.separator === true
        readonly property bool hasSubmenu: modelData.hasChildren === true || typeof modelData.submenu === "function"
        readonly property bool checked: modelData.checked === true || modelData.checkState === Qt.Checked
        readonly property bool hasMark: !checked && !separator && (modelData.mark ?? "") !== ""
        readonly property bool hasIcon: !checked && !separator && (modelData.icon ?? "") !== ""
        readonly property bool hasMenuGlyph: !checked && !separator && modelData.menuResult === true
        readonly property bool spotlighted: menu.spotlightText !== "" && !separator
            && String(modelData.text ?? "").trim() === menu.spotlightText
        readonly property bool highlighted: (menu.current === index || spotlighted) && enabled && !separator && !heading
        readonly property bool heading: modelData.heading === true
        readonly property int textLeft: heading ? 11 : ((menu.hasGutter || hasIcon || hasMenuGlyph) ? (menu.search ? 31 : 34) : 11)
        Accessible.role: separator ? Accessible.Separator : Accessible.MenuItem
        Accessible.name: String(modelData.text ?? "")
        Accessible.checked: checked
        property bool collapsed: false
        // The app's About, settings and Quit are in the menu bar's app menu
        // (MenuBar.appNameMenu), not here where the app has them.
        readonly property bool lifted: menu.handle !== null
            && (modelData === menu.lifted.about || modelData === menu.lifted.settings || modelData === menu.lifted.quit)
        onLiftedChanged: rows.measure()

        enabled: modelData.enabled !== false
        visible: !collapsed && !lifted
        width: rows.width
        height: collapsed || lifted ? 0 : separator ? menu.separatorHeight : menu.rowHeight
        implicitWidth: separator || lifted ? 0 : textLeft + label.implicitWidth + 12
            + (shortcutRow.visible ? Theme.space.s6 + shortcutRow.implicitWidth : 0)
            + (hasSubmenu ? Theme.space.s6 + 12 : 0)
        onImplicitWidthChanged: Qt.callLater(rows.measure)

        function activate() {
            if (separator || heading || !enabled) return;
            if (hasSubmenu) {
                openSubmenu(true);
                return;
            }
            // An app's item reaches the app before its menu closes; ours run
            // after, since they may open something else (a confirmation).
            if (typeof modelData.triggered === "function") {
                modelData.triggered();
                Popups.close();
            } else {
                const action = modelData.action;
                Popups.close();
                action?.();
            }
        }
        // From the keyboard, the submenu starts with its first row selected.
        function openSubmenu(fromKeyboard) {
            Popups.openSubmenu(menu.depth, typeof modelData.submenu === "function" ? modelData.submenu : modelData,
                Tr.isRtl ? (menu.x + menu.padding) : (menu.x + menu.width - menu.padding),
                menu.y + scroller.y + y - scroller.contentY, fromKeyboard === true);
        }

        Rectangle {
            visible: row.separator
            anchors.verticalCenter: parent.verticalCenter
            x: 11
            width: parent.width - 2 * x
            height: 1
            color: Theme.increaseContrast
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.32) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10))
        }

        Rectangle {
            visible: !row.separator
            anchors.fill: parent
            radius: 8
            color: Theme.accent.bg
            border.width: Theme.increaseContrast && row.highlighted ? 1 : 0
            border.color: Theme.accent.fg
            opacity: row.highlighted ? 1 : 0
        }

        Icon {
            visible: row.checked
            name: "check"
            size: 14
            anchors { left: parent.left; leftMargin: 11.5; verticalCenter: parent.verticalCenter }
            color: label.color
        }

        Icon {
            visible: row.hasIcon
            name: row.modelData.icon ?? ""
            size: menu.search ? 15 : 16
            anchors { left: parent.left; leftMargin: menu.search ? 11.5 : 10.5; verticalCenter: parent.verticalCenter }
            color: label.color
        }

        // macOS 26 miniature menu-card glyph on Help search Menu Items results
        Rectangle {
            visible: row.hasMenuGlyph
            anchors { left: parent.left; leftMargin: 11.5; verticalCenter: parent.verticalCenter }
            width: 15
            height: 11
            radius: 2
            color: "transparent"
            border.width: 1
            border.color: row.highlighted ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.72) : Qt.rgba(0, 0, 0, 0.62))

            Rectangle {
                x: 2.5; y: 2.2; width: 10; height: 1.4; radius: 0.7
                color: row.highlighted ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
            }
            Rectangle {
                x: 2.5; y: 4.8; width: 10; height: 2.0; radius: 0.8
                color: row.highlighted ? Theme.accent.fg : Theme.accent.bg
            }
            Rectangle {
                x: 2.5; y: 7.8; width: 7.5; height: 1.4; radius: 0.7
                color: row.highlighted ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
            }
        }

        // A sign of a row's own in the check mark's place (a window in
        // the Dock has a diamond).
        Label {
            visible: row.hasMark
            anchors { left: parent.left; leftMargin: 11.5 + (14 - width) / 2; verticalCenter: parent.verticalCenter }
            text: row.modelData.mark ?? ""
            font.pixelSize: 9
            color: label.color
        }

        Label {
            id: label
            visible: !row.separator
            anchors { left: parent.left; leftMargin: row.textLeft; verticalCenter: parent.verticalCenter; verticalCenterOffset: 0.5 }
            text: row.modelData.text ?? ""
            style: row.heading ? Theme.text.caption : Theme.text.body
            font.weight: row.heading ? Font.DemiBold : row.highlighted ? Font.Medium : Font.Normal
            color: row.heading ? Theme.color.label.secondary
                : !row.enabled ? Theme.color.label.tertiary
                : row.highlighted ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.94) : Qt.rgba(0, 0, 0, 0.88))
        }

        Row {
            id: shortcutRow
            readonly property var tokens: row.separator ? [] : menu.shortcutTokens(row.modelData.shortcut)
            visible: !row.separator && tokens.length > 0
            anchors { right: parent.right; rightMargin: 12.5; verticalCenter: parent.verticalCenter; verticalCenterOffset: 0.5 }
            spacing: 0

            Repeater {
                model: shortcutRow.tokens
                Item {
                    required property string modelData
                    width: Math.max(13.25, tokLabel.implicitWidth)
                    height: tokLabel.implicitHeight

                    Label {
                        id: tokLabel
                        anchors.centerIn: parent
                        text: parent.modelData
                        color: !row.enabled ? Theme.color.label.tertiary
                            : row.highlighted ? Theme.accent.fg
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.31) : Qt.rgba(0, 0, 0, 0.24))
                        opacity: row.highlighted ? 0.85 : 1
                    }
                }
            }
        }

        Icon {
            visible: row.hasSubmenu
            name: "right"
            size: 16.5
            weight: 2.8
            anchors { right: parent.right; rightMargin: 8.5; verticalCenter: parent.verticalCenter; verticalCenterOffset: 0.5 }
            transform: Scale { origin.x: 8.25; xScale: Tr.isRtl ? -1 : 1 }
            color: !row.enabled ? Theme.color.label.tertiary
                : row.highlighted ? Theme.accent.fg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.90) : Qt.rgba(0, 0, 0, 0.82))
            opacity: 1
        }

        // Takes the press, so it doesn't reach the Overlay's click-outside.
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            enabled: true
            onEntered: {
                menu.current = row.separator || row.heading || !row.enabled ? -1 : row.index;
                if (row.hasSubmenu && row.enabled) row.openSubmenu();
                else Popups.closeSubmenus(menu.depth);
            }
            onExited: {
                if (menu.current === row.index && !row.hasSubmenu)
                    menu.current = -1;
            }
            onClicked: row.activate()
        }
    }
}
