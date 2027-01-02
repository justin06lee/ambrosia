// Calculator's history, apart from its window so it can be tested
// (calculator/history.test.ts): the sums = has worked out, newest first,
// each { asked, shown, value, at } (the sum as the display wrote it, its
// result as shown and as a number, when), and how the sidebar lists them
// under the days they were made on.

const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const day = 86400000;

// One more, in front; no more kept than `most`.
export function added(list, entry, most = 300) {
    return [entry].concat(list).slice(0, most);
}

export function removed(list, index) {
    return list.filter((entry, at) => at !== index);
}

// Without the sums at several places.
export function without(list, places) {
    return list.filter((entry, at) => !places.includes(at));
}

// Capture only the deleted entries with their distance from the oldest end of
// `list` so Undo can splice ONLY those entries back into their exact original
// positions without wiping any new calculations added at the front in between.
export function captureRemoved(list, places) {
    const uniq = Array.from(new Set(places)).filter(at => at >= 0 && at < list.length).sort((a, b) => a - b);
    const total = list.length;
    return uniq.map(at => ({ fromEnd: total - 1 - at, entry: list[at] }));
}

export function restoreRemoved(list, removedItems, most = 300) {
    const next = list.slice();
    // Restore oldest-first (smallest fromEnd first) so every entry lands at its exact prior place.
    const ordered = removedItems.slice().sort((a, b) => a.fromEnd - b.fromEnd);
    for (const item of ordered) {
        const insertAt = Math.max(0, Math.min(next.length, next.length - item.fromEnd));
        next.splice(insertAt, 0, item.entry);
    }
    return next.slice(0, most);
}

export function dropEntries(list, removedItems) {
    const targets = removedItems.map(item => item.entry);
    const used = new Set();
    const out = [];
    for (const row of list) {
        const matchIdx = targets.findIndex((t, i) => !used.has(i) && (t === row || (t.at === row.at && t.asked === row.asked && t.shown === row.shown)));
        if (matchIdx >= 0) {
            used.add(matchIdx);
            continue;
        }
        out.push(row);
    }
    return out;
}

// The sums chosen in the sidebar: { chosen, anchor, lead }, the places
// chosen in order, where a run of them began and where it was last taken
// to. `picked` is a click on one: alone; "toggle" (with Command) in or out
// of those chosen; "range" (with Shift) from the anchor to it.
export const none = { chosen: [], anchor: -1, lead: -1 };

function run(from, to) {
    const out = [];
    for (let at = Math.min(from, to); at <= Math.max(from, to); ++at)
        out.push(at);
    return out;
}

export function picked(selection, index, how) {
    if (how === "toggle") {
        const chosen = selection.chosen.includes(index) ? selection.chosen.filter(at => at !== index) : selection.chosen.concat([index]).sort((a, b) => a - b);
        return { chosen: chosen, anchor: index, lead: index };
    }
    if (how === "range" && selection.anchor >= 0)
        return { chosen: run(selection.anchor, index), anchor: selection.anchor, lead: index };
    return { chosen: [index], anchor: index, lead: index };
}

// An arrow key: the one above or below the last taken, alone or (with
// Shift) with all from the anchor to it. Nothing chosen: nothing.
export function stepped(selection, by, extend, count) {
    if (selection.lead < 0 || selection.chosen.length === 0 || count <= 0)
        return selection;
    const next = Math.max(0, Math.min(count - 1, selection.lead + by));
    if (extend)
        return { chosen: run(selection.anchor >= 0 ? selection.anchor : next, next), anchor: selection.anchor >= 0 ? selection.anchor : next, lead: next };
    return { chosen: [next], anchor: next, lead: next };
}

// What the sheet asks before sums are deleted, and its button, as a
// Mac's words them: one, several, or all there are.
export function deleteWords(chosen, total) {
    if (chosen > 1 && chosen >= total)
        return { title: "Are you sure you want to delete all calculations?", button: "Clear History" };
    if (chosen > 1)
        return { title: "Are you sure you want to delete " + chosen + " calculations?", button: "Delete" };
    return { title: "Are you sure you want to delete this calculation?", button: "Delete" };
}

function midnight(at) {
    const date = new Date(at);
    if (!Number.isFinite(date.getTime()))
        return NaN;
    return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
}

// The heading a time stands under, seen from now.
export function heading(at, now) {
    const days = Math.round((midnight(now) - midnight(at)) / day);
    if (!Number.isFinite(days) || days <= 0)
        return "Today";
    if (days === 1)
        return "Yesterday";
    if (days <= 7)
        return "Previous 7 Days";
    if (days <= 30)
        return "Previous 30 Days";
    const date = new Date(at), nowDate = new Date(now);
    if (!Number.isFinite(date.getTime()) || !Number.isFinite(nowDate.getTime()))
        return "Today";
    return date.getFullYear() === nowDate.getFullYear() ? (months[date.getMonth()] ?? String(date.getFullYear())) : String(date.getFullYear());
}

function normalizeQuery(text) {
    return String(text ?? "").trim().toLowerCase()
        .replace(/\*/g, "×")
        .replace(/\//g, "÷")
        .replace(/-/g, "−");
}

export function matchesQuery(entry, query) {
    const needle = normalizeQuery(query);
    if (!needle)
        return true;
    const rawHay = [
        entry.asked,
        entry.shown,
        String(entry.value),
        entry.unit ?? "",
        entry.otherUnit ?? "",
        entry.other !== undefined ? String(entry.other) : "",
    ].map(normalizeQuery).join(" ");
    const plainHay = rawHay.replace(/,/g, "");
    const tokens = needle.split(/\s+/).filter(Boolean);
    return tokens.every(tok => {
        const plainTok = tok.replace(/,/g, "");
        return rawHay.includes(tok) || (plainTok !== "" && plainHay.includes(plainTok));
    });
}

// The sidebar's rows from top to bottom: a heading ({ heading }), then
// the sums made under it ({ entry, index }: where it is in the list).
// When `query` is non-empty, only matching sums (and their headings) are emitted.
export function rows(list, now, query = "") {
    if (!Array.isArray(list))
        return [];
    const out = [];
    let last = "";
    list.forEach((entry, index) => {
        if (!entry || !matchesQuery(entry, query))
            return;
        const title = heading(entry.at, now);
        if (title !== last) {
            out.push({ heading: title });
            last = title;
        }
        out.push({ entry: entry, index: index });
    });
    return out;
}

// A sum chosen in the sidebar, as a state of calc.mjs to go on from: its
// result under what gave it. `kept` is the memory and the angle's unit.
export function restored(entry, kept) {
    return Object.assign({ tokens: [], result: entry.value, asked: entry.asked }, kept);
}

// The list as kept on disk, and read back (anything else: none).
export function written(list) {
    return JSON.stringify(list);
}
export function read(text) {
    try {
        const list = JSON.parse(text);
        if (!Array.isArray(list))
            return [];
        return list.filter(entry => entry && typeof entry.asked === "string" && typeof entry.shown === "string"
                           && typeof entry.value === "number" && Number.isFinite(entry.value)
                           && typeof entry.at === "number" && Number.isFinite(entry.at)).slice(0, 1000);
    } catch (error) {
        return [];
    }
}

// Format a single history entry as a clean equation line ("7×6 = 42" or
// "10 kg = 22.04622622 lb"). Callers pass Calc's formatters via `opts`.
export function formatEntry(entry, opts = {}) {
    if (!entry)
        return "";
    const places = opts.places !== undefined ? opts.places : 8;
    const grouped = opts.grouped !== undefined ? opts.grouped : true;
    const fmtNum = opts.format || ((v) => String(v));
    const fmtMoney = opts.money || fmtNum;
    const ungroup = opts.ungrouped || ((t) => String(t).replace(/,/g, ""));
    const clean = (t) => grouped ? String(t) : ungroup(String(t));
    if (entry.unit) {
        const left = clean(fmtNum(entry.value, places)) + " " + entry.unit;
        const right = clean(entry.money ? fmtMoney(entry.other) : fmtNum(entry.other, places)) + " " + entry.otherUnit;
        return left + " = " + right;
    }
    return clean(entry.asked) + " = " + clean(fmtNum(entry.value, places));
}

// Export the calculation history as a readable plain-text paper tape grouped
// under date headings (Today, Yesterday, Previous 7 Days, …).
export function formatTape(list, now, opts = {}) {
    const items = rows(list, now, opts.query ?? "");
    if (items.length === 0)
        return "";
    const trHeading = typeof opts.localizeHeading === "function" ? opts.localizeHeading : (h) => h;
    const lines = [opts.title || "Calculator History"];
    for (const item of items) {
        if (item.heading !== undefined) {
            lines.push("");
            lines.push(trHeading(item.heading));
        } else {
            lines.push("  " + formatEntry(item.entry, opts));
        }
    }
    return lines.join("\n") + "\n";
}
