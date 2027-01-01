import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import "emoji.js" as Emoji

// The macOS 27 Emoji & Symbols compact popover (⌃⌘Space):
// - Top Search capsule (300×28 pt, blue focus ring) directly at top (no 36 pt title strip)
// - Frequently Used + 8 Emoji categories OR full Unicode Symbols categories
//   (Technical ⌘⌥⌃⇧, Arrows, Math, Currency, Punctuation, Bullets & Stars, Greek)
// - Press-and-hold (or right-click) skin-tone popover (Fitzpatrick 🏻🏼🏽🏾🏿)
//   with per-emoji remembered tone in emoji.json
// - Bottom category strip with trailing '>' Symbols / Character Viewer mode toggle
// - Arrows move, Return or click inserts via ambrosia-input, Escape clears/closes
Item {
    id: panel
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    readonly property Region blurArea: Region { item: panel; radius: 20 }
    readonly property var size: Theme.size.emoji
    property alias query: field.text
    // The chosen item, as its place in `flat`.
    property int current: 0
    // Where the pointer last was over the grid, while open.
    property var pointer: undefined
    // Whether the user has hovered or arrow-navigated (no stale selection box on initial open, matching macOS 26).
    property bool highlightActive: false
    // False = Emoji mode; True = Character Viewer / Unicode Symbols mode.
    property bool symbolsMode: false

    // Active skin-tone popover state: { base, name, x, y } or null, plus keyboard focus index (0..5).
    property var tonePopup: null
    property int toneIndex: 0
    readonly property var skinTones: ["", "\uD83C\uDFFB", "\uD83C\uDFFC", "\uD83C\uDFFD", "\uD83C\uDFFE", "\uD83C\uDFFF"]

    // Common skin-tone-capable single-codepoint emojis (hands, gestures, people),
    // normalized without VS16 (\uFE0F) into an exact lookup map so partial UTF-16
    // substrings never false-match and VS16 differences (e.g. ✌ vs ✌️) always match.
    readonly property var toneCapableList: [
        "👍","👎","👊","✊","🤛","🤜","🤞","✌️","🤟","🤘","👌","🤌","🤏","👈","👉","👆","👇","☝️","✋","🤚","🖐️","🖖","👋","🤙","💪","✍️","🙏","🦶","🦵","👂","🦻","👃",
        "👶","👧","🧒","👦","👩","🧑","👨","👵","🧓","👴","👮","🕵️","💂","🥷","👷","🫅","🤴","👸","👳","👲","🧕","🤵","👰","🤰","🫃","🫄","🤱","👼","🎅","🤶","🦸","🦹","🧙","🧚","🧛","🧜","🧝",
        "💆","💇","🚶","🧍","🧎","🏃","💃","🕺","🧖","🧗","🏇","🏂","🏌️","🏄","🚣","🏊","⛹️","🏋️","🚴","🚵","🤸","🤽","🤾","🤹","🧘","🛀","🛌","👏","🙌","🫶","👐","🤲","🤝","💅",
    ]
    readonly property var toneCapableMap: {
        const m = Object.create(null);
        for (const e of toneCapableList)
            m[e.replace(/\uFE0F/g, "")] = true;
        return m;
    }

    function supportsTone(emoji) {
        if (!emoji) return false;
        const base = stripTone(emoji).replace(/\uFE0F/g, "");
        return base !== "" && toneCapableMap[base] === true;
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
        const tones = kept.tones;
        const saved = (tones && Object.prototype.hasOwnProperty.call(tones, base)) ? tones[base] : "";
        return saved ? applyTone(base, saved) : base;
    }

    // Unicode Symbols / Character Viewer catalog (macOS Character Viewer categories).
    readonly property var symbolGroups: [
        { enTitle: "Technical", title: Tr.t("Technical"), glyph: "gear", items: [
            ["⌘", "place of interest sign command"], ["⌥", "option key alt"], ["⌃", "up arrowhead control"],
            ["⇧", "upwards white arrow shift"], ["⎋", "broken circle escape"], ["⌫", "erase to the left delete backspace"],
            ["⌦", "erase to the right forward delete"], ["⏎", "return symbol enter"], ["⇥", "rightwards arrow to bar tab"],
            ["⇤", "leftwards arrow to bar backtab"], ["⇪", "upwards white arrow from bar caps lock"], ["⏏", "eject symbol"],
            ["⌤", "up arrowhead between two horizontal bars enter"], ["⇞", "upwards arrow with double stroke page up"], ["⇟", "downwards arrow with double stroke page down"],
            ["↖", "north west arrow home"], ["↘", "south east arrow end"], ["␣", "open box space"],
        ] },
        { enTitle: "Arrows", title: Tr.t("Arrows"), glyph: "car", items: [
            ["←", "leftwards arrow"], ["→", "rightwards arrow"], ["↑", "upwards arrow"], ["↓", "downwards arrow"],
            ["↔", "left right arrow"], ["↕", "up down arrow"], ["↗", "north east arrow"], ["↙", "south west arrow"],
            ["⇐", "leftwards double arrow"], ["⇒", "rightwards double arrow"], ["⇑", "upwards double arrow"], ["⇓", "downwards double arrow"],
            ["⇔", "left right double arrow"], ["↺", "anticlockwise open circle arrow"], ["↻", "clockwise open circle arrow"],
            ["↩", "leftwards arrow with hook"], ["↪", "rightwards arrow with hook"], ["➜", "heavy round-tipped rightwards arrow"],
        ] },
        { enTitle: "Math Symbols", title: Tr.t("Math Symbols"), glyph: "bulb", items: [
            ["±", "plus-minus sign"], ["×", "multiplication sign"], ["÷", "division sign"], ["≠", "not equal to"],
            ["≈", "almost equal to"], ["≤", "less-than or equal to"], ["≥", "greater-than or equal to"], ["∞", "infinity"],
            ["√", "square root"], ["∑", "n-ary summation sigma"], ["∏", "n-ary product"], ["∫", "integral"],
            ["∂", "partial differential"], ["∆", "increment delta"], ["∇", "nabla"], ["∈", "element of"],
            ["∉", "not an element of"], ["∅", "empty set"], ["∩", "intersection"], ["∪", "union"],
            ["∧", "logical and"], ["∨", "logical or"], ["¬", "not sign"], ["∀", "for all"],
            ["∃", "there exists"], ["°", "degree sign"], ["′", "prime"], ["″", "double prime"],
        ] },
        { enTitle: "Punctuation & Currency", title: Tr.t("Punctuation & Currency"), glyph: "cup", items: [
            ["—", "em dash"], ["–", "en dash"], ["…", "horizontal ellipsis"], ["•", "bullet"],
            ["·", "middle dot"], ["“", "left double quotation mark"], ["”", "right double quotation mark"], ["‘", "left single quotation mark"],
            ["’", "right single quotation mark"], ["«", "left-pointing double angle quotation"], ["»", "right-pointing double angle quotation"], ["§", "section sign"],
            ["¶", "pilcrow sign"], ["†", "dagger"], ["‡", "double dagger"], ["©", "copyright sign"],
            ["®", "registered sign"], ["™", "trade mark sign"], ["€", "euro sign"], ["£", "pound sign"],
            ["¥", "yen sign"], ["₩", "won sign"], ["¢", "cent sign"], ["₹", "indian rupee sign"],
        ] },
        { enTitle: "Bullets & Stars", title: Tr.t("Bullets & Stars"), glyph: "heart", items: [
            ["★", "black star"], ["☆", "white star"], ["✦", "black four pointed star"], ["✧", "white four pointed star"],
            ["●", "black circle"], ["○", "white circle"], ["◆", "black diamond"], ["◇", "white diamond"],
            ["■", "black square"], ["□", "white square"], ["▲", "black up-pointing triangle"], ["△", "white up-pointing triangle"],
            ["▸", "black right-pointing small triangle"], ["▾", "black down-pointing small triangle"], ["✓", "check mark"], ["✔", "heavy check mark"],
            ["✕", "multiplication x"], ["✗", "ballot x"],
        ] },
        { enTitle: "Greek", title: Tr.t("Greek"), glyph: "flag", items: [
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
    readonly property var glyphs: ["face", "dog", "appleFruit", "soccer", "car", "bulb", "heart", "flag"]
    // Leading Smileys order matching macOS 27.3's first three Smileys rows.
    readonly property var smileyHead: [
        "😀", "😃", "😄", "😁", "😆", "🥹",
        "😅", "😂", "🤣", "🥲", "☺️", "😊",
        "😇", "🙂", "🙃", "😉", "😌", "😍",
    ]
    function load() {
        if (groups.length > 0) return;
        groups = Emoji.groups.map((group, at) => {
            let items = String(group[1] ?? "").split("\n").filter(Boolean).map(line => {
                const parts = line.split("\t");
                const name = parts[1] ?? "";
                return { emoji: parts[0] ?? "", name: name, key: name.toLowerCase(), words: parts[2] ?? "", isSymbol: false };
            }).filter(item => item.emoji !== "");
            if (at === 0) {
                const byEmoji = Object.create(null);
                for (const item of items) byEmoji[item.emoji] = item;
                const lead = [];
                const seen = Object.create(null);
                for (const e of smileyHead) {
                    if (byEmoji[e]) { lead.push(byEmoji[e]); seen[e] = true; }
                }
                items = lead.concat(items.filter(item => !seen[item.emoji]));
            }
            return { title: Tr.t(group[0]), glyph: glyphs[at] ?? "face", items: items };
        });
    }

    readonly property var mappedSymbolGroups: symbolGroups.map(g => ({
        title: g.title,
        glyph: g.glyph,
        items: g.items.map(pair => ({ emoji: pair[0], name: pair[1], key: pair[1].toLowerCase(), words: (g.enTitle || g.title).toLowerCase(), isSymbol: true })),
    }))

    // The ones chosen lately, newest first, kept between logins (30 = 5 rows × 6 cols, matching macOS 27).
    readonly property var starters: [
        "😭", "😂", "🥲", "😔", "🔥", "✋",
        "💯", "🧊", "💪", "❤️", "😍", "😒",
        "👌", "☺️", "😊", "😘", "😩", "💕",
        "😏", "😁", "😳", "👍", "✌️", "😉",
        "😌", "💁", "🙈", "😎", "🎶", "👀",
    ]
    FileView {
        path: Quickshell.statePath("emoji.json")
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: kept
            property list<string> recent: []
            property list<string> favorites: []
            property var tones: ({})
        }
    }
    property bool copiedToast: false
    property string copiedToastText: "Copied"
    Timer {
        id: copiedTimer
        interval: 900
        onTriggered: panel.copiedToast = false
    }
    function isSafeGlyph(emoji) {
        return typeof emoji === "string" && emoji.length > 0 && emoji.length <= 64 && !/[\r\n\0]/.test(emoji);
    }
    function isFavorite(emoji) {
        return !!emoji && kept.favorites.includes(emoji);
    }
    function toggleFavorite(emoji) {
        if (!isSafeGlyph(emoji)) return;
        kept.favorites = kept.favorites.includes(emoji)
            ? kept.favorites.filter(e => e !== emoji)
            : [emoji].concat(kept.favorites).slice(0, 36);
    }
    function copyCurrent() {
        if (!currentCell) return;
        Session.copyText(currentCell.emoji);
        copiedToastText = Tr.t("Copied");
        copiedToast = true;
        copiedTimer.restart();
    }
    function copyCodepoint() {
        if (!currentCell) return;
        const cp = codepointLabel(currentCell.emoji);
        if (!cp) return;
        Session.copyText(cp);
        copiedToastText = Tr.fmt("Copied %1", cp);
        copiedToast = true;
        copiedTimer.restart();
    }
    function remember(emoji) {
        if (!isSafeGlyph(emoji)) return;
        kept.recent = [emoji].concat(kept.recent.filter(e => e !== emoji)).slice(0, size.recent);
    }
    function rememberTone(base, tone) {
        if (!base || base === "__proto__" || base === "constructor" || base === "prototype") return;
        const next = Object.assign(Object.create(null), kept.tones || {});
        if (tone) next[base] = tone;
        else delete next[base];
        kept.tones = next;
    }

    readonly property string wanted: query.trim().toLowerCase()
    readonly property var activeCatalog: symbolsMode ? mappedSymbolGroups : groups
    readonly property var sections: {
        if (activeCatalog.length === 0) return [];
        if (wanted !== "") return [{ title: "", glyph: "", items: find(wanted) }];
        const lookup = Object.create(null);
        for (const group of groups)
            for (const item of group.items) lookup[item.emoji] = item;
        for (const group of mappedSymbolGroups)
            for (const item of group.items) lookup[item.emoji] = item;
        const favItems = kept.favorites
            .map(e => lookup[e] ?? (lookup[stripTone(e)] ? Object.assign({}, lookup[stripTone(e)], { emoji: e }) : null))
            .filter(item => item && (symbolsMode ? item.isSymbol : !item.isSymbol));
        if (symbolsMode)
            return (favItems.length > 0 ? [{ title: Tr.t("Favorites"), glyph: "heart", items: favItems }] : []).concat(mappedSymbolGroups);
        const lately = kept.recent.concat(starters.filter(e => !kept.recent.includes(e)))
            .slice(0, 5 * size.columns).map(e => lookup[stripTone(e)] ? Object.assign({}, lookup[stripTone(e)], { emoji: e }) : null)
            .filter(item => item);
        const head = [{ title: Tr.t("Frequently Used"), glyph: "clock", items: lately }];
        if (favItems.length > 0)
            head.push({ title: Tr.t("Favorites"), glyph: "heart", items: favItems });
        return head.concat(groups);
    }
    property var rows: []
    property var flat: []
    property var starts: []
    onSectionsChanged: {
        const rows = [], flat = [], starts = [];
        sections.forEach((section, at) => {
            starts.push(rows.length);
            // macOS 26 compact Emoji picker separates groups with a clean 10 pt gap (no uppercase text banners);
            // Symbols mode keeps quiet category headers so Technical/Arrows/Math/Greek stay legible.
            if (section.title !== "" && (panel.symbolsMode || at > 0))
                rows.push({ heading: panel.symbolsMode ? section.title : "", gap: !panel.symbolsMode, section: at, cells: [] });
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
                rows.push({ heading: "", gap: false, section: at, cells: cells });
            }
        });
        panel.flat = flat;
        panel.starts = starts;
        panel.rows = rows;
        current = 0;
        highlightActive = false;
        tonePopup = null;
        list.positionViewAtBeginning();
    }

    readonly property var currentCell: flat[current] ?? null

    function codepointLabel(ch) {
        if (!ch) return "";
        const cp = ch.codePointAt(0);
        if (cp === undefined) return "";
        return "U+" + cp.toString(16).toUpperCase().padStart(4, "0");
    }
    function titleCase(s) {
        if (!s) return "";
        return s.replace(/\b\w/g, c => c.toUpperCase());
    }

    function find(q) {
        const trimmed = q.trim();
        const parts = trimmed.split(/\s+/).filter(part => part !== "");
        const found = [];
        let exactCp = -1;
        const cpMatch = trimmed.match(/^(?:u\+|0x)([0-9a-f]{2,6})$/i) || trimmed.match(/^([0-9a-f]{4,6})$/i);
        if (cpMatch) {
            const parsed = parseInt(cpMatch[1], 16);
            if (parsed >= 0x21 && parsed <= 0x10FFFF && !(parsed >= 0x7F && parsed <= 0x9F) && !(parsed >= 0xD800 && parsed <= 0xDFFF))
                exactCp = parsed;
        }
        let cpMatchedCatalog = false;
        // Search active catalog first, then the other catalog so searching "command" or "arrow" works anywhere!
        const catalogs = symbolsMode ? [mappedSymbolGroups, groups] : [groups, mappedSymbolGroups];
        for (const cat of catalogs) {
            for (const group of cat) {
                for (const item of group.items) {
                    const itemCp = item.emoji ? item.emoji.codePointAt(0) : -1;
                    if (exactCp >= 0 && itemCp === exactCp) {
                        cpMatchedCatalog = true;
                        found.push({ item: item, score: 100, at: found.length });
                        continue;
                    }
                    if (trimmed !== "" && (item.emoji === trimmed || stripTone(item.emoji) === trimmed)) {
                        found.push({ item: item, score: 90, at: found.length });
                        continue;
                    }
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
        if (exactCp >= 0 && !cpMatchedCatalog) {
            const hex = "U+" + exactCp.toString(16).toUpperCase().padStart(4, "0");
            found.unshift({
                item: { emoji: String.fromCodePoint(exactCp), name: "unicode " + hex.toLowerCase(), key: hex.toLowerCase(), words: "unicode", isSymbol: true },
                score: 100,
                at: -1,
            });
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
        highlightActive = true;
        list.positionViewAtIndex(flat[next].row, ListView.Contain);
    }
    function accept() {
        const cell = flat[current];
        if (cell) choose(cell.emoji);
    }
    function choose(emoji) {
        if (!isSafeGlyph(emoji)) return;
        tonePopup = null;
        remember(emoji);
        Popups.close();
        if (typist.running) typist.running = false;
        typist.emoji = emoji;
        typist.running = true;
    }
    Process {
        id: typist
        property string emoji: ""
        command: ["/usr/lib/ambrosia/ambrosia-input", "type", emoji]
        onExited: code => {
            if (code !== 0) Session.copyText(emoji);
        }
    }
    function jump(section) {
        tonePopup = null;
        if (starts[section] === undefined) return;
        list.positionViewAtIndex(starts[section], ListView.Beginning);
        const first = rows.slice(starts[section]).find(row => row.cells.length > 0);
        if (first) current = first.cells[0].index;
    }

    Component.onCompleted: {
        if (visible) load();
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
        highlightActive = false;
        tonePopup = null;
        list.positionViewAtBeginning();
        field.forceActiveFocus();
        field.cursorVisible = true;
    }

    // Exact measured macOS 27.3 Golden Gate Emoji & Symbols compact popover: 320 × 444 pt.
    width: 320
    height: 444
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.t("Emoji & Symbols")

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 20
        tint: Theme.dark ? "#464646" : "#f2f2f2"
        rimColor: Theme.dark ? "#797979" : "#ffffff"
        edgeColor: Theme.dark ? "#282828" : Qt.rgba(0, 0, 0, 0.16)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: {
            panel.tonePopup = null;
            field.forceActiveFocus();
        }
    }

    // Full-width macOS 27.3 Search capsule directly at top: x=10, y=10, w=300, h=28, radius=14
    Item {
        id: header
        x: 10
        y: 10
        width: 300
        height: 28

        Rectangle {
            id: well
            anchors.fill: parent
            radius: height / 2
            color: Theme.dark ? "#6f7070" : "#eaeaeb"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: (field.activeFocus || panel.visible)
                ? "transparent"
                : ((Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.40))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.18)))

            // macOS 27.3 full-capsule blue outer focus ring while search field is focused
            Rectangle {
                visible: field.activeFocus || panel.visible
                anchors.fill: parent
                anchors.margins: -2.75
                radius: well.radius + 2.75
                color: "transparent"
                border.width: 3.25
                border.color: Theme.accentName === "blue"
                    ? (Theme.dark ? "#3679a7" : "#8daef2")
                    : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
            }

            Icon {
                id: magnifier
                anchors { left: parent.left; leftMargin: 7.5; verticalCenter: parent.verticalCenter }
                name: "search"
                size: 16.5
                weight: 2.0
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.56) : Qt.rgba(0, 0, 0, 0.46)
            }

            TextInput {
                id: field
                anchors { left: magnifier.right; right: clearBtn.visible ? clearBtn.left : parent.right; leftMargin: 3; rightMargin: 8; verticalCenter: parent.verticalCenter }
                horizontalAlignment: TextInput.AlignLeft
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: Theme.color.label.primary
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.color.label.primary
                selectByMouse: true
                clip: true
                focus: panel.visible
                readOnly: true
                Accessible.role: Accessible.EditableText
                Accessible.name: panel.symbolsMode ? Tr.t("Search Symbols") : Tr.t("Search Emoji")

                // macOS 27 blue I-beam caret (drawn explicitly because readOnly suppresses Qt's cursor for Wayland IME isolation).
                Rectangle {
                    visible: (field.activeFocus || panel.visible) && field.selectedText === ""
                    x: Math.max(0, Math.min(field.width - 1.75, Math.round(field.cursorRectangle.x)))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1.75
                    height: 16
                    radius: 0.875
                    color: Theme.accent.bg
                }

                Keys.onPressed: event => {
                    const command = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                    if (panel.tonePopup !== null) {
                        if (event.key === Qt.Key_Escape || (command && event.key === Qt.Key_Period)) {
                            panel.tonePopup = null;
                            event.accepted = true;
                            return;
                        }
                        if (event.key === Qt.Key_Left) {
                            panel.toneIndex = (panel.toneIndex + panel.skinTones.length - 1) % panel.skinTones.length;
                            event.accepted = true;
                            return;
                        }
                        if (event.key === Qt.Key_Right) {
                            panel.toneIndex = (panel.toneIndex + 1) % panel.skinTones.length;
                            event.accepted = true;
                            return;
                        }
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            const tone = panel.skinTones[Math.max(0, Math.min(panel.skinTones.length - 1, panel.toneIndex))] ?? "";
                            const variant = panel.applyTone(panel.tonePopup.base, tone);
                            panel.rememberTone(panel.tonePopup.base, tone);
                            panel.choose(variant);
                            event.accepted = true;
                            return;
                        }
                        if (!command && event.key >= Qt.Key_1 && event.key <= Qt.Key_6) {
                            const idx = event.key - Qt.Key_1;
                            const tone = panel.skinTones[idx] ?? "";
                            const variant = panel.applyTone(panel.tonePopup.base, tone);
                            panel.rememberTone(panel.tonePopup.base, tone);
                            panel.choose(variant);
                            event.accepted = true;
                            return;
                        }
                    }
                    switch (event.key) {
                    case Qt.Key_Backspace:
                        if (command) text = "";
                        else if (selectedText !== "") remove(selectionStart, selectionEnd);
                        else if (cursorPosition > 0) remove(cursorPosition - 1, cursorPosition);
                        break;
                    case Qt.Key_Delete:
                        if (command) text = "";
                        else if (selectedText !== "") remove(selectionStart, selectionEnd);
                        else if (cursorPosition < text.length) remove(cursorPosition, cursorPosition + 1);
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
                    case Qt.Key_PageUp:
                        panel.move(0, -5);
                        break;
                    case Qt.Key_PageDown:
                        panel.move(0, 5);
                        break;
                    case Qt.Key_Home:
                        if (panel.flat.length > 0) {
                            panel.highlightActive = true;
                            panel.current = 0;
                            list.positionViewAtBeginning();
                        }
                        break;
                    case Qt.Key_End:
                        if (panel.flat.length > 0) {
                            panel.highlightActive = true;
                            panel.current = panel.flat.length - 1;
                            list.positionViewAtEnd();
                        }
                        break;
                    case Qt.Key_Tab:
                    case Qt.Key_Backtab:
                        panel.symbolsMode = !panel.symbolsMode;
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                        if (event.modifiers & Qt.ShiftModifier) panel.copyCurrent();
                        else panel.accept();
                        break;
                    default:
                        if (command && event.key === Qt.Key_X && selectedText !== "") {
                            Session.copyText(selectedText);
                            remove(selectionStart, selectionEnd);
                            break;
                        }
                        if (command && event.key === Qt.Key_A) {
                            selectAll();
                            break;
                        }
                        if (command && event.key === Qt.Key_F) {
                            forceActiveFocus();
                            selectAll();
                            break;
                        }
                        if (command && event.key === Qt.Key_Period) {
                            if (panel.tonePopup) panel.tonePopup = null;
                            else if (text !== "") text = "";
                            else Popups.close();
                            break;
                        }
                        if (command && event.key === Qt.Key_C) {
                            if (event.modifiers & Qt.AltModifier) panel.copyCodepoint();
                            else if (selectedText !== "") Session.copyText(selectedText);
                            else panel.copyCurrent();
                            break;
                        }
                        if (command && event.key === Qt.Key_D && panel.currentCell) {
                            panel.toggleFavorite(panel.currentCell.emoji);
                            break;
                        }
                        if (command && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                            panel.jump(event.key - Qt.Key_1);
                            break;
                        }
                        if (event.matches(StandardKey.Paste)) {
                            write(String(Quickshell.clipboardText ?? "").split(/[\r\n]/)[0].slice(0, 128));
                            break;
                        }
                        if (command || (event.modifiers & Qt.AltModifier) || event.text === "" || event.text.charCodeAt(0) < 32 || event.text.charCodeAt(0) === 127)
                            return;
                        write(event.text);
                    }
                    event.accepted = true;
                }
                function write(letters) {
                    const clean = String(letters ?? "");
                    if (selectedText !== "") remove(selectionStart, selectionEnd);
                    const room = Math.max(0, 128 - text.length);
                    if (room > 0) insert(cursorPosition, clean.slice(0, room));
                }

                Label {
                    anchors { left: parent.left; leftMargin: 1.5; right: parent.right; verticalCenter: parent.verticalCenter; verticalCenterOffset: 0.5 }
                    horizontalAlignment: Text.AlignLeft
                    visible: field.text === ""
                    text: panel.symbolsMode ? Tr.t("Search Symbols") : Tr.t("Search")
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(13)
                    font.variableAxes: ({ "opsz": 13 })
                    color: Theme.dark ? "#bcbcbc" : "#808080"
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
    }

    // The grid: 6 columns × 47.8 pt wide = 286.8 pt (measured macOS 27.3), extending beneath
    // the frosted bottom category strip (y=47..444, footer 44 pt) so row 9 blurs behind the strip.
    ListView {
        id: list
        anchors.left: parent.left
        anchors.leftMargin: 8
        y: 47
        width: 287
        height: panel.height - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: panel.rows
        footer: Item { width: list.width; height: 44 }
        onContentYChanged: panel.tonePopup = null
        readonly property int section: (contentY, panel.rows[Math.max(0, indexAt(0, contentY + 1))]?.section ?? 0)

        delegate: Item {
            id: line
            required property var modelData
            width: list.width
            height: modelData.gap ? 10 : (modelData.heading !== "" ? 24 : 44)

            Label {
                visible: line.modelData.heading !== ""
                anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; bottom: parent.bottom; bottomMargin: 3 }
                horizontalAlignment: Text.AlignLeft
                text: Tr.t(line.modelData.heading).toUpperCase()
                style: Theme.text.caption
                font.weight: Font.DemiBold
                font.letterSpacing: Tr.isArabic ? 0 : 0.4
                color: Theme.color.label.secondary
            }

            Item {
                width: list.width
                height: 44
                Repeater {
                    model: line.modelData.cells

                    Item {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool chosen: panel.highlightActive && modelData.index === panel.current
                        readonly property bool hasTones: !modelData.isSymbol && panel.supportsTone(modelData.base)
                        // Pixel-aligned macOS 27.3 6-column centers (31.5, 79.5, 127.0, 175.0, 223.0, 270.25 pt).
                        x: [0, 48, 95.5, 143.5, 191.5, 239][index] ?? (index * 47.8)
                        width: 48
                        height: 44
                        Accessible.role: Accessible.Button
                        Accessible.name: cell.modelData.name

                        Rectangle {
                            anchors.centerIn: parent
                            width: 40
                            height: 40
                            radius: 9
                            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08)
                            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                            border.color: Theme.accent.bg
                            visible: cell.chosen
                        }
                        Text {
                            anchors.centerIn: parent
                            text: cell.modelData.emoji
                            font.family: cell.modelData.isSymbol ? Theme.uiFont : "Noto Color Emoji"
                            font.pixelSize: cell.modelData.isSymbol ? 20 : 32
                            color: Theme.color.label.primary
                            renderType: Text.QtRendering
                        }
                        // Tiny bottom-right skin-tone dot indicator on tone-capable emojis when hovered
                        Rectangle {
                            visible: cell.chosen && cell.hasTones
                            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 5; bottomMargin: 4 }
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
                                if (moved) {
                                    panel.current = cell.modelData.index;
                                    panel.highlightActive = true;
                                }
                            }
                            function openTones() {
                                if (!cell.hasTones) return;
                                const pt = cell.mapToItem(panel, cell.width / 2, 0);
                                const savedTone = (kept.tones && Object.prototype.hasOwnProperty.call(kept.tones, cell.modelData.base)) ? kept.tones[cell.modelData.base] : "";
                                const savedIdx = panel.skinTones.indexOf(savedTone);
                                panel.toneIndex = savedIdx >= 0 ? savedIdx : 0;
                                panel.tonePopup = { base: cell.modelData.base, name: cell.modelData.name, x: pt.x, y: pt.y };
                            }
                            onEntered: point()
                            onPositionChanged: point()
                            onPressAndHold: openTones()
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    if (cell.hasTones) openTones();
                                    else panel.toggleFavorite(cell.modelData.emoji);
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
            text: panel.symbolsMode ? Tr.t("No Symbols Found") : Tr.t("No Emoji Found")
            color: Theme.color.label.secondary
        }
    }

    // macOS 27.3 overlay capsule scrollbar on the right edge (x=306, y=51, w=11, h=346)
    Rectangle {
        id: scrollTrack
        visible: list.contentHeight > list.height
        anchors.right: parent.right
        anchors.rightMargin: 3
        y: 51
        width: 11
        height: 346
        radius: 5.5
        color: Theme.dark ? "#7a7a7a" : "#ababab"

        Rectangle {
            id: scrollThumb
            width: parent.width
            radius: 5.5
            height: Math.max(20, parent.height * Math.min(1, list.visibleArea.heightRatio))
            y: Math.max(0, Math.min(parent.height - height, list.visibleArea.yPosition * parent.height))
            color: Theme.dark ? "#c3c3c3" : "#424242"
        }

        MouseArea {
            anchors.fill: parent
            function jumpTo(my) {
                const maxY = Math.max(0, list.contentHeight - list.height);
                const frac = Math.max(0, Math.min(1, (my - scrollThumb.height / 2) / Math.max(1, scrollTrack.height - scrollThumb.height)));
                list.contentY = frac * maxY;
            }
            onPressed: mouse => jumpTo(mouse.y)
            onPositionChanged: mouse => { if (pressed) jumpTo(mouse.y); }
        }
    }

    // Quiet macOS hover/selection name & Unicode codepoint pill (shown in Symbols mode or copy toast so it never covers emoji row 8).
    Rectangle {
        visible: (panel.copiedToast || (panel.symbolsMode && panel.highlightActive && panel.currentCell !== null)) && panel.tonePopup === null
        anchors { horizontalCenter: parent.horizontalCenter; bottom: rule.top; bottomMargin: 4 }
        z: 8
        width: Math.min(panel.width - 28, hoverRow.implicitWidth + 16)
        height: 20
        radius: 10
        color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.88) : Qt.rgba(0.98, 0.98, 0.99, 0.92)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.36))
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12))

        Row {
            id: hoverRow
            anchors.centerIn: parent
            spacing: 6
            Label {
                readonly property bool fav: panel.currentCell !== null && panel.isFavorite(panel.currentCell.emoji)
                text: fav ? "★" : "☆"
                font.pixelSize: 11
                color: fav ? "#ff9f0a" : Theme.color.label.secondary
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (panel.currentCell) panel.toggleFavorite(panel.currentCell.emoji)
                }
            }
            Label {
                text: panel.copiedToast ? panel.copiedToastText : (panel.currentCell ? panel.titleCase(panel.currentCell.name) : "")
                font.pixelSize: 11
                font.weight: Font.Medium
                color: panel.copiedToast ? Theme.accent.bg : Theme.color.label.primary
                elide: Text.ElideRight
                width: Math.min(implicitWidth, panel.width - 126)
            }
            Label {
                visible: !panel.copiedToast
                text: panel.currentCell ? panel.codepointLabel(panel.currentCell.emoji) : ""
                font.pixelSize: 10
                font.features: ({ "tnum": 1 })
                color: Theme.color.label.secondary
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.copyCodepoint()
                }
            }
        }
    }

    // Crisp upper grid viewport (y=47..400); hideSource keeps list interactive while
    // routing the lower strip region (y=400..444) through the blurred backdrop below.
    ShaderEffectSource {
        id: gridUpper
        x: list.x
        y: list.y
        width: list.width
        height: 353
        sourceItem: list
        sourceRect: Qt.rect(0, 0, list.width, 353)
        hideSource: true
        live: true
    }

    // Blurred under-strip continuation of the emoji grid, masked to the popover's bottom corners
    // so live desktop glass behind the panel stays transparent where no emoji sits.
    Item {
        id: stripMask
        x: 1
        y: 400
        width: panel.width - 2
        height: panel.height - 401
        visible: false
        layer.enabled: true
        Rectangle {
            anchors.fill: parent
            bottomLeftRadius: 19
            bottomRightRadius: 19
            color: "#ffffff"
        }
    }
    ShaderEffectSource {
        id: stripUnderSource
        x: 1
        y: 400
        width: panel.width - 2
        height: panel.height - 401
        sourceItem: list
        sourceRect: Qt.rect(1 - list.x, 400 - list.y, width, height)
        live: true
        visible: false
    }
    MultiEffect {
        id: stripUnderBlur
        x: 1
        y: 400
        z: 4
        width: panel.width - 2
        height: panel.height - 401
        source: stripUnderSource
        blurEnabled: true
        blur: 0.90
        blurMax: 44
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: stripMask
        opacity: Theme.dark ? 0.34 : 0.26
    }
    Rectangle {
        x: 1
        y: 400
        z: 5
        width: panel.width - 2
        height: panel.height - 401
        bottomLeftRadius: 19
        bottomRightRadius: 19
        color: Theme.dark ? Qt.rgba(0.28, 0.28, 0.28, 0.16) : Qt.rgba(0.95, 0.95, 0.95, 0.20)
    }

    Rectangle {
        id: rule
        x: 0
        y: 400
        z: 6
        width: parent.width
        height: 0.5
        color: Theme.increaseContrast
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(0, 0, 0, 0.04))
    }

    // Bottom category strip: 9 categories (31.75 pt pitch) + trailing '>' Symbols
    // switcher (18.5 pt slot) = 304.25 pt centered (measured live on macOS 27.3 Emoji Picker).
    Row {
        id: strip
        z: 7
        anchors { top: rule.bottom; topMargin: 1; horizontalCenter: parent.horizontalCenter }
        height: 41.5
        opacity: panel.wanted === "" ? 1 : 0.35

        readonly property var tabsModel: {
            if (panel.symbolsMode) return panel.wanted === "" ? panel.sections : panel.mappedSymbolGroups;
            return panel.wanted === "" ? panel.sections : (panel.groups.length > 0 ? [{ glyph: "clock" }].concat(panel.groups) : []);
        }

        Repeater {
            model: strip.tabsModel

            Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool here: panel.wanted === "" && list.section === index
                width: strip.tabsModel.length > 0 ? 285.75 / strip.tabsModel.length : 31.75
                height: strip.height

                Rectangle {
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    radius: 12
                    color: tab.here
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.12))
                        : (press.containsMouse && panel.wanted === "" ? Theme.color.fill.secondary : "transparent")
                    border.width: tab.here
                        ? ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
                        : ((Theme.increaseContrast || Theme.showBorders) ? 0.5 : 0)
                    border.color: (Theme.increaseContrast || Theme.showBorders)
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.48) : Qt.rgba(0, 0, 0, 0.36))
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.08))
                }
                Icon {
                    anchors.centerIn: parent
                    name: Theme.dark && tab.modelData.glyph === "face"
                        ? "faceFilled"
                        : (Theme.dark && tab.modelData.glyph === "dog" ? "dogFilled" : tab.modelData.glyph)
                    size: (tab.modelData.glyph === "dog" || tab.modelData.glyph === "car") ? 20 : 17
                    color: tab.here
                        ? (Theme.dark ? "#ffffff" : "#000000")
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(0, 0, 0, 0.88))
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

        // Trailing '>' button at far right of category strip (toggles Symbols / Character Viewer mode)
        Item {
            width: 18.5
            height: strip.height
            Accessible.role: Accessible.Button
            Accessible.name: panel.symbolsMode ? Tr.t("Show Emoji") : Tr.t("Show Symbols")
            Rectangle {
                anchors.centerIn: parent
                width: 24
                height: 24
                radius: 12
                color: nextMouse.containsMouse ? Theme.color.fill.secondary : "transparent"
            }
            Shape {
                anchors.centerIn: parent
                width: 12
                height: 14
                preferredRendererType: Shape.CurveRenderer
                transform: Scale { origin.x: 6; xScale: Tr.isRtl ? -1 : 1 }
                ShapePath {
                    strokeColor: Theme.dark ? "#ffffff" : "#000000"
                    strokeWidth: 1.9
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M3.8 2.3L8.8 7.0L3.8 11.7" }
                }
            }
            MouseArea {
                id: nextMouse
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
                    required property int index
                    readonly property string variant: panel.tonePopup ? panel.applyTone(panel.tonePopup.base, modelData) : ""
                    width: 34
                    height: 34
                    Accessible.role: Accessible.Button
                    Accessible.name: panel.tonePopup ? (panel.tonePopup.name + " " + toneCell.variant) : toneCell.variant

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 8
                        color: (toneMouse.containsMouse || panel.toneIndex === toneCell.index) ? Theme.color.fill.primary : "transparent"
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
