// What Reminders knows: its lists and the reminders in them, what a list's
// file says (an iCalendar file of VTODOs, read and written through
// ical.mjs so that what another program put there stays), which reminders
// each smart list holds and under what headings, and what is said of a
// reminder under its title. The window (RemindersWindow.qml) keeps the
// lists and calls these; the Store only reads and writes the files.
//
// A day is "2026-12-10" and a time "09:30", this computer's: a reminder
// for nine is for nine wherever its owner is.
//
// A subtask is a reminder that names another of its list as its parent
// (RELATED-TO in the file); one level, as a Mac has it: what a file nests
// deeper is shown under the topmost. A reminder's tags are its
// CATEGORIES. The order of a list is the order of its file.

import * as Cal from "../../kit/ical.mjs";
import * as Days from "../../kit/days.mjs";

// The colors a list can have, as a Mac names them (the Light ones are
// what a file holds; Look.qml shows each as Dark has it).
export const colors = [
    { name: "Red", value: "#FF3B30" },
    { name: "Orange", value: "#FF9500" },
    { name: "Yellow", value: "#FFCC00" },
    { name: "Green", value: "#34C759" },
    { name: "Light Blue", value: "#5AC8FA" },
    { name: "Blue", value: "#007AFF" },
    { name: "Indigo", value: "#5856D6" },
    { name: "Pink", value: "#FF2D55" },
    { name: "Purple", value: "#AF52DE" },
    { name: "Brown", value: "#A2845E" },
    { name: "Gray", value: "#8E8E93" },
];
export const blue = "#007AFF";

// The smart lists, in the sidebar's order.
export const smart = [
    { key: "today", name: "Today", color: "#007AFF", glyph: "today" },
    { key: "scheduled", name: "Scheduled", color: "#FF3B30", glyph: "scheduled" },
    { key: "all", name: "All", color: "", glyph: "tray" },
    { key: "flagged", name: "Flagged", color: "#FF9500", glyph: "flag" },
    { key: "completed", name: "Completed", color: "#8E8E93", glyph: "check" },
];

const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

// ---- days and times (../../kit/days.mjs, shared with Calendar) ----

const two = Days.two;
const parts = Days.parts;
export const dayOf = Days.dayOf;
export const timeOf = Days.timeOf;
export const addDays = Days.addDays;
export const daysBetween = Days.daysBetween;
export const weekdayOf = Days.weekdayOf;
export const timeText = Days.timeText;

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

function localeTime(time, hour24, loc) {
    if (hour24 || typeof time !== "string" || !time.includes(":"))
        return timeText(time, hour24);
    const code = localeCode(loc);
    if (!code.startsWith("ko") && !code.startsWith("ar"))
        return timeText(time, hour24);
    const [hour, minute] = time.split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return "";
    const h12 = hour % 12 === 0 ? 12 : hour % 12;
    if (code.startsWith("ko"))
        return (hour < 12 ? "오전 " : "오후 ") + h12 + ":" + two(minute);
    return h12 + ":" + two(minute) + (hour < 12 ? "\u202Fص" : "\u202Fم");
}

// When a reminder is due, as a moment: a day's is the day's start.
export function dueMoment(due) {
    const [year, month, date] = parts(due.date);
    const [hour, minute] = due.time === "" ? [0, 0] : due.time.split(":").map(Number);
    return new Date(year, month - 1, date, hour, minute, 0).getTime();
}

export function sameDue(a, b) {
    return a === null || b === null ? a === b : a.date === b.date && a.time === b.time;
}

// Past due: a time once it has passed, a day once it is over.
export function late(reminder, now) {
    if (reminder.due === null || reminder.completed !== 0)
        return false;
    return reminder.due.time === "" ? reminder.due.date < dayOf(now) : dueMoment(reminder.due) < now;
}

// A day as few words: Today, Tomorrow, Yesterday, else its date
// (`shortDate`, the window's, says it as the place writes dates; 12/10/26
// without one).
export function dayText(day, now, shortDate, loc) {
    if (typeof day !== "string")
        return "";
    const [year, month, date] = parts(day);
    if (!Number.isFinite(year) || !Number.isFinite(month) || !Number.isFinite(date) || month < 1 || month > 12)
        return "";
    const code = localeCode(loc);
    const from = daysBetween(dayOf(now), day);
    if (from === 0)
        return code.startsWith("ko") ? "오늘" : code.startsWith("ar") ? "اليوم" : "Today";
    if (from === 1)
        return code.startsWith("ko") ? "내일" : code.startsWith("ar") ? "غدًا" : "Tomorrow";
    if (from === -1)
        return code.startsWith("ko") ? "어제" : code.startsWith("ar") ? "أمس" : "Yesterday";
    if (shortDate)
        return shortDate(day);
    if (code.startsWith("ko"))
        return year + ". " + month + ". " + date + ".";
    return month + "/" + date + "/" + two(year % 100);
}

export function dueText(due, now, hour24, shortDate, loc) {
    if (!due || typeof due.date !== "string" || due.date === "")
        return "";
    const day = dayText(due.date, now, shortDate, loc);
    if (!due.time)
        return day;
    const sep = localeCode(loc).startsWith("ar") ? "، " : ", ";
    return day + sep + localeTime(due.time, hour24, loc);
}

// A day as a heading in Scheduled: Today, Tomorrow, the weekday for the
// six days after, else the date in words.
export function dayHeading(day, now, loc) {
    if (typeof day !== "string")
        return "";
    const [year, month, date] = parts(day);
    if (!Number.isFinite(year) || !Number.isFinite(month) || !Number.isFinite(date) || month < 1 || month > 12)
        return "";
    const from = daysBetween(dayOf(now), day);
    if (from >= -1 && from <= 1)
        return dayText(day, now, null, loc);
    const l = activeLocale(loc);
    const code = localeCode(loc);
    if (from > 1 && from < 7) {
        if (l && typeof l.dayName === "function") {
            const dn = l.dayName(weekdayOf(day), 0);
            if (dn && dn.length > 0)
                return dn;
        }
        return weekdays[weekdayOf(day)];
    }
    if (code.startsWith("ko"))
        return (year === parts(dayOf(now))[0] ? "" : year + "년 ") + month + "월 " + date + "일";
    return months[month - 1] + " " + date + (year === parts(dayOf(now))[0] ? "" : ", " + year);
}

function monthHeading(day, now) {
    const [year, month] = parts(day);
    const [thisYear, thisMonth] = parts(dayOf(now));
    if (year === thisYear && month === thisMonth)
        return "Rest of " + months[month - 1];
    return months[month - 1] + (year === thisYear ? "" : " " + year);
}

// Where "Mark Due Date As" puts a reminder: `to` is none, today,
// tomorrow, weekend (the coming Saturday; on a Saturday, the Sunday) or
// nextWeek (the coming Monday). A time it had stays.
export function postponed(due, to, now) {
    if (to === "none")
        return null;
    const today = dayOf(now);
    const weekday = weekdayOf(today);
    let day = today;
    if (to === "tomorrow")
        day = addDays(today, 1);
    else if (to === "weekend")
        day = addDays(today, weekday === 6 ? 1 : 6 - weekday);
    else if (to === "nextWeek")
        day = addDays(today, weekday === 0 ? 1 : 8 - weekday);
    return { date: day, time: due === null ? "" : due.time };
}

// ---- repeating ----

// How a reminder with a due date comes round again, as a Mac's Reminders
// names the ways, and the RRULE each is in a file.
export const repeats = [
    { text: "Never", value: "none" }, {},
    { text: "Hourly", value: "hourly" }, { text: "Daily", value: "daily" }, { text: "Weekdays", value: "weekdays" }, { text: "Weekends", value: "weekends" },
    { text: "Weekly", value: "weekly" }, { text: "Biweekly", value: "biweekly" }, { text: "Monthly", value: "monthly" },
    { text: "Every 3 Months", value: "quarterly" }, { text: "Every 6 Months", value: "halfyearly" }, { text: "Yearly", value: "yearly" },
];
const rules = Object.assign(Object.create(null), {
    hourly: "FREQ=HOURLY", daily: "FREQ=DAILY", weekdays: "FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR", weekends: "FREQ=WEEKLY;BYDAY=SA,SU", weekly: "FREQ=WEEKLY",
    biweekly: "FREQ=WEEKLY;INTERVAL=2", monthly: "FREQ=MONTHLY", quarterly: "FREQ=MONTHLY;INTERVAL=3", halfyearly: "FREQ=MONTHLY;INTERVAL=6",
    yearly: "FREQ=YEARLY",
});
const dayCodes = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"];

const dayShortNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

function parseCustomRule(rule) {
    if (!rule)
        return null;
    const said = Object.create(null);
    for (const piece of String(rule).split(";")) {
        const cut = piece.indexOf("=");
        if (cut > 0)
            said[piece.slice(0, cut).trim().toUpperCase()] = piece.slice(cut + 1).trim().toUpperCase();
    }
    const freq = said.FREQ ?? "";
    if (!["HOURLY", "DAILY", "WEEKLY", "MONTHLY", "YEARLY"].includes(freq))
        return null;
    const interval = said.INTERVAL !== undefined ? Number(said.INTERVAL) : 1;
    if (!Number.isInteger(interval) || interval < 1 || interval > 999)
        return null;
    let days = [], nth = null, monthDay = 0;
    for (const k of Object.keys(said)) {
        if (k === "FREQ" || k === "INTERVAL" || k === "WKST")
            continue;
        if (k === "BYDAY" && freq === "WEEKLY") {
            const parsed = said[k].split(",").map(d => dayCodes.indexOf(d.trim()));
            if (parsed.some(d => d < 0))
                return null;
            days = parsed;
        } else if (k === "BYDAY" && freq === "MONTHLY") {
            const m = /^([+-]?\d+)(SU|MO|TU|WE|TH|FR|SA)$/.exec(said[k]);
            if (!m)
                return null;
            const n = parseInt(m[1], 10);
            if (!n || n < -5 || n > 5)
                return null;
            nth = { n, day: dayCodes.indexOf(m[2]) };
        } else if (k === "BYMONTHDAY" && freq === "MONTHLY" && /^-?\d+$/.test(said[k])) {
            const md = parseInt(said[k], 10);
            if (md === 0 || md < -31 || md > 31)
                return null;
            monthDay = md;
        } else {
            return null;
        }
    }
    return { freq, interval, days, nth, monthDay };
}

function nthWeekdayOfMonth(year, month, n, weekday) {
    if (!n || n < -5 || n > 5)
        return null;
    const length = new Date(year, month, 0).getDate();
    if (n > 0) {
        const first = weekdayOf(String(year).padStart(4, "0") + "-" + two(month) + "-01");
        const date = 1 + ((weekday - first + 7) % 7) + (n - 1) * 7;
        return date >= 1 && date <= length ? String(year).padStart(4, "0") + "-" + two(month) + "-" + two(date) : null;
    }
    const last = weekdayOf(String(year).padStart(4, "0") + "-" + two(month) + "-" + two(length));
    const date = length - ((last - weekday + 7) % 7) + (n + 1) * 7;
    return date >= 1 && date <= length ? String(year).padStart(4, "0") + "-" + two(month) + "-" + two(date) : null;
}

export function repeatName(value, rule = "") {
    if (value === "custom") {
        const parsed = parseCustomRule(rule);
        if (parsed !== null) {
            if (parsed.freq === "WEEKLY" && parsed.days.length > 0 && parsed.interval === 1) {
                const ordered = [1, 2, 3, 4, 5, 6, 0].filter(d => parsed.days.includes(d));
                return "Every " + ordered.map(d => dayShortNames[d]).join(", ");
            }
            if (parsed.freq === "MONTHLY" && parsed.monthDay === -1 && parsed.interval === 1)
                return "Monthly (Last Day)";
            if (parsed.interval > 1 && parsed.days.length === 0 && parsed.nth === null && parsed.monthDay === 0) {
                const units = Object.assign(Object.create(null), { HOURLY: "Hours", DAILY: "Days", WEEKLY: "Weeks", MONTHLY: "Months", YEARLY: "Years" });
                const unit = units[parsed.freq];
                if (unit)
                    return "Every " + parsed.interval + " " + unit;
            }
        }
        return "Custom";
    }
    return repeats.find(item => item.value === value)?.text ?? "";
}

// An RRULE in one plain form: what says nothing more than the due date
// does (every one week, the month's same date) is left out. Null where
// it holds more than is followed here.
function plainRule(value) {
    const said = Object.create(null);
    for (const piece of String(value).split(";")) {
        const cut = piece.indexOf("=");
        if (cut > 0)
            said[piece.slice(0, cut).trim().toUpperCase()] = piece.slice(cut + 1).trim().toUpperCase();
    }
    const freq = said.FREQ ?? "";
    let text = "FREQ=" + freq;
    for (const key of Object.keys(said)) {
        const each = said[key];
        if (key === "FREQ" || key === "WKST" || (key === "INTERVAL" && each === "1"))
            continue;
        if (key === "INTERVAL" && /^\d+$/.test(each)) {
            continue;
        } else if (key === "BYDAY" && freq === "WEEKLY") {
            const days = each.split(",").map(day => dayCodes.indexOf(day.trim()));
            if (days.some(day => day < 0))
                return null;
            // (One weekday alone is the due date's own.)
            if (days.length > 1)
                text += ";BYDAY=" + [1, 2, 3, 4, 5, 6, 0].filter(day => days.includes(day)).map(day => dayCodes[day]).join(",");
        } else if (!((key === "BYMONTHDAY" && (freq === "MONTHLY" || freq === "YEARLY") && /^\d+$/.test(each))
                     || (key === "BYMONTH" && freq === "YEARLY" && /^\d+$/.test(each)))) {
            return null;
        }
    }
    if (said.INTERVAL !== undefined && said.INTERVAL !== "1")
        text += ";INTERVAL=" + said.INTERVAL;
    return text;
}

// Which of the ways an RRULE is ("custom": none of them; it is kept).
export function repeatOf(value) {
    const plain = plainRule(value);
    const found = plain === null ? undefined : Object.keys(rules).find(key => plainRule(rules[key]) === plain);
    return found ?? "custom";
}

export function setRepeat(reminder, value) {
    reminder.repeat = value;
    reminder.rule = "";
}

// Returns a 7-element boolean array [Sun..Sat] for a weekly repeating reminder.
export function weeklyDaysOf(reminder) {
    const out = [false, false, false, false, false, false, false];
    if (!reminder) return out;
    if (reminder.repeat === "weekdays")
        return [false, true, true, true, true, true, false];
    if (reminder.repeat === "weekends")
        return [true, false, false, false, false, false, true];
    const rule = String(reminder.rule || "");
    const m = /BYDAY=([A-Z,]+)/i.exec(rule);
    if (m) {
        for (const tok of m[1].toUpperCase().split(",")) {
            const idx = dayCodes.indexOf(tok.trim());
            if (idx >= 0) out[idx] = true;
        }
        if (out.some(Boolean)) return out;
    }
    if (reminder.due && reminder.due.date) {
        const [y, mo, d] = parts(reminder.due.date);
        const dow = new Date(y, mo - 1, d).getDay();
        if (dow >= 0 && dow < 7) out[dow] = true;
    }
    return out;
}

// Updates a weekly reminder's selected weekdays (7-element [Sun..Sat] array),
// preserving any extra RRULE parameters (INTERVAL, COUNT, UNTIL, WKST, etc.)
// and mapping cleanly to standard presets only when no extra parameters exist.
export function setWeeklyDays(reminder, days) {
    if (!reminder || !Array.isArray(days) || days.length !== 7) return;
    const active = [];
    for (let i = 0; i < 7; ++i)
        if (days[i]) active.push(i);
    if (active.length === 0) return;
    const rawRule = String(reminder.rule || "").trim();
    const extraParts = [];
    if (rawRule !== "") {
        for (const piece of rawRule.split(";")) {
            const p = piece.trim();
            if (!p) continue;
            const eq = p.indexOf("=");
            const key = (eq >= 0 ? p.slice(0, eq) : p).trim().toUpperCase();
            if (key === "FREQ" || key === "BYDAY")
                continue;
            extraParts.push(p);
        }
    }
    if (extraParts.length === 0) {
        if (active.length === 5 && [1, 2, 3, 4, 5].every(d => days[d])) {
            reminder.repeat = "weekdays";
            reminder.rule = "";
            return;
        }
        if (active.length === 2 && days[0] && days[6]) {
            reminder.repeat = "weekends";
            reminder.rule = "";
            return;
        }
    }
    const ordered = [1, 2, 3, 4, 5, 6, 0].filter(d => days[d]);
    if (extraParts.length === 0 && ordered.length === 1 && reminder.due && reminder.due.date) {
        const [y, mo, d] = parts(reminder.due.date);
        if (new Date(y, mo - 1, d).getDay() === ordered[0]) {
            reminder.repeat = "weekly";
            reminder.rule = "";
            return;
        }
    }
    reminder.repeat = "custom";
    const ruleParts = ["FREQ=WEEKLY"].concat(extraParts, ["BYDAY=" + ordered.map(d => dayCodes[d]).join(",")]);
    reminder.rule = ruleParts.join(";");
}

function addMonths(day, by) {
    const [year, month, date] = parts(day);
    const index = year * 12 + month - 1 + by;
    const toYear = Math.floor(index / 12), toMonth = index - toYear * 12 + 1;
    // (A month without the date: its last day.)
    const last = new Date(toYear, toMonth, 0).getDate();
    return String(toYear).padStart(4, "0") + "-" + two(toMonth) + "-" + two(Math.min(date, last));
}

function addHoursDue(due, hours) {
    const [h, m] = due.time !== "" ? due.time.split(":").map(Number) : [0, 0];
    const total = h + hours;
    const dayShift = Math.floor(total / 24);
    const nextH = ((total % 24) + 24) % 24;
    return {
        date: dayShift !== 0 ? addDays(due.date, dayShift) : due.date,
        time: two(nextH) + ":" + two(m),
    };
}

// The day a reminder comes round after one day.
function dayAfter(day, repeat) {
    if (repeat === "daily")
        return addDays(day, 1);
    if (repeat === "weekdays" || repeat === "weekends") {
        const wanted = repeat === "weekdays" ? [1, 2, 3, 4, 5] : [0, 6];
        let next = addDays(day, 1);
        let guard = 0;
        while (!wanted.includes(weekdayOf(next)) && guard++ < 8)
            next = addDays(next, 1);
        return next;
    }
    if (repeat === "weekly" || repeat === "biweekly")
        return addDays(day, repeat === "weekly" ? 7 : 14);
    const byMap = { monthly: 1, quarterly: 3, halfyearly: 6, yearly: 12 };
    const by = Object.prototype.hasOwnProperty.call(byMap, repeat) ? byMap[repeat] : 0;
    return by ? addMonths(day, by) : day;
}

export function stepDue(due, repeat, rule) {
    if (repeat === "hourly")
        return addHoursDue(due, 1);
    if (repeat === "custom") {
        const parsed = parseCustomRule(rule);
        if (parsed === null)
            return null;
        if (parsed.freq === "HOURLY")
            return addHoursDue(due, parsed.interval);
        if (parsed.freq === "DAILY")
            return { date: addDays(due.date, parsed.interval), time: due.time };
        if (parsed.freq === "WEEKLY") {
            if (parsed.days.length > 0) {
                // Find the next matching weekday in the current Mon..Sun week, else jump `interval` weeks.
                const curWd = weekdayOf(due.date);
                const monIdx = (wd) => (wd + 6) % 7;
                const curMon = monIdx(curWd);
                const weekStart = addDays(due.date, -curMon);
                for (let offset = curMon + 1; offset < 7; ++offset) {
                    const cand = addDays(weekStart, offset);
                    if (parsed.days.includes(weekdayOf(cand)))
                        return { date: cand, time: due.time };
                }
                const nextWeekStart = addDays(weekStart, parsed.interval * 7);
                for (let offset = 0; offset < 7; ++offset) {
                    const cand = addDays(nextWeekStart, offset);
                    if (parsed.days.includes(weekdayOf(cand)))
                        return { date: cand, time: due.time };
                }
                return null;
            }
            return { date: addDays(due.date, parsed.interval * 7), time: due.time };
        }
        if (parsed.freq === "MONTHLY") {
            if (parsed.nth !== null || parsed.monthDay !== 0) {
                const [year, month] = parts(due.date);
                for (let step = 1; step <= 12; ++step) {
                    const index = month - 1 + step * parsed.interval;
                    const inYear = year + Math.floor(index / 12), inMonth = index % 12 + 1;
                    if (parsed.nth !== null) {
                        const hit = nthWeekdayOfMonth(inYear, inMonth, parsed.nth.n, parsed.nth.day);
                        if (hit !== null)
                            return { date: hit, time: due.time };
                    } else {
                        const dim = new Date(inYear, inMonth, 0).getDate();
                        const d = parsed.monthDay < 0 ? (dim + 1 + parsed.monthDay) : parsed.monthDay;
                        if (d >= 1 && d <= dim)
                            return { date: String(inYear).padStart(4, "0") + "-" + two(inMonth) + "-" + two(d), time: due.time };
                    }
                }
                return null;
            }
            return { date: addMonths(due.date, parsed.interval), time: due.time };
        }
        if (parsed.freq === "YEARLY")
            return { date: addMonths(due.date, parsed.interval * 12), time: due.time };
        return null;
    }
    if (rules[repeat] === undefined)
        return null;
    return { date: dayAfter(due.date, repeat), time: due.time };
}

// When a repeating reminder done now is next due: the first time round
// after the one it had that hasn't passed yet. Null where it doesn't
// repeat in a way followed here.
export function dueAgain(due, repeat, now, rule = "") {
    if (due === null)
        return null;
    let next = stepDue(due, repeat, rule);
    if (next === null)
        return null;
    for (let tries = 0; tries < 4000 && (next.time === "" ? next.date < dayOf(now) : dueMoment(next) <= now); ++tries) {
        next = stepDue(next, repeat, rule);
        if (next === null)
            return null;
    }
    return next;
}

// ---- the file ----

export const uid = Days.uid;

// A new list's file name.
export function listId(name, taken) {
    return Days.fileId(name, taken, "list");
}

export function freshList(id, name, color, order) {
    return { id: id, name: name, color: color ?? blue, order: order ?? 0, group: "", listType: "standard", sections: [], reminders: [], extra: [], others: [] };
}

export function freshReminder(now, more) {
    return Object.assign({
        uid: uid(now), title: "", notes: "", due: null, dueKept: null, repeat: "none", rule: "", early: "", flagged: false, priority: 0, completed: 0,
        status: "", created: now, modified: now, url: "", parent: "", section: "", tags: [], extra: [], parts: [],
    }, more ?? {});
}

export function addSection(list, name, now) {
    if (!list.sections)
        list.sections = [];
    const made = { id: uid(now ?? Date.now()).slice(0, 8), name: (String(name ?? "").trim() || "New Section") };
    list.sections.push(made);
    return made;
}

export function renameSection(list, sectionId, name) {
    const clean = String(name ?? "").trim();
    if (!clean || !list.sections)
        return false;
    const found = list.sections.find(each => each.id === sectionId);
    if (!found || found.name === clean)
        return false;
    found.name = clean;
    return true;
}

export function deleteSection(list, sectionId) {
    if (!list.sections)
        return false;
    const before = list.sections.length;
    list.sections = list.sections.filter(each => each.id !== sectionId);
    if (list.sections.length === before)
        return false;
    for (const reminder of list.reminders) {
        if (reminder.section === sectionId)
            reminder.section = "";
    }
    return true;
}

// Clone a list into a reusable template (keeps open reminders, sections,
// subtask hierarchy, tags, priority, flags, notes and URLs; drops completed).
export function makeTemplate(list, name, templateId, now) {
    const stamp = now ?? Date.now();
    const out = freshList(templateId, String(name ?? "").trim() || list.name, list.color, 0);
    out.sections = (list.sections ?? []).map(s => ({ id: s.id, name: s.name }));
    const open = (list.reminders ?? []).filter(r => r.completed === 0);
    const map = Object.create(null);
    for (let i = 0; i < open.length; ++i)
        map[open[i].uid] = uid(stamp + i);
    for (let i = 0; i < open.length; ++i) {
        const src = open[i];
        out.reminders.push(freshReminder(stamp + i, {
            uid: map[src.uid],
            title: src.title,
            notes: src.notes,
            due: null,
            repeat: "none",
            rule: "",
            early: "",
            flagged: !!src.flagged,
            priority: src.priority || 0,
            url: src.url || "",
            parent: src.parent && map[src.parent] ? map[src.parent] : "",
            section: src.section || "",
            tags: (src.tags ?? []).slice(),
        }));
    }
    return out;
}

// Instantiate a brand-new live list from a saved template with fresh UIDs.
export function instantiateTemplate(tmpl, newId, newName, order, now) {
    const stamp = now ?? Date.now();
    const made = makeTemplate(tmpl, newName || tmpl.name, newId, stamp);
    made.order = order ?? 0;
    return made;
}

// Early Reminder choices matching macOS Reminders (RFC 5545 VALARM TRIGGER durations).
export const earlyOptions = [
    { text: "None", value: "" },
    {},
    { text: "5 minutes before", value: "-PT5M" },
    { text: "15 minutes before", value: "-PT15M" },
    { text: "30 minutes before", value: "-PT30M" },
    { text: "1 hour before", value: "-PT1H" },
    { text: "2 hours before", value: "-PT2H" },
    {},
    { text: "1 day before", value: "-P1D" },
    { text: "2 days before", value: "-P2D" },
    { text: "1 week before", value: "-P1W" },
    { text: "1 month before", value: "-P30D" },
];

export function earlyOffsetMs(trigger) {
    const m = /^-P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/i.exec(String(trigger ?? "").trim());
    if (!m)
        return 0;
    const weeks = Number(m[1] || 0), days = Number(m[2] || 0), hours = Number(m[3] || 0), mins = Number(m[4] || 0), secs = Number(m[5] || 0);
    return ((((weeks * 7 + days) * 24 + hours) * 60 + mins) * 60 + secs) * 1000;
}

export function earlyLabel(trigger) {
    const val = String(trigger ?? "").trim().toUpperCase();
    const found = earlyOptions.find(each => each.value === val);
    return found ? found.text : (val === "" ? "None" : val);
}

const calendarKnown = ["VERSION", "PRODID", "X-WR-CALNAME", "X-APPLE-CALENDAR-COLOR", "X-AMBROSIA-ORDER", "X-AMBROSIA-SECTIONS", "X-AMBROSIA-GROUP", "X-AMBROSIA-LIST-TYPE"];

// macOS Reminders Smart Groceries aisle classifier.
const GROCERY_AISLES = [
    ["Produce", /\b(apples?|bananas?|avocados?|spinach|lettuce|tomato(?:es)?|onions?|garlic|potato(?:es)?|carrots?|lemons?|limes?|berr(?:y|ies)|strawberr(?:y|ies)|blueberr(?:y|ies)|raspberr(?:y|ies)|broccoli|cilantro|parsley|basil|herbs?|fruit|veggies?|vegetables?|salad|mushrooms?|peppers?|cucumbers?|ginger|kale|oranges?|grapes?|pears?|peaches?|plums?|mango(?:es)?|pineapple|celery|corn|zucchini|squash|cabbage|arugula|scallions?|green onions?)\b/i],
    ["Dairy, Eggs & Cheese", /\b(milk|eggs?|butter|cheese|yogurt|cream|sour cream|mozzarella|cheddar|parmesan|feta|brie|ricotta|oat milk|almond milk|soy milk|kefir|cottage cheese|half and half|whipped cream|ghee)\b/i],
    ["Bakery & Bread", /\b(bread|bagels?|croissants?|tortillas?|buns?|pita|sourdough|muffins?|baguette|rolls?|pastr(?:y|ies)|cake|brioche|naan|english muffins?|ciabatta)\b/i],
    ["Meat & Seafood", /\b(chicken|beef|pork|steak|salmon|tuna|shrimp|bacon|sausage|turkey|ham|fish|ground beef|lamb|tofu|tempeh|cod|tilapia|scallops?|crab|lobster|ribs|wings|prosciutto|salami)\b/i],
    ["Frozen", /\b(ice cream|frozen|dumplings?|waffles?|popsicles?|gelato|sorbet|tater tots|edamame)\b/i],
    ["Beverages", /\b(coffee|tea|water|sparkling water|seltzer|juice|soda|kombucha|beer|wine|espresso|matcha|lemonade|cider|cola|tonic|oat latte)\b/i],
    ["Household", /\b(paper towels?|toilet paper|dish soap|detergent|trash bags?|garbage bags?|foil|aluminum foil|plastic wrap|sponge|bleach|laundry|napkins?|tissues?|batteries|light bulbs?|cleaner|wipes|ziploc)\b/i],
    ["Personal Care", /\b(shampoo|conditioner|soap|toothpaste|toothbrush|deodorant|lotion|sunscreen|floss|razors?|body wash|mouthwash|face wash|chapstick|lip balm|bandages?)\b/i],
    ["Pantry", /\b(rice|pasta|noodles?|flour|sugar|salt|pepper|olive oil|oil|vinegar|beans?|oats?|oatmeal|cereal|honey|peanut butter|almond butter|jam|jelly|sauce|soup|lentils?|spices?|soy sauce|ketchup|mustard|mayo|mayonnaise|canned|nuts?|almonds?|walnuts?|cashews?|chips|crackers?|chocolate|granola|quinoa|couscous|broth|stock|syrup|salsa|hummus|pickles?)\b/i],
];

export function groceryCategory(title) {
    const clean = String(title ?? "").trim();
    if (clean === "")
        return "";
    for (let i = 0; i < GROCERY_AISLES.length; ++i) {
        if (GROCERY_AISLES[i][1].test(clean))
            return GROCERY_AISLES[i][0];
    }
    return "";
}

export function ensureSection(list, name, now) {
    if (!list.sections)
        list.sections = [];
    const want = String(name ?? "").trim();
    if (want === "")
        return null;
    const found = list.sections.find(s => s.name.toLowerCase() === want.toLowerCase());
    if (found)
        return found;
    return addSection(list, want, now);
}

// Categorizes all open top-level reminders in `list` into macOS Grocery aisle sections.
// Returns the number of reminders assigned or moved.
export function categorizeGroceries(list, now) {
    if (!list || !Array.isArray(list.reminders))
        return 0;
    const stamp = now ?? Date.now();
    let changed = 0;
    for (let i = 0; i < list.reminders.length; ++i) {
        const r = list.reminders[i];
        if (!r || r.completed !== 0 || r.parent !== "")
            continue;
        const aisle = groceryCategory(r.title);
        if (aisle === "")
            continue;
        const sec = ensureSection(list, aisle, stamp + i);
        if (sec && r.section !== sec.id) {
            r.section = sec.id;
            changed += 1;
        }
    }
    return changed;
}
const todoKnown = ["UID", "DTSTAMP", "CREATED", "LAST-MODIFIED", "SUMMARY", "DESCRIPTION", "DUE", "STATUS", "COMPLETED", "PERCENT-COMPLETE",
                   "PRIORITY", "URL", "X-AMBROSIA-FLAGGED", "X-AMBROSIA-SECTION", "RRULE", "CATEGORIES"];
const todoKnownSet = new Set(todoKnown);

export function colorOf(value) {
    return Days.colorOf(value, blue);
}

// A due date as this computer's day and time: one written in UTC or for
// another known zone (when Cal.useZones is wired) is turned to here.
function dueOf(each) {
    const read = Cal.readDate(each.value);
    if (read === null)
        return null;
    const zone = Cal.zoneOf(each);
    if (!read.utc && zone === "")
        return { date: read.date, time: read.time };
    const at = zone === "" ? Cal.moment(each.value) : Cal.momentIn(each.value, zone);
    return { date: dayOf(at), time: timeOf(at) };
}

// ---- tags ----

// Tags as kept: no # before them, none empty, none twice (whatever its
// capitals: the first spelling stays).
export function cleanTags(names) {
    const out = [];
    for (const each of names) {
        let name = String(each).trim();
        while (name.startsWith("#"))
            name = name.slice(1).trim();
        if (name !== "" && !out.some(had => had.toLowerCase() === name.toLowerCase()))
            out.push(name);
    }
    return out;
}

// The tags in words typed for them: "#home errands, #work".
export function readTags(text) {
    return cleanTags(String(text).split(/[\s,]+/));
}

export function tagText(tags) {
    return tags.map(each => "#" + each).join(" ");
}

export function hasTag(reminder, name) {
    const wanted = name.toLowerCase();
    return reminder.tags.some(each => each.toLowerCase() === wanted);
}

// A title typed with tags in it ("Buy milk #errands"): the words that
// start with # (and aren't a number: "#42") are its tags, the rest its
// title. A title of tags alone stays as typed.
export function takeTags(title) {
    const words = String(title).split(/\s+/).filter(word => word !== "");
    const isTag = (word) => word.length > 1 && word.startsWith("#") && !word.slice(1).includes("#") && !/^#[0-9]+$/.test(word);
    const tags = words.filter(isTag);
    const rest = words.filter(word => !isTag(word));
    if (tags.length === 0 || rest.length === 0)
        return { title: String(title).trim(), tags: [] };
    return { title: rest.join(" "), tags: cleanTags(tags) };
}

// Extract a natural-language due date/time/recurrence from typed reminder words
// (e.g. "Pay rent tomorrow at 5pm", "Doctor Friday 3:30pm", "Taxes Apr 15",
// "Follow up in 3 days", "Standup every monday 9am", "Check oven in 20 mins").
// Leaves the title untouched if no date/time/recurrence is recognized or if
// stripping would empty the title.
export function takeDate(raw, now) {
    const orig = String(raw ?? "").trim();
    if (orig === "")
        return { title: "", due: null };
    const baseNow = now ?? Date.now();
    const todayStr = dayOf(baseNow);
    const curYear = Number(todayStr.slice(0, 4));
    const two = (n) => String(n).padStart(2, "0");
    const wdNames = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"];
    const wdShort = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];

    let text = orig;
    let date = "";
    let time = "";
    let repeat = "";
    let rule = "";

    const parseClock = (hStr, mStr, apStr) => {
        let h = Number(hStr);
        const m = mStr ? Number(mStr) : 0;
        const ap = (apStr ?? "").toLowerCase();
        if (ap === "am" || ap === "pm") {
            if (h < 1 || h > 12) return "";
            if (ap === "pm" && h < 12) h += 12;
            else if (ap === "am" && h === 12) h = 0;
        }
        if (h < 0 || h > 23 || m < 0 || m > 59) return "";
        return two(h) + ":" + two(m);
    };

    // 0. Recurrence ("every monday", "every day", "daily", "every weekday", "weekly", "monthly", "yearly")
    const everyWdRe = /\bevery\s+(sunday|monday|tuesday|wednesday|thursday|friday|saturday|sun|mon|tue|wed|thu|fri|sat)\b/i;
    const everyWdM = text.match(everyWdRe);
    if (everyWdM) {
        const low = everyWdM[1].toLowerCase();
        const target = wdNames.indexOf(low) >= 0 ? wdNames.indexOf(low) : wdShort.indexOf(low);
        const cur = weekdayOf(todayStr);
        const delta = (target - cur + 7) % 7;
        date = addDays(todayStr, delta);
        repeat = "weekly";
        text = text.replace(everyWdRe, " ");
    } else {
        const repTable = [
            [/\bevery\s+hour\b/i, "hourly", ""],
            [/\bevery\s+other\s+day\b/i, "custom", "FREQ=DAILY;INTERVAL=2"],
            [/\bevery\s+day\b/i, "daily", ""],
            [/\bevery\s+weekday\b/i, "weekdays", ""],
            [/\bevery\s+weekend\b/i, "weekends", ""],
            [/\bevery\s+(?:2\s+weeks|other\s+week)\b/i, "biweekly", ""],
            [/\bevery\s+week\b/i, "weekly", ""],
            [/\bevery\s+3\s+months\b/i, "quarterly", ""],
            [/\bevery\s+6\s+months\b/i, "halfyearly", ""],
            [/\bevery\s+other\s+month\b/i, "custom", "FREQ=MONTHLY;INTERVAL=2"],
            [/\bevery\s+month\b/i, "monthly", ""],
            [/\bevery\s+year\b/i, "yearly", ""],
            [/\bhourly\b/i, "hourly", ""],
            [/\bdaily\b/i, "daily", ""],
            [/\bweekdays\b/i, "weekdays", ""],
            [/\bweekends\b/i, "weekends", ""],
            [/\bbiweekly\b/i, "biweekly", ""],
            [/\bweekly\b/i, "weekly", ""],
            [/\bquarterly\b/i, "quarterly", ""],
            [/\b(?:half-?yearly|semi-?annually)\b/i, "halfyearly", ""],
            [/\bmonthly\b/i, "monthly", ""],
            [/\b(?:yearly|annually)\b/i, "yearly", ""],
        ];
        for (const [re, kind, customRule] of repTable) {
            if (re.test(text)) {
                repeat = kind;
                rule = customRule;
                text = text.replace(re, " ");
                break;
            }
        }
        if (repeat === "") {
            const everyNRe = /\bevery\s+(\d+)\s+(hours?|hrs?|days?|weeks?|wks?|months?|mos?|years?|yrs?)\b/i;
            const nm = text.match(everyNRe);
            if (nm) {
                const n = Number(nm[1]);
                const u = nm[2].toLowerCase();
                if (n >= 2 && n <= 999) {
                    const freq = u.startsWith("h") ? "HOURLY"
                        : u.startsWith("d") ? "DAILY"
                        : u.startsWith("w") ? "WEEKLY"
                        : u.startsWith("m") ? "MONTHLY"
                        : "YEARLY";
                    repeat = "custom";
                    rule = "FREQ=" + freq + ";INTERVAL=" + n;
                    text = text.replace(everyNRe, " ");
                }
            }
        }
    }

    // 1. Relative offset in hours / minutes ("in 2 hours", "in an hour", "in 30 mins")
    const inTimeRe = /\bin\s+(\d+|an?)\s+(hours?|hrs?|minutes?|mins?)\b/i;
    const inTimeM = text.match(inTimeRe);
    if (inTimeM) {
        const amt = /^an?$/i.test(inTimeM[1]) ? 1 : Number(inTimeM[1]);
        if (amt > 0 && amt <= 1000) {
            const isHr = inTimeM[2].toLowerCase().startsWith("h");
            const targetMs = baseNow + amt * (isHr ? 3600000 : 60000);
            date = dayOf(targetMs);
            time = timeOf(targetMs);
            text = text.replace(inTimeRe, " ");
        }
    }

    // 2. Time ("at 5pm", "at 12:30 pm", "14:00", "9am", "at noon", "at midnight")
    if (time === "") {
        const timeRe = /\b(?:at\s+)?(?:(\d{1,2}):(\d{2})\s*(am|pm)?|(\d{1,2})\s*(am|pm))\b/i;
        const tm = text.match(timeRe);
        if (tm) {
            const parsed = tm[1] ? parseClock(tm[1], tm[2], tm[3]) : parseClock(tm[4], "00", tm[5]);
            if (parsed !== "") {
                time = parsed;
                text = text.replace(timeRe, " ");
            }
        } else {
            const atNoonRe = /\bat\s+(noon|midnight)\b/i;
            const bareNoonRe = /\b(noon|midnight)\b/i;
            const nm = text.match(atNoonRe) || text.match(bareNoonRe);
            if (nm) {
                time = nm[1].toLowerCase() === "noon" ? "12:00" : "00:00";
                text = text.replace(atNoonRe.test(text) ? atNoonRe : bareNoonRe, " ");
            }
        }
    }

    // 3. Relative day ("day after tomorrow", "today", "tomorrow", "tonight", "end of month", "next week", "this weekend", "in N days/weeks/months", weekday)
    if (date === "") {
        const datRe = /\b(?:the\s+)?day\s+after\s+tomorrow\b/i;
        const eomRe = /\b(?:at\s+)?(?:the\s+)?end\s+of\s+(?:the\s+)?month\b/i;
        const relRe = /\b(today|tomorrow|tonight)\b/i;
        const relM = text.match(relRe);
        if (datRe.test(text)) {
            date = addDays(todayStr, 2);
            text = text.replace(datRe, " ");
        } else if (eomRe.test(text)) {
            const [y, mo] = parts(todayStr);
            const lastDay = new Date(y, mo, 0).getDate();
            date = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(lastDay);
            text = text.replace(eomRe, " ");
        } else if (relM) {
            const w = relM[1].toLowerCase();
            date = w === "tomorrow" ? addDays(todayStr, 1) : todayStr;
            if (w === "tonight" && time === "")
                time = "19:00";
            text = text.replace(relRe, " ");
        } else if (/\bnext\s+week\b/i.test(text)) {
            const cur = weekdayOf(todayStr);
            date = addDays(todayStr, cur === 0 ? 1 : 8 - cur);
            text = text.replace(/\bnext\s+week\b/i, " ");
        } else if (/\bthis\s+weekend\b/i.test(text)) {
            const cur = weekdayOf(todayStr);
            date = addDays(todayStr, cur === 6 ? 1 : 6 - cur);
            text = text.replace(/\bthis\s+weekend\b/i, " ");
        } else {
            const inDaysRe = /\bin\s+(\d+|an?)\s+(days?|weeks?|months?)\b/i;
            const inM = text.match(inDaysRe);
            if (inM) {
                const amt = /^an?$/i.test(inM[1]) ? 1 : Number(inM[1]);
                const unit = inM[2].toLowerCase();
                if (amt > 0 && amt <= 1000) {
                    if (unit.startsWith("m"))
                        date = addMonths(todayStr, amt);
                    else
                        date = addDays(todayStr, amt * (unit.startsWith("w") ? 7 : 1));
                    text = text.replace(inDaysRe, " ");
                }
            } else {
                const wdRe = /\b(?:(on|next|this)\s+)?(sunday|monday|tuesday|wednesday|thursday|friday|saturday|sun|mon|tue|wed|thu|fri|sat)\b/i;
                const wdM = text.match(wdRe);
                if (wdM) {
                    const low = wdM[2].toLowerCase();
                    const target = wdNames.indexOf(low) >= 0 ? wdNames.indexOf(low) : wdShort.indexOf(low);
                    const cur = weekdayOf(todayStr);
                    let delta = (target - cur + 7) % 7;
                    if (delta === 0 || (wdM[1] && wdM[1].toLowerCase() === "next"))
                        delta = delta === 0 ? 7 : delta;
                    date = addDays(todayStr, delta);
                    text = text.replace(wdRe, " ");
                }
            }
        }
    }

    // 4. Explicit ISO or Month-Day ("2026-12-25", "Apr 15", "December 25, 2027")
    if (date === "") {
        const isoRe = /\b(\d{4})-(\d{2})-(\d{2})\b/;
        const isoM = text.match(isoRe);
        if (isoM) {
            const y = Number(isoM[1]), mo = Number(isoM[2]), d = Number(isoM[3]);
            if (mo >= 1 && mo <= 12 && d >= 1 && d <= new Date(y, mo, 0).getDate()) {
                date = isoM[1] + "-" + isoM[2] + "-" + isoM[3];
                text = text.replace(isoRe, " ");
            }
        } else {
            const monthMap = Object.assign(Object.create(null), {
                jan: 1, january: 1, feb: 2, february: 2, mar: 3, march: 3, apr: 4, april: 4,
                may: 5, jun: 6, june: 6, jul: 7, july: 7, aug: 8, august: 8,
                sep: 9, sept: 9, september: 9, oct: 10, october: 10, nov: 11, november: 11, dec: 12, december: 12,
            });
            const mdRe = /\b(?:on\s+)?(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\s+(\d{1,2})(?:st|nd|rd|th)?(?:,?\s+(\d{4}))?\b/i;
            const mdM = text.match(mdRe);
            if (mdM) {
                const mo = monthMap[mdM[1].toLowerCase()];
                const d = Number(mdM[2]);
                let y = mdM[3] ? Number(mdM[3]) : curYear;
                if (mo && d >= 1 && d <= new Date(y, mo, 0).getDate()) {
                    let cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                    if (!mdM[3] && cand < todayStr) {
                        y = curYear + 1;
                        if (d <= new Date(y, mo, 0).getDate())
                            cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                    }
                    date = cand;
                    text = text.replace(mdRe, " ");
                }
            }
        }
    }

    // 5. Part-of-day phrases ("this morning", "tomorrow afternoon", "in the evening")
    if (time === "") {
        const podRe = date !== ""
            ? /\b(?:(?:in\s+the|this)\s+)?(morning|afternoon|evening)\b/i
            : /\bthis\s+(morning|afternoon|evening)\b/i;
        const podM = text.match(podRe);
        if (podM) {
            const p = podM[1].toLowerCase();
            time = p === "morning" ? "09:00" : p === "afternoon" ? "15:00" : "18:00";
            if (date === "") date = todayStr;
            text = text.replace(podRe, " ");
        }
    }

    if (date === "" && time === "" && repeat === "")
        return { title: orig, due: null };
    if (date === "")
        date = todayStr;

    const cleaned = text.replace(/\s+/g, " ").replace(/^\s*(?:on|at)\s+/i, "").replace(/\s+(?:on|at)\s*$/i, "").trim();
    if (cleaned === "")
        return { title: orig, due: null };
    if (repeat !== "") {
        const res = { title: cleaned, due: { date, time }, repeat };
        if (rule !== "")
            res.rule = rule;
        return res;
    }
    return { title: cleaned, due: { date, time } };
}

export function urlHost(raw) {
    const s = String(raw ?? "").trim();
    if (s === "")
        return "";
    return s.replace(/^https?:\/\//i, "").replace(/^www\./i, "").replace(/\/+$/, "");
}

// Every tag there is, by name.
export function allTags(lists) {
    const found = [];
    for (const list of lists) {
        for (const reminder of list.reminders)
            found.push(...reminder.tags);
    }
    return cleanTags(found).sort((a, b) => a.localeCompare(b, undefined, { sensitivity: "base" }));
}

// A CATEGORIES value: its names, between the commas that aren't escaped.
function listed(value) {
    const out = [];
    let piece = "";
    for (let i = 0; i < value.length; ++i) {
        const char = value[i];
        if (char === "\\" && i + 1 < value.length) {
            piece += char + value[++i];
        } else if (char === ",") {
            out.push(piece);
            piece = "";
        } else {
            piece += char;
        }
    }
    out.push(piece);
    return out.map(each => Cal.unescape(each));
}

function todo(part, fallback) {
    let uidProp = null, summaryProp = null, descProp = null, dueProp = null, ruleProp = null;
    let statusProp = null, completedProp = null, pctProp = null, prioProp = null;
    let lastModProp = null, dtstampProp = null, createdProp = null, flaggedProp = null, urlProp = null, sectionProp = null;
    let related = null;
    const tags = [];
    const extra = [];
    const props = part.props;
    for (let i = 0; i < props.length; ++i) {
        const p = props[i];
        const name = p.name;
        if (name === "RELATED-TO" && related === null && ["", "PARENT"].includes(Cal.param(p, "RELTYPE").trim().toUpperCase())) {
            related = p;
            continue;
        }
        if (!todoKnownSet.has(name))
            extra.push(p);
        switch (name) {
        case "UID": if (uidProp === null) uidProp = p; break;
        case "SUMMARY": if (summaryProp === null) summaryProp = p; break;
        case "DESCRIPTION": if (descProp === null) descProp = p; break;
        case "DUE": if (dueProp === null) dueProp = p; break;
        case "RRULE": if (ruleProp === null) ruleProp = p; break;
        case "STATUS": if (statusProp === null) statusProp = p; break;
        case "COMPLETED": if (completedProp === null) completedProp = p; break;
        case "PERCENT-COMPLETE": if (pctProp === null) pctProp = p; break;
        case "PRIORITY": if (prioProp === null) prioProp = p; break;
        case "LAST-MODIFIED": if (lastModProp === null) lastModProp = p; break;
        case "DTSTAMP": if (dtstampProp === null) dtstampProp = p; break;
        case "CREATED": if (createdProp === null) createdProp = p; break;
        case "X-AMBROSIA-FLAGGED": if (flaggedProp === null) flaggedProp = p; break;
        case "URL": if (urlProp === null) urlProp = p; break;
        case "X-AMBROSIA-SECTION": if (sectionProp === null) sectionProp = p; break;
        case "CATEGORIES": tags.push(...listed(p.value)); break;
        }
    }
    const due = dueProp === null ? null : dueOf(dueProp);
    const status = statusProp === null ? "" : Cal.unescape(statusProp.value).trim().toUpperCase();
    const modified = (lastModProp !== null ? Cal.moment(lastModProp.value) : 0)
        || (dtstampProp !== null ? Cal.moment(dtstampProp.value) : 0) || fallback;
    const done = status === "COMPLETED" || completedProp !== null
        || (pctProp !== null && Cal.unescape(pctProp.value).trim() === "100");
    const priority = prioProp === null ? 0 : Number(Cal.unescape(prioProp.value).trim());
    let early = "";
    let earlyKept = null;
    const keptParts = [];
    for (const sub of part.parts) {
        if (early === "" && sub.name === "VALARM") {
            const trig = Cal.find(sub, "TRIGGER");
            const val = trig ? trig.value.trim().toUpperCase() : "";
            if (earlyOffsetMs(val) > 0) {
                early = val;
                earlyKept = { trigger: val, part: sub };
                continue;
            }
        }
        keptParts.push(sub);
    }
    return {
        uid: (uidProp === null ? "" : Cal.unescape(uidProp.value)) || uid(fallback),
        title: summaryProp === null ? "" : Cal.unescape(summaryProp.value),
        notes: descProp === null ? "" : Cal.unescape(descProp.value),
        due: due,
        // The line as it came, written back while the date is unchanged
        // (its zone and all).
        dueKept: due === null ? null : { due: due, value: dueProp.value, params: dueProp.params },
        // How it comes round again, and the rule as it came (written
        // back until the way is changed).
        repeat: ruleProp === null || due === null ? "none" : repeatOf(ruleProp.value),
        rule: ruleProp === null ? "" : ruleProp.value,
        early: early,
        earlyKept: earlyKept,
        flagged: flaggedProp !== null && Cal.unescape(flaggedProp.value).trim().toUpperCase() === "TRUE",
        priority: priority >= 1 && priority <= 9 ? Math.floor(priority) : 0,
        completed: done ? ((completedProp !== null ? Cal.moment(completedProp.value) : 0) || modified || 1) : 0,
        status: done ? "" : status,
        created: (createdProp !== null ? Cal.moment(createdProp.value) : 0) || modified,
        modified: modified,
        url: urlProp === null ? "" : Cal.unescape(urlProp.value),
        parent: related === null ? "" : Cal.unescape(related.value).trim(),
        section: sectionProp === null ? "" : Cal.unescape(sectionProp.value).trim(),
        tags: tags.length === 0 ? [] : cleanTags(tags),
        extra: extra,
        parts: keptParts,
    };
}

// A list's file read. `id` is the file's name; `stamp` when it last
// changed (for a reminder that doesn't say when it was made).
export function parseList(text, id, stamp) {
    const top = Cal.parse(text);
    const calendar = top.find(part => part.name === "VCALENDAR") ?? Cal.component("VCALENDAR");
    const said = (name) => {
        const found = Cal.find(calendar, name);
        return found === null ? "" : Cal.unescape(found.value);
    };
    const list = freshList(id, said("X-WR-CALNAME").trim() || id, colorOf(said("X-APPLE-CALENDAR-COLOR")), Number(said("X-AMBROSIA-ORDER")) || 0);
    list.group = said("X-AMBROSIA-GROUP").trim();
    list.listType = said("X-AMBROSIA-LIST-TYPE").trim().toLowerCase() === "groceries" ? "groceries" : "standard";
    const rawSections = said("X-AMBROSIA-SECTIONS").trim();
    if (rawSections !== "") {
        try {
            const parsed = JSON.parse(rawSections);
            if (Array.isArray(parsed))
                list.sections = parsed.filter(s => s && typeof s.id === "string" && s.id !== "" && typeof s.name === "string").map(s => ({ id: s.id, name: s.name }));
        } catch (_) {}
    }
    list.extra = calendar.props.filter(each => !calendarKnown.includes(each.name));
    for (const part of calendar.parts) {
        if (part.name === "VTODO")
            list.reminders.push(todo(part, stamp ?? 0));
        else
            list.others.push(part);
    }
    return list;
}

function written(reminder) {
    const props = [];
    const add = (name, value, params) => props.push(Cal.prop(name, value, params));
    add("UID", Cal.escape(reminder.uid));
    add("DTSTAMP", Cal.stamp(reminder.modified));
    add("CREATED", Cal.stamp(reminder.created));
    add("LAST-MODIFIED", Cal.stamp(reminder.modified));
    add("SUMMARY", Cal.escape(reminder.title));
    if (reminder.notes !== "")
        add("DESCRIPTION", Cal.escape(reminder.notes));
    if (reminder.due !== null) {
        const kept = reminder.dueKept;
        if (kept !== null && kept !== undefined && sameDue(kept.due, reminder.due))
            add("DUE", kept.value, kept.params);
        else if (reminder.due.time === "")
            add("DUE", reminder.due.date.split("-").join(""), [["VALUE", "DATE"]]);
        else
            add("DUE", reminder.due.date.split("-").join("") + "T" + reminder.due.time.split(":").join("") + "00");
    }
    // (Only with a due date is there anything to come round.)
    if (reminder.due !== null && reminder.rule !== "")
        add("RRULE", reminder.rule);
    else if (reminder.due !== null && rules[reminder.repeat] !== undefined)
        add("RRULE", rules[reminder.repeat]);
    if (reminder.completed !== 0) {
        add("STATUS", "COMPLETED");
        add("COMPLETED", Cal.stamp(reminder.completed));
        add("PERCENT-COMPLETE", "100");
    } else {
        add("STATUS", reminder.status === "" ? "NEEDS-ACTION" : reminder.status);
    }
    if (reminder.priority !== 0)
        add("PRIORITY", String(reminder.priority));
    if (reminder.url !== "")
        add("URL", reminder.url);
    if (reminder.flagged)
        add("X-AMBROSIA-FLAGGED", "TRUE");
    if (reminder.section)
        add("X-AMBROSIA-SECTION", Cal.escape(reminder.section));
    if (reminder.tags.length > 0)
        add("CATEGORIES", reminder.tags.map(each => Cal.escape(each)).join(","));
    if (reminder.parent !== "")
        add("RELATED-TO", Cal.escape(reminder.parent));
    // (A start after a changed due date would make the file wrong: it
    // goes with the date it came with.)
    const moved = reminder.dueKept !== null && reminder.dueKept !== undefined && !sameDue(reminder.dueKept.due, reminder.due);
    for (const each of reminder.extra) {
        if (!(moved && each.name === "DTSTART"))
            props.push(each);
    }
    const outParts = reminder.parts.slice();
    if (reminder.early && earlyOffsetMs(reminder.early) > 0) {
        if (reminder.earlyKept && reminder.earlyKept.trigger === reminder.early) {
            outParts.push(reminder.earlyKept.part);
        } else if (reminder.due !== null) {
            outParts.push(Cal.component("VALARM", [
                Cal.prop("ACTION", "DISPLAY"),
                Cal.prop("DESCRIPTION", Cal.escape(reminder.title || "Reminder")),
                Cal.prop("TRIGGER", reminder.early),
            ], []));
        }
    }
    return Cal.component("VTODO", props, outParts);
}

// Canonical serialized VTODO text for a single reminder (everything `written()`
// emits: url, section, early, rule, status, extra, parts, params, dates, tags).
export function reminderText(reminder) {
    return Cal.write([written(reminder)]);
}

export function writeList(list) {
    const props = [Cal.prop("VERSION", "2.0"), Cal.prop("PRODID", "-//Ambrosia//Reminders//EN")].concat(list.extra);
    props.push(Cal.prop("X-WR-CALNAME", Cal.escape(list.name)));
    props.push(Cal.prop("X-APPLE-CALENDAR-COLOR", list.color));
    props.push(Cal.prop("X-AMBROSIA-ORDER", String(list.order)));
    if (list.group && list.group !== "")
        props.push(Cal.prop("X-AMBROSIA-GROUP", Cal.escape(list.group)));
    if (list.listType === "groceries")
        props.push(Cal.prop("X-AMBROSIA-LIST-TYPE", "GROCERIES"));
    if (list.sections && list.sections.length > 0)
        props.push(Cal.prop("X-AMBROSIA-SECTIONS", Cal.escape(JSON.stringify(list.sections))));
    return Cal.write([Cal.component("VCALENDAR", props, list.others.concat(list.reminders.map(written)))]);
}

// ---- what is where ----

export function keyOf(list, reminder) {
    return list.id + "/" + reminder.uid;
}

// { list, reminder, index } for a row's key, or null.
export function locate(lists, key) {
    const cut = key.indexOf("/");
    const list = lists.find(each => each.id === key.slice(0, cut));
    if (cut < 0 || list === undefined)
        return null;
    const index = list.reminders.findIndex(each => each.uid === key.slice(cut + 1));
    return index < 0 ? null : { list: list, reminder: list.reminders[index], index: index };
}

export function sorted(lists) {
    return lists.slice().sort((a, b) => a.order - b.order || a.name.localeCompare(b.name) || (a.id < b.id ? -1 : 1));
}

// Parse a tag view identifier: "tags" (all tagged), "tag:foo" (single),
// "tags-all:foo,bar" (match ALL selected tags), or "tags-any:foo,bar"
// (match ANY selected tag).
export function parseTagView(view) {
    if (view === "tags")
        return { isTag: true, all: true, mode: "any", tags: [] };
    if (view.startsWith("tag:"))
        return { isTag: true, all: false, mode: "all", tags: cleanTags([view.slice(4)]) };
    if (view.startsWith("tags-all:"))
        return { isTag: true, all: false, mode: "all", tags: cleanTags(view.slice(9).split(",")) };
    if (view.startsWith("tags-any:"))
        return { isTag: true, all: false, mode: "any", tags: cleanTags(view.slice(9).split(",")) };
    return { isTag: false, all: false, mode: "all", tags: [] };
}

export function formatTagView(tags, mode) {
    const clean = cleanTags(tags);
    if (clean.length === 0)
        return "tags";
    if (clean.length === 1)
        return "tag:" + clean[0];
    return (mode === "any" ? "tags-any:" : "tags-all:") + clean.join(",");
}

export function isTagView(view) {
    return parseTagView(view).isTag;
}

// Whether a smart list would hold a reminder, were it not completed.
function belongs(view, reminder, now) {
    const tv = parseTagView(view);
    if (tv.isTag) {
        if (tv.all)
            return reminder.tags.length > 0;
        if (tv.tags.length === 0)
            return false;
        return tv.mode === "any"
            ? tv.tags.some(t => hasTag(reminder, t))
            : tv.tags.every(t => hasTag(reminder, t));
    }
    switch (view) {
    case "today": return reminder.due !== null && reminder.due.date <= dayOf(now);
    case "scheduled": return reminder.due !== null;
    case "flagged": return reminder.flagged;
    default: return true;
    }
}

// How many each tile and each list says: the reminders not yet done.
export function counts(lists, now) {
    const said = { today: 0, scheduled: 0, all: 0, flagged: 0, completed: 0, lists: Object.create(null) };
    const today = dayOf(now);
    for (const list of lists) {
        let open = 0;
        const rems = list.reminders;
        for (let i = 0; i < rems.length; ++i) {
            const reminder = rems[i];
            if (reminder.completed !== 0) {
                ++said.completed;
                continue;
            }
            ++open;
            ++said.all;
            if (reminder.due !== null) {
                ++said.scheduled;
                if (reminder.due.date <= today)
                    ++said.today;
            }
            if (reminder.flagged)
                ++said.flagged;
        }
        said.lists[list.id] = open;
    }
    return said;
}

export function priorityName(priority) {
    return priority === 0 ? "none" : priority <= 4 ? "high" : priority === 5 ? "medium" : "low";
}
export function priorityValue(name) {
    return name === "high" ? 1 : name === "medium" ? 5 : name === "low" ? 9 : 0;
}
// The marks before a title: ! low, !! medium, !!! high.
export function priorityMarks(priority) {
    return ["", "!", "!!", "!!!"][["none", "low", "medium", "high"].indexOf(priorityName(priority))];
}

function compare(sort) {
    const rank = (row) => [3, 0, 1, 2][["none", "high", "medium", "low"].indexOf(priorityName(row.priority))];
    switch (sort) {
    case "due": return (a, b) => {
        if (a.dueKey !== undefined && b.dueKey !== undefined)
            return a.dueKey < b.dueKey ? -1 : a.dueKey > b.dueKey ? 1 : a.at - b.at;
        const da = a.due === null ? Infinity : dueMoment(a.due);
        const db = b.due === null ? Infinity : dueMoment(b.due);
        return da - db || a.at - b.at;
    };
    case "created": return (a, b) => a.created - b.created || a.at - b.at;
    case "priority": return (a, b) => rank(a) - rank(b) || a.at - b.at;
    case "title": return (a, b) => a.title.localeCompare(b.title, undefined, { sensitivity: "base" }) || a.at - b.at;
    default: return (a, b) => a.at - b.at;
    }
}

function tokenizeQuery(query) {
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

function matches(reminder, words, listName) {
    const where = (reminder.title + "\n" + reminder.notes + "\n" + tagText(reminder.tags) + "\n" + (reminder.url ?? "")).toLowerCase();
    const lname = String(listName ?? "").toLowerCase();
    for (const rawTok of words) {
        let neg = false;
        let tok = rawTok;
        if (tok.startsWith("-") && tok.length > 1) {
            neg = true;
            tok = tok.slice(1);
        }
        let hit = false;
        if (tok === "is:flagged") {
            hit = !!reminder.flagged;
        } else if (tok === "is:scheduled") {
            hit = reminder.due !== null;
        } else if (tok === "is:completed") {
            hit = reminder.completed !== 0;
        } else if (tok === "priority:high") {
            hit = reminder.priority >= 1 && reminder.priority <= 4;
        } else if (tok === "priority:medium") {
            hit = reminder.priority === 5;
        } else if (tok === "priority:low") {
            hit = reminder.priority >= 6 && reminder.priority <= 9;
        } else if (tok.startsWith("list:")) {
            hit = lname.includes(tok.slice(5));
        } else {
            hit = where.includes(tok);
        }
        if (neg ? hit : !hit)
            return false;
    }
    return true;
}

// Rows as a list has them: each reminder with its subtasks under it (and
// what is under those: one level), the rest in `sort`'s order and the
// subtasks in it among themselves. A subtask whose parent isn't among
// the rows stands by itself. `folded`: the keys of those whose subtasks
// are put away.
function nested(rows, sort, folded) {
    const by = compare(sort);
    const here = Object.create(null);
    for (const each of rows)
        here[each.uid] = each;
    const tops = [], under = Object.create(null);
    for (const each of rows) {
        const over = topOf(each, here, "parentUid");
        if (over === each)
            tops.push(each);
        else
            (under[over.uid] = under[over.uid] ?? []).push(each);
    }
    const out = [];
    for (const each of tops.sort(by)) {
        const kids = (under[each.uid] ?? []).sort(by);
        each.kids = kids.length;
        each.folded = kids.length > 0 && folded.includes(each.key);
        out.push(each);
        if (each.folded)
            continue;
        for (const kid of kids) {
            kid.parent = each.uid;
            kid.depth = 1;
            out.push(kid);
        }
    }
    return out;
}

// The topmost of those a reminder is under, among `here` (by uid);
// itself when it is under none there.
function topOf(each, here, field) {
    let at = each;
    for (let steps = 0; steps < 16; ++steps) {
        const over = at[field] === "" || at[field] === at.uid ? undefined : here[at[field]];
        if (over === undefined)
            break;
        at = over;
    }
    return at;
}

// What a view lists: [{ key, title, color, rows }], a heading with no
// title standing for none. `view` is a smart list's key, "list:" and a
// list's id, "tag:" and a tag, or "tags" (whatever has one). A row is the
// reminder as the list shows it: { key, list, uid, title, notes, due,
// flagged, priority, completed, late, color, note, info, tags } (the
// lines under its title: its notes' first, and where and when: red when
// `late`, with its tags after). In a list and in All a subtask stands
// under its parent: { parent (its uid), depth: 1 }, and the parent says
// how many it has (kids) and whether they are put away (folded).
// `options`: sort (manual, due, created, priority, title), showCompleted,
// groupByTime (Today's Morning, Afternoon, Tonight), query (a search:
// every list, under its name), keep (keys shown though completed: just
// ticked, on their way out), folded (keys), hour24, shortDate.
export function sections(lists, view, now, options) {
    const opts = options ?? {};
    const keep = opts.keep ?? [];
    const folded = opts.folded ?? [];
    const words = tokenizeQuery(opts.query ?? "");
    const searching = words.length > 0;
    const inList = view.startsWith("list:") ? view.slice(5) : "";
    const inGroup = view.startsWith("group:") ? view.slice(6) : "";
    const inCustomSmartId = view.startsWith("smart:") ? view.slice(6) : "";
    const customSmartList = inCustomSmartId !== ""
        ? (opts.customSmartLists ?? []).find(s => s && s.id === inCustomSmartId) ?? null
        : null;
    const tagged = !searching && isTagView(view);
    const smartView = searching || inList !== "" || inGroup !== "" || inCustomSmartId !== "" ? "all" : view;
    const today = dayOf(now);
    const smartTag = parseTagView(smartView);
    const dayCache = Object.create(null);
    const timeCache = Object.create(null);
    const h24 = !!opts.hour24;
    const shortDateFn = opts.shortDate;
    const dueSep = localeCode().startsWith("ar") ? "، " : ", ";
    const cachedDayText = (day) => {
        const hit = dayCache[day];
        if (hit !== undefined)
            return hit;
        const val = dayText(day, now, shortDateFn);
        dayCache[day] = val;
        return val;
    };
    const cachedDueText = (due) => {
        if (!due || typeof due.date !== "string" || due.date === "")
            return "";
        const d = cachedDayText(due.date);
        if (!due.time)
            return d;
        let t = timeCache[due.time];
        if (t === undefined) {
            t = localeTime(due.time, h24);
            timeCache[due.time] = t;
        }
        return d + dueSep + t;
    };
    const fastLate = (reminder) => {
        const due = reminder.due;
        if (due === null || reminder.completed !== 0)
            return false;
        if (due.date < today)
            return true;
        if (due.date > today || due.time === "")
            return false;
        return dueMoment(due) < now;
    };
    const fastBelongs = (reminder) => {
        if (smartTag.isTag) {
            if (smartTag.all)
                return reminder.tags.length > 0;
            if (smartTag.tags.length === 0)
                return false;
            return smartTag.mode === "any"
                ? smartTag.tags.some(t => hasTag(reminder, t))
                : smartTag.tags.every(t => hasTag(reminder, t));
        }
        switch (smartView) {
        case "today": return reminder.due !== null && reminder.due.date <= today;
        case "scheduled": return reminder.due !== null;
        case "flagged": return reminder.flagged;
        default: return true;
        }
    };
    let at = 0;

    const row = (list, reminder) => {
        const first = reminder.notes === "" ? undefined : reminder.notes.split("\n").find(line => line.trim() !== "");
        // Elsewhere than in its own list a reminder says which it is in.
        const where = inList === "" && smartView !== "all" && !tagged ? list.name : "";
        const round = reminder.due === null || reminder.repeat === "none" ? "" : ", ↻ " + repeatName(reminder.repeat, reminder.rule);
        const when = reminder.due === null ? "" : cachedDueText(reminder.due) + round;
        const dueKey = reminder.due === null ? "\uffff" : reminder.due.date + " " + (reminder.due.time || "00:00");
        return {
            key: keyOf(list, reminder), list: list.id, uid: reminder.uid, title: reminder.title, notes: reminder.notes, due: reminder.due, dueKey: dueKey,
            url: reminder.url ?? "", urlLabel: reminder.url ? urlHost(reminder.url) : "",
            flagged: reminder.flagged, priority: reminder.priority, completed: reminder.completed !== 0, done: reminder.completed,
            created: reminder.created, late: fastLate(reminder), color: list.color,
            note: first === undefined ? "" : first.trim(), info: where !== "" && when !== "" ? where + " – " + when : where + when, at: at++,
            tags: reminder.tags.length === 0 ? "" : tagText(reminder.tags), parentUid: reminder.parent, parent: "", section: reminder.section ?? "", depth: 0, kids: 0, folded: false,
        };
    };

    const rows = [];
    const perList = [];
    for (const list of sorted(lists)) {
        if (inList !== "" && !searching && list.id !== inList)
            continue;
        if (inGroup !== "" && !searching && (list.group ?? "") !== inGroup)
            continue;
        const mine = [];
        for (const reminder of list.reminders) {
            const done = reminder.completed !== 0;
            if (smartView === "completed") {
                if (!done)
                    continue;
            } else {
                if (done && !opts.showCompleted && (keep.length === 0 || !keep.includes(keyOf(list, reminder))))
                    continue;
                if (!fastBelongs(reminder))
                    continue;
                if (inCustomSmartId !== "" && !searching && !matchesCustomSmartList(reminder, customSmartList, now))
                    continue;
            }
            if (searching && !matches(reminder, words, list.name))
                continue;
            mine.push(row(list, reminder));
        }
        perList.push({ list: list, rows: mine });
        for (const each of mine)
            rows.push(each);
    }
    const section = (key, title, list, color) => ({ key: key, title: title, color: color ?? "", rows: list });
    const byDue = compare("due");

    if (searching || tagged)
        return perList.filter(each => each.rows.length > 0).map(each => section("list:" + each.list.id, each.list.name, each.rows.sort(compare(opts.sort)), each.list.color));
    if (inCustomSmartId !== "")
        return [section("", "", rows.sort(compare(opts.sort)))];
    if (inList !== "") {
        const activeList = perList.length > 0 ? perList[0].list : null;
        const userSecs = activeList && Array.isArray(activeList.sections) ? activeList.sections : [];
        if (userSecs.length === 0)
            return [section("", "", nested(rows, opts.sort, folded))];
        const validIds = new Set(userSecs.map(s => s.id));
        const byUid = Object.create(null);
        for (const r of rows)
            byUid[r.uid] = r;
        const unsec = [];
        const bySec = Object.create(null);
        for (const s of userSecs)
            bySec[s.id] = [];
        for (const r of rows) {
            const top = topOf(r, byUid, "parentUid");
            const sid = top.section && validIds.has(top.section) ? top.section : "";
            if (sid === "")
                unsec.push(r);
            else
                bySec[sid].push(r);
        }
        const collapsedSecs = opts.collapsedSections ?? [];
        const out = [];
        if (unsec.length > 0)
            out.push(section("", "", nested(unsec, opts.sort, folded)));
        for (const s of userSecs) {
            const secRows = nested(bySec[s.id], opts.sort, folded);
            const secKey = activeList.id + "/" + s.id;
            const collapsed = collapsedSecs.includes(secKey);
            out.push({
                key: "sec:" + s.id,
                sectionId: s.id,
                title: s.name,
                color: "",
                collapsible: true,
                collapsed: collapsed,
                count: secRows.length,
                rows: collapsed ? [] : secRows,
            });
        }
        return out;
    }

    switch (smartView) {
    case "today": {
        rows.sort(byDue);
        if (!opts.groupByTime)
            return [section("", "", rows)];
        // Over the three: what is past its day, and today's with no time.
        const slot = (each) => each.due.date < today || each.due.time === "" ? "" : each.due.time < "12:00" ? "morning" : each.due.time < "17:00" ? "afternoon" : "tonight";
        const made = [section("", "", rows.filter(each => slot(each) === ""))];
        for (const [key, title] of [["morning", "Morning"], ["afternoon", "Afternoon"], ["tonight", "Tonight"]])
            made.push(section(key, title, rows.filter(each => slot(each) === key)));
        return made[0].rows.length === 0 ? made.slice(1) : made;
    }
    case "scheduled": {
        rows.sort(byDue);
        // A heading for each day through the coming week (and each day
        // gone by), then for each month.
        const made = [];
        for (const each of rows) {
            const far = daysBetween(today, each.due.date) >= 7;
            const key = far ? each.due.date.slice(0, 7) : each.due.date;
            if (made.length === 0 || made[made.length - 1].key !== key)
                made.push(section(key, far ? monthHeading(each.due.date, now) : dayHeading(each.due.date, now), []));
            made[made.length - 1].rows.push(each);
        }
        if (!made.some(each => each.key === today)) {
            const after = made.findIndex(each => each.key > today);
            made.splice(after < 0 ? made.length : after, 0, section(today, "Today", []));
        }
        return made;
    }
    case "completed": {
        rows.sort((a, b) => b.done - a.done || a.at - b.at);
        const made = [];
        for (const each of rows) {
            const day = dayOf(each.done);
            const ago = daysBetween(day, today);
            const [year, month] = parts(day);
            const key = ago <= 0 ? "today" : ago <= 7 ? "week" : ago <= 30 ? "month" : day.slice(0, 7);
            const title = ago <= 0 ? "Today" : ago <= 7 ? "Previous 7 Days" : ago <= 30 ? "Previous 30 Days" : months[month - 1] + " " + year;
            if (made.length === 0 || made[made.length - 1].key !== key)
                made.push(section(key, title, []));
            made[made.length - 1].rows.push(each);
        }
        return made;
    }
    case "flagged":
        return [section("", "", rows.sort(compare(opts.sort)))];
    default:
        // All: every list under its name, in its color.
        return perList.map(each => section("list:" + each.list.id, each.list.name, nested(each.rows, opts.sort, folded), each.list.color));
    }
}

// ---- what falls due (the watch's: watch.mjs) ----

// When a reminder is told of: at its time; one for a day, at `dayTime`
// that day ("09:00"; none: never). 0 for never.
export function alertMoment(due, dayTime) {
    if (due.time !== "")
        return dueMoment(due);
    return dayTime === "" ? 0 : dueMoment({ date: due.date, time: dayTime });
}

// What fell due after one moment and up to another, earliest first:
// [{ key, list, title, notes, at }]. Not what is done.
export function fallingDue(lists, after, until, dayTime) {
    const found = [];
    for (const list of lists) {
        for (const reminder of list.reminders) {
            if (reminder.due === null || reminder.completed !== 0)
                continue;
            const at = alertMoment(reminder.due, dayTime);
            const offset = earlyOffsetMs(reminder.early);
            if (offset > 0) {
                const earlyAt = at - offset;
                if (earlyAt > after && earlyAt <= until)
                    found.push({ key: keyOf(list, reminder), list: list.name, title: reminder.title, notes: reminder.notes, at: earlyAt, early: true, earlyLabel: earlyLabel(reminder.early) });
            }
            if (at > after && at <= until)
                found.push({ key: keyOf(list, reminder), list: list.name, title: reminder.title, notes: reminder.notes, at: at, early: false });
        }
    }
    return found.sort((a, b) => a.at - b.at);
}

// The next moment after `now` that something falls due (or triggers an early reminder); 0 for none.
export function nextDue(lists, now, dayTime) {
    let next = 0;
    for (const list of lists) {
        for (const reminder of list.reminders) {
            if (reminder.due === null || reminder.completed !== 0)
                continue;
            const at = alertMoment(reminder.due, dayTime);
            const offset = earlyOffsetMs(reminder.early);
            if (offset > 0) {
                const earlyAt = at - offset;
                if (earlyAt > now && (next === 0 || earlyAt < next))
                    next = earlyAt;
            }
            if (at > now && (next === 0 || at < next))
                next = at;
        }
    }
    return next;
}

// ---- changes (to the lists given; the window writes them) ----

export function touch(reminder, now) {
    reminder.modified = now;
}

export function setCompleted(reminder, done, now) {
    reminder.completed = done ? now : 0;
    if (done)
        reminder.status = "";
    touch(reminder, now);
}

// A reminder ticked: done, and with it what is under it. One that
// repeats stays, due the next time round, leaves a done copy of
// itself behind (given back) with any completed subtasks archived under
// that copy, and resets its own subtasks to incomplete for the next cycle.
export function complete(list, reminder, now) {
    const next = reminder.completed === 0 ? dueAgain(reminder.due, reminder.repeat, now, reminder.rule) : null;
    if (next === null) {
        setCompleted(reminder, true, now);
        for (const each of subtasks(list, reminder.uid)) {
            if (each.completed === 0)
                setCompleted(each, true, now);
        }
        return null;
    }
    const copy = Object.assign({}, reminder, { uid: uid(now), repeat: "none", rule: "", tags: reminder.tags.slice(), extra: reminder.extra.slice(), parts: reminder.parts.slice() });
    setCompleted(copy, true, now);
    insert(list, copy, reminder.uid);
    let afterUid = copy.uid;
    for (const kid of subtasks(list, reminder.uid)) {
        if (kid.completed !== 0) {
            const kidCopy = Object.assign({}, kid, { uid: uid(now), parent: copy.uid, repeat: "none", rule: "", tags: kid.tags.slice(), extra: kid.extra.slice(), parts: kid.parts.slice() });
            insert(list, kidCopy, afterUid);
            afterUid = kidCopy.uid;
            setCompleted(kid, false, now);
        }
    }
    reminder.due = next;
    touch(reminder, now);
    return copy;
}

// A reminder put into a list: after the one with `afterUid`, or last.
export function insert(list, reminder, afterUid) {
    const after = afterUid === undefined || afterUid === "" ? -1 : list.reminders.findIndex(each => each.uid === afterUid);
    if (after < 0)
        list.reminders.push(reminder);
    else
        list.reminders.splice(after + 1, 0, reminder);
}

export function remove(list, uid) {
    const index = list.reminders.findIndex(each => each.uid === uid);
    return index < 0 ? null : list.reminders.splice(index, 1)[0];
}

// ---- subtasks and order ----

// What is under a reminder (and under those), in the list's order.
export function subtasks(list, uid) {
    const under = Object.create(null);
    under[uid] = true;
    for (let grew = true; grew;) {
        grew = false;
        for (const each of list.reminders) {
            if (!under[each.uid] && each.parent !== "" && under[each.parent] === true) {
                under[each.uid] = true;
                grew = true;
            }
        }
    }
    return list.reminders.filter(each => each.uid !== uid && under[each.uid] === true);
}

// A reminder gone with what is under it. Says how many went.
export function removeWith(list, uid) {
    const going = subtasks(list, uid).map(each => each.uid).concat([uid]);
    const before = list.reminders.length;
    list.reminders = list.reminders.filter(each => !going.includes(each.uid));
    return before - list.reminders.length;
}

// A list's reminders put in the order they are shown: each followed by
// what is under it.
export function arrange(list) {
    const here = Object.create(null);
    for (const each of list.reminders)
        here[each.uid] = each;
    const tops = [], under = Object.create(null);
    for (const each of list.reminders) {
        const over = topOf(each, here, "parent");
        if (over === each)
            tops.push(each);
        else
            (under[over.uid] = under[over.uid] ?? []).push(each);
    }
    const out = [];
    for (const each of tops) {
        out.push(each);
        for (const kid of under[each.uid] ?? [])
            out.push(kid);
    }
    list.reminders = out;
}

// Whether the reminder at a place of an arranged list is under another.
function isUnder(list, index) {
    const each = list.reminders[index];
    return each.parent !== "" && each.parent !== each.uid && list.reminders.some(other => other.uid === each.parent);
}

// Reminders put elsewhere, each with what is under it: into the list
// `to.list`, under the reminder `to.parent` (none: under none) and before
// the reminder `to.before` (none: last, or last of those under the
// parent). Says the ids of the lists it changed; none where it can't be
// (a reminder under itself).
export function place(lists, keys, to, now) {
    const target = lists.find(each => each.id === to.list);
    if (target === undefined)
        return [];
    // What goes, in the order shown: `lead` for those named (not one
    // whose parent goes too: it follows).
    const going = [], changed = [];
    for (const list of sorted(lists)) {
        const named = list.reminders.filter(each => keys.includes(keyOf(list, each)));
        if (named.length === 0)
            continue;
        arrange(list);
        const moves = Object.create(null);
        for (const each of named) {
            moves[each.uid] = moves[each.uid] ?? "lead";
            for (const kid of subtasks(list, each.uid))
                moves[kid.uid] = "follows";
        }
        for (const each of list.reminders) {
            if (moves[each.uid] !== undefined)
                going.push({ list: list, reminder: each, lead: moves[each.uid] === "lead" });
        }
        changed.push(list.id);
    }
    if (going.length === 0)
        return [];
    // One level: under a subtask is under its parent.
    let parent = to.parent ?? "";
    if (parent !== "") {
        const here = Object.create(null);
        for (const each of target.reminders)
            here[each.uid] = each;
        if (here[parent] === undefined)
            return [];
        parent = topOf(here[parent], here, "parent").uid;
        if (going.some(each => each.list === target && each.reminder.uid === parent))
            return [];
    }
    for (const each of going)
        each.list.reminders = each.list.reminders.filter(other => other !== each.reminder);
    arrange(target);
    let index = (to.before ?? "") === "" ? -1 : target.reminders.findIndex(each => each.uid === to.before);
    if (index < 0 && parent !== "") {
        index = target.reminders.findIndex(each => each.uid === parent) + 1;
        while (index < target.reminders.length && isUnder(target, index))
            ++index;
    }
    if (index < 0)
        index = target.reminders.length;
    for (const each of going) {
        if (each.lead || parent !== "") {
            if (each.reminder.parent !== parent || each.list !== target)
                touch(each.reminder, now);
            each.reminder.parent = parent;
        }
        if (each.list !== target) {
            each.reminder.section = to.section ?? "";
        } else if (to.section !== undefined && each.reminder.section !== to.section) {
            each.reminder.section = to.section;
            touch(each.reminder, now);
        }
    }
    target.reminders.splice(index, 0, ...going.map(each => each.reminder));
    if (!changed.includes(target.id))
        changed.push(target.id);
    return changed;
}

// A subtask taken out from under its parent: it stands after the parent
// and what is left under it. False where it was under none.
export function outdent(list, uid, now) {
    arrange(list);
    const index = list.reminders.findIndex(each => each.uid === uid);
    if (index < 0 || !isUnder(list, index))
        return false;
    const [reminder] = list.reminders.splice(index, 1);
    let end = index;
    while (end < list.reminders.length && isUnder(list, end) && list.reminders[end].parent !== uid)
        ++end;
    reminder.parent = "";
    touch(reminder, now);
    list.reminders.splice(end, 0, reminder);
    return true;
}

// A tag taken off every reminder that has it. Says the lists changed.
export function dropTag(lists, name, now) {
    const changed = [];
    for (const list of lists) {
        for (const reminder of list.reminders) {
            if (!hasTag(reminder, name))
                continue;
            reminder.tags = reminder.tags.filter(each => each.toLowerCase() !== name.toLowerCase());
            touch(reminder, now);
            if (!changed.includes(list.id))
                changed.push(list.id);
        }
    }
    return changed;
}

// Renames a tag across every list, merging case-insensitively with any existing
// tag of the new name. Says the lists changed.
export function renameTag(lists, oldName, newName, now) {
    const cleaned = cleanTags([String(newName ?? "").replace(/^#+/, "")]);
    if (cleaned.length === 0)
        return [];
    const target = cleaned[0];
    const changed = [];
    for (const list of lists) {
        for (const reminder of list.reminders) {
            if (!hasTag(reminder, oldName))
                continue;
            reminder.tags = cleanTags(reminder.tags.map(each =>
                each.toLowerCase() === oldName.toLowerCase() ? target : each
            ));
            touch(reminder, now);
            if (!changed.includes(list.id))
                changed.push(list.id);
        }
    }
    return changed;
}

// What a new reminder made in a view starts with: Today's and
// Scheduled's are due today, Flagged's flagged, a tag's has the tag.
export function startFor(view, now) {
    if (view === "today" || view === "scheduled")
        return { due: { date: dayOf(now), time: "" } };
    if (view === "flagged")
        return { flagged: true };
    const tv = parseTagView(view);
    if (tv.isTag && tv.tags.length > 0)
        return { tags: tv.tags.slice() };
    return {};
}

// Build a serializable print model for App.makePrintPdf(model, target, paper).
export function buildPrintModel(title, color, parts) {
    return {
        title: title || "Reminders",
        color: color || blue,
        sections: (parts ?? []).map(part => ({
            heading: part.title || "",
            color: part.color || "",
            items: (part.rows ?? []).map(row => ({
                title: row.title || "",
                note: row.note || "",
                info: row.info || "",
                tags: row.tags || "",
                completed: !!row.completed,
                flagged: !!row.flagged,
                late: !!row.late,
                priority: row.priority || 0,
                depth: row.depth || 0,
                color: row.color || blue,
            })),
        })),
    };
}

// Every reminder past its day or time, put on today (its time kept).
// Says how many.
export function overdueToToday(lists, now) {
    let moved = 0;
    for (const list of lists) {
        for (const reminder of list.reminders) {
            if (late(reminder, now) && reminder.due.date < dayOf(now)) {
                reminder.due = { date: dayOf(now), time: reminder.due.time };
                touch(reminder, now);
                ++moved;
            }
        }
    }
    return moved;
}

// ---- list groups (folders of lists) ----

export function parseGroups(json) {
    if (!json || typeof json !== "string")
        return [];
    try {
        const parsed = JSON.parse(json);
        if (!Array.isArray(parsed))
            return [];
        return parsed
            .filter(g => g && typeof g.id === "string" && g.id.trim() !== "" && typeof g.name === "string")
            .map(g => ({ id: g.id.trim(), name: g.name.trim() || "New Group" }));
    } catch (_) {
        return [];
    }
}

export function saveGroups(groups) {
    return JSON.stringify((groups ?? []).map(g => ({ id: g.id, name: g.name })));
}

export function addGroup(groups, name) {
    const list = Array.isArray(groups) ? groups.slice() : [];
    const label = String(name ?? "").trim() || "New Group";
    const taken = list.map(g => g.id);
    const id = "grp-" + Days.fileId(label, taken.map(t => t.replace(/^grp-/, "")), "group");
    list.push({ id, name: label });
    return { groups: list, id };
}

export function renameGroup(groups, id, name) {
    const wanted = String(name ?? "").trim();
    if (!wanted)
        return groups ?? [];
    return (groups ?? []).map(g => g.id === id ? { id: g.id, name: wanted } : g);
}

export function removeGroup(groups, id) {
    return (groups ?? []).filter(g => g.id !== id);
}

export function sidebarRows(lists, groups, collapsedGroups, listCounts) {
    const ordered = sorted(lists ?? []);
    const grps = Array.isArray(groups) ? groups : [];
    const collapsed = collapsedGroups ?? {};
    const countsMap = listCounts ?? {};
    const validGroupIds = new Set(grps.map(g => g.id));
    const rows = [];

    for (const g of grps) {
        const members = ordered.filter(l => (l.group ?? "") === g.id);
        let total = 0;
        for (const m of members)
            total += countsMap[m.id] ?? m.reminders.filter(r => r.completed === 0).length;
        const isCollapsed = !!collapsed[g.id];
        rows.push({ kind: "group", id: g.id, name: g.name, count: total, collapsed: isCollapsed, memberCount: members.length });
        if (!isCollapsed) {
            for (const m of members)
                rows.push({ kind: "list", id: m.id, name: m.name, color: m.color, group: g.id, indented: true, list: m });
        }
    }
    for (const l of ordered) {
        if (!l.group || !validGroupIds.has(l.group))
            rows.push({ kind: "list", id: l.id, name: l.name, color: l.color, group: "", indented: false, list: l });
    }
    return rows;
}

// ---- rich copy & paste ----

function formatSingleReminder(item, indent) {
    const out = [];
    const prefix = indent > 0 ? "  ".repeat(indent) + "- " : "";
    const doneMark = item.completed ? "[x] " : "";
    const pName = priorityName(item.priority || 0);
    const bangs = pName === "high" ? "!!! " : pName === "medium" ? "!! " : pName === "low" ? "! " : "";
    let line = prefix + doneMark + bangs + String(item.title ?? "").trim();
    const clean = cleanTags(item.tags ?? []);
    if (clean.length > 0)
        line += " " + clean.map(t => "#" + t).join(" ");
    if (item.flagged)
        line += " [flagged]";
    if (item.due && item.due.date)
        line += " (due: " + item.due.date + (item.due.time ? " " + item.due.time : "") + ")";
    out.push(line);
    const metaPad = "  ".repeat(indent + 1);
    const urlStr = String(item.url ?? "").trim();
    if (urlStr !== "")
        out.push(metaPad + "url: " + urlStr);
    const noteStr = String(item.notes ?? "").trim();
    if (noteStr !== "")
        out.push(metaPad + "notes: " + noteStr.replace(/\r\n|\n|\r/g, "\\n"));
    return out;
}

// Format copied reminders (with their subtasks, notes, URL, priority, flag,
// tags, and due date) into clean, readable, round-trippable plain text.
// `entries` is an array of { reminder, subtasks?: reminder[] }.
export function formatCopiedReminders(entries) {
    const lines = [];
    for (const entry of (entries ?? [])) {
        const item = entry.reminder ?? entry;
        if (!item || !String(item.title ?? "").trim())
            continue;
        lines.push(...formatSingleReminder(item, 0));
        const kids = Array.isArray(entry.subtasks) ? entry.subtasks : [];
        for (const kid of kids) {
            if (!kid || !String(kid.title ?? "").trim())
                continue;
            lines.push(...formatSingleReminder(kid, 1));
        }
    }
    return lines.join("\n");
}

function parseReminderLine(raw, now) {
    let text = raw.replace(/^\s*(?:[-*•]\s+)?/, "");
    let completed = false;
    const cb = text.match(/^\[([ xX]?)\]\s+(.*)$/);
    if (cb) {
        completed = cb[1].toLowerCase() === "x";
        text = cb[2];
    }
    let priority = 0;
    const pm = text.match(/^(!{1,3})\s+(.*)$/);
    if (pm) {
        priority = pm[1].length >= 3 ? 1 : pm[1].length === 2 ? 5 : 9;
        text = pm[2];
    }
    let due = null;
    const dm = text.match(/\s*\(due:\s*(\d{4}-\d{2}-\d{2})(?:\s+(\d{2}:\d{2}))?\)\s*$/i);
    if (dm) {
        due = { date: dm[1], time: dm[2] ?? "" };
        text = text.slice(0, dm.index).trimEnd();
    }
    let flagged = false;
    const fm = text.match(/\s*\[flagged\]\s*$/i);
    if (fm) {
        flagged = true;
        text = text.slice(0, fm.index).trimEnd();
    }
    const typed = takeTags(text);
    const dated = due === null && now !== undefined ? takeDate(typed.title, now) : { title: typed.title, due: null };
    return {
        title: dated.title.trim(),
        notes: "",
        url: "",
        due: due ?? dated.due,
        repeat: due === null && dated.repeat ? dated.repeat : "none",
        rule: due === null && dated.rule ? dated.rule : "",
        flagged,
        priority,
        tags: cleanTags(typed.tags),
        completed,
        subtasks: [],
    };
}

// Parse plain text or rich copied reminders back into structured items
// (preserving notes, URL, due date, priority, flagged, tags, and subtasks).
export function parsePastedReminders(text, now) {
    const rawLines = String(text ?? "").split(/\r\n|\n|\r/);
    const out = [];
    let lastTop = null;
    let lastTarget = null;
    let total = 0;
    for (const raw of rawLines) {
        if (!raw.trim())
            continue;
        const indentMatch = raw.match(/^(\s*)/);
        const indent = indentMatch ? indentMatch[1].replace(/\t/g, "  ").length : 0;
        const trimmed = raw.trim();
        if (indent >= 2 && lastTarget !== null) {
            if (/^url:\s+/i.test(trimmed)) {
                lastTarget.url = trimmed.replace(/^url:\s+/i, "").trim();
                continue;
            }
            if (/^notes:\s+/i.test(trimmed)) {
                const n = trimmed.replace(/^notes:\s+/i, "").replace(/\\n/g, "\n");
                lastTarget.notes = lastTarget.notes ? lastTarget.notes + "\n" + n : n;
                continue;
            }
        }
        if (total >= 500)
            break;
        const parsed = parseReminderLine(trimmed, now);
        if (!parsed.title)
            continue;
        if (indent >= 2 && lastTop !== null) {
            lastTop.subtasks.push(parsed);
            lastTarget = parsed;
        } else {
            out.push(parsed);
            lastTop = parsed;
            lastTarget = parsed;
        }
        ++total;
    }
    return out;
}

// Parse an external .ics VTODO file into a fresh Reminders list ready to add
// to the store (generating a unique list id and preserving subtasks, sections,
// repeats, tags, and early reminders). Returns null if the file has no VTODOs.
export function importIcsList(text, fallbackName, existingIds, nextOrder, now) {
    if (!text || typeof text !== "string")
        return null;
    if (text.indexOf("BEGIN:VCALENDAR") < 0 || text.indexOf("END:VCALENDAR") < 0)
        return null;
    const probe = parseList(text, "__import__", now);
    if (!probe || probe.reminders.length === 0)
        return null;
    const cleanFallback = String(fallbackName ?? "").trim() || "Imported";
    const name = (probe.name && probe.name !== "__import__") ? probe.name : cleanFallback;
    const id = listId(name, existingIds ?? []);
    const made = parseList(text, id, now);
    made.name = name;
    made.order = nextOrder ?? 0;
    made.group = "";
    return made;
}

// ---- custom smart lists ----

export function parseSmartLists(json) {
    if (!json || typeof json !== "string")
        return [];
    try {
        const parsed = JSON.parse(json);
        if (!Array.isArray(parsed))
            return [];
        return parsed
            .filter(s => s && typeof s.id === "string" && s.id.trim() !== "" && typeof s.name === "string")
            .map(s => ({
                id: s.id.trim(),
                name: s.name.trim() || "Smart List",
                color: typeof s.color === "string" && s.color !== "" ? s.color : blue,
                matchMode: s.matchMode === "any" ? "any" : "all",
                tags: cleanTags(Array.isArray(s.tags) ? s.tags : readTags(s.tags ?? "")),
                dateFilter: ["any", "today", "scheduled", "overdue", "noDate"].includes(s.dateFilter) ? s.dateFilter : "any",
                priority: ["any", "high", "medium", "low", "none"].includes(s.priority) ? s.priority : "any",
                flaggedOnly: Boolean(s.flaggedOnly),
                text: String(s.text ?? "").trim(),
            }));
    } catch (_) {
        return [];
    }
}

export function saveSmartLists(items) {
    return JSON.stringify((items ?? []).map(s => ({
        id: s.id,
        name: s.name,
        color: s.color || blue,
        matchMode: s.matchMode === "any" ? "any" : "all",
        tags: cleanTags(Array.isArray(s.tags) ? s.tags : readTags(s.tags ?? "")),
        dateFilter: s.dateFilter || "any",
        priority: s.priority || "any",
        flaggedOnly: Boolean(s.flaggedOnly),
        text: String(s.text ?? "").trim(),
    })));
}

export function matchesCustomSmartList(reminder, smartDef, now) {
    if (!reminder || !smartDef)
        return false;
    const checks = [];
    const wantedTags = cleanTags(Array.isArray(smartDef.tags) ? smartDef.tags : readTags(smartDef.tags ?? ""));
    if (wantedTags.length > 0) {
        checks.push(smartDef.matchMode === "any"
            ? wantedTags.some(t => hasTag(reminder, t))
            : wantedTags.every(t => hasTag(reminder, t)));
    }
    const df = smartDef.dateFilter || "any";
    if (df !== "any") {
        const today = dayOf(now ?? Date.now());
        if (df === "today") checks.push(reminder.due !== null && reminder.due.date <= today);
        else if (df === "scheduled") checks.push(reminder.due !== null);
        else if (df === "overdue") checks.push(late(reminder, now ?? Date.now()));
        else if (df === "noDate") checks.push(reminder.due === null);
    }
    const pr = smartDef.priority || "any";
    if (pr !== "any")
        checks.push(priorityName(reminder.priority || 0) === pr);
    if (smartDef.flaggedOnly)
        checks.push(Boolean(reminder.flagged));
    const txt = String(smartDef.text ?? "").trim().toLowerCase();
    if (txt !== "") {
        const hay = (String(reminder.title ?? "") + " " + String(reminder.notes ?? "")).toLowerCase();
        checks.push(hay.indexOf(txt) >= 0);
    }
    if (checks.length === 0)
        return true;
    return smartDef.matchMode === "any" ? checks.some(Boolean) : checks.every(Boolean);
}

export function countCustomSmartList(lists, smartDef, now) {
    if (!smartDef)
        return 0;
    let total = 0;
    for (const list of (lists ?? [])) {
        for (const r of (list.reminders ?? [])) {
            if (r.completed === 0 && matchesCustomSmartList(r, smartDef, now))
                total += 1;
        }
    }
    return total;
}

// Surgical single-list undo/redo diff: applies ONLY the delta between
// `afterText` and `beforeText` onto the live `curText` on disk so reminders
// added externally (by Calendar or iCloud sync) survive Undo/Redo intact.
// Returns `{ status: "conflict" }` if the exact changed reminder or metadata
// was ALSO modified externally (leaving the external edit untouched).
export function listApplyDiff(curText, listId, beforeText, afterText, stamp) {
    const hasCur = curText !== null && curText !== undefined;
    const hasBefore = beforeText !== null && beforeText !== undefined;
    const hasAfter = afterText !== null && afterText !== undefined;

    if (!hasBefore && hasAfter) {
        if (!hasCur)
            return { status: "conflict" };
        if (curText !== afterText)
            return { status: "conflict" };
        return { status: "ok", text: null };
    }
    if (hasBefore && !hasAfter) {
        if (hasCur)
            return { status: "conflict" };
        return { status: "ok", text: beforeText };
    }
    if (!hasBefore && !hasAfter)
        return { status: "conflict" };
    if (!hasCur)
        return { status: "conflict" };
    if (beforeText === afterText)
        return { status: "conflict" };
    if (curText === afterText)
        return { status: "ok", text: beforeText };

    const ts = stamp ?? Date.now();
    const beforeList = parseList(beforeText, listId, ts);
    const afterList = parseList(afterText, listId, ts);
    const curList = parseList(curText, listId, ts);

    const groupMap = (list) => {
        const byUid = new Map();
        const sig = new Map();
        const uids = [];
        for (const r of (list.reminders || [])) {
            const u = String(r.uid || "");
            byUid.set(u, r);
            sig.set(u, Cal.write([written(r)]));
            uids.push(u);
        }
        return { byUid, sig, uids };
    };

    const bG = groupMap(beforeList);
    const aG = groupMap(afterList);
    const cG = groupMap(curList);

    const allDeltaUids = new Set();
    for (const u of bG.uids) allDeltaUids.add(u);
    for (const u of aG.uids) allDeltaUids.add(u);

    const changedUids = [];
    for (const u of allDeltaUids) {
        if ((bG.sig.get(u) ?? null) !== (aG.sig.get(u) ?? null))
            changedUids.push(u);
    }

    for (const u of changedUids) {
        if ((cG.sig.get(u) ?? null) !== (aG.sig.get(u) ?? null))
            return { status: "conflict" };
    }

    // Check relative order of reminders present in BOTH before and after.
    const commonSet = new Set(bG.uids.filter(u => aG.byUid.has(u)));
    const beforeCommon = bG.uids.filter(u => commonSet.has(u));
    const afterCommon = aG.uids.filter(u => commonSet.has(u));
    const orderChanged = beforeCommon.length === afterCommon.length
        && beforeCommon.some((u, idx) => afterCommon[idx] !== u);
    if (orderChanged) {
        const curCommon = cG.uids.filter(u => commonSet.has(u));
        if (curCommon.length !== afterCommon.length || curCommon.some((u, idx) => afterCommon[idx] !== u))
            return { status: "conflict" };
    }

    const metaFields = ["name", "color", "order", "group", "listType"];
    for (const f of metaFields) {
        if (beforeList[f] !== afterList[f]) {
            if (curList[f] !== afterList[f])
                return { status: "conflict" };
            curList[f] = beforeList[f];
        }
    }

    // Sections (X-AMBROSIA-SECTIONS)
    const secSig = (list) => JSON.stringify(list.sections || []);
    if (secSig(beforeList) !== secSig(afterList)) {
        if (secSig(curList) !== secSig(afterList))
            return { status: "conflict" };
        curList.sections = (beforeList.sections || []).map(s => ({ id: s.id, name: s.name }));
    }

    // Unknown calendar-level properties (extra) and non-VTODO components (others)
    const extraSig = (list) => Cal.write([Cal.component("VCALENDAR", list.extra || [], [])]);
    if (extraSig(beforeList) !== extraSig(afterList)) {
        if (extraSig(curList) !== extraSig(afterList))
            return { status: "conflict" };
        curList.extra = (beforeList.extra || []).slice();
    }
    const othersSig = (list) => Cal.write([Cal.component("VCALENDAR", [], list.others || [])]);
    if (othersSig(beforeList) !== othersSig(afterList)) {
        if (othersSig(curList) !== othersSig(afterList))
            return { status: "conflict" };
        curList.others = (beforeList.others || []).slice();
    }

    // Rebuild reminders preserving in-place edits, restoring reorders, and
    // reinserting deleted reminders at their original neighbor positions.
    const changedSet = new Set(changedUids);
    const kept = [];
    for (const r of (curList.reminders || [])) {
        const u = String(r.uid || "");
        if (!changedSet.has(u)) {
            kept.push(r);
        } else if (bG.byUid.has(u)) {
            // Modified in place: restore prior content at same slot.
            kept.push(bG.byUid.get(u));
        }
        // Else: added by the action (absent in before) -> omit.
    }

    if (orderChanged) {
        const slotIndices = [];
        const byUidKept = new Map();
        for (let i = 0; i < kept.length; ++i) {
            const u = String(kept[i].uid || "");
            if (commonSet.has(u)) {
                slotIndices.push(i);
                byUidKept.set(u, kept[i]);
            }
        }
        for (let i = 0; i < slotIndices.length; ++i)
            kept[slotIndices[i]] = byUidKept.get(beforeCommon[i]);
    }

    // Reinsert reminders deleted by the action (present in before, absent in after)
    // at their original anchor position in beforeList.reminders.
    const deletedInAction = bG.uids.filter(u => !aG.byUid.has(u));
    if (deletedInAction.length > 0) {
        for (const u of deletedInAction) {
            const bIdx = bG.uids.indexOf(u);
            let insertAt = -1;
            // Prefer right before the first surviving successor in beforeUids.
            for (let j = bIdx + 1; j < bG.uids.length; ++j) {
                const pos = kept.findIndex(r => String(r.uid || "") === bG.uids[j]);
                if (pos >= 0) {
                    insertAt = pos;
                    break;
                }
            }
            // Otherwise right after the nearest surviving predecessor in beforeUids.
            if (insertAt < 0) {
                for (let j = bIdx - 1; j >= 0; --j) {
                    const pos = kept.findIndex(r => String(r.uid || "") === bG.uids[j]);
                    if (pos >= 0) {
                        insertAt = pos + 1;
                        break;
                    }
                }
            }
            if (insertAt < 0)
                insertAt = bIdx === 0 ? 0 : kept.length;
            kept.splice(insertAt, 0, bG.byUid.get(u));
        }
    }

    curList.reminders = kept;
    const outText = writeList(curList);
    if (outText === curText)
        return { status: "conflict" };
    return { status: "ok", text: outText };
}
