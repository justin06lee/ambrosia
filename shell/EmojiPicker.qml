import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Shapes
import Ambrosia
import "emoji.js" as Emoji

// The macOS 26 Emoji & Symbols picker (⌃⌘Space):
// - Search pill + Character Viewer / Symbols mode toggle (⌘) in header
// - Frequently Used + 8 Emoji categories OR full Unicode Symbols categories
//   (Technical ⌘⌥⌃⇧, Arrows, Math, Currency, Punctuation, Bullets & Stars, Greek)
// - Press-and-hold (or right-click) skin-tone popover (Fitzpatrick 🏻🏼🏽🏾🏿)
//   with per-emoji remembered tone in emoji.json
// - Selected emoji / symbol name footer bar above the category strip
// - Arrows move, Return or click inserts via ambrosia-input, Escape clears/closes
Item {
    id: panel

    readonly property Region blurArea: Region { item: panel; radius: 22 }
    readonly property var size: Theme.size.emoji
    property alias query: field.text
    // The chosen item, as its place in `flat`.
    property int current: 0
    // Where the pointer last was over the grid, while open.
    property var pointer: undefined
    // False = Emoji mode; True = Character Viewer / Unicode Symbols mode.
    property bool symbolsMode: false

    // Active skin-tone popover state: { base, name, x, y } or null.
    property var tonePopup: null
    readonly property var skinTones: ["", "\uD83C\uDFFB", "\uD83C\uDFFC", "\uD83C\uDFFD", "\uD83C\uDFFE", "\uD83C\uDFFF"]

    // Common skin-tone-capable single-codepoint emojis (hands, gestures, people).
    readonly property string toneCapableSet:
        "👍👎👊✊🤛🤜🤞✌️🤟🤘👌🤌🤏👈👉👆👇☝️✋🤚🖐️🖖👋🤙💪✍️🙏🦶🦵👂🦻👃"
        + "👶👧🧒👦👩🧑👨👵🧓👴👮🕵️💂🥷👷🫅🤴👸👳👲🧕🤵👰🤰🫃🫄🤱👼🎅🤶🦸🦹🧙🧚🧛🧜🧝"
        + "💆💇🚶🧍🧎🏃💃🕺🧖🧗🏇🏂🏌️🏄🚣🏊⛹️🏋️🚴🚵🤸🤽🤾🤹🧘🛀🛌👏🙌🫶👐🤲🤝💅"

    function supportsTone(emoji) {
        if (!emoji) return false;
        const base = stripTone(emoji);
        return toneCapableSet.indexOf(base) >= 0;
    }
    function stripTone(emoji) {
        return emoji.replace(/[\uD83C][\uDFFB-\uDFFF]/g, "");
    }
    function applyTone(base, tone) {
        if (!tone) return base;
        // Strip variation selector-16 before adding Fitzpatrick modifier (standard UTS #51).
        return base.replace(/\uFE0F/g, "") + tone;
    }
    function displayEmoji(base) {
        const saved = kept.tones[base];
        return saved ? applyTone(base, saved) : base;
    }

    // Unicode Symbols / Character Viewer catalog (macOS Character Viewer categories).
    readonly property var symbolGroups: [
        { title: "Technical", glyph: "gear", items: [
            ["⌘", "place of interest sign command"], ["⌥", "option key alt"], ["⌃", "up arrowhead control"],
            ["⇧", "upwards white arrow shift"], ["⎋", "broken circle escape"], ["⌫", "erase to the left delete backspace"],
            ["⌦", "erase to the right forward delete"], ["⏎", "return symbol enter"], ["⇥", "rightwards arrow to bar tab"],
            ["⇤", "leftwards arrow to bar backtab"], ["⇪", "upwards white arrow from bar caps lock"], ["⏏", "eject symbol"],
            ["⌤", "up arrowhead between two horizontal bars enter"], ["⇞", "upwards arrow with double stroke page up"], ["⇟", "downwards arrow with double stroke page down"],
            ["↖", "north west arrow home"], ["↘", "south east arrow end"], ["␣", "open box space"],
        ] },
        { title: "Arrows", glyph: "car", items: [
            ["←", "leftwards arrow"], ["→", "rightwards arrow"], ["↑", "upwards arrow"], ["↓", "downwards arrow"],
            ["↔", "left right arrow"], ["↕", "up down arrow"], ["↗", "north east arrow"], ["↙", "south west arrow"],
            ["⇐", "leftwards double arrow"], ["⇒", "rightwards double arrow"], ["⇑", "upwards double arrow"], ["⇓", "downwards double arrow"],
            ["⇔", "left right double arrow"], ["↺", "anticlockwise open circle arrow"], ["↻", "clockwise open circle arrow"],
            ["↩", "leftwards arrow with hook"], ["↪", "rightwards arrow with hook"], ["➜", "heavy round-tipped rightwards arrow"],
        ] },
        { title: "Math Symbols", glyph: "bulb", items: [
            ["±", "plus-minus sign"], ["×", "multiplication sign"], ["÷", "division sign"], ["≠", "not equal to"],
            ["≈", "almost equal to"], ["≤", "less-than or equal to"], ["≥", "greater-than or equal to"], ["∞", "infinity"],
            ["√", "square root"], ["∑", "n-ary summation sigma"], ["∏", "n-ary product"], ["∫", "integral"],
            ["∂", "partial differential"], ["∆", "increment delta"], ["∇", "nabla"], ["∈", "element of"],
            ["∉", "not an element of"], ["∅", "empty set"], ["∩", "intersection"], ["∪", "union"],
            ["∧", "logical and"], ["∨", "logical or"], ["¬", "not sign"], ["∀", "for all"],
            ["∃", "there exists"], ["°", "degree sign"], ["′", "prime"], ["″", "double prime"],
        ] },
        { title: "Punctuation & Currency", glyph: "cup", items: [
            ["—", "em dash"], ["–", "en dash"], ["…", "horizontal ellipsis"], ["•", "bullet"],
            ["·", "middle dot"], ["“", "left double quotation mark"], ["”", "right double quotation mark"], ["‘", "left single quotation mark"],
            ["’", "right single quotation mark"], ["«", "left-pointing double angle quotation"], ["»", "right-pointing double angle quotation"], ["§", "section sign"],
            ["¶", "pilcrow sign"], ["†", "dagger"], ["‡", "double dagger"], ["©", "copyright sign"],
            ["®", "registered sign"], ["™", "trade mark sign"], ["€", "euro sign"], ["£", "pound sign"],
            ["¥", "yen sign"], ["₩", "won sign"], ["¢", "cent sign"], ["₹", "indian rupee sign"],
        ] },
        { title: "Bullets & Stars", glyph: "heart", items: [
            ["★", "black star"], ["☆", "white star"], ["✦", "black four pointed star"], ["✧", "white four pointed star"],
            ["●", "black circle"], ["○", "white circle"], ["◆", "black diamond"], ["◇", "white diamond"],
            ["■", "black square"], ["□", "white square"], ["▲", "black up-pointing triangle"], ["△", "white up-pointing triangle"],
            ["▸", "black right-pointing small triangle"], ["▾", "black down-pointing small triangle"], ["✓", "check mark"], ["✔", "heavy check mark"],
            ["✕", "multiplication x"], ["✗", "ballot x"],
        ] },
        { title: "Greek", glyph: "flag", items: [
            ["α", "greek small letter alpha"], ["β", "greek small letter beta"], ["γ", "greek small letter gamma"], ["δ", "greek small letter delta"],
            ["ε", "greek small letter epsilon"], ["ζ", "greek small letter zeta"], ["η", "greek small letter eta"], ["θ", "greek small letter theta"],
            ["λ", "greek small letter lambda"], ["μ", "greek small letter mu"], ["π", "greek small letter pi"], ["ρ", "greek small letter rho"],
            ["σ", "greek small letter sigma"], ["τ", "greek small letter tau"], ["φ", "greek small letter phi"], ["ψ", "greek small letter psi"],
            ["ω", "greek small letter omega"], ["Ω", "greek capital letter omega"],
        ] },
    ]

    // Every emoji, read from emoji.js the first time this opens: a list of
    // { title, glyph, items }, an item { emoji, name, key, words }.
    property var groups: []
    readonly property var glyphs: ["face", "paw", "cup", "ball", "car", "bulb", "heart", "flag"]
    function load() {
        if (groups.length > 0) return;
        groups = Emoji.groups.map((group, at) => ({
            title: group[0],
            glyph: glyphs[at],
            items: group[1].split("\n").map(line => {
                const parts = line.split("\t");
                return { emoji: parts[0], name: parts[1], key: parts[1].toLowerCase(), words: parts[2] ?? "", isSymbol: false };
            }),
        }));
    }

    readonly property var mappedSymbolGroups: symbolGroups.map(g => ({
        title: g.title,
        glyph: g.glyph,
        items: g.items.map(pair => ({ emoji: pair[0], name: pair[1], key: pair[1].toLowerCase(), words: g.title.toLowerCase(), isSymbol: true })),
    }))

    // The ones chosen lately, newest first, kept between logins.
    readonly property var starters: ["😀", "😂", "🥰", "😎", "🤔", "😭", "👍", "🙏", "👏", "🎉", "❤️", "🔥", "✨", "✅", "👀", "💯", "🙌", "😅"]
    FileView {
        path: Quickshell.statePath("emoji.json")
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: kept
            property list<string> recent: []
            property var tones: ({})
        }
    }
    function remember(emoji) {
        kept.recent = [emoji].concat(kept.recent.filter(e => e !== emoji)).slice(0, size.recent);
    }
    function rememberTone(base, tone) {
        const next = Object.assign({}, kept.tones || {});
        if (tone) next[base] = tone;
        else delete next[base];
        kept.tones = next;
    }

    readonly property string wanted: query.trim().toLowerCase()
    readonly property var activeCatalog: symbolsMode ? mappedSymbolGroups : groups
    readonly property var sections: {
        if (activeCatalog.length === 0) return [];
        if (wanted !== "") return [{ title: "", glyph: "", items: find(wanted) }];
        if (symbolsMode) return mappedSymbolGroups;
        const byEmoji = {};
        for (const group of groups)
            for (const item of group.items) byEmoji[item.emoji] = item;
        const lately = kept.recent.concat(starters.filter(e => !kept.recent.includes(e)))
            .slice(0, 2 * size.columns).map(e => byEmoji[stripTone(e)] ? Object.assign({}, byEmoji[stripTone(e)], { emoji: e }) : null)
            .filter(item => item);
        return [{ title: "Frequently Used", glyph: "clock", items: lately }].concat(groups);
    }
    property var rows: []
    property var flat: []
    property var starts: []
    onSectionsChanged: {
        const rows = [], flat = [], starts = [];
        sections.forEach((section, at) => {
            starts.push(rows.length);
            if (section.title !== "") rows.push({ heading: section.title, section: at, cells: [] });
            for (let i = 0; i < section.items.length; i += size.columns) {
                const cells = section.items.slice(i, i + size.columns).map((item, column) => {
                    const shownChar = item.isSymbol ? item.emoji : displayEmoji(item.emoji);
                    const cell = {
                        emoji: shownChar,
                        base: stripTone(item.emoji),
                        name: item.name,
                        isSymbol: item.isSymbol === true,
                        index: flat.length,
                        row: rows.length,
                        column: column,
                    };
                    flat.push(cell);
                    return cell;
                });
                rows.push({ heading: "", section: at, cells: cells });
            }
        });
        panel.flat = flat;
        panel.starts = starts;
        panel.rows = rows;
        current = 0;
        tonePopup = null;
        list.positionViewAtBeginning();
    }

    readonly property var currentCell: flat[current] ?? null

    function find(q) {
        const parts = q.split(/\s+/).filter(part => part !== "");
        const found = [];
        // Search active catalog first, then the other catalog so searching "command" or "arrow" works anywhere!
        const catalogs = symbolsMode ? [mappedSymbolGroups, groups] : [groups, mappedSymbolGroups];
        for (const cat of catalogs) {
            for (const group of cat) {
                for (const item of group.items) {
                    const names = item.key.split(/[\s:,-]+/);
                    const words = item.words.split(" ");
                    let total = 0;
                    for (const part of parts) {
                        let score = 0;
                        if (item.key === part) score = 7;
                        else if (names.includes(part)) score = 6;
                        else if (item.key.startsWith(part)) score = 5;
                        else if (names.some(word => word.startsWith(part))) score = 4;
                        else if (words.includes(part)) score = 3;
                        else if (words.some(word => word.startsWith(part))) score = 2;
                        if (score === 0) {
                            total = 0;
                            break;
                        }
                        total += score;
                    }
                    if (total > 0) found.push({ item: item, score: total, at: found.length });
                }
            }
        }
        found.sort((a, b) => b.score - a.score || a.at - b.at);
        return found.slice(0, 20 * size.columns).map(entry => entry.item);
    }

    function move(dx, dy) {
        tonePopup = null;
        const cell = flat[current];
        if (!cell) return;
        let next = current;
        if (dx !== 0) {
            next = Math.max(0, Math.min(flat.length - 1, current + dx));
        } else {
            let row = cell.row + dy;
            while (rows[row] && rows[row].cells.length === 0) row += dy;
            if (!rows[row]) return;
            const cells = rows[row].cells;
            next = cells[Math.min(cell.column, cells.length - 1)].index;
        }
        current = next;
        list.positionViewAtIndex(flat[next].row, ListView.Contain);
    }
    function accept() {
        const cell = flat[current];
        if (cell) choose(cell.emoji);
    }
    function choose(emoji) {
        tonePopup = null;
        if (!symbolsMode) remember(emoji);
        Popups.close();
        typist.emoji = emoji;
        typist.running = true;
    }
    Process {
        id: typist
        property string emoji: ""
        command: ["/usr/lib/ambrosia/ambrosia-input", "type", emoji]
        onExited: code => {
            if (code !== 0) Quickshell.clipboardText = emoji;
        }
    }
    function jump(section) {
        tonePopup = null;
        if (starts[section] === undefined) return;
        list.positionViewAtIndex(starts[section], ListView.Beginning);
        const first = rows.slice(starts[section]).find(row => row.cells.length > 0);
        if (first) current = first.cells[0].index;
    }

    onVisibleChanged: {
        if (!visible) {
            tonePopup = null;
            return;
        }
        load();
        field.text = "";
        current = 0;
        pointer = undefined;
        tonePopup = null;
        list.positionViewAtBeginning();
        field.forceActiveFocus();
        field.cursorVisible = true;
    }

    width: size.columns * size.cell + 2 * size.padding
    height: size.padding + size.field + Theme.space.s2 + list.height + 24 + 1 + size.bar

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 22
        tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.11, 0.86) : Qt.rgba(0.97, 0.97, 0.98, 0.88)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(1, 1, 1, 0.90)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
        onPressed: {
            panel.tonePopup = null;
            field.forceActiveFocus();
        }
    }

    // Header row: pill Search field + macOS Character Viewer / Symbols toggle button (⌘).
    Item {
        id: header
        x: panel.size.padding
        y: panel.size.padding
        width: parent.width - 2 * panel.size.padding
        height: panel.size.field

        Rectangle {
            id: well
            anchors { left: parent.left; right: modeBtn.left; rightMargin: 6; top: parent.top; bottom: parent.bottom }
            radius: height / 2
            color: Theme.dark ? "#565554" : "#e8e8ea"
            border.width: 0.5
            border.color: field.activeFocus ? "transparent" : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08))

            // macOS 26 full-capsule blue outer focus ring on the Emoji Search pill.
            Rectangle {
                visible: field.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: well.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Theme.dark ? "#2f648f" : "#90aef5"
            }

            Icon {
                id: magnifier
                x: Theme.space.s2
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 14
                color: Theme.color.label.secondary
            }

            TextInput {
                id: field
                anchors { left: magnifier.right; right: clearBtn.visible ? clearBtn.left : parent.right; leftMargin: Theme.space.s1_5; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.body.size
                color: Theme.color.label.primary
                selectionColor: Theme.accent.highlight
                clip: true
                focus: panel.visible
                readOnly: true

                Keys.onPressed: event => {
                    const command = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                    switch (event.key) {
                    case Qt.Key_Backspace:
                    case Qt.Key_Delete:
                        if (command) text = "";
                        else if (selectedText !== "") remove(selectionStart, selectionEnd);
                        else if (cursorPosition > 0) remove(cursorPosition - 1, cursorPosition);
                        break;
                    case Qt.Key_Escape:
                        if (panel.tonePopup) panel.tonePopup = null;
                        else if (text !== "") text = "";
                        else Popups.close();
                        break;
                    case Qt.Key_Left:
                        panel.move(-1, 0);
                        break;
                    case Qt.Key_Right:
                        panel.move(1, 0);
                        break;
                    case Qt.Key_Up:
                        panel.move(0, -1);
                        break;
                    case Qt.Key_Down:
                        panel.move(0, 1);
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        panel.accept();
                        break;
                    default:
                        if (event.matches(StandardKey.Paste)) {
                            write(Quickshell.clipboardText.split("\n")[0]);
                            break;
                        }
                        if (command || (event.modifiers & Qt.AltModifier) || event.text === "" || event.text.charCodeAt(0) < 32 || event.text.charCodeAt(0) === 127)
                            return;
                        write(event.text);
                    }
                    event.accepted = true;
                }
                function write(letters) {
                    if (selectedText !== "") remove(selectionStart, selectionEnd);
                    insert(cursorPosition, letters);
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: field.text === ""
                    text: panel.symbolsMode ? "Search Symbols" : "Search"
                    color: Theme.dark ? "#b8b7b6" : Theme.color.label.tertiary
                }
            }

            // Clear search circle button
            Rectangle {
                id: clearBtn
                visible: field.text !== ""
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 15
                height: 15
                radius: 7.5
                color: Theme.color.label.tertiary
                Text {
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: Theme.dark ? "#1e1e1e" : "#ffffff"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: field.text = ""
                }
            }
        }

        // Character Viewer / Symbols mode toggle pill (⌘)
        Rectangle {
            id: modeBtn
            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
            width: height
            radius: height / 2
            color: panel.symbolsMode
                ? Theme.accent.bg
                : (modeMouse.containsMouse ? Theme.color.fill.primary : Theme.color.fill.secondary)
            border.width: 0.5
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)

            Text {
                anchors.centerIn: parent
                text: panel.symbolsMode ? "😀" : "⌘"
                font.family: panel.symbolsMode ? "Noto Color Emoji" : Theme.uiFont
                font.pixelSize: panel.symbolsMode ? 14 : 13
                font.weight: Font.Medium
                color: panel.symbolsMode ? Theme.accent.fg : Theme.color.label.primary
            }

            MouseArea {
                id: modeMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    panel.tonePopup = null;
                    panel.symbolsMode = !panel.symbolsMode;
                    field.forceActiveFocus();
                }
            }
        }
    }

    // The grid: a list of its lines, so only the ones in view are drawn.
    ListView {
        id: list
        anchors { top: header.bottom; topMargin: Theme.space.s2 }
        x: panel.size.padding
        width: panel.size.columns * panel.size.cell
        height: panel.size.rows * panel.size.cell
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: panel.rows
        onContentYChanged: panel.tonePopup = null
        readonly property int section: (contentY, panel.rows[Math.max(0, indexAt(0, contentY + 1))]?.section ?? 0)

        delegate: Item {
            id: line
            required property var modelData
            width: list.width
            height: modelData.heading !== "" ? panel.size.heading : panel.size.cell

            Label {
                visible: line.modelData.heading !== ""
                x: Theme.space.s1
                anchors { bottom: parent.bottom; bottomMargin: Theme.space.s1 }
                text: line.modelData.heading.toUpperCase()
                style: Theme.text.caption
                font.weight: Font.DemiBold
                font.letterSpacing: 0.4
                color: Theme.color.label.secondary
            }

            Row {
                Repeater {
                    model: line.modelData.cells

                    Item {
                        id: cell
                        required property var modelData
                        readonly property bool chosen: modelData.index === panel.current
                        readonly property bool hasTones: !modelData.isSymbol && panel.supportsTone(modelData.base)
                        width: panel.size.cell
                        height: panel.size.cell

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            radius: 8
                            color: Theme.color.fill.primary
                            visible: cell.chosen
                        }
                        Text {
                            anchors.centerIn: parent
                            text: cell.modelData.emoji
                            font.family: cell.modelData.isSymbol ? Theme.uiFont : "Noto Color Emoji"
                            font.pixelSize: cell.modelData.isSymbol ? 18 : panel.size.glyph
                            color: Theme.color.label.primary
                            renderType: Text.QtRendering
                        }
                        // Tiny bottom-right skin-tone dot indicator on tone-capable emojis when hovered
                        Rectangle {
                            visible: cell.chosen && cell.hasTones
                            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 3; bottomMargin: 3 }
                            width: 4
                            height: 4
                            radius: 2
                            color: Theme.color.label.tertiary
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            function point() {
                                const at = mapToItem(null, mouseX, mouseY);
                                const moved = panel.pointer !== undefined && (at.x !== panel.pointer.x || at.y !== panel.pointer.y);
                                panel.pointer = at;
                                if (moved) panel.current = cell.modelData.index;
                            }
                            function openTones() {
                                if (!cell.hasTones) return;
                                const pt = cell.mapToItem(panel, cell.width / 2, 0);
                                panel.tonePopup = { base: cell.modelData.base, name: cell.modelData.name, x: pt.x, y: pt.y };
                            }
                            onEntered: point()
                            onPositionChanged: point()
                            onPressAndHold: openTones()
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    openTones();
                                    return;
                                }
                                if (panel.tonePopup) {
                                    panel.tonePopup = null;
                                    return;
                                }
                                panel.choose(cell.modelData.emoji);
                            }
                        }
                    }
                }
            }
        }

        Label {
            visible: panel.rows.length === 0 && panel.activeCatalog.length > 0
            anchors.centerIn: parent
            text: panel.symbolsMode ? "No Symbols Found" : "No Emoji Found"
            color: Theme.color.label.secondary
        }
    }

    // macOS Emoji / Character name footer bar (shows hovered/selected name + skin-tone hint)
    Item {
        id: nameBar
        anchors.top: list.bottom
        x: panel.size.padding
        width: list.width
        height: 24

        Label {
            anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter }
            width: toneHint.visible ? parent.width - toneHint.width - 12 : parent.width - 8
            elide: Text.ElideRight
            text: panel.currentCell ? panel.currentCell.name : ""
            style: Theme.text.caption
            font.weight: Font.Medium
            color: Theme.color.label.secondary
        }
        Label {
            id: toneHint
            visible: panel.currentCell !== null && !panel.currentCell.isSymbol && panel.supportsTone(panel.currentCell.base)
            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
            text: "Hold for tone"
            style: Theme.text.caption
            color: Theme.color.label.tertiary
        }
    }

    Rectangle {
        id: rule
        anchors.top: nameBar.bottom
        width: parent.width
        height: 1
        color: Theme.color.separator
    }

    // Category strip at the bottom.
    Row {
        id: strip
        anchors { top: rule.bottom; horizontalCenter: parent.horizontalCenter }
        height: panel.size.bar
        opacity: panel.wanted === "" ? 1 : 0.35

        readonly property var tabsModel: {
            if (panel.symbolsMode) return panel.mappedSymbolGroups;
            return panel.wanted === "" ? panel.sections : (panel.groups.length > 0 ? [{ glyph: "clock" }].concat(panel.groups) : []);
        }

        Repeater {
            model: strip.tabsModel

            Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool here: panel.wanted === "" && list.section === index
                width: strip.tabsModel.length > 0 ? list.width / strip.tabsModel.length : 32
                height: strip.height

                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    radius: 14
                    color: tab.here
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.09))
                        : (press.containsMouse && panel.wanted === "" ? Theme.color.fill.secondary : "transparent")
                    border.width: tab.here ? 0.5 : 0
                    border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.08)
                }
                Icon {
                    anchors.centerIn: parent
                    name: tab.modelData.glyph
                    size: 17
                    color: tab.here ? Theme.color.label.primary : Theme.color.label.secondary
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: panel.wanted === ""
                    onClicked: panel.jump(tab.index)
                }
            }
        }
    }

    // Floating macOS 26 Liquid Glass Skin-Tone Picker Popover (Fitzpatrick modifiers).
    Item {
        id: toneOverlay
        visible: panel.tonePopup !== null
        z: 10
        width: 6 * 34 + 12
        height: 44
        x: panel.tonePopup ? Math.max(8, Math.min(panel.width - width - 8, panel.tonePopup.x - width / 2)) : 0
        y: panel.tonePopup ? Math.max(8, panel.tonePopup.y - height - 4) : 0

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.dark ? "#e8343332" : "#f5fafafa"
            border.width: 0.75
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.14)
            clip: true
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.75
                radius: height / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.dark ? "#20ffffff" : "#80ffffff" }
                    GradientStop { position: 0.22; color: "transparent" }
                    GradientStop { position: 0.80; color: "transparent" }
                    GradientStop { position: 1.0; color: Theme.dark ? "#18ffffff" : "transparent" }
                }
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 0

            Repeater {
                model: panel.skinTones

                Item {
                    id: toneCell
                    required property string modelData
                    readonly property string variant: panel.tonePopup ? panel.applyTone(panel.tonePopup.base, modelData) : ""
                    width: 34
                    height: 34

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 8
                        color: toneMouse.containsMouse ? Theme.color.fill.primary : "transparent"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: toneCell.variant
                        font.family: "Noto Color Emoji"
                        font.pixelSize: 22
                        renderType: Text.QtRendering
                    }
                    MouseArea {
                        id: toneMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (panel.tonePopup)
                                panel.rememberTone(panel.tonePopup.base, toneCell.modelData);
                            panel.choose(toneCell.variant);
                        }
                    }
                }
            }
        }
    }
}
