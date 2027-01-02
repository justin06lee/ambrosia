// Pure parser for Notification Center's Mail Inbox widget.
// Reads Ambrosia Mail's JSON store (~/.local/share/ambrosia/mail/messages.json)
// and returns unread count + newest inbox messages for display.

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

function trText(tr, key) {
    return (tr && typeof tr.t === "function") ? tr.t(key) : key;
}

function trFmt(tr, key, ...args) {
    if (tr && typeof tr.fmt === "function")
        return tr.fmt(key, ...args);
    let out = key;
    for (let i = 0; i < args.length; i++)
        out = out.replace("%" + (i + 1), String(args[i]));
    return out;
}

function shortMonth(idx, tr) {
    if (typeof Qt !== "undefined" && Qt && typeof Qt.locale === "function") {
        const s = Qt.locale().monthName(idx, 1);
        if (s && s.length > 0) return s;
    }
    const base = MONTHS[idx] || "";
    return base ? trText(tr, base) : "";
}

function formatWhen(tsSec, fallbackLabel, nowDate, clock24, tr = null) {
    const ts = Number(tsSec);
    if (!Number.isFinite(ts) || ts <= 0)
        return String(fallbackLabel || "");
    const d = new Date(ts * 1000);
    if (!Number.isFinite(d.getTime()))
        return String(fallbackLabel || "");
    const now = nowDate instanceof Date && Number.isFinite(nowDate.getTime()) ? nowDate : new Date();
    const sameDay = d.getFullYear() === now.getFullYear()
        && d.getMonth() === now.getMonth()
        && d.getDate() === now.getDate();
    if (sameDay) {
        const h = d.getHours();
        const m = String(d.getMinutes()).padStart(2, "0");
        if (clock24)
            return `${String(h).padStart(2, "0")}:${m}`;
        const h12 = h % 12 === 0 ? 12 : h % 12;
        const period = h < 12 ? trText(tr, "AM") : trText(tr, "PM");
        const isKo = Boolean(tr && (tr.isKorean || trText(tr, "AM") === "오전"));
        return isKo ? `${period} ${h12}:${m}` : `${h12}:${m} ${period}`;
    }
    const yest = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1);
    if (d.getFullYear() === yest.getFullYear()
        && d.getMonth() === yest.getMonth()
        && d.getDate() === yest.getDate())
        return trText(tr, "Yesterday");
    return trFmt(tr, "%1 %2", shortMonth(d.getMonth(), tr), d.getDate());
}

export function parseInboxSummary(rawJson, limit, nowDate, clock24, tr = null) {
    const maxItems = Math.max(1, Math.min(10, Number(limit) || 3));
    const empty = { unreadCount: 0, totalCount: 0, items: [] };
    if (!rawJson || typeof rawJson !== "string")
        return empty;
    let parsed;
    try {
        parsed = JSON.parse(rawJson);
    } catch (e) {
        return empty;
    }
    if (!Array.isArray(parsed))
        return empty;

    const inbox = [];
    let unreadCount = 0;
    const unknownSender = trText(tr, "Unknown");
    const noSubject = trText(tr, "(No Subject)");
    for (let i = 0; i < parsed.length; i++) {
        const m = parsed[i];
        if (!m || typeof m !== "object")
            continue;
        if (String(m.mailbox || "").toLowerCase() !== "inbox")
            continue;
        const unread = m.read === false;
        if (unread)
            unreadCount += 1;
        const rawSender = String(m.sender || m.from || "").trim();
        const sender = rawSender || unknownSender;
        const rawSubject = String(m.subject || "").trim();
        const subject = rawSubject || noSubject;
        const preview = String(m.preview || "").replace(/\s+/g, " ").trim();
        const rawTs = Number(m.timestamp);
        const ts = Number.isFinite(rawTs) ? rawTs : 0;
        inbox.push({
            id: String(m.id || ""),
            sender,
            subject,
            preview,
            unread,
            flagged: m.flagged === true,
            timestamp: ts,
            when: formatWhen(ts, m.dateLabel, nowDate, clock24, tr),
        });
    }
    inbox.sort((a, b) => b.timestamp - a.timestamp);
    return {
        unreadCount,
        totalCount: inbox.length,
        items: inbox.slice(0, maxItems),
    };
}

export function applyMarkReadSummary(summary, msgId) {
    if (!summary || !Array.isArray(summary.items))
        return { unreadCount: 0, totalCount: 0, items: [] };
    const markAll = !msgId;
    let delta = 0;
    const nextItems = summary.items.map(item => {
        if (!item || !item.unread)
            return item;
        if (markAll || item.id === msgId) {
            delta += 1;
            return Object.assign({}, item, { unread: false });
        }
        return item;
    });
    return {
        unreadCount: markAll ? 0 : Math.max(0, (Number(summary.unreadCount) || 0) - delta),
        totalCount: Number(summary.totalCount) || nextItems.length,
        items: nextItems,
    };
}
