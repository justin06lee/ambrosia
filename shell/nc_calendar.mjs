// Pure RFC 5545 reader for Notification Center's live Calendar & Reminders widgets.
// Zero dependencies; works in both Quickshell QML and Bun unit tests.

function unfold(text) {
    return String(text ?? "").replace(/\r\n/g, "\n").replace(/\n[ \t]/g, "");
}

function unescapeIcs(s) {
    return String(s ?? "")
        .replace(/\\n/gi, " ")
        .replace(/\\,/g, ",")
        .replace(/\\;/g, ";")
        .replace(/\\\\/g, "\\")
        .trim();
}

function parseStamp(raw) {
    const clean = String(raw ?? "").trim();
    const m = clean.match(/^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2}))?/);
    if (!m) return null;
    const date = `${m[1]}-${m[2]}-${m[3]}`;
    const time = m[4] !== undefined ? `${m[4]}:${m[5]}` : "";
    return { date, time };
}

export function formatClock12(hhmm) {
    if (!hhmm) return "All day";
    const [hStr, mStr] = hhmm.split(":");
    const h = Number(hStr);
    const m = Number(mStr);
    if (!Number.isFinite(h) || !Number.isFinite(m)) return hhmm;
    const suffix = h >= 12 ? "PM" : "AM";
    const h12 = h % 12 === 0 ? 12 : h % 12;
    return `${h12}:${String(m).padStart(2, "0")} ${suffix}`;
}

function daysBetweenIso(a, b) {
    const pa = a.split("-").map(Number);
    const pb = b.split("-").map(Number);
    return Math.round((Date.UTC(pb[0], pb[1] - 1, pb[2]) - Date.UTC(pa[0], pa[1] - 1, pa[2])) / 86400000);
}

function occursOnDate(startDate, rrule, targetDate) {
    if (!startDate || !targetDate) return false;
    if (startDate === targetDate) return true;
    if (!rrule || targetDate < startDate) return false;
    const parts = {};
    for (const seg of rrule.split(";")) {
        const eq = seg.indexOf("=");
        if (eq > 0) parts[seg.slice(0, eq).toUpperCase()] = seg.slice(eq + 1).toUpperCase();
    }
    if (parts.UNTIL) {
        const u = parseStamp(parts.UNTIL);
        if (u && targetDate > u.date) return false;
    }
    const interval = Math.max(1, parseInt(parts.INTERVAL || "1", 10) || 1);
    const freq = parts.FREQ || "";
    const diff = daysBetweenIso(startDate, targetDate);
    if (freq === "DAILY") return diff % interval === 0;
    if (freq === "WEEKLY") return diff % (7 * interval) === 0;
    if (freq === "MONTHLY") {
        const [sy, sm, sd] = startDate.split("-").map(Number);
        const [ty, tm, td] = targetDate.split("-").map(Number);
        const months = (ty - sy) * 12 + (tm - sm);
        return months >= 0 && months % interval === 0 && sd === td;
    }
    if (freq === "YEARLY") {
        const [sy, sm, sd] = startDate.split("-").map(Number);
        const [ty, tm, td] = targetDate.split("-").map(Number);
        const years = ty - sy;
        return years >= 0 && years % interval === 0 && sm === tm && sd === td;
    }
    return false;
}

// Parse a list of raw calendar .ics strings and return events occurring on `todayIso` ("YYYY-MM-DD").
export function parseTodayEvents(icsTexts, todayIso, clock24 = false) {
    const out = [];
    for (const raw of icsTexts ?? []) {
        const lines = unfold(raw).split("\n");
        let calColor = "#007aff";
        let inEvent = false;
        let cur = null;
        for (const line of lines) {
            if (line.startsWith("X-APPLE-CALENDAR-COLOR:")) {
                const c = line.slice("X-APPLE-CALENDAR-COLOR:".length).trim();
                if (/^#[0-9a-fA-F]{6}/.test(c)) calColor = c.slice(0, 7);
            } else if (line === "BEGIN:VEVENT") {
                inEvent = true;
                cur = { title: "", start: null, rrule: "", exdates: [], color: calColor };
            } else if (line === "END:VEVENT" && inEvent) {
                inEvent = false;
                if (cur && cur.start && occursOnDate(cur.start.date, cur.rrule, todayIso) && !cur.exdates.includes(todayIso)) {
                    out.push({
                        title: cur.title || "Untitled Event",
                        time: cur.start.time,
                        timeLabel: cur.start.time ? (clock24 ? cur.start.time : formatClock12(cur.start.time)) : "All day",
                        allDay: cur.start.time === "",
                        color: cur.color,
                    });
                }
                cur = null;
            } else if (inEvent && cur) {
                const colon = line.indexOf(":");
                if (colon <= 0) continue;
                const key = line.slice(0, colon).split(";")[0].toUpperCase();
                const val = line.slice(colon + 1).trim();
                if (key === "SUMMARY") cur.title = unescapeIcs(val);
                else if (key === "DTSTART") cur.start = parseStamp(val);
                else if (key === "RRULE") cur.rrule = val;
                else if (key === "EXDATE") {
                    for (const part of val.split(",")) {
                        const s = parseStamp(part);
                        if (s) cur.exdates.push(s.date);
                    }
                }
            }
        }
    }
    out.sort((a, b) => {
        if (a.allDay !== b.allDay) return a.allDay ? -1 : 1;
        return a.time.localeCompare(b.time) || a.title.localeCompare(b.title);
    });
    return out;
}

// Parse a list of raw reminders .ics strings and return incomplete reminders due today or overdue.
export function parseDueReminders(icsTexts, todayIso, clock24 = false) {
    const out = [];
    for (const raw of icsTexts ?? []) {
        const lines = unfold(raw).split("\n");
        let listColor = "#007aff";
        let filePath = "";
        let inTodo = false;
        let cur = null;
        for (const line of lines) {
            if (line.startsWith("X-AMBROSIA-FILE:")) {
                filePath = line.slice("X-AMBROSIA-FILE:".length).trim();
            } else if (line.startsWith("X-APPLE-CALENDAR-COLOR:")) {
                const c = line.slice("X-APPLE-CALENDAR-COLOR:".length).trim();
                if (/^#[0-9a-fA-F]{6}/.test(c)) listColor = c.slice(0, 7);
            } else if (line === "BEGIN:VTODO") {
                inTodo = true;
                cur = { uid: "", title: "", due: null, completed: false, color: listColor };
            } else if (line === "END:VTODO" && inTodo) {
                inTodo = false;
                if (cur && !cur.completed && cur.due && cur.due.date <= todayIso) {
                    const entry = {
                        title: cur.title || "Reminder",
                        dueDate: cur.due.date,
                        overdue: cur.due.date < todayIso,
                        timeLabel: cur.due.time ? (clock24 ? cur.due.time : formatClock12(cur.due.time)) : (cur.due.date < todayIso ? "Overdue" : "Today"),
                        color: cur.color,
                    };
                    if (cur.uid) entry.uid = cur.uid;
                    if (filePath) entry.file = filePath;
                    out.push(entry);
                }
                cur = null;
            } else if (inTodo && cur) {
                const colon = line.indexOf(":");
                if (colon <= 0) continue;
                const key = line.slice(0, colon).split(";")[0].toUpperCase();
                const val = line.slice(colon + 1).trim();
                if (key === "UID") cur.uid = val;
                else if (key === "SUMMARY") cur.title = unescapeIcs(val);
                else if (key === "DUE") cur.due = parseStamp(val);
                else if (key === "STATUS" && val.toUpperCase() === "COMPLETED") cur.completed = true;
                else if (key === "COMPLETED" && val !== "") cur.completed = true;
            }
        }
    }
    out.sort((a, b) => a.dueDate.localeCompare(b.dueDate) || a.title.localeCompare(b.title));
    return out;
}

// Marks the VTODO matching `uid` as completed in an RFC 5545 .ics string.
export function completeTodoInIcs(icsText, uid, completedStamp) {
    if (!icsText || !uid) return icsText;
    const eol = icsText.includes("\r\n") ? "\r\n" : "\n";
    const lines = icsText.split(/\r?\n/);
    const out = [];
    let inTodo = false;
    let block = [];
    let matched = false;
    let hasStatus = false;
    let hasCompleted = false;
    for (const line of lines) {
        if (line === "BEGIN:VTODO") {
            inTodo = true;
            block = [line];
            matched = false;
            hasStatus = false;
            hasCompleted = false;
        } else if (line === "END:VTODO" && inTodo) {
            if (matched) {
                const updated = block.map(l => {
                    if (/^STATUS:/i.test(l)) { hasStatus = true; return "STATUS:COMPLETED"; }
                    if (/^COMPLETED:/i.test(l)) { hasCompleted = true; return "COMPLETED:" + completedStamp; }
                    return l;
                });
                if (!hasStatus) updated.push("STATUS:COMPLETED");
                if (!hasCompleted && completedStamp) updated.push("COMPLETED:" + completedStamp);
                for (const u of updated) out.push(u);
            } else {
                for (const b of block) out.push(b);
            }
            out.push(line);
            inTodo = false;
            block = [];
        } else if (inTodo) {
            if (line.startsWith("UID:") && line.slice(4).trim() === uid)
                matched = true;
            block.push(line);
        } else {
            out.push(line);
        }
    }
    return out.join(eol);
}
