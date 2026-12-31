// What Notes keeps and lists: a note as paragraphs, the file it is kept in
// (Markdown, a line a paragraph, under a few lines of dates), its name and
// the line under it in the list, the list's sections by date, the folders
// of the sidebar, and searching. The C++ Store only reads and writes files
// and the Editor only shows and edits paragraphs; this decides. Shared
// with bun (notes/notes.test.ts), so it keeps to what QML's JavaScript
// runs: no object spread, no `??=`.
//
// A paragraph is { kind, level, checked, quote, runs }: one of `kinds`; how
// far in a list item stands (0 to 8); a checklist item's mark; whether it
// is quoted; its text as runs of { text, bold, italic, underline, strike }.
// A run that is a link has `link` too (where it goes); a picture is a run
// of one character (`pictureChar`) with `picture`: its file's name in the
// store's attachments. A run that is neither has neither key.
//
// A table is its cells, one paragraph each (body text, a line break where
// the cell has more than one line), row by row: each has `table` (which of
// the note's tables it is in: 1, 2, …), `row` and `column` (from 0). In
// the file it is a table as Markdown writes one, the first row over the
// rule.

export const kinds = ["title", "heading", "subheading", "body", "mono", "bullet", "dash", "number", "check"];
export const deepest = 8;
// What stands in the text where a picture is.
export const pictureChar = "\ufffc";
// Where a note's file finds the pictures, from the folder it is in.
export const attachments = "../.attachments/";
// Folders. A folder is a directory; "Notes" is always there; what was
// deleted waits thirty days in one of its own.
export const home = "Notes";
export const deleted = ".deleted";
export const everything = "*";
export const smartPrefix = "smart:";
export const keptDays = 30;

export function isList(kind) {
    return kind === "bullet" || kind === "dash" || kind === "number" || kind === "check";
}

export function paragraph(kind, text, more) {
    const made = { kind: kind || "body", level: 0, checked: false, quote: false, runs: [] };
    if (text)
        made.runs.push({ text: text, bold: false, italic: false, underline: false, strike: false });
    if (more) {
        for (const key of Object.keys(more))
            made[key] = more[key];
    }
    return made;
}

export function textOf(para) {
    let text = "";
    for (const run of para.runs || [])
        text += run.text;
    return text;
}

// ---------------------------------------------------------------------------
// The file.

const flags = ["bold", "italic", "underline", "strike"];
const marks = Object.assign(Object.create(null), { bold: ["**", "**"], italic: ["*", "*"], underline: ["<u>", "</u>"], strike: ["~~", "~~"] });
export const highlightColors = ["purple", "pink", "orange", "mint", "blue"];

function isSpace(c) {
    return c === " " || c === "\t" || c === "\u2028" || c === "\u00a0";
}
function isWord(c) {
    return c !== undefined && /[0-9A-Za-z\u00c0-\uffff]/.test(c);
}

// Text as Markdown reads it back unchanged: a backslash before whatever
// would be taken for a mark.
function escaped(text, inLink) {
    let out = "";
    for (let at = 0; at < text.length; ++at) {
        const c = text[at], before = text[at - 1], after = text[at + 1];
        if (c === "`") {
            const close = text.indexOf("`", at + 1);
            if (close > at + 1) {
                out += text.slice(at, close + 1);
                at = close;
                continue;
            }
        }
        if (c === "\\" || c === "*")
            out += "\\" + c;
        else if (c === "~" && (before === "~" || after === "~"))
            out += "\\~";
        else if (c === "=" && (before === "=" || after === "="))
            out += "\\=";
        else if (c === "<" && (text.startsWith("u>", at + 1) || text.startsWith("/u>", at + 1) || text.startsWith("mark", at + 1) || text.startsWith("/mark>", at + 1)))
            out += "\\<";
        else if (c === "_" && !isWord(before) && after !== undefined && !isSpace(after))
            out += "\\_";
        else if ((c === "[" || c === "]") && inLink)
            out += "\\" + c;
        else if (c === "[" && /^\[(?:\\.|[^\]\\])*\]\(/.test(text.slice(at)))
            out += "\\[";
        else if (c === "<" && /^<https?:\/\//i.test(text.slice(at)))
            out += "\\<";
        else if (c === ":" && text.startsWith("//", at + 1) && /https?$/i.test(text.slice(0, at)))
            out += "\\:";
        else
            out += c;
    }
    return out;
}

function countChar(str, ch) {
    let n = 0;
    for (let i = 0; i < str.length; ++i) {
        if (str[i] === ch)
            ++n;
    }
    return n;
}

// The web address that begins at a place in text, as Markdown takes one
// for a link without being told: to the next space, less what closes a
// sentence or an unmatched delimiter after it. "" when none does.
export function addressAt(text, at) {
    const found = /^https?:\/\/[^\s<>]+/i.exec(text.slice(at));
    if (!found)
        return "";
    let url = found[0];
    for (;;) {
        const last = url[url.length - 1];
        if (".,;:!?*_~'\"".includes(last)
            || (last === ")" && countChar(url, ")") > countChar(url, "("))
            || (last === "]" && countChar(url, "]") > countChar(url, "["))
            || (last === "}" && countChar(url, "}") > countChar(url, "{")))
            url = url.slice(0, -1);
        else
            break;
    }
    return /^https?:\/\/[^/]/i.test(url) ? url : "";
}

// What is typed as a web address ("www." alone will do), as where it goes.
export function addressOf(typed) {
    const text = String(typed).trim();
    if (text === "" || /\s/.test(text))
        return "";
    if (/^[a-z][a-z0-9+.-]*:/i.test(text))
        return text;
    return /^[^\s.]+\.[^\s]+$/.test(text) || text.startsWith("localhost") ? "https://" + text : "";
}

// Internal note-to-note links: ambrosia-note://<folder>/<id> (explicit)
// or ambrosia-note-title://<title> (from [[Wiki Link]] shorthand).
export const noteScheme = "ambrosia-note://";
export const noteTitleScheme = "ambrosia-note-title://";

export function isNoteLink(link) {
    const s = String(link ?? "");
    return s.startsWith(noteScheme) || s.startsWith(noteTitleScheme);
}

// Allowlist for external URLs opened via Qt.openUrlExternally from note content.
export function isSafeExternalUrl(link) {
    const s = String(link ?? "").trim();
    if (!s || /[\x00-\x1f\x7f]/.test(s))
        return false;
    return /^(https?:\/\/|mailto:|tel:|sms:|geo:|maps:|facetime:)/i.test(s);
}

export function noteLinkOf(row) {
    if (!row || !row.id)
        return "";
    const folder = encodeURIComponent(row.folder || home);
    const id = encodeURIComponent(row.id);
    return noteScheme + folder + "/" + id;
}

export function noteTitleLink(title) {
    const t = String(title ?? "").trim();
    return t === "" ? "" : noteTitleScheme + encodeURIComponent(t);
}

export function resolveNoteLink(rows, link) {
    const s = String(link ?? "").trim();
    const list = rows || [];
    if (s.startsWith(noteScheme)) {
        const rest = s.slice(noteScheme.length);
        const cut = rest.lastIndexOf("/");
        if (cut > 0) {
            let folder = "", id = "";
            try {
                folder = decodeURIComponent(rest.slice(0, cut));
                id = decodeURIComponent(rest.slice(cut + 1));
            } catch (_) {
                return null;
            }
            const exact = list.find(r => r.folder === folder && r.id === id);
            if (exact)
                return exact;
            return list.find(r => r.id === id && r.folder !== deleted) || null;
        }
    }
    if (s.startsWith(noteTitleScheme)) {
        let wanted = "";
        try {
            wanted = decodeURIComponent(s.slice(noteTitleScheme.length)).trim().toLowerCase();
        } catch (_) {
            return null;
        }
        if (wanted === "")
            return null;
        return list.find(r => r.folder !== deleted && (r.title || "").trim().toLowerCase() === wanted) || null;
    }
    return null;
}

export function matchingNotes(rows, query, excludeKey) {
    const q = String(query ?? "").trim().toLowerCase();
    if (q === "" || isNoteLink(q) || /^https?:\/\//i.test(q) || /^mailto:/i.test(q))
        return [];
    const alive = (rows || []).filter(r => r.folder !== deleted && r.key !== excludeKey && (r.title || "").trim() !== "");
    const hits = alive.filter(r => r.title.toLowerCase().includes(q) || (r.folder || "").toLowerCase().includes(q));
    hits.sort((a, b) => {
        const al = a.title.toLowerCase(), bl = b.title.toLowerCase();
        const aPre = al.startsWith(q) ? 0 : 1;
        const bPre = bl.startsWith(q) ? 0 : 1;
        if (aPre !== bPre)
            return aPre - bPre;
        return (b.modified || 0) - (a.modified || 0);
    });
    return hits.slice(0, 6);
}

// Runs cut into pieces of text and of space, a stretch of space keeping
// only the marks of both its neighbors: a mark then opens before a letter
// and closes after one, as Markdown wants.
function pieces(runs) {
    const cut = [];
    for (const run of runs) {
        let from = 0;
        const text = run.text || "";
        while (from < text.length) {
            const space = isSpace(text[from]);
            let to = from + 1;
            while (to < text.length && isSpace(text[to]) === space)
                ++to;
            const picture = run.picture && text[from] === pictureChar ? run.picture : "";
            if (picture)
                to = from + 1;
            cut.push({ text: text.slice(from, to), space: space, bold: !!run.bold, italic: !!run.italic, underline: !!run.underline, strike: !!run.strike,
                       link: picture ? "" : run.link || "", highlight: picture ? "" : (run.highlight || ""), picture: picture });
            from = to;
        }
    }
    for (let at = 0; at < cut.length; ++at) {
        if (!cut[at].space)
            continue;
        let before = at - 1, after = at + 1;
        while (before >= 0 && cut[before].space)
            --before;
        while (after < cut.length && cut[after].space)
            ++after;
        // (Nor across a link's end: marks are shut there.)
        const within = before >= 0 && after < cut.length && cut[before].link === cut[after].link;
        for (const flag of flags)
            cut[at][flag] = within && cut[before][flag] && cut[after][flag];
        cut[at].link = within ? cut[before].link : "";
        cut[at].highlight = (within && cut[before].highlight === cut[after].highlight) ? cut[before].highlight : "";
    }
    return cut;
}

// How a link's pieces (from `at` on) are written: "bare" when its words
// are where it goes and Markdown will take them for a link as they stand,
// "angle" between <> when only the first holds, else "full": [words](where).
function linkForm(cut, at) {
    const link = cut[at].link;
    let end = at, text = "", plain = true, even = true;
    for (; end < cut.length && cut[end].link === link && !cut[end].picture; ++end) {
        text += cut[end].text;
        for (const flag of flags) {
            plain = plain && !cut[end][flag];
            even = even && cut[end][flag] === cut[at][flag];
        }
    }
    if (text !== link || /[\s<>]/.test(link))
        return "full";
    const before = cut[at - 1], after = cut[end];
    if (even && addressAt(link, 0) === link && (!before || before.space) && (!after || after.space))
        return "bare";
    return plain && /^https?:\/\//i.test(link) ? "angle" : "full";
}

function inlineOut(runs) {
    let out = "", open = [], link = "", form = "", hl = "";
    const cut = pieces(runs);
    const shut = (keep) => {
        for (let at = open.length - 1; at >= keep; --at)
            out += marks[open[at]][1];
        open = open.slice(0, keep);
    };
    const endHighlight = () => {
        if (hl !== "") {
            out += "</mark>";
            hl = "";
        }
    };
    const endLink = () => {
        if (link !== "")
            out += form === "full" ? "](" + (/[\s()]/.test(link) ? "<" + link + ">" : link) + ")" : form === "angle" ? ">" : "";
        link = "";
    };
    for (let k = 0; k < cut.length; ++k) {
        const piece = cut[k];
        if (piece.link !== link) {
            // A mark never runs across a link's end: Markdown reads the
            // words of a link by themselves.
            shut(0);
            endHighlight();
            endLink();
            link = piece.link;
            if (link !== "") {
                form = linkForm(cut, k);
                out += form === "full" ? "[" : form === "angle" ? "<" : "";
            }
        }
        if (piece.highlight !== hl) {
            shut(0);
            endHighlight();
            hl = piece.highlight;
            if (hl !== "")
                out += '<mark class="' + hl + '">';
        }
        let keep = open.length;
        for (let at = 0; at < open.length; ++at) {
            if (!piece[open[at]]) {
                keep = at;
                break;
            }
        }
        shut(keep);
        for (const flag of flags) {
            if (piece[flag] && !open.includes(flag)) {
                out += marks[flag][0];
                open.push(flag);
            }
        }
        if (piece.picture)
            out += "![](" + attachments + piece.picture + ")";
        else
            out += link !== "" && form !== "full" ? piece.text : escaped(piece.text, link !== "");
    }
    shut(0);
    endHighlight();
    endLink();
    return out;
}

const inlineQuickRe = /[\\`!\[<*_~=]|https?:\/\//i;

function inlineIn(source, depth) {
    if (!source)
        return [];
    if (!inlineQuickRe.test(source))
        return [{ text: source, bold: false, italic: false, underline: false, strike: false }];
    const level = depth ?? 0;
    const runs = [];
    let state = { bold: false, italic: false, underline: false, strike: false, highlight: "" };
    let under = false; // italic opened by an underscore
    let buffer = "";
    const flush = () => {
        if (buffer === "")
            return;
        const last = runs[runs.length - 1];
        if (last && !last.link && !last.picture && (last.highlight || "") === state.highlight && flags.every(flag => last[flag] === state[flag]))
            last.text += buffer;
        else {
            const r = { text: buffer, bold: state.bold, italic: state.italic, underline: state.underline, strike: state.strike };
            if (state.highlight)
                r.highlight = state.highlight;
            runs.push(r);
        }
        buffer = "";
    };
    // A mark opens only before something and closes only after something.
    const fits = (opens, closes, before, after) =>
        (!opens || (after !== undefined && !isSpace(after))) && (!closes || (before !== undefined && !isSpace(before)));
    // A run of a link's words, or a picture, in the marks open around it.
    const special = (text, more) => {
        flush();
        const run = { text: text, bold: state.bold || !!more.bold, italic: state.italic || !!more.italic, underline: state.underline || !!more.underline, strike: state.strike || !!more.strike };
        const h = more.highlight || state.highlight || "";
        if (h)
            run.highlight = h;
        if (more.link)
            run.link = more.link;
        if (more.picture)
            run.picture = more.picture;
        const last = runs[runs.length - 1];
        if (last && run.link && last.link === run.link && (last.highlight || "") === (run.highlight || "") && flags.every(flag => last[flag] === run[flag]))
            last.text += text;
        else
            runs.push(run);
    };
    let at = 0;
    while (at < source.length) {
        const c = source[at];
        if (c === "\\" && at + 1 < source.length && /[\\`*_{}\[\]()#+\-.!~<>|:=]/.test(source[at + 1])) {
            buffer += source[at + 1];
            at += 2;
            continue;
        }
        if (c === "`") {
            const close = source.indexOf("`", at + 1);
            if (close > at + 1) {
                buffer += source.slice(at, close + 1);
                at = close + 1;
                continue;
            }
        }
        if (c === "!" && source[at + 1] === "[") {
            const picture = /^!\[(?:\\.|[^\]\\])*\]\(\.\.\/\.attachments\/([^()\s\/<>]+)\)/.exec(source.slice(at));
            if (picture) {
                special(pictureChar, { picture: picture[1] });
                at += picture[0].length;
                continue;
            }
        }
        if (c === "[" && source[at + 1] === "[") {
            const wiki = /^\[\[([^\]\n]+?)\]\]/.exec(source.slice(at));
            if (wiki && wiki[1].trim() !== "") {
                const label = wiki[1].trim();
                special(label, { link: noteTitleLink(label) });
                at += wiki[0].length;
                continue;
            }
        }
        if (c === "[") {
            const link = /^\[((?:\\.|[^\]\\])*)\]\((?:<([^<>]*)>|([^()\s<>]*(?:\([^()\s<>]*\)[^()\s<>]*)*))\)/.exec(source.slice(at));
            const where = link ? (link[2] !== undefined ? link[2] : link[3]) : "";
            if (link && where !== "" && link[1] !== "") {
                const safeLink = /^\s*(?:javascript|vbscript|data):/i.test(where) ? "" : where;
                if (level < 16) {
                    for (const run of inlineIn(link[1], level + 1))
                        special(run.text, { bold: run.bold, italic: run.italic, underline: run.underline, strike: run.strike, highlight: run.highlight, link: safeLink });
                } else {
                    special(link[1], { link: safeLink });
                }
                at += link[0].length;
                continue;
            }
        }
        if (c === "<" && /^<(?:https?:\/\/|mailto:)/i.test(source.slice(at, at + 9))) {
            const link = /^<((?:https?:\/\/|mailto:)[^\s<>]+)>/i.exec(source.slice(at));
            if (link) {
                special(link[1], { link: link[1] });
                at += link[0].length;
                continue;
            }
        }
        if ((c === "h" || c === "H") && (at === 0 || isSpace(source[at - 1]) || "*_~(>".includes(source[at - 1]))) {
            const url = addressAt(source, at);
            if (url !== "") {
                special(url, { link: url });
                at += url.length;
                continue;
            }
        }
        if (c === "*") {
            let n = 1;
            while (n < 3 && source[at + n] === "*")
                ++n;
            const bold = n >= 2, italic = n !== 2;
            const opens = (bold && !state.bold) || (italic && !state.italic);
            const closes = (bold && state.bold) || (italic && state.italic);
            if (fits(opens, closes, source[at - 1], source[at + n])) {
                flush();
                if (bold)
                    state.bold = !state.bold;
                if (italic) {
                    state.italic = !state.italic;
                    under = false;
                }
            } else {
                buffer += source.slice(at, at + n);
            }
            at += n;
            continue;
        }
        if (c === "~" && source[at + 1] === "~") {
            if (fits(!state.strike, state.strike, source[at - 1], source[at + 2])) {
                flush();
                state.strike = !state.strike;
            } else {
                buffer += "~~";
            }
            at += 2;
            continue;
        }
        if (c === "<" && source.startsWith("u>", at + 1)) {
            flush();
            state.underline = true;
            at += 3;
            continue;
        }
        if (c === "<" && source.startsWith("/u>", at + 1)) {
            flush();
            state.underline = false;
            at += 4;
            continue;
        }
        if (c === "<" && source.startsWith("mark", at + 1)) {
            const m = /^<mark(?:\s+class="([a-z]+)")?>/i.exec(source.slice(at));
            if (m) {
                flush();
                const col = (m[1] || "purple").toLowerCase();
                state.highlight = highlightColors.includes(col) ? col : "purple";
                at += m[0].length;
                continue;
            }
        }
        if (c === "<" && source.startsWith("/mark>", at + 1)) {
            flush();
            state.highlight = "";
            at += 7;
            continue;
        }
        if (c === "=" && source[at + 1] === "=") {
            if (fits(state.highlight === "", state.highlight !== "", source[at - 1], source[at + 2])) {
                flush();
                state.highlight = state.highlight === "" ? "purple" : "";
            } else {
                buffer += "==";
            }
            at += 2;
            continue;
        }
        if (c === "_") {
            const before = source[at - 1], after = source[at + 1];
            if (!state.italic && !isWord(before) && before !== "_" && after !== undefined && !isSpace(after) && after !== "_") {
                flush();
                state.italic = true;
                under = true;
                ++at;
                continue;
            }
            if (state.italic && under && before !== undefined && !isSpace(before) && before !== "_" && !isWord(after) && after !== "_") {
                flush();
                state.italic = false;
                under = false;
                ++at;
                continue;
            }
        }
        buffer += c;
        ++at;
    }
    flush();
    return runs;
}

// A cell as a table's row holds it: every bar in it behind a backslash.
function cellOut(runs) {
    const text = inlineOut(runs || []);
    let out = "";
    for (let at = 0; at < text.length; ++at) {
        if (text[at] === "\\" && at + 1 < text.length) {
            out += text[at] + text[at + 1];
            ++at;
        } else {
            out += text[at] === "|" ? "\\|" : text[at];
        }
    }
    return out;
}

// A row's cells as they were written, or nothing when the line is no row:
// between bars, a bar behind a backslash being the cell's own.
function rowCells(line) {
    // (Not `.`: a cell's line break is a line's end to it.)
    if (!/^\|[\s\S]*\|[ \t]*$/.test(line) || /^\|[ \t]*$/.test(line))
        return null;
    const cells = [];
    let cell = "";
    const inner = line.replace(/[ \t]+$/, "");
    for (let at = 1; at < inner.length; ++at) {
        const c = inner[at];
        if (c === "\\" && at + 1 < inner.length) {
            cell += inner[at + 1] === "|" ? "|" : c + inner[at + 1];
            ++at;
        } else if (c === "|") {
            cells.push(cell.trim());
            cell = "";
        } else {
            cell += c;
        }
    }
    // (A backslash was the line's last bar's: the line doesn't end a row.)
    return cell === "" ? cells : null;
}

function isRule(line) {
    return /^\|([ \t]*:?-+:?[ \t]*\|)+[ \t]*$/.test(line);
}

// The lines of the table that begins a run of cells at `at`, and where
// the run ends.
function tableOut(paragraphs, at) {
    const which = paragraphs[at].table;
    let end = at, rows = 0, columns = 0;
    for (; end < paragraphs.length && paragraphs[end].table === which; ++end) {
        rows = Math.max(rows, (paragraphs[end].row || 0) + 1);
        columns = Math.max(columns, (paragraphs[end].column || 0) + 1);
    }
    const grid = [];
    for (let row = 0; row < rows; ++row)
        grid.push(new Array(columns).fill(""));
    for (let k = at; k < end; ++k) {
        const row = Math.max(0, paragraphs[k].row || 0), column = Math.max(0, paragraphs[k].column || 0);
        const text = cellOut(paragraphs[k].runs);
        grid[row][column] = grid[row][column] === "" ? text : grid[row][column] + "\u2028" + text;
    }
    const lines = [];
    for (let row = 0; row < rows; ++row) {
        lines.push("| " + grid[row].join(" | ") + " |");
        if (row === 0)
            lines.push("|" + " --- |".repeat(columns));
    }
    return { lines: lines, end: end };
}

// Some of a paragraph's text is bold, italic, underlined, struck, highlighted,
// a link, or a picture.
function marked(para) {
    return (para.runs || []).some(run => run.text !== "" && /[^ \t\u2028\u00a0]/.test(run.text) && (run.link || run.picture || run.highlight || flags.some(flag => run[flag])));
}

function iso(when) {
    const d = new Date(when);
    return Number.isFinite(d.getTime()) ? d.toISOString() : new Date(0).toISOString();
}

// A note as its file's text.
export function serialize(note) {
    const lines = ["---", "created: " + iso(note.created), "modified: " + iso(note.modified)];
    if (note.pinned)
        lines.push("pinned: true");
    if (note.deleted)
        lines.push("deleted: " + iso(note.deleted));
    if (note.from)
        lines.push("folder: " + note.from);
    if (note.locked && note.lockPayload) {
        lines.push("locked: true");
        const safeTitle = String(note.lockTitle || titleOf(note) || "Locked Note").replace(/[\r\n]+/g, " ").trim();
        lines.push("lock-title: " + safeTitle);
        if (note.lockHint)
            lines.push("lock-hint: " + String(note.lockHint).replace(/[\r\n]+/g, " ").trim());
    }
    for (const line of note.extra || [])
        lines.push(line);
    lines.push("---");

    if (note.locked && note.lockPayload) {
        lines.push("<!-- ambrosia-locked-v1 -->");
        lines.push(String(note.lockPayload).trim());
        return lines.join("\n") + "\n";
    }

    const paragraphs = note.paragraphs || [];
    let numbers = [];
    for (let at = 0; at < paragraphs.length; ++at) {
        const para = paragraphs[at];
        const quote = para.quote ? "> " : "";
        if (para.table > 0) {
            const made = tableOut(paragraphs, at);
            for (const line of made.lines)
                lines.push(line);
            at = made.end - 1;
            numbers = [];
            continue;
        }
        if (para.kind === "mono" && marked(para)) {
            // Marks mean nothing between fences: a marked one is a line of
            // its own, in the tags Markdown still reads marks inside.
            lines.push(quote + "<code>" + inlineOut(para.runs) + "</code>");
            numbers = [];
            continue;
        }
        if (para.kind === "mono") {
            // A run of them between fences longer than any in it.
            let end = at, ticks = 3;
            while (end < paragraphs.length && paragraphs[end].kind === "mono" && !marked(paragraphs[end]) && !!paragraphs[end].quote === !!para.quote) {
                const found = /^`+/.exec(textOf(paragraphs[end]));
                if (found)
                    ticks = Math.max(ticks, found[0].length + 1);
                ++end;
            }
            const fence = quote + "`".repeat(ticks);
            lines.push(fence);
            for (; at < end; ++at)
                lines.push(quote + textOf(paragraphs[at]));
            lines.push(fence);
            --at;
            numbers = [];
            continue;
        }
        const level = isList(para.kind) ? Math.max(0, Math.min(deepest, para.level || 0)) : 0;
        let text = inlineOut(para.runs || []);
        let mark = "";
        if (para.kind === "number") {
            numbers = numbers.slice(0, level + 1);
            numbers[level] = (numbers[level] || 0) + 1;
            mark = numbers[level] + ". ";
        } else if (isList(para.kind)) {
            numbers = numbers.slice(0, level);
            mark = para.kind === "bullet" ? "* " : para.kind === "dash" ? "- " : para.checked ? "- [x] " : "- [ ] ";
            // A dash's own text that begins as a checklist's box does.
            if (para.kind !== "check" && /^\[[ xX]\]/.test(text))
                text = "\\" + text;
        } else {
            numbers = [];
            if (para.kind === "title")
                mark = "# ";
            else if (para.kind === "heading")
                mark = "## ";
            else if (para.kind === "subheading")
                mark = "### ";
            else
                text = text.replace(/^([\t ]*)([-+] |[-+]$|#{1,6} |> |>$|```)/, "$1\\$2").replace(/^([\t ]*\d+)([.)] |[.)]$)/, "$1\\$2").replace(/^<code>/, "\\<code>")
                    .replace(/^\|/, "\\|");
        }
        lines.push(quote + "\t".repeat(level) + mark + text);
    }
    return lines.join("\n") + "\n";
}

function levelOf(space) {
    let tabs = 0, spaces = 0;
    for (const c of space) {
        if (c === "\t")
            ++tabs;
        else
            ++spaces;
    }
    return Math.min(deepest, tabs + Math.ceil(spaces / 4));
}

function parseLine(line) {
    let quote = false, rest = line;
    if (rest === ">" || rest.startsWith("> ")) {
        quote = true;
        rest = rest.slice(rest === ">" ? 1 : 2);
    }
    const made = { kind: "body", level: 0, checked: false, quote: quote, runs: [] };
    const code = /^<code>(.*)<\/code>$/.exec(rest);
    if (code) {
        made.kind = "mono";
        made.runs = inlineIn(code[1]);
        return made;
    }
    const heading = /^(#{1,6}) (.*)$/.exec(rest);
    if (heading) {
        made.kind = ["title", "heading", "subheading"][Math.min(3, heading[1].length) - 1];
        made.runs = inlineIn(heading[2]);
        return made;
    }
    const item = /^([\t ]*)(?:([-*+])|\d+[.)])(?: (.*))?$/.exec(rest);
    if (item) {
        let text = item[3] || "";
        made.level = levelOf(item[1]);
        if (item[2] === undefined) {
            made.kind = "number";
        } else {
            const box = /^\[([ xX])\](?: (.*))?$/.exec(text);
            if (box) {
                made.kind = "check";
                made.checked = box[1] !== " ";
                text = box[2] || "";
            } else {
                made.kind = item[2] === "-" ? "dash" : "bullet";
            }
        }
        made.runs = inlineIn(text);
        return made;
    }
    made.runs = inlineIn(rest);
    return made;
}

// A file's text as a note; `stamp` (when the file was last changed) stands
// in for dates the file doesn't give.
export function parse(text, stamp) {
    const note = { created: stamp || 0, modified: stamp || 0, pinned: false, deleted: 0, from: "", extra: [], paragraphs: [] };
    let isLocked = false, lockTitle = "", lockHint = "";
    const lines = String(text === undefined || text === null ? "" : text).replace(/\r\n?/g, "\n").split("\n");
    if (lines.length > 0 && lines[lines.length - 1] === "")
        lines.pop();
    let at = 0;
    if (lines[0] === "---") {
        let end = 1;
        while (end < lines.length && lines[end] !== "---")
            ++end;
        if (end < lines.length) {
            for (let k = 1; k < end; ++k) {
                const pair = /^([A-Za-z][A-Za-z0-9-]*):\s*(.*)$/.exec(lines[k]);
                const key = pair ? pair[1] : "", value = pair ? pair[2].trim() : "";
                if (key === "created" || key === "modified" || key === "deleted") {
                    const when = Date.parse(value);
                    if (!isNaN(when))
                        note[key] = when;
                } else if (key === "pinned") {
                    note.pinned = value === "true";
                } else if (key === "folder") {
                    note.from = value;
                } else if (key === "locked") {
                    isLocked = value === "true";
                } else if (key === "lock-title") {
                    lockTitle = value;
                } else if (key === "lock-hint") {
                    lockHint = value;
                } else {
                    note.extra.push(lines[k]);
                }
            }
            at = end + 1;
        }
    }
    if (isLocked) {
        note.locked = true;
        note.lockTitle = lockTitle;
        note.lockHint = lockHint;
        note.lockPayload = "";
        for (; at < lines.length; ++at) {
            const candidate = lines[at].trim();
            if (candidate.startsWith("v1:")) {
                note.lockPayload = candidate;
                break;
            }
        }
        return note;
    }
    let tables = 0;
    for (; at < lines.length; ++at) {
        const line = lines[at];
        // A row of cells over a rule: a table, to the last row after it.
        const head = at + 1 < lines.length && isRule(lines[at + 1]) ? rowCells(line) : null;
        if (head !== null) {
            const rows = [head];
            let end = at + 2;
            for (; end < lines.length; ++end) {
                const cells = rowCells(lines[end]);
                if (cells === null)
                    break;
                rows.push(cells);
            }
            let columns = rowCells(lines[at + 1]).length;
            for (const cells of rows)
                columns = Math.max(columns, cells.length);
            ++tables;
            for (let row = 0; row < rows.length; ++row) {
                for (let column = 0; column < columns; ++column) {
                    const made = paragraph("body", "", { table: tables, row: row, column: column });
                    made.runs = inlineIn(rows[row][column] || "");
                    note.paragraphs.push(made);
                }
            }
            at = end - 1;
            continue;
        }
        const quoted = line === ">" || line.startsWith("> ");
        const bare = quoted ? line.slice(line === ">" ? 1 : 2) : line;
        const fence = /^(`{3,})[^`]*$/.exec(bare);
        if (fence) {
            let end = at + 1;
            const closes = (candidate) => {
                const inner = quoted && (candidate === ">" || candidate.startsWith("> ")) ? candidate.slice(candidate === ">" ? 1 : 2) : candidate;
                return inner.startsWith(fence[1]) && /^`+\s*$/.test(inner);
            };
            while (end < lines.length && !closes(lines[end]))
                ++end;
            for (let k = at + 1; k < end; ++k) {
                const inner = quoted && (lines[k] === ">" || lines[k].startsWith("> ")) ? lines[k].slice(lines[k] === ">" ? 1 : 2) : lines[k];
                note.paragraphs.push(paragraph("mono", inner, { quote: quoted }));
            }
            at = end;
            continue;
        }
        note.paragraphs.push(parseLine(line));
    }
    if (note.paragraphs.length === 0)
        note.paragraphs.push(paragraph("body", ""));
    return note;
}

// ---------------------------------------------------------------------------
// What a note is called and what the list says under its name.

function shown(text) {
    return text.replace(/\ufffc/g, "").replace(/[\t\u2028\u00a0]+/g, " ").replace(/ {2,}/g, " ").trim();
}

function saidLines(note) {
    const said = [];
    for (const para of note.paragraphs || []) {
        const text = shown(textOf(para));
        if (text !== "")
            said.push(text);
        if (said.length === 2)
            break;
    }
    return said;
}

export function titleOf(note) {
    if (note && note.locked)
        return note.lockTitle || "Locked Note";
    const said = saidLines(note);
    return said.length > 0 ? said[0] : "New Note";
}

export function snippetOf(note) {
    if (note && note.locked)
        return "Locked";
    const said = saidLines(note);
    return said.length > 1 ? said[1] : "No additional text";
}

export function plainOf(note) {
    if (note && note.locked)
        return note.lockTitle || "";
    return (note.paragraphs || []).map(textOf).join("\n").replace(/\ufffc/g, "");
}

// The names of a note's attachments (pictures, PDFs, generic files), in order.
export function picturesOf(note) {
    const names = [];
    for (const para of note.paragraphs || []) {
        for (const run of para.runs || []) {
            if (run.picture)
                names.push(run.picture);
        }
    }
    return names;
}

const imageExtRe = /\.(png|jpe?g|gif|webp|bmp|tiff?|avif|heic|heif|svg)$/i;
export function isImageAttachment(name) {
    return imageExtRe.test(String(name ?? ""));
}
export function firstImageOf(names) {
    for (const name of names || []) {
        if (isImageAttachment(name))
            return name;
    }
    return "";
}
export function attachmentDisplayName(name) {
    const raw = String(name ?? "");
    const base = raw.includes("/") ? raw.slice(raw.lastIndexOf("/") + 1) : raw;
    const m = /^[0-9a-f]{10}-(.+)$/.exec(base);
    return m ? m[1] : base;
}

// Unique external web links (http/https) found in a note's runs or plain text.
export function linksOf(note) {
    if (note && note.locked)
        return [];
    const out = [];
    const seen = new Set();
    const pushUrl = (raw) => {
        const clean = addressAt(String(raw || "").trim(), 0);
        if (!clean || seen.has(clean))
            return;
        seen.add(clean);
        out.push(clean);
    };
    const re = /https?:\/\/[^\s<>]+/gi;
    for (const para of note.paragraphs || []) {
        for (const run of para.runs || []) {
            if (run.link)
                pushUrl(run.link);
            if (run.text) {
                re.lastIndex = 0;
                let m;
                while ((m = re.exec(run.text)) !== null)
                    pushUrl(m[0]);
            }
        }
    }
    return out;
}

// Collect all attachments across unlocked, non-deleted note rows for the Attachments Browser.
export function collectAttachments(rows) {
    const photos = [];
    const documents = [];
    const links = [];
    for (const row of rows || []) {
        if (!row || row.deleted || row.folder === ".deleted" || row.locked)
            continue;
        const noteKey = row.folder + "/" + row.id;
        const noteTitle = row.title || "New Note";
        for (const pic of row.pictures || []) {
            const item = { name: pic, displayName: attachmentDisplayName(pic), noteKey, noteTitle, modified: row.modified || 0 };
            if (isImageAttachment(pic))
                photos.push(item);
            else
                documents.push(item);
        }
        for (const url of row.links || []) {
            const hm = /^https?:\/\/([^/]+)/i.exec(url);
            links.push({ url, host: hm ? hm[1] : url, noteKey, noteTitle, modified: row.modified || 0 });
        }
    }
    const byRecent = (a, b) => (b.modified || 0) - (a.modified || 0);
    photos.sort(byRecent);
    documents.sort(byRecent);
    links.sort(byRecent);
    return { photos, documents, links };
}

export function isEmpty(note) {
    if (note && note.locked)
        return false;
    return (note.paragraphs || []).every(para => textOf(para).trim() === "");
}

// Wrap a note's metadata with an encrypted payload so its body is never stored in clear.
export function lockedNote(note, payload, hint) {
    return {
        created: note.created,
        modified: note.modified,
        pinned: !!note.pinned,
        deleted: note.deleted || 0,
        from: note.from || "",
        locked: true,
        lockTitle: note.locked ? (note.lockTitle || "Locked Note") : titleOf(note),
        lockHint: hint !== undefined ? String(hint || "").trim() : (note.lockHint || ""),
        lockPayload: String(payload || "").trim(),
        extra: (note.extra || []).slice(),
        paragraphs: [],
    };
}

// The unique #tags in a note's text (first-seen casing, deduplicated).
// Supports ASCII and Unicode letters; ignores Markdown headings (# Title),
// pure numbers (#42), and URL anchors.
const tagLead = "A-Za-z\\u00c0-\\u024f\\u0370-\\u1fff\\u3040-\\u30ff\\u3400-\\u9fff\\uac00-\\ud7af";
const tagBody = tagLead + "0-9_-";
const tagScanRe = new RegExp(`(?:^|[\\s(\\[])#([${tagLead}][${tagBody}]*)`, "g");
const tagValidRe = new RegExp(`^[${tagLead}][${tagBody}]*$`);

export function tagsOf(note) {
    if (note && note.locked)
        return [];
    const out = [];
    const seen = new Set();
    for (const para of note.paragraphs || []) {
        const text = textOf(para);
        tagScanRe.lastIndex = 0;
        let m;
        while ((m = tagScanRe.exec(text)) !== null) {
            const name = m[1];
            const low = name.toLowerCase();
            if (!seen.has(low)) {
                seen.add(low);
                out.push(name);
            }
        }
    }
    return out;
}

// What a note is known by everywhere but in the editor: a row of the list.
export function entry(folder, id, note) {
    const paras = note.paragraphs || [];
    return {
        folder: folder, id: id, created: note.created, modified: note.modified, pinned: !!note.pinned, deleted: note.deleted || 0, from: note.from || "",
        locked: !!note.locked, lockHint: note.lockHint || "", lockPayload: note.lockPayload || "",
        title: titleOf(note), snippet: snippetOf(note), plain: plainOf(note).toLowerCase(), pictures: picturesOf(note), links: linksOf(note), tags: tagsOf(note),
        hasChecklist: paras.some(p => p.kind === "check"),
        hasUnchecked: paras.some(p => p.kind === "check" && !p.checked),
    };
}

// Fast-path list-row builder for startup indexing of thousands of notes:
// extracts metadata, title, snippet, lowercase plain text, tags, and checklist
// flags in a single linear pass without allocating paragraph/run AST objects,
// falling back to exact `entry(folder, id, parse(text, stamp))` whenever a note
// contains complex Markdown constructs (tables, links, attachments, HTML, fences,
// escapes, or inline formatting ambiguity).
const complexFastPathRe = /[!\\|<]|```|\]\(|\[\[|https?:\/\/|[*_~=`]/i;
const headingPrefixRe = /^#{1,3} /;
const checkPrefixRe = /^- \[([ xX])\] (.*)$/;
const bulletPrefixRe = /^(?:[-*•] |\d+\. )/;

export function entryFromText(folder, id, text, stamp) {
    const raw = String(text === undefined || text === null ? "" : text);
    let created = stamp || 0, modified = stamp || 0, pinned = false, del = 0, from = "";
    let isLocked = false, lockTitle = "", lockHint = "";
    const normalized = raw.includes("\r") ? raw.replace(/\r\n?/g, "\n") : raw;
    const lines = normalized.split("\n");
    if (lines.length > 0 && lines[lines.length - 1] === "")
        lines.pop();
    let at = 0;
    if (lines[0] === "---") {
        let end = 1;
        while (end < lines.length && lines[end] !== "---")
            ++end;
        if (end < lines.length) {
            for (let k = 1; k < end; ++k) {
                const line = lines[k];
                const colon = line.indexOf(":");
                if (colon <= 0)
                    continue;
                const key = line.slice(0, colon);
                const value = line.slice(colon + 1).trim();
                if (key === "created") {
                    const w = Date.parse(value);
                    if (!isNaN(w)) created = w;
                } else if (key === "modified") {
                    const w = Date.parse(value);
                    if (!isNaN(w)) modified = w;
                } else if (key === "deleted") {
                    const w = Date.parse(value);
                    if (!isNaN(w)) del = w;
                } else if (key === "pinned") {
                    pinned = value === "true";
                } else if (key === "folder") {
                    from = value;
                } else if (key === "locked") {
                    isLocked = value === "true";
                } else if (key === "lock-title") {
                    lockTitle = value;
                } else if (key === "lock-hint") {
                    lockHint = value;
                }
            }
            at = end + 1;
        }
    }
    if (isLocked) {
        let lockPayload = "";
        for (; at < lines.length; ++at) {
            const candidate = lines[at].trim();
            if (candidate.startsWith("v1:")) {
                lockPayload = candidate;
                break;
            }
        }
        const t = lockTitle || "Locked Note";
        return {
            folder: folder, id: id, created: created, modified: modified, pinned: pinned, deleted: del, from: from,
            locked: true, lockHint: lockHint, lockPayload: lockPayload,
            title: t, snippet: "Locked", plain: (lockTitle || "").toLowerCase(), pictures: [], links: [], tags: [],
            hasChecklist: false, hasUnchecked: false,
        };
    }
    // Check body portion for any construct that needs full inline/block parsing.
    for (let i = at; i < lines.length; ++i) {
        if (complexFastPathRe.test(lines[i]))
            return entry(folder, id, parse(text, stamp));
    }
    let title = "", snippet = "";
    let hasChecklist = false, hasUnchecked = false;
    const tags = [];
    const seenTags = new Set();
    const plainLines = [];
    for (let i = at; i < lines.length; ++i) {
        let line = lines[i];
        if (line === ">")
            line = "";
        else if (line.startsWith("> "))
            line = line.slice(2);
        let indent = 0;
        while (indent < line.length && line[indent] === " ")
            ++indent;
        const trimmedLead = indent >= 2 ? line.slice(Math.min(Math.floor(indent / 2) * 2, 16)) : line;
        const chk = checkPrefixRe.exec(trimmedLead);
        if (chk) {
            hasChecklist = true;
            if (chk[1] === " ")
                hasUnchecked = true;
            line = chk[2];
        } else if (headingPrefixRe.test(line)) {
            line = line.replace(headingPrefixRe, "");
        } else if (bulletPrefixRe.test(trimmedLead)) {
            line = trimmedLead.replace(bulletPrefixRe, "");
        }
        plainLines.push(line);
        if (title === "" || snippet === "") {
            const s = shown(line);
            if (s !== "") {
                if (title === "") title = s;
                else snippet = s;
            }
        }
        if (line.includes("#")) {
            tagScanRe.lastIndex = 0;
            let m;
            while ((m = tagScanRe.exec(line)) !== null) {
                const name = m[1];
                const low = name.toLowerCase();
                if (!seenTags.has(low)) {
                    seenTags.add(low);
                    tags.push(name);
                }
            }
        }
    }
    return {
        folder: folder, id: id, created: created, modified: modified, pinned: pinned, deleted: del, from: from,
        locked: false, lockHint: "", lockPayload: "",
        title: title !== "" ? title : "New Note",
        snippet: snippet !== "" ? snippet : "No additional text",
        plain: plainLines.join("\n").replace(/\ufffc/g, "").toLowerCase(),
        pictures: [], links: [], tags: tags,
        hasChecklist: hasChecklist, hasUnchecked: hasUnchecked,
    };
}

// ---------------------------------------------------------------------------
// Dates, as a Mac's Notes writes them.

const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

let _cachedLocInit = false;
let _cachedLoc = null;
let _cachedCode = "";

function activeLocale(loc) {
    if (loc && typeof loc.name === "string")
        return loc;
    if (!_cachedLocInit) {
        _cachedLocInit = true;
        if (typeof Qt !== "undefined" && Qt && typeof Qt.locale === "function") {
            _cachedLoc = Qt.locale();
            _cachedCode = _cachedLoc && typeof _cachedLoc.name === "string" ? _cachedLoc.name.toLowerCase() : "";
        }
    }
    return _cachedLoc;
}

function localeCode(loc) {
    if (loc && typeof loc.name === "string")
        return loc.name.toLowerCase();
    if (!_cachedLocInit)
        activeLocale(null);
    return _cachedCode;
}

function dayStart(when) {
    const d = new Date(when);
    if (!Number.isFinite(d.getTime()))
        return NaN;
    return new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
}

// Whole days from one date's day to another's (yesterday to today is 1),
// whatever the clocks did between.
function daysBetween(then, now) {
    return Math.round((dayStart(now) - dayStart(then)) / 86400000);
}

function formatClock(d, hour24, code) {
    const minutes = String(d.getMinutes()).padStart(2, "0");
    if (hour24)
        return String(d.getHours()).padStart(2, "0") + ":" + minutes;
    const hour = d.getHours() % 12;
    const h12 = hour === 0 ? 12 : hour;
    if (code.startsWith("ko"))
        return (d.getHours() < 12 ? "오전 " : "오후 ") + h12 + ":" + minutes;
    if (code.startsWith("ar"))
        return h12 + ":" + minutes + (d.getHours() < 12 ? "\u202Fص" : "\u202Fم");
    return h12 + ":" + minutes + (d.getHours() < 12 ? "\u202FAM" : "\u202FPM");
}

export function clock(when, hour24, loc) {
    const d = new Date(when);
    if (!Number.isFinite(d.getTime()))
        return "";
    return formatClock(d, hour24, hour24 ? "" : localeCode(loc));
}

// A row's date: the time today, Yesterday, the weekday within the week,
// then the date in figures.
export function rowDate(when, now, hour24, loc) {
    const d = new Date(when);
    if (!Number.isFinite(d.getTime()))
        return "";
    const days = daysBetween(when, now);
    if (!Number.isFinite(days))
        return "";
    const code = localeCode(loc);
    if (days <= 0)
        return formatClock(d, hour24, code);
    if (days === 1)
        return code.startsWith("ko") ? "어제" : code.startsWith("ar") ? "أمس" : "Yesterday";
    if (days < 7) {
        const l = activeLocale(loc);
        if (l && typeof l.dayName === "function") {
            const name = l.dayName(d.getDay(), 0);
            if (name && name.length > 0)
                return name;
        }
        return weekdays[d.getDay()];
    }
    if (code.startsWith("ko"))
        return d.getFullYear() + ". " + (d.getMonth() + 1) + ". " + d.getDate() + ".";
    return (d.getMonth() + 1) + "/" + d.getDate() + "/" + String(d.getFullYear() % 100).padStart(2, "0");
}

// Over a note: November 28, 2026 at 3:40 AM.
export function longDate(when, hour24, loc) {
    const d = new Date(when);
    if (!Number.isFinite(d.getTime()))
        return "";
    const code = localeCode(loc);
    if (code.startsWith("ko"))
        return d.getFullYear() + "년 " + (d.getMonth() + 1) + "월 " + d.getDate() + "일 " + formatClock(d, hour24, code);
    if (code.startsWith("ar")) {
        const l = activeLocale(loc);
        const mon = (l && typeof l.monthName === "function") ? (l.monthName(d.getMonth(), 0) || months[d.getMonth()]) : months[d.getMonth()];
        return d.getDate() + " " + mon + " " + d.getFullYear() + " الساعة " + formatClock(d, hour24, code);
    }
    return months[d.getMonth()] + " " + d.getDate() + ", " + d.getFullYear() + " at " + formatClock(d, hour24, code);
}

// ---------------------------------------------------------------------------
// The list.

function dateOf(row, by) {
    return by === "created" ? row.created : row.modified;
}

export function sorted(rows, by) {
    const copy = rows.slice();
    const n = copy.length;
    if (n <= 1)
        return copy;
    if (by === "title") {
        copy.sort((a, b) => a.title.toLowerCase() < b.title.toLowerCase() ? -1 : a.title.toLowerCase() > b.title.toLowerCase() ? 1 : (Number(b.modified) || 0) - (Number(a.modified) || 0));
    } else {
        const useCreated = by === "created";
        let inOrder = true;
        for (let i = 1; i < n; ++i) {
            const pa = Number(useCreated ? copy[i - 1].created : copy[i - 1].modified) || 0;
            const pb = Number(useCreated ? copy[i].created : copy[i].modified) || 0;
            if (pa < pb || (pa === pb && copy[i - 1].id > copy[i].id)) {
                inOrder = false;
                break;
            }
        }
        if (!inOrder)
            copy.sort((a, b) => (Number(useCreated ? b.created : b.modified) || 0) - (Number(useCreated ? a.created : a.modified) || 0) || (a.id < b.id ? -1 : 1));
    }
    return copy;
}

// The rows under their headings: Pinned first; then by date (Today,
// Yesterday, Previous 7 Days, Previous 30 Days, this year's months, the
// years before) when sorted by a date and `grouped`; else the rest under
// one heading, shown only when there are pinned ones over it.
export function sections(rows, now, by, grouped, pinnedApart) {
    const made = [];
    const pinned = pinnedApart === false ? [] : rows.filter(row => row.pinned);
    const rest = pinnedApart === false ? rows : rows.filter(row => !row.pinned);
    if (pinned.length > 0)
        made.push({ key: "pinned", title: "Pinned", rows: sorted(pinned, by) });
    const ordered = sorted(rest, by);
    if (by === "title" || !grouped) {
        if (ordered.length > 0)
            made.push({ key: "notes", title: pinned.length > 0 ? "Notes" : "", rows: ordered });
        return made;
    }
    const rawNow = new Date(now);
    const nowMs = Number.isFinite(rawNow.getTime()) ? rawNow.getTime() : Date.now();
    const nowDate = new Date(nowMs);
    const year = nowDate.getFullYear();
    const nowDayStart = new Date(year, nowDate.getMonth(), nowDate.getDate()).getTime();
    const yesterdayStart = nowDayStart - 86400000;
    const weekStart = nowDayStart - 7 * 86400000;
    const monthStart = nowDayStart - 30 * 86400000;
    for (const row of ordered) {
        const when = dateOf(row, by);
        let title;
        if (typeof when !== "number" || !Number.isFinite(when)) {
            title = "Earlier";
        } else if (when >= nowDayStart) {
            title = "Today";
        } else if (when >= yesterdayStart) {
            title = "Yesterday";
        } else if (when >= weekStart) {
            title = "Previous 7 Days";
        } else if (when >= monthStart) {
            title = "Previous 30 Days";
        } else {
            const d = new Date(when);
            title = !Number.isFinite(d.getTime()) ? "Earlier"
                : d.getFullYear() === year ? (months[d.getMonth()] ?? "Earlier") : String(d.getFullYear());
        }
        const last = made[made.length - 1];
        if (last && last.key === "date:" + title)
            last.rows.push(row);
        else
            made.push({ key: "date:" + title, title: title, rows: [row] });
    }
    return made;
}

function tokenizeSearch(query) {
    const raw = String(query ?? "").trim().toLowerCase();
    if (raw === "")
        return [];
    const tokens = [];
    let i = 0;
    while (i < raw.length) {
        while (i < raw.length && /\s/.test(raw[i]))
            ++i;
        if (i >= raw.length)
            break;
        let tok = "";
        if (raw[i] === "-" && i + 1 < raw.length && raw[i + 1] === '"') {
            tok += "-";
            i += 2;
            while (i < raw.length && raw[i] !== '"')
                tok += raw[i++];
            if (i < raw.length && raw[i] === '"')
                ++i;
        } else if (raw[i] === '"') {
            ++i;
            while (i < raw.length && raw[i] !== '"')
                tok += raw[i++];
            if (i < raw.length && raw[i] === '"')
                ++i;
        } else {
            while (i < raw.length && !/\s/.test(raw[i])) {
                if (raw[i] === '"') {
                    ++i;
                    while (i < raw.length && raw[i] !== '"')
                        tok += raw[i++];
                    if (i < raw.length && raw[i] === '"')
                        ++i;
                } else {
                    tok += raw[i++];
                }
            }
        }
        if (tok !== "" && tok !== "-")
            tokens.push(tok);
    }
    return tokens;
}

// Every word, quoted phrase, or -negated term is matched in the note, plus macOS Notes
// smart search tokens: is:pinned, is:unpinned, is:locked, is:unlocked, has:checklist,
// has:unchecked, has:attachments, has:links, tag:<name>, and folder:<name>.
export function found(rows, query) {
    if (!Array.isArray(rows))
        return [];
    const words = tokenizeSearch(query);
    if (words.length === 0)
        return rows;
    return rows.filter(row => words.every(rawWord => {
        let neg = false;
        let word = rawWord;
        if (word.startsWith("-") && word.length > 1) {
            neg = true;
            word = word.slice(1);
        }
        let hit = false;
        if (word === "is:pinned") {
            hit = !!row.pinned;
        } else if (word === "is:unpinned") {
            hit = !row.pinned;
        } else if (word === "is:locked") {
            hit = !!row.locked;
        } else if (word === "is:unlocked") {
            hit = !row.locked;
        } else if (word === "has:checklist" || word === "has:checklists") {
            hit = !!row.hasChecklist;
        } else if (word === "has:unchecked") {
            hit = !!row.hasUnchecked;
        } else if (word === "has:attachment" || word === "has:attachments") {
            hit = (row.pictures || []).length > 0;
        } else if (word === "has:link" || word === "has:links") {
            hit = (row.links || []).length > 0;
        } else if (word.startsWith("tag:")) {
            const want = word.slice(4).replace(/^#/, "");
            hit = want === ""
                ? (row.tags || []).length > 0
                : (row.tags || []).some(t => String(t).toLowerCase() === want);
        } else if (word.startsWith("folder:")) {
            const want = word.slice(7);
            const f = String(row.folder || "").toLowerCase();
            hit = want === "" || f === want || f.endsWith("/" + want) || f.includes(want);
        } else {
            hit = String(row.plain || "").includes(word);
        }
        return neg ? !hit : hit;
    }));
}

export function countText(count) {
    return count === 0 ? "No Notes" : count === 1 ? "1 note" : count + " notes";
}

// ---------------------------------------------------------------------------
// Folders (constants declared near top of file).

export function folderDepth(key) {
    if (!key || key === everything || key === deleted || key.startsWith(smartPrefix))
        return 0;
    return key.split("/").length - 1;
}

export function folderLeaf(key) {
    const idx = String(key || "").lastIndexOf("/");
    return idx >= 0 ? key.slice(idx + 1) : String(key || "");
}

export function folderParent(key) {
    const idx = String(key || "").lastIndexOf("/");
    return idx >= 0 ? key.slice(0, idx) : "";
}

export function matchesSmartRule(row, rule, now) {
    const kind = String(rule?.kind || "tags").toLowerCase();
    const rawVal = String(rule?.value ?? "").trim();
    const lowVal = rawVal.toLowerCase();
    if (kind === "tags") {
        const mine = (row.tags || []).map(t => String(t).toLowerCase());
        if (lowVal === "")
            return mine.length > 0;
        const wanted = lowVal.split(",").map(s => s.trim().replace(/^#/, "")).filter(s => s !== "");
        return wanted.length === 0 ? mine.length > 0 : wanted.every(w => mine.includes(w));
    }
    if (kind === "pinned")
        return lowVal === "false" ? !row.pinned : !!row.pinned;
    if (kind === "locked")
        return lowVal === "false" ? !row.locked : !!row.locked;
    if (kind === "folder") {
        if (lowVal === "") return true;
        const f = String(row.folder || "").toLowerCase();
        return f === lowVal || f.startsWith(lowVal + "/");
    }
    if (kind === "checklists") {
        if (lowVal === "unchecked") return !!row.hasUnchecked;
        if (lowVal === "checked") return !!row.hasChecklist && !row.hasUnchecked;
        return !!row.hasChecklist;
    }
    if (kind === "attachments")
        return (row.pictures || []).length > 0;
    if (kind === "text") {
        if (lowVal === "") return true;
        return String(row.plain || "").includes(lowVal) || String(row.title || "").toLowerCase().includes(lowVal);
    }
    if (kind === "modifieddays" || kind === "createddays") {
        const days = Math.max(1, parseInt(rawVal, 10) || 7);
        const ts = kind === "createddays" ? (row.created || 0) : (row.modified || 0);
        return (now - ts) <= days * 86400000;
    }
    return true;
}

export function matchesSmartFolder(row, smart, now) {
    if (!smart || row.folder === deleted)
        return false;
    const rules = smart.rules || [];
    if (rules.length === 0)
        return false;
    const refNow = now === undefined ? Date.now() : now;
    const anyMode = String(smart.matchMode || "all").toLowerCase() === "any";
    return anyMode
        ? rules.some(r => matchesSmartRule(row, r, refNow))
        : rules.every(r => matchesSmartRule(row, r, refNow));
}

// The sidebar's rows: all of them when there is more than one folder,
// Notes, nested user folders in tree order, smart folders, and Recently Deleted.
export function sidebar(names, rows, smartFolders, collapsedFolders) {
    const byFolder = Object.create(null);
    let nonDeleted = 0;
    for (let i = 0; i < rows.length; ++i) {
        const f = rows[i].folder;
        byFolder[f] = (byFolder[f] || 0) + 1;
        if (f !== deleted)
            ++nonDeleted;
    }
    const count = (name) => byFolder[name] || 0;
    const others = names.filter(name => name !== home && name !== deleted && !name.startsWith("."));
    const smarts = Array.isArray(smartFolders) ? smartFolders : [];
    const closed = Array.isArray(collapsedFolders) ? collapsedFolders : [];
    const made = [];
    if (others.length > 0 || smarts.length > 0)
        made.push({ key: everything, name: "All On My Computer", glyph: "folder", count: nonDeleted, fixed: true, depth: 0, hasChildren: false, collapsed: false, smart: false });
    made.push({ key: home, name: home, glyph: "folder", count: count(home), fixed: true, depth: 0, hasChildren: false, collapsed: false, smart: false });

    // Build parent -> sorted child folder tree so subfolders appear indented under their parent.
    const set = new Set(others);
    const kids = Object.create(null);
    const roots = [];
    for (const name of others) {
        const parent = folderParent(name);
        if (parent !== "" && set.has(parent)) {
            if (!kids[parent]) kids[parent] = [];
            kids[parent].push(name);
        } else {
            roots.push(name);
        }
    }
    const cmp = (a, b) => folderLeaf(a).toLowerCase().localeCompare(folderLeaf(b).toLowerCase());
    function walk(list, depth) {
        list.sort(cmp);
        for (const name of list) {
            const myKids = kids[name] || [];
            const isCollapsed = closed.includes(name);
            made.push({
                key: name,
                name: folderLeaf(name),
                glyph: "folder",
                count: count(name),
                fixed: false,
                depth: depth,
                hasChildren: myKids.length > 0,
                collapsed: isCollapsed,
                smart: false,
            });
            if (myKids.length > 0 && !isCollapsed)
                walk(myKids, depth + 1);
        }
    }
    walk(roots, 0);

    for (const sf of smarts) {
        const key = smartPrefix + sf.id;
        made.push({
            key: key,
            id: sf.id,
            name: sf.name || "Smart Folder",
            glyph: "smartFolder",
            count: inFolder(rows, key, smarts).length,
            fixed: false,
            depth: 0,
            hasChildren: false,
            collapsed: false,
            smart: true,
        });
    }
    const gone = count(deleted);
    if (gone > 0)
        made.push({ key: deleted, name: "Recently Deleted", glyph: "trash", count: gone, fixed: true, depth: 0, hasChildren: false, collapsed: false, smart: false });
    return made;
}

export function inFolder(rows, key, smartFolders, now) {
    if (key === everything)
        return rows.filter(row => row.folder !== deleted);
    if (String(key || "").startsWith(smartPrefix)) {
        const id = String(key).slice(smartPrefix.length);
        const sf = (smartFolders || []).find(s => s.id === id);
        return sf ? rows.filter(row => matchesSmartFolder(row, sf, now)) : [];
    }
    return rows.filter(row => row.folder === key);
}

// Validate a child folder leaf name inside an optional parent folder path.
export function subfolderFault(leafName, parentFolder, names) {
    const wanted = String(leafName).trim();
    if (wanted === "")
        return "A folder needs a name.";
    if (wanted.includes("/") || wanted.startsWith(".") || wanted.length > 100)
        return "That name can’t be used.";
    const full = parentFolder ? (parentFolder + "/" + wanted) : wanted;
    if (full === "Recently Deleted" || full === "All On My Computer")
        return "That name is taken.";
    const lower = full.toLowerCase();
    if (names.some(other => other.toLowerCase() === lower))
        return "That name is taken.";
    return "";
}

// Why a folder can't be called this, or nothing when it can.
export function nameFault(name, names) {
    const wanted = String(name).trim();
    if (wanted === "")
        return "A folder needs a name.";
    if (wanted.includes("/") || wanted.startsWith(".") || wanted.length > 100)
        return "That name can’t be used.";
    if (wanted === "Recently Deleted" || wanted === "All On My Computer")
        return "That name is taken.";
    const lower = wanted.toLowerCase();
    if (names.some(other => other.toLowerCase() === lower))
        return "That name is taken.";
    return "";
}

export function freeName(names) {
    const lower = names.map(name => name.toLowerCase());
    if (!lower.includes("new folder"))
        return "New Folder";
    for (let n = 2; ; ++n) {
        if (!lower.includes("new folder " + n))
            return "New Folder " + n;
    }
}

// A new note's name on disk: when it was made, and a few letters more.
export function newId(now, salt) {
    const d = new Date(now), two = (n) => String(n).padStart(2, "0");
    return "" + d.getFullYear() + two(d.getMonth() + 1) + two(d.getDate()) + "-" + two(d.getHours()) + two(d.getMinutes()) + two(d.getSeconds())
        + "-" + Math.floor((salt === undefined ? Math.random() : salt) * 46656).toString(36).padStart(3, "0");
}

// Which of the deleted have waited their thirty days.
export function expired(rows, now) {
    return rows.filter(row => row.folder === deleted && now - (row.deleted || row.modified) > keptDays * 86400000);
}

export function allTags(rows) {
    const map = new Map();
    for (const row of rows || []) {
        if (row.folder === deleted)
            continue;
        for (const tag of row.tags || []) {
            const low = tag.toLowerCase();
            if (!map.has(low))
                map.set(low, tag);
        }
    }
    return Array.from(map.values()).sort((a, b) => a.toLowerCase().localeCompare(b.toLowerCase()));
}

export function filterByTags(rows, selectedTags) {
    const wanted = (selectedTags || []).map(t => String(t).toLowerCase()).filter(t => t !== "");
    if (wanted.length === 0)
        return rows;
    return rows.filter(row => {
        const mine = (row.tags || []).map(t => t.toLowerCase());
        return wanted.every(w => mine.includes(w));
    });
}

// Rename or delete a #tag across a note's paragraphs (case-insensitive match,
// respecting tag word boundaries so #work never touches #workplace).
// Pass newTag === "" to delete the tag cleanly. Returns true if the note changed.
export function replaceTagInNote(note, oldTag, newTag) {
    if (!note || note.locked || !oldTag)
        return false;
    const cleanOld = String(oldTag).replace(/^#+/, "").trim();
    const cleanNew = String(newTag ?? "").replace(/^#+/, "").trim();
    if (!cleanOld)
        return false;
    if (cleanNew !== "" && !tagValidRe.test(cleanNew))
        return false;
    const escaped = cleanOld.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    const re = new RegExp(`(^|[\\s(\\[])#${escaped}(?![${tagBody}])`, "gi");
    let changed = false;
    for (const para of note.paragraphs || []) {
        for (const run of para.runs || []) {
            if (typeof run.text !== "string" || !run.text.includes("#"))
                continue;
            const next = run.text.replace(re, (_, lead) => {
                changed = true;
                return cleanNew === "" ? (lead === "(" || lead === "[" ? lead : "") : `${lead}#${cleanNew}`;
            });
            if (next !== run.text)
                run.text = cleanNew === "" ? next.replace(/ {2,}/g, " ").replace(/^ +(?=\S)/, "") : next;
        }
    }
    return changed;
}

// Resolve a filesystem path inside Store.root into { folder, id } so launching
// `ambrosia-notes <stored-note.md>` opens the existing note instead of importing a duplicate.
export function resolveStoredNotePath(filePath, storeRoot) {
    if (!filePath || !storeRoot)
        return null;
    const normRoot = String(storeRoot).replace(/\/+$/, "");
    const raw = String(filePath).replace(/^file:\/\//, "");
    if (!normRoot || !raw.startsWith(normRoot + "/") || !raw.endsWith(".md"))
        return null;
    const rel = raw.slice(normRoot.length + 1, -3);
    const slash = rel.lastIndexOf("/");
    if (slash <= 0 || slash === rel.length - 1)
        return null;
    const folder = rel.slice(0, slash);
    const id = rel.slice(slash + 1);
    if (!id || id.startsWith(".") || id.includes(".."))
        return null;
    if (folder === ".attachments" || folder.startsWith(".attachments/"))
        return null;
    const segs = folder.split("/");
    if (segs.some(s => !s || s === "." || s === ".."))
        return null;
    return { folder, id };
}
