// Pure parser for Ambrosia Notification Center's recent Notes widget.
// Input lines are tab-separated: mtimeSec\tfolder\ttitle\tsnippet\tpath

export function formatShortWhen(mtimeSec, nowMs, clock24 = false) {
    const sec = Number(mtimeSec);
    if (!Number.isFinite(sec) || sec <= 0) return "";
    const d = new Date(sec * 1000);
    if (!Number.isFinite(d.getTime())) return "";
    const rawNow = nowMs instanceof Date ? nowMs : new Date(nowMs ?? Date.now());
    const now = Number.isFinite(rawNow.getTime()) ? rawNow : new Date();
    const sameDay = d.getFullYear() === now.getFullYear()
        && d.getMonth() === now.getMonth()
        && d.getDate() === now.getDate();
    if (sameDay) {
        const hh = d.getHours();
        const mm = String(d.getMinutes()).padStart(2, "0");
        if (clock24)
            return `${String(hh).padStart(2, "0")}:${mm}`;
        const h12 = ((hh + 11) % 12) + 1;
        return `${h12}:${mm} ${hh >= 12 ? "PM" : "AM"}`;
    }
    const yest = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1);
    if (d.getFullYear() === yest.getFullYear()
        && d.getMonth() === yest.getMonth()
        && d.getDate() === yest.getDate())
        return "Yesterday";
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    const mon = (typeof Qt !== "undefined" && Qt && typeof Qt.locale === "function" && Qt.locale().monthName(d.getMonth(), 1))
        || months[d.getMonth()];
    return `${mon} ${d.getDate()}`;
}

export function parseRecentNotes(raw, limit = 3, nowMs = Date.now(), clock24 = false) {
    if (!raw || typeof raw !== "string") return [];
    const items = [];
    for (const line of raw.split(/\r?\n/)) {
        if (!line.trim()) continue;
        const parts = line.split("\t");
        if (parts.length < 5) continue;
        const rawMtime = Number(parts[0]);
        const mtime = Number.isFinite(rawMtime) ? rawMtime : 0;
        const folder = (parts[1] || "Notes").trim();
        const title = (parts[2] || "").trim();
        const snippet = (parts[3] || "").trim();
        const path = parts.slice(4).join("\t").trim();
        if (!title || !path) continue;
        items.push({
            mtime,
            folder,
            title,
            snippet,
            path,
            when: formatShortWhen(mtime, nowMs, clock24),
        });
    }
    items.sort((a, b) => b.mtime - a.mtime || a.title.localeCompare(b.title));
    const maxItems = Number.isFinite(Number(limit)) ? Math.max(0, Math.floor(Number(limit))) : 3;
    return items.slice(0, maxItems);
}
