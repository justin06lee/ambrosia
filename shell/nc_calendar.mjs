// Pure RFC 5545 reader for Notification Center's live Calendar & Reminders widgets.
// Zero dependencies; works in both Quickshell QML and Bun unit tests.

function unfold(text) {
    return String(text ?? "").replace(/\r\n/g, "\n").replace(/\n[ \t]/g, "");
}

function unescapeIcs(s) {
    return String(s ?? "")
        .replace(/\\([nN,;\\])/g, (_, ch) => (ch === "n" || ch === "N") ? " " : ch)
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

function trText(tr, s) {
    return (tr && typeof tr.t === "function") ? tr.t(s) : s;
}

function isKoreanTr(tr) {
    return Boolean(tr && (tr.isKorean || trText(tr, "AM") === "오전"));
}

export function formatClock12(hhmm, tr = null) {
    if (!hhmm || typeof hhmm !== "string") return trText(tr, "All day");
    const [hStr, mStr] = hhmm.split(":");
    const h = Number(hStr);
    const m = Number(mStr);
    if (!Number.isFinite(h) || !Number.isFinite(m)) return hhmm;
    const period = trText(tr, h >= 12 ? "PM" : "AM");
    const h12 = h % 12 === 0 ? 12 : h % 12;
    const hm = `${h12}:${String(m).padStart(2, "0")}`;
    return isKoreanTr(tr) ? `${period} ${hm}` : `${hm} ${period}`;
}

function daysBetweenIso(a, b) {
    const pa = a.split("-").map(Number);
    const pb = b.split("-").map(Number);
    if (pa.length < 3 || pb.length < 3 || pa.some(n => !Number.isFinite(n)) || pb.some(n => !Number.isFinite(n)))
        return NaN;
    return Math.round((Date.UTC(pb[0], pb[1] - 1, pb[2]) - Date.UTC(pa[0], pa[1] - 1, pa[2])) / 86400000);
}

function weekdayIndexMon(iso) {
    const [y, m, d] = iso.split("-").map(Number);
    const sun0 = new Date(Date.UTC(y, m - 1, d)).getUTCDay();
    return (sun0 + 6) % 7; // Mon=0 .. Sun=6 (RFC 5545 default WKST=MO)
}

const ICS_DOW_MON = Object.assign(Object.create(null), { MO: 0, TU: 1, WE: 2, TH: 3, FR: 4, SA: 5, SU: 6 });

function daysInMonthUtc(year, month) {
    return new Date(Date.UTC(year, month, 0)).getUTCDate();
}

function matchesNthWeekday(year, month, day, spec) {
    const m = /^([+-]?\d+)?([A-Z]{2})$/.exec(String(spec ?? "").trim().toUpperCase());
    if (!m) return false;
    const dow = ICS_DOW_MON[m[2]];
    if (dow === undefined) return false;
    const actualDow = (new Date(Date.UTC(year, month - 1, day)).getUTCDay() + 6) % 7;
    if (actualDow !== dow) return false;
    if (!m[1]) return true;
    const n = parseInt(m[1], 10);
    if (!n) return false;
    if (n > 0) return Math.floor((day - 1) / 7) + 1 === n;
    const dim = daysInMonthUtc(year, month);
    return -Math.floor((dim - day) / 7) - 1 === n;
}

function matchesMonthDays(year, month, day, raw) {
    const dim = daysInMonthUtc(year, month);
    for (const part of String(raw ?? "").split(",")) {
        const d = parseInt(part.trim(), 10);
        if (!d) continue;
        const resolved = d > 0 ? d : dim + 1 + d;
        if (resolved === day) return true;
    }
    return false;
}

function occursOnDate(startDate, rrule, targetDate) {
    if (!startDate || !targetDate) return false;
    if (startDate === targetDate) return true;
    if (!rrule || targetDate < startDate) return false;
    const parts = Object.create(null);
    for (const seg of rrule.split(";")) {
        const eq = seg.indexOf("=");
        if (eq > 0) parts[seg.slice(0, eq).toUpperCase()] = seg.slice(eq + 1).toUpperCase();
    }
    if (parts.UNTIL) {
        const u = parseStamp(parts.UNTIL);
        if (u && targetDate > u.date) return false;
    }
    const interval = Math.max(1, parseInt(parts.INTERVAL || "1", 10) || 1);
    const count = parts.COUNT ? (parseInt(parts.COUNT, 10) || 0) : 0;
    const freq = parts.FREQ || "";
    const diff = daysBetweenIso(startDate, targetDate);
    if (!Number.isFinite(diff) || diff < 0) return false;
    if (freq === "DAILY") {
        if (diff % interval !== 0) return false;
        const occ = Math.floor(diff / interval) + 1;
        return count <= 0 || occ <= count;
    }
    if (freq === "WEEKLY") {
        const startDow = weekdayIndexMon(startDate);
        const targetDow = weekdayIndexMon(targetDate);
        const byDays = parts.BYDAY
            ? parts.BYDAY.split(",").map(s => ICS_DOW_MON[s.replace(/[^A-Z]/g, "")]).filter(n => n !== undefined)
            : [startDow];
        if (!byDays.includes(targetDow)) return false;
        const weekDiff = Math.floor((diff + startDow) / 7);
        if (weekDiff < 0 || weekDiff % interval !== 0) return false;
        if (count > 0) {
            const uniqueDays = Array.from(new Set(byDays)).sort((a, b) => a - b);
            const fullIntervals = Math.floor(weekDiff / interval);
            let occ = 0;
            if (fullIntervals === 0) {
                occ = uniqueDays.filter(d => d >= startDow && d <= targetDow).length;
            } else {
                const firstWeek = uniqueDays.filter(d => d >= startDow).length;
                const midWeeks = Math.max(0, fullIntervals - 1) * uniqueDays.length;
                const lastWeek = uniqueDays.filter(d => d <= targetDow).length;
                occ = firstWeek + midWeeks + lastWeek;
            }
            if (occ > count) return false;
        }
        return true;
    }
    if (freq === "MONTHLY") {
        const [sy, sm, sd] = startDate.split("-").map(Number);
        const [ty, tm, td] = targetDate.split("-").map(Number);
        const months = (ty - sy) * 12 + (tm - sm);
        if (months < 0 || months % interval !== 0) return false;
        let hit = false;
        if (parts.BYDAY) {
            hit = parts.BYDAY.split(",").some(spec => matchesNthWeekday(ty, tm, td, spec));
        } else if (parts.BYMONTHDAY) {
            hit = matchesMonthDays(ty, tm, td, parts.BYMONTHDAY);
        } else {
            hit = sd === td;
        }
        if (!hit) return false;
        const occ = Math.floor(months / interval) + 1;
        return count <= 0 || occ <= count;
    }
    if (freq === "YEARLY") {
        const [sy, sm, sd] = startDate.split("-").map(Number);
        const [ty, tm, td] = targetDate.split("-").map(Number);
        const years = ty - sy;
        if (years < 0 || years % interval !== 0) return false;
        const byMonths = parts.BYMONTH ? parts.BYMONTH.split(",").map(Number) : [sm];
        if (!byMonths.includes(tm)) return false;
        let hit = false;
        if (parts.BYDAY) {
            hit = parts.BYDAY.split(",").some(spec => matchesNthWeekday(ty, tm, td, spec));
        } else if (parts.BYMONTHDAY) {
            hit = matchesMonthDays(ty, tm, td, parts.BYMONTHDAY);
        } else {
            hit = sd === td;
        }
        if (!hit) return false;
        const occ = Math.floor(years / interval) + 1;
        return count <= 0 || occ <= count;
    }
    return false;
}

function spansDate(start, end, targetDate) {
    if (!start || !end || !targetDate) return false;
    if (end.date <= start.date) return false;
    if (targetDate < start.date) return false;
    // RFC 5545: DATE DTEND (all-day) and midnight DTEND are exclusive.
    if (!start.time || end.time === "" || end.time === "00:00")
        return targetDate < end.date;
    return targetDate <= end.date;
}

// Parse hidden calendar IDs from ~/.config/ambrosia/calendar.conf (`hidden=a/b`).
export function parseHiddenCalendars(confText) {
    if (!confText || typeof confText !== "string") return [];
    let inCal = false;
    for (const rawLine of confText.split(/\r?\n/)) {
        const line = rawLine.trim();
        if (!line || line.startsWith("#") || line.startsWith(";")) continue;
        if (line.startsWith("[")) {
            inCal = line.toLowerCase() === "[calendar]";
            continue;
        }
        if (!inCal) continue;
        const eq = line.indexOf("=");
        if (eq <= 0) continue;
        if (line.slice(0, eq).trim().toLowerCase() === "hidden") {
            return line.slice(eq + 1).trim().split("/").map(s => s.trim()).filter(Boolean);
        }
    }
    return [];
}

// Parse a list of raw calendar .ics strings and return events occurring on `todayIso` ("YYYY-MM-DD").
export function parseTodayEvents(icsTexts, todayIso, clock24 = false, hiddenIds = null, tr = null) {
    const trFn = (s) => (tr && typeof tr.t === "function") ? tr.t(s) : s;
    const out = [];
    if (!Array.isArray(icsTexts)) return out;
    const hiddenSet = Array.isArray(hiddenIds) && hiddenIds.length > 0 ? new Set(hiddenIds) : null;
    for (const raw of icsTexts) {
        const lines = unfold(raw).split("\n");
        let calColor = "#007aff";
        let inEvent = false;
        let alarmDepth = 0;
        let cur = null;
        let skipCal = false;
        for (const line of lines) {
            const up = line.trim().toUpperCase();
            if (up.startsWith("X-AMBROSIA-CALID:")) {
                const cid = line.slice(line.indexOf(":") + 1).trim();
                if (hiddenSet && cid && (hiddenSet.has(cid) || hiddenSet.has(cid + ".ics"))) {
                    skipCal = true;
                    break;
                }
            } else if (up.startsWith("X-APPLE-CALENDAR-COLOR:")) {
                const c = line.slice(line.indexOf(":") + 1).trim();
                if (/^#[0-9a-fA-F]{6}/.test(c)) calColor = c.slice(0, 7);
            } else if (up === "BEGIN:VEVENT") {
                inEvent = true;
                alarmDepth = 0;
                cur = { title: "", start: null, end: null, rrule: "", exdates: [], color: calColor };
            } else if (up === "END:VEVENT" && inEvent) {
                inEvent = false;
                alarmDepth = 0;
                const hit = cur && cur.start && (
                    occursOnDate(cur.start.date, cur.rrule, todayIso)
                    || (!cur.rrule && spansDate(cur.start, cur.end, todayIso))
                );
                if (hit && !cur.exdates.includes(todayIso)) {
                    const continuation = cur.start.date < todayIso && !cur.rrule;
                    const effTime = continuation ? "" : cur.start.time;
                    out.push({
                        title: cur.title || trFn("Untitled Event"),
                        time: effTime,
                        timeLabel: effTime ? (clock24 ? effTime : formatClock12(effTime, tr)) : trFn("All day"),
                        allDay: effTime === "",
                        color: cur.color,
                    });
                }
                cur = null;
            } else if (inEvent && up === "BEGIN:VALARM") {
                alarmDepth += 1;
            } else if (inEvent && up === "END:VALARM" && alarmDepth > 0) {
                alarmDepth -= 1;
            } else if (inEvent && cur && alarmDepth === 0) {
                const colon = line.indexOf(":");
                if (colon <= 0) continue;
                const key = line.slice(0, colon).split(";")[0].toUpperCase();
                const val = line.slice(colon + 1).trim();
                if (key === "SUMMARY") cur.title = unescapeIcs(val);
                else if (key === "DTSTART") cur.start = parseStamp(val);
                else if (key === "DTEND") cur.end = parseStamp(val);
                else if (key === "RRULE") cur.rrule = val;
                else if (key === "EXDATE") {
                    for (const part of val.split(",")) {
                        const s = parseStamp(part);
                        if (s) cur.exdates.push(s.date);
                    }
                }
            }
        }
        if (skipCal) continue;
    }
    out.sort((a, b) => {
        if (a.allDay !== b.allDay) return a.allDay ? -1 : 1;
        return a.time.localeCompare(b.time) || a.title.localeCompare(b.title);
    });
    return out;
}

// Parse a list of raw reminders .ics strings and return incomplete reminders due today or overdue.
export function parseDueReminders(icsTexts, todayIso, clock24 = false, tr = null) {
    const out = [];
    if (!Array.isArray(icsTexts)) return out;
    for (const raw of icsTexts) {
        const lines = unfold(raw).split("\n");
        let listColor = "#007aff";
        let filePath = "";
        let inTodo = false;
        let alarmDepth = 0;
        let cur = null;
        for (const line of lines) {
            const up = line.trim().toUpperCase();
            if (up.startsWith("X-AMBROSIA-FILE:")) {
                filePath = line.slice(line.indexOf(":") + 1).trim();
            } else if (up.startsWith("X-APPLE-CALENDAR-COLOR:")) {
                const c = line.slice(line.indexOf(":") + 1).trim();
                if (/^#[0-9a-fA-F]{6}/.test(c)) listColor = c.slice(0, 7);
            } else if (up === "BEGIN:VTODO") {
                inTodo = true;
                alarmDepth = 0;
                cur = { uid: "", title: "", due: null, completed: false, color: listColor };
            } else if (up === "END:VTODO" && inTodo) {
                inTodo = false;
                alarmDepth = 0;
                if (cur && !cur.completed && cur.due && cur.due.date <= todayIso) {
                    const entry = {
                        title: cur.title || trText(tr, "Reminder"),
                        dueDate: cur.due.date,
                        overdue: cur.due.date < todayIso,
                        timeLabel: cur.due.time ? (clock24 ? cur.due.time : formatClock12(cur.due.time, tr)) : trText(tr, cur.due.date < todayIso ? "Overdue" : "Today"),
                        color: cur.color,
                    };
                    if (cur.uid) entry.uid = cur.uid;
                    if (filePath) entry.file = filePath;
                    out.push(entry);
                }
                cur = null;
            } else if (inTodo && up === "BEGIN:VALARM") {
                alarmDepth += 1;
            } else if (inTodo && up === "END:VALARM" && alarmDepth > 0) {
                alarmDepth -= 1;
            } else if (inTodo && cur && alarmDepth === 0) {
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
    let alarmDepth = 0;
    let block = [];
    let matched = false;
    let hasStatus = false;
    let hasCompleted = false;
    let hasPercent = false;
    for (const line of lines) {
        const up = line.trim().toUpperCase();
        if (up === "BEGIN:VTODO") {
            inTodo = true;
            alarmDepth = 0;
            block = [line];
            matched = false;
            hasStatus = false;
            hasCompleted = false;
            hasPercent = false;
        } else if (up === "END:VTODO" && inTodo) {
            if (matched) {
                let innerAlarm = 0;
                const updated = block.map(l => {
                    const lu = l.trim().toUpperCase();
                    if (lu === "BEGIN:VALARM") { innerAlarm += 1; return l; }
                    if (lu === "END:VALARM" && innerAlarm > 0) { innerAlarm -= 1; return l; }
                    if (innerAlarm > 0) return l;
                    if (/^STATUS(?:;[^:]*)?:/i.test(l)) { hasStatus = true; return "STATUS:COMPLETED"; }
                    if (/^COMPLETED(?:;[^:]*)?:/i.test(l)) { hasCompleted = true; return "COMPLETED:" + completedStamp; }
                    if (/^PERCENT-COMPLETE(?:;[^:]*)?:/i.test(l)) { hasPercent = true; return "PERCENT-COMPLETE:100"; }
                    return l;
                });
                if (!hasStatus) updated.push("STATUS:COMPLETED");
                if (!hasCompleted && completedStamp) updated.push("COMPLETED:" + completedStamp);
                if (!hasPercent) updated.push("PERCENT-COMPLETE:100");
                for (const u of updated) out.push(u);
            } else {
                for (const b of block) out.push(b);
            }
            out.push(line);
            inTodo = false;
            alarmDepth = 0;
            block = [];
        } else if (inTodo) {
            if (up === "BEGIN:VALARM") {
                alarmDepth += 1;
            } else if (up === "END:VALARM" && alarmDepth > 0) {
                alarmDepth -= 1;
            } else if (alarmDepth === 0) {
                const um = /^UID(?:;[^:]*)?:(.*)$/i.exec(line);
                if (um && um[1].trim() === uid)
                    matched = true;
            }
            block.push(line);
        } else {
            out.push(line);
        }
    }
    return out.join(eol);
}
