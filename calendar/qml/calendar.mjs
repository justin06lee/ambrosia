// What Calendar knows: its calendars and the events in them, what a
// calendar's file says (an iCalendar file of VEVENTs, read and written
// through ../../kit/ical.mjs so that what another program put there
// stays), on which days an event that repeats falls, what a month, a week
// and a day show and where, and what is said of an event. The window
// (CalendarWindow.qml) keeps the calendars and calls these; the Store only
// reads and writes the files.
//
// A day is "2026-12-10" and a time "09:30", this computer's. An event
// that lasts whole days ends on its last day ({ date, time: "" }); one
// with times ends at a moment (a day and a time, perhaps the next day's).
// A time written in UTC or for a named zone is turned to here (the
// zones are the window's to give: useZones; with none, a named zone's
// time is taken as said there); a time made here is written for this
// computer's zone. An alert is so many minutes from when the event
// starts (before it: less than nothing; for whole days, from the first
// day's midnight), kept in the file as a VALARM. Reminders with a day
// show among the events (reminders.mjs reads their lists).

import * as Cal from "../../kit/ical.mjs";
import * as Days from "../../kit/days.mjs";
import * as Rem from "../../reminders/qml/reminders.mjs";

// What knows the named zones ({ here, offset(name, ms) }: ical.mjs).
export function useZones(source) {
    Cal.useZones(source);
}

// The colors a calendar can have, as a Mac names them and writes them.
export const colors = [
    { name: "Red", value: "#FF2968" },
    { name: "Orange", value: "#FF9500" },
    { name: "Yellow", value: "#FFCC00" },
    { name: "Green", value: "#63DA38" },
    { name: "Blue", value: "#1BADF8" },
    { name: "Purple", value: "#CC73E1" },
    { name: "Brown", value: "#A2845E" },
];
export const blue = "#1BADF8";

export const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
export const weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
const codes = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"];

let _cachedLocInit = false;
let _cachedLoc = null;
let _cachedCode = "";

function activeLocale(loc) {
    if (loc && typeof loc.monthName === "function")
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

// Localized month name (index 0..11; QML Qt.locale().monthName is 0-indexed).
export function localeMonth(index, shortForm, loc) {
    const i = ((Math.trunc(Number(index)) % 12) + 12) % 12;
    const l = activeLocale(loc);
    if (l) {
        const s = l.monthName(i, shortForm ? 1 : 0);
        if (s && s.length > 0)
            return s;
    }
    const en = months[i] || "";
    return shortForm ? en.slice(0, 3) : en;
}

// Localized weekday name (index 0=Sunday..6=Saturday; form: "long"|"short"|"narrow").
export function localeWeekday(index, form, loc) {
    const i = ((Math.trunc(Number(index)) % 7) + 7) % 7;
    const l = activeLocale(loc);
    if (l && typeof l.dayName === "function") {
        const fmt = form === "narrow" ? 2 : form === "short" ? 1 : 0;
        const s = l.dayName(i, fmt);
        if (s && s.length > 0)
            return s;
    }
    const en = weekdays[i] || "";
    return form === "narrow" ? en.slice(0, 1) : form === "short" ? en.slice(0, 3) : en;
}

const two = Days.two;
const parts = Days.parts;
export const dayOf = Days.dayOf;
export const timeOf = Days.timeOf;
export const addDays = Days.addDays;
export const daysBetween = Days.daysBetween;
export const weekdayOf = Days.weekdayOf;
export const timeText = Days.timeText;
export const uid = Days.uid;

// ---- days and times ----

export function minutes(time) {
    if (!time)
        return 0;
    const [hour, minute] = String(time).split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return 0;
    return hour * 60 + minute;
}

// A day and a time, so many minutes on (by the clock's face).
export function plus(point, by) {
    const total = minutes(point.time) + by;
    const days = Math.floor(total / 1440);
    const left = total - days * 1440;
    return { date: addDays(point.date, days), time: two(Math.floor(left / 60)) + ":" + two(left % 60) };
}

export function minutesBetween(from, to) {
    return daysBetween(from.date, to.date) * 1440 + minutes(to.time) - minutes(from.time);
}

function order(a, b) {
    if (a.date !== b.date)
        return a.date < b.date ? -1 : 1;
    return a.time < b.time ? -1 : a.time > b.time ? 1 : 0;
}

export function samePoint(a, b) {
    return a.date === b.date && a.time === b.time;
}

export function daysIn(year, month) {
    return new Date(year, month, 0).getDate();
}

function dayString(year, month, date) {
    return String(year).padStart(4, "0") + "-" + two(month) + "-" + two(date);
}

// The last day an event shows on: one that ends at a midnight ends the
// day before.
export function lastDay(span) {
    if (!span.allDay && span.end.time === "00:00" && span.end.date > span.start.date)
        return addDays(span.end.date, -1);
    return span.end.date;
}

// A week's number in its year. Where weeks start on a Monday, as ISO
// 8601 counts them (the first is the one with the year's first
// Thursday); elsewhere the week that holds January 1 is the first.
export function weekNumber(day, firstWeekday) {
    const first = weekOf(day, firstWeekday)[0];
    if (firstWeekday === 1) {
        const thursday = addDays(first, 3);
        return Math.floor(daysBetween(thursday.slice(0, 4) + "-01-01", thursday) / 7) + 1;
    }
    const year = addDays(first, 6).slice(0, 4);
    return Math.round(daysBetween(weekOf(year + "-01-01", firstWeekday)[0], first) / 7) + 1;
}

// The week a day is in, from the weekday weeks start on here (0 Sunday).
export function weekOf(day, firstWeekday) {
    const first = addDays(day, -((weekdayOf(day) - firstWeekday + 7) % 7));
    return [0, 1, 2, 3, 4, 5, 6].map(by => addDays(first, by));
}

// The days shown in Week view: 7 full days, or 5 work days (Mon–Fri) when
// Calendar Settings ▸ Days per week is 5.
export function weekDays(day, firstWeekday, daysPerWeek = 7) {
    const full = weekOf(day, firstWeekday);
    if (Number(daysPerWeek) === 5)
        return full.filter(each => { const w = weekdayOf(each); return w !== 0 && w !== 6; });
    return full;
}

// A month as six weeks, as a Mac shows any month.
export function monthWeeks(day, firstWeekday) {
    const [year, month] = parts(day);
    const first = weekOf(dayString(year, month, 1), firstWeekday)[0];
    return [0, 1, 2, 3, 4, 5].map(week => [0, 1, 2, 3, 4, 5, 6].map(by => addDays(first, week * 7 + by)));
}

// The day a view shows after a step forward or back: a day, a week (respecting
// Settings ▸ Scroll in week view by: day / week / weekToday), a month (the same
// date, or the month's last) or a year on.
export function stepped(view, day, by, scrollBy = "week", today = "") {
    if (view === "day")
        return addDays(day, by);
    if (view === "week") {
        if (scrollBy === "day")
            return addDays(day, by);
        const next = addDays(day, 7 * by);
        if (scrollBy === "weekToday" && today !== "") {
            if ((by > 0 && day < today && next > today) || (by < 0 && day > today && next < today))
                return today;
        }
        return next;
    }
    const [year, month, date] = parts(day);
    const index = view === "year" ? (year + by) * 12 + month - 1 : year * 12 + month - 1 + by;
    const toYear = Math.floor(index / 12), toMonth = index - toYear * 12 + 1;
    return dayString(toYear, toMonth, Math.min(date, daysIn(toYear, toMonth)));
}

function localeCode(loc) {
    if (loc && typeof loc.name === "string")
        return loc.name.toLowerCase();
    if (!_cachedLocInit)
        activeLocale(null);
    return _cachedCode;
}

// A view's title: what is bold in it and what is light.
export function title(view, day, loc) {
    const [year, month, date] = parts(day);
    const code = localeCode(loc);
    if (code.startsWith("ko")) {
        if (view === "year")
            return { bold: year + "년", light: "" };
        const mon = localeMonth(month - 1, false, loc);
        if (view === "day")
            return { bold: year + "년 " + mon + " " + date + "일", light: "" };
        return { bold: year + "년 " + mon, light: "" };
    }
    if (view === "year")
        return { bold: "", light: String(year) };
    const mon = localeMonth(month - 1, false, loc);
    if (view === "day")
        return { bold: mon + " " + date + ",", light: String(year) };
    return { bold: mon, light: String(year) };
}

// An hour beside its line: "11" with "AM", "Noon", or "11:00".
export function hourLabel(hour, hour24, loc) {
    if (!Number.isFinite(hour))
        return { text: "", half: "" };
    const h = Math.max(0, Math.min(23, Math.trunc(hour)));
    if (hour24)
        return { text: two(h) + ":00", half: "" };
    const code = localeCode(loc);
    if (code.startsWith("ko")) {
        if (h === 12)
            return { text: "정오", half: "" };
        return { text: String(h % 12 === 0 ? 12 : h % 12) + "시", half: h < 12 ? "오전" : "오후" };
    }
    if (code.startsWith("ar")) {
        if (h === 12)
            return { text: "ظهرًا", half: "" };
        return { text: String(h % 12 === 0 ? 12 : h % 12), half: h < 12 ? "ص" : "م" };
    }
    if (h === 12)
        return { text: "Noon", half: "" };
    return { text: String(h % 12 === 0 ? 12 : h % 12), half: h < 12 ? "AM" : "PM" };
}

// A time in few letters: "9 AM", "9:30 AM", "09:30".
export function shortTime(time, hour24, loc) {
    if (typeof time !== "string" || !time.includes(":"))
        return "";
    if (hour24)
        return time;
    const [hour, minute] = time.split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return "";
    const h12 = hour % 12 === 0 ? 12 : hour % 12;
    const code = localeCode(loc);
    if (code.startsWith("ko"))
        return (hour < 12 ? "오전 " : "오후 ") + h12 + (minute === 0 ? "시" : ":" + two(minute));
    if (code.startsWith("ar"))
        return h12 + (minute === 0 ? "" : ":" + two(minute)) + (hour < 12 ? "\u202Fص" : "\u202Fم");
    return h12 + (minute === 0 ? "" : ":" + two(minute)) + (hour < 12 ? "\u202FAM" : "\u202FPM");
}

// Full localized time with minutes: "9:00 AM", "오전 9:00", "9:00 ص", or "09:00".
export function localeTime(time, hour24, loc) {
    if (typeof time !== "string" || !time.includes(":"))
        return "";
    if (hour24)
        return time;
    const [hour, minute] = time.split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return "";
    const h12 = hour % 12 === 0 ? 12 : hour % 12;
    const code = localeCode(loc);
    if (code.startsWith("ko"))
        return (hour < 12 ? "오전 " : "오후 ") + h12 + ":" + two(minute);
    if (code.startsWith("ar"))
        return h12 + ":" + two(minute) + (hour < 12 ? "\u202Fص" : "\u202Fم");
    return h12 + ":" + two(minute) + (hour < 12 ? "\u202FAM" : "\u202FPM");
}

// "Dec 10, 2026" / "2026년 12월 10일" / "10 ديسمبر 2026" (localized in QML / watch).
export function dayLabel(day, loc) {
    if (typeof day !== "string")
        return "";
    const [year, month, date] = parts(day);
    if (!Number.isFinite(year) || !Number.isFinite(month) || !Number.isFinite(date) || month < 1 || month > 12)
        return "";
    const code = localeCode(loc);
    if (code.startsWith("ko"))
        return year + "년 " + month + "월 " + date + "일";
    if (code.startsWith("ar"))
        return date + " " + localeMonth(month - 1, true, loc) + " " + year;
    return localeMonth(month - 1, true, loc) + " " + date + ", " + year;
}

// The whole hour after now ("14:00"; the day's last is 23:00).
export function nextHour(now) {
    return two(Math.min(23, new Date(now).getHours() + 1)) + ":00";
}

// ---- repeating ----

// An RRULE as much as is followed here: every so many days, weeks (on
// which weekdays), months (on the date, or on the second Tuesday) or
// years; so many times, or until a day. `odd` says the rule holds more
// than that, which is not followed. `start` is when the event starts
// here: a last moment said in UTC is then the day of the last time round
// that starts by it (without it, that moment's day here).
export function readRule(value, start) {
    const said = Object.create(null);
    for (const piece of String(value).split(";")) {
        const cut = piece.indexOf("=");
        if (cut > 0)
            said[piece.slice(0, cut).trim().toUpperCase()] = piece.slice(cut + 1).trim();
    }
    const freqs = Object.assign(Object.create(null), { DAILY: "daily", WEEKLY: "weekly", MONTHLY: "monthly", YEARLY: "yearly" });
    const freq = freqs[(said.FREQ ?? "").toUpperCase()];
    if (freq === undefined)
        return null;
    const rule = {
        freq: freq, interval: Math.max(1, parseInt(said.INTERVAL, 10) || 1), count: Math.max(0, parseInt(said.COUNT, 10) || 0),
        until: "", days: [], nth: null, monthDay: 0, month: 0, setPos: 0, weekStart: 1, odd: false,
    };
    if (said.UNTIL !== undefined) {
        const read = Cal.readDate(said.UNTIL);
        if (read !== null && !read.utc) {
            rule.until = read.date;
        } else if (read !== null) {
            const at = Cal.moment(said.UNTIL);
            rule.until = dayOf(at);
            // (Whole days: the day as it is written.)
            if (start !== undefined && start.time === "")
                rule.until = read.date;
            else if (start !== undefined && momentOf({ date: rule.until, time: start.time }) > at)
                rule.until = addDays(rule.until, -1);
        }
    }
    if (said.WKST !== undefined && codes.includes(said.WKST.toUpperCase()))
        rule.weekStart = codes.indexOf(said.WKST.toUpperCase());
    for (const key of Object.keys(said)) {
        if (["FREQ", "INTERVAL", "COUNT", "UNTIL", "WKST"].includes(key))
            continue;
        const value = said[key].toUpperCase();
        if (key === "BYDAY") {
            const read = value.split(",").map(item => /^([+-]?\d+)?(SU|MO|TU|WE|TH|FR|SA)$/.exec(item.trim()));
            if (read.some(item => item === null))
                rule.odd = true;
            else if (freq === "weekly" && read.every(item => item[1] === undefined))
                rule.days = read.map(item => codes.indexOf(item[2]));
            else if ((freq === "monthly" || freq === "yearly") && read.length === 1 && read[0][1] !== undefined) {
                const n = parseInt(read[0][1], 10);
                if (n === 0 || n < -5 || n > 5)
                    rule.odd = true;
                else
                    rule.nth = { n: n, day: codes.indexOf(read[0][2]) };
            }
            else if ((freq === "monthly" || freq === "yearly") && read.every(item => item[1] === undefined))
                rule.days = read.map(item => codes.indexOf(item[2]));
            else
                rule.odd = true;
        } else if (key === "BYMONTHDAY" && /^-?\d+$/.test(value) && (freq === "monthly" || freq === "yearly")) {
            const md = parseInt(value, 10);
            if (md === 0 || md < -31 || md > 31)
                rule.odd = true;
            else
                rule.monthDay = md;
        } else if (key === "BYMONTH" && /^\d+$/.test(value) && freq === "yearly") {
            const mo = parseInt(value, 10);
            if (mo >= 1 && mo <= 12)
                rule.month = mo;
            else
                rule.odd = true;
        } else if (key === "BYSETPOS" && /^-?\d+$/.test(value) && (freq === "monthly" || freq === "yearly")) {
            const sp = parseInt(value, 10);
            if (sp !== 0 && sp >= -366 && sp <= 366)
                rule.setPos = sp;
            else
                rule.odd = true;
        } else {
            rule.odd = true;
        }
    }
    return rule;
}

// (`utc`: the event's times name a zone, so its last day's end is said
// in UTC, as the format asks.)
export function writeRule(rule, allDay, utc) {
    let text = "FREQ=" + rule.freq.toUpperCase();
    if (rule.interval > 1)
        text += ";INTERVAL=" + rule.interval;
    if (rule.count > 0)
        text += ";COUNT=" + rule.count;
    else if (rule.until !== "" && utc && !allDay)
        text += ";UNTIL=" + Cal.stamp(momentOf({ date: rule.until, time: "23:59" }) + 59000);
    else if (rule.until !== "")
        text += ";UNTIL=" + rule.until.split("-").join("") + (allDay ? "" : "T235959");
    if (rule.freq === "weekly" && rule.days.length > 0)
        text += ";BYDAY=" + rule.days.map(day => codes[day]).join(",");
    if (rule.freq === "monthly") {
        if (rule.nth !== null)
            text += ";BYDAY=" + rule.nth.n + codes[rule.nth.day];
        else if (rule.days.length > 0) {
            text += ";BYDAY=" + rule.days.map(day => codes[day]).join(",");
            if ((rule.setPos ?? 0) !== 0)
                text += ";BYSETPOS=" + rule.setPos;
        } else if (rule.monthDay !== 0)
            text += ";BYMONTHDAY=" + rule.monthDay;
    }
    if (rule.freq === "yearly") {
        if ((rule.month ?? 0) > 0)
            text += ";BYMONTH=" + rule.month;
        if (rule.nth !== null)
            text += ";BYDAY=" + rule.nth.n + codes[rule.nth.day];
        else if (rule.days.length > 0) {
            text += ";BYDAY=" + rule.days.map(day => codes[day]).join(",");
            if ((rule.setPos ?? 0) !== 0)
                text += ";BYSETPOS=" + rule.setPos;
        } else if (rule.monthDay !== 0)
            text += ";BYMONTHDAY=" + rule.monthDay;
    }
    return text;
}

// The choices the event card gives, and the rule each makes.
export const repeats = [
    { text: "None", value: "none" }, {},
    { text: "Every Day", value: "daily" }, { text: "Every Week", value: "weekly" }, { text: "Every 2 Weeks", value: "biweekly" },
    { text: "Every Month", value: "monthly" }, { text: "Every Year", value: "yearly" },
];
export function repeatValue(rule) {
    if (rule === null)
        return "none";
    const plain = !rule.odd && rule.days.length === 0 && rule.nth === null && rule.monthDay === 0 && (rule.month ?? 0) === 0 && (rule.setPos ?? 0) === 0;
    if (plain && rule.interval === 1)
        return rule.freq;
    return plain && rule.freq === "weekly" && rule.interval === 2 ? "biweekly" : "custom";
}
export function repeatRule(value, until) {
    if (value === "none")
        return null;
    return {
        freq: value === "biweekly" ? "weekly" : value, interval: value === "biweekly" ? 2 : 1, count: 0, until: until ?? "",
        days: [], nth: null, monthDay: 0, month: 0, setPos: 0, weekStart: 1, odd: false,
    };
}

// The nth of a weekday in a month (-1: the last), or none.
function nthWeekday(year, month, n, weekday) {
    if (!n || n < -5 || n > 5)
        return null;
    const length = daysIn(year, month);
    if (n > 0) {
        const first = weekdayOf(dayString(year, month, 1));
        const date = 1 + ((weekday - first + 7) % 7) + (n - 1) * 7;
        return date >= 1 && date <= length ? dayString(year, month, date) : null;
    }
    const last = weekdayOf(dayString(year, month, length));
    const date = length - ((last - weekday + 7) % 7) + (n + 1) * 7;
    return date >= 1 && date <= length ? dayString(year, month, date) : null;
}

// All days in a month matching any weekday in `days`, narrowed by BYSETPOS when set.
function monthWeekdayDays(year, month, days, setPos) {
    const length = daysIn(year, month);
    const matches = [];
    for (let d = 1; d <= length; ++d) {
        const ds = dayString(year, month, d);
        if (days.includes(weekdayOf(ds)))
            matches.push(ds);
    }
    if (!setPos)
        return matches;
    const idx = setPos > 0 ? setPos - 1 : matches.length + setPos;
    return idx >= 0 && idx < matches.length ? [matches[idx]] : [];
}

// The days an event starts on, in order, each given to `visit` until it
// says false. `from` is a day before which none is wanted (a rule with no
// count skips ahead to it).
function eachStart(event, from, visit) {
    const rule = event.repeat, first = event.start.date;
    if (rule === null) {
        visit(first);
        return;
    }
    let left = rule.count > 0 ? rule.count : Infinity;
    let tries = 0;
    const give = (day) => {
        if ((rule.until !== "" && day > rule.until) || left <= 0)
            return false;
        --left;
        return visit(day) !== false;
    };
    const ahead = rule.count === 0 && from > first;
    const every = rule.interval;
    const [year, month, date] = parts(first);
    if (rule.freq === "daily") {
        for (let k = ahead ? Math.floor(daysBetween(first, from) / every) : 0; tries < 40000; ++k, ++tries) {
            if (!give(addDays(first, k * every)))
                return;
        }
    } else if (rule.freq === "weekly") {
        const wanted = rule.days.length > 0 ? rule.days : [weekdayOf(first)];
        const base = addDays(first, -((weekdayOf(first) - rule.weekStart + 7) % 7));
        for (let k = ahead ? Math.max(0, Math.floor(daysBetween(base, from) / (7 * every))) : 0; tries < 40000; ++k, ++tries) {
            for (let by = 0; by < 7; ++by) {
                const day = addDays(base, k * 7 * every + by);
                if (day >= first && wanted.includes(weekdayOf(day)) && !give(day))
                    return;
            }
        }
    } else if (rule.freq === "monthly") {
        const [fromYear, fromMonth] = parts(from);
        const gone = (fromYear - year) * 12 + fromMonth - month;
        for (let k = ahead ? Math.max(0, Math.floor(gone / every) - 1) : 0; tries < 40000; ++k, ++tries) {
            const index = month - 1 + k * every;
            const inYear = year + Math.floor(index / 12), inMonth = index % 12 + 1;
            let candidates = [];
            if (rule.nth !== null) {
                const d = nthWeekday(inYear, inMonth, rule.nth.n, rule.nth.day);
                if (d !== null)
                    candidates = [d];
            } else if (rule.days.length > 0) {
                candidates = monthWeekdayDays(inYear, inMonth, rule.days, rule.setPos ?? 0);
            } else {
                const dim = daysIn(inYear, inMonth);
                const on = rule.monthDay < 0 ? (dim + 1 + rule.monthDay) : (rule.monthDay > 0 ? rule.monthDay : date);
                // (A month without the date has none.)
                if (on >= 1 && on <= dim)
                    candidates = [dayString(inYear, inMonth, on)];
            }
            for (const day of candidates) {
                if (day >= first && !give(day))
                    return;
            }
        }
    } else {
        const gone = parts(from)[0] - year;
        const targetMonth = (rule.month ?? 0) > 0 ? rule.month : month;
        for (let k = ahead ? Math.max(0, Math.floor(gone / every) - 1) : 0; tries < 40000; ++k, ++tries) {
            const inYear = year + k * every;
            let candidates = [];
            if (rule.nth !== null) {
                const d = nthWeekday(inYear, targetMonth, rule.nth.n, rule.nth.day);
                if (d !== null)
                    candidates = [d];
            } else if (rule.days.length > 0) {
                candidates = monthWeekdayDays(inYear, targetMonth, rule.days, rule.setPos ?? 0);
            } else {
                const dim = daysIn(inYear, targetMonth);
                const on = rule.monthDay < 0 ? (dim + 1 + rule.monthDay) : (rule.monthDay > 0 ? rule.monthDay : date);
                if (on >= 1 && on <= dim)
                    candidates = [dayString(inYear, targetMonth, on)];
            }
            for (const day of candidates) {
                if (day >= first && !give(day))
                    return;
            }
        }
    }
}

// The days an event starts on that show from `from` to `to`: not those
// taken out of it, nor those a changed copy stands for (`skip`).
export function occurrences(event, from, to, skip) {
    const span = daysBetween(event.start.date, event.end.date);
    const out = [];
    eachStart(event, addDays(from, -span), (day) => {
        if (day > to)
            return false;
        if (addDays(day, span) >= from && !event.excluded.includes(day) && !(skip !== undefined && skip.includes(day)))
            out.push(day);
        return true;
    });
    if (Array.isArray(event.rdates) && event.rdates.length > 0) {
        let addedAny = false;
        for (const day of event.rdates) {
            if (day <= to && addDays(day, span) >= from && !event.excluded.includes(day) && !(skip !== undefined && skip.includes(day)) && !out.includes(day)) {
                out.push(day);
                addedAny = true;
            }
        }
        if (addedAny)
            out.sort();
    }
    return out;
}

// The day an event next comes round after `day` (`by` less than
// nothing: last came round before it); none: "". (`calendar` holds the
// changed copies that stand for some of its times.)
export function occurrenceBeside(calendar, event, day, by) {
    if (event.repeat === null)
        return "";
    const skip = calendar.events.filter(other => other !== event && other.uid === event.uid && other.recurrence !== null).map(other => other.recurrence.date);
    let found = "";
    eachStart(event, by > 0 ? addDays(day, 1) : event.start.date, (start) => {
        const there = !event.excluded.includes(start) && !skip.includes(start);
        if (by > 0) {
            if (start <= day || !there)
                return true;
            found = start;
            return false;
        }
        if (start >= day)
            return false;
        if (there)
            found = start;
        return true;
    });
    return found;
}

// How many times an event has come round before a day.
export function countBefore(event, day) {
    let count = 0;
    eachStart(event, event.start.date, (each) => {
        if (each >= day)
            return false;
        ++count;
        return true;
    });
    return count;
}

// ---- alerts ----

// The choices the event card gives: for an event with times, and for one
// of whole days (told of at nine, as a Mac tells).
export const alerts = [
    { text: "None", value: "none" }, {},
    { text: "At time of event", value: 0 }, { text: "5 minutes before", value: -5 }, { text: "10 minutes before", value: -10 },
    { text: "15 minutes before", value: -15 }, { text: "30 minutes before", value: -30 }, { text: "1 hour before", value: -60 },
    { text: "2 hours before", value: -120 }, { text: "1 day before", value: -1440 }, { text: "2 days before", value: -2880 },
];
export const dayAlerts = [
    { text: "None", value: "none" }, {},
    { text: "On day of event (9 AM)", value: 540 }, { text: "1 day before (9 AM)", value: -900 }, { text: "2 days before (9 AM)", value: -2340 },
    { text: "1 week before", value: -10080 },
];

// An alert in words, for one that is none of the choices: "45 minutes
// before", "3 hours after".
export function alertText(alert) {
    if (!Number.isFinite(alert))
        return "";
    if (alert === 0)
        return "At time of event";
    const size = Math.abs(alert);
    const [count, unit] = size % 10080 === 0 ? [size / 10080, "week"] : size % 1440 === 0 ? [size / 1440, "day"]
                        : size % 60 === 0 ? [size / 60, "hour"] : [size, "minute"];
    return count + " " + unit + (count === 1 ? "" : "s") + (alert < 0 ? " before" : " after");
}

// The card's choices for an event, with its own alert among them.
export function alertChoices(allDay, alert) {
    const usual = allDay ? dayAlerts : alerts;
    if (alert === null || usual.some(item => item.value === alert))
        return usual;
    return usual.concat([{}, { text: alertText(alert), value: alert }]);
}

// A DURATION with its sign, in minutes; null when it is none.
function signedDuration(value) {
    const text = String(value).trim().toUpperCase();
    const read = /^([+-]?)P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/.exec(text);
    if (read === null || text.endsWith("P") || text.endsWith("T"))
        return null;
    const size = (Number(read[2] ?? 0) * 7 + Number(read[3] ?? 0)) * 1440 + Number(read[4] ?? 0) * 60 + Number(read[5] ?? 0);
    return read[1] === "-" ? -size : size;
}

// A VALARM as minutes from the event's start, or null where it is not
// one to tell of (a Mac writes "no alert" as an alarm that does nothing)
// or says a moment that an event coming round many times can't use.
function alarmOffset(part, start, end, repeats) {
    if (part.name !== "VALARM")
        return null;
    const action = Cal.find(part, "ACTION"), trigger = Cal.find(part, "TRIGGER");
    if (trigger === null || (action !== null && action.value.trim().toUpperCase() === "NONE"))
        return null;
    if (Cal.param(trigger, "VALUE").toUpperCase() === "DATE-TIME") {
        const at = Cal.moment(trigger.value);
        if (at === 0 || repeats)
            return null;
        return Math.round((at - momentOf(start)) / 60000);
    }
    const by = signedDuration(trigger.value);
    if (by === null)
        return null;
    return Cal.param(trigger, "RELATED").toUpperCase() === "END" ? minutesBetween(start, end) + by : by;
}

function durationText(minutes) {
    const size = Math.abs(minutes);
    const days = Math.floor(size / 1440), hours = Math.floor((size % 1440) / 60), left = size % 60;
    let text = (minutes < 0 ? "-" : "") + "P" + (days > 0 ? days + "D" : "");
    if (hours > 0 || left > 0 || days === 0)
        text += "T" + (hours > 0 ? hours + "H" : "") + (left > 0 || hours === 0 ? left + "M" : "");
    return text;
}

function alarmFor(alert) {
    return Cal.component("VALARM", [Cal.prop("ACTION", "DISPLAY"), Cal.prop("DESCRIPTION", "Reminder"), Cal.prop("TRIGGER", durationText(alert))]);
}

export function setAlert(each, alert) {
    each.alert = alert;
}

export function eventAlerts(each) {
    if (!each)
        return [];
    const out = each.alert === null || each.alert === undefined ? [] : [each.alert];
    for (const extra of (each.extraAlerts ?? [])) {
        if (extra !== null && extra !== undefined && !out.includes(extra))
            out.push(extra);
    }
    return out;
}

export function setAlerts(each, list) {
    const clean = [];
    for (const v of (list ?? [])) {
        if (typeof v === "number" && !Number.isNaN(v) && !clean.includes(v))
            clean.push(v);
    }
    each.alert = clean.length > 0 ? clean[0] : null;
    each.extraAlerts = clean.slice(1);
}

export function addAlert(each, offset) {
    const cur = eventAlerts(each);
    const presets = each.allDay ? [540, -900, -2340, -10080] : [-15, -30, -60, -1440, -5, 0];
    const next = typeof offset === "number" ? offset : (presets.find(v => !cur.includes(v)) ?? -15);
    if (!cur.includes(next))
        cur.push(next);
    setAlerts(each, cur);
}

export function setAlertAt(each, index, offset) {
    const cur = eventAlerts(each);
    if (offset === null || offset === undefined) {
        if (index >= 0 && index < cur.length)
            cur.splice(index, 1);
    } else if (index >= 0 && index < cur.length) {
        cur[index] = offset;
    } else {
        cur.push(offset);
    }
    setAlerts(each, cur);
}

export function removeAlertAt(each, index) {
    setAlertAt(each, index, null);
}

export const commonZones = [
    { text: "Floating (Local)", value: "" },
    { text: "UTC", value: "UTC" },
    { text: "Pacific (Los Angeles)", value: "America/Los_Angeles" },
    { text: "Mountain (Denver)", value: "America/Denver" },
    { text: "Central (Chicago)", value: "America/Chicago" },
    { text: "Eastern (New York)", value: "America/New_York" },
    { text: "London", value: "Europe/London" },
    { text: "Paris", value: "Europe/Paris" },
    { text: "Berlin", value: "Europe/Berlin" },
    { text: "Tokyo", value: "Asia/Tokyo" },
    { text: "Seoul", value: "Asia/Seoul" },
    { text: "Singapore", value: "Asia/Singapore" },
    { text: "Sydney", value: "Australia/Sydney" },
];

export function zoneChoices(current) {
    const cur = current ?? "";
    if (cur === "" || commonZones.some(z => z.value === cur))
        return commonZones;
    return commonZones.concat([{}, { text: cur, value: cur }]);
}

export function setZone(each, tzid) {
    each.zone = String(tzid ?? "").trim();
    each.kept = null;
}

// A day and a time (a day alone: its midnight) as a moment here.
export function momentOf(point) {
    const [year, month, date] = parts(point.date);
    const [hour, minute] = point.time === "" ? [0, 0] : point.time.split(":").map(Number);
    return new Date(year, month - 1, date, hour, minute, 0).getTime();
}

// Every alert an event has: all card alerts, plus any unparsed alarms in parts.
function offsetsOf(each) {
    const out = eventAlerts(each);
    for (const part of each.parts) {
        const more = alarmOffset(part, each.start, each.end, each.repeat !== null);
        if (more !== null && !out.includes(more))
            out.push(more);
    }
    return out;
}

// Each alert whose moment is after `after` and no later than `until`,
// given to `visit` as { calendar, event, day, at }: in every calendar,
// shown or not (a Mac tells of a calendar it hides).
function eachAlert(calendars, after, until, visit) {
    for (const calendar of calendars) {
        if (calendar.ignoreAlerts)
            continue;
        const taken = Object.create(null);
        for (const each of calendar.events) {
            if (each.recurrence !== null)
                taken[each.uid] = (taken[each.uid] ?? []).concat([each.recurrence.date]);
        }
        for (const each of calendar.events) {
            const travel = !each.allDay && each.travelMinutes > 0 ? each.travelMinutes : 0;
            for (const offset of offsetsOf(each)) {
                const by = (offset - travel) * 60000;
                const from = addDays(dayOf(after - by), -1), to = addDays(dayOf(until - by), 1);
                for (const day of occurrences(each, from, to, each.recurrence === null ? taken[each.uid] : undefined)) {
                    const at = momentOf(spanOn(each, day).start) + by;
                    if (at > after && at <= until)
                        visit({ calendar: calendar, event: each, day: day, at: at });
                }
            }
        }
    }
}

// What is to be told of from one moment to another, earliest first:
// [{ key, title, location, allDay, start, end, at }].
export function alertsDue(calendars, after, until) {
    const found = [];
    eachAlert(calendars, after, until, (one) => {
        const span = spanOn(one.event, one.day);
        found.push({ key: keyOf(one.calendar, one.event, one.day), title: one.event.title, location: one.event.location, allDay: span.allDay,
                     start: span.start, end: span.end, at: one.at });
    });
    return found.sort((a, b) => a.at - b.at || (a.key < b.key ? -1 : 1));
}

// The next moment after `now`, within a day, that an alert is for; 0 for
// none.
export function nextAlert(calendars, now) {
    let next = 0;
    eachAlert(calendars, now, now + 86400000, (one) => {
        if (next === 0 || one.at < next)
            next = one.at;
    });
    return next;
}

// What a banner says under an event's title: "Today at 3:00 PM",
// "Tomorrow", "Dec 24, 2026 at 09:00", and where it is.
export function alertBody(found, now, hour24, labels) {
    const by = daysBetween(dayOf(now), found.start.date);
    const lbl = labels || {};
    const loc = lbl.locale
        ? {
            name: String(lbl.locale),
            monthName: (i) => (Array.isArray(lbl.months) && lbl.months[i]) ? String(lbl.months[i]) : "",
        }
        : null;
    const day = by === 0 ? (lbl.today || "Today")
        : by === 1 ? (lbl.tomorrow || "Tomorrow")
        : by === -1 ? (lbl.yesterday || "Yesterday")
        : dayLabel(found.start.date, loc);
    const tm = timeText(found.start.time, hour24, loc);
    let when = day;
    if (!found.allDay) {
        if (lbl.atFormat)
            when = String(lbl.atFormat).replace("%1", day).replace("%2", tm);
        else
            when = day + " at " + tm;
    }
    return found.location === "" ? when : when + "\n" + found.location;
}

// ---- the file ----

// A new calendar's file name.
export function calendarId(name, taken) {
    return Days.fileId(name, taken, "calendar");
}

export function colorOf(value) {
    return Days.colorOf(value, blue);
}

export function freshCalendar(id, name, color, order) {
    return { id: id, name: name, color: color ?? blue, order: order ?? 0, description: "", ignoreAlerts: false, subscriptionUrl: "", events: [], extra: [], others: [] };
}

// A new event: an hour (or `length` minutes) from `time` on `day`; with
// no time, the whole day.
export function freshEvent(now, day, time, length, more) {
    const start = { date: day, time: time ?? "" };
    return Object.assign({
        uid: uid(now), title: "New Event", location: "", notes: "", url: "", allDay: start.time === "",
        start: start, end: start.time === "" ? { date: day, time: "" } : plus(start, length ?? 60),
        repeat: null, rule: "", excluded: [], rdates: [], added: [], recurrence: null, kept: null,
        zone: "", alert: null, extraAlerts: [], alarm: null, alarmParts: [],
        availability: "busy", availabilityKept: "", organizer: null, attendees: [], travelMinutes: 0,
        created: now, modified: now, extra: [], parts: [],
    }, more ?? {});
}

export const travelTimes = [
    { text: "None", value: 0 },
    {},
    { text: "5 minutes", value: 5 },
    { text: "15 minutes", value: 15 },
    { text: "30 minutes", value: 30 },
    { text: "1 hour", value: 60 },
    { text: "1 hour 30 minutes", value: 90 },
    { text: "2 hours", value: 120 },
];

export function formatTravelDuration(minutes) {
    const n = Number(minutes);
    const m = Number.isFinite(n) ? Math.max(0, Math.round(n)) : 0;
    if (m <= 0)
        return "";
    if (m % 60 === 0)
        return "PT" + (m / 60) + "H";
    return "PT" + m + "M";
}

export function travelLabel(minutes) {
    const n = Number(minutes);
    const m = Number.isFinite(n) ? Math.max(0, Math.round(n)) : 0;
    if (m <= 0)
        return "None";
    const h = Math.floor(m / 60), rem = m % 60;
    if (h === 0)
        return m + " min travel";
    if (rem === 0)
        return (h === 1 ? "1 hr" : h + " hr") + " travel";
    return h + " hr " + rem + " min travel";
}

export const availabilities = [
    { text: "Busy", value: "busy" },
    { text: "Free", value: "free" },
];

export function parseAttendeeInput(raw) {
    const s = String(raw ?? "").trim();
    if (!s)
        return null;
    const m = /^(.*?)\s*<([^<>\s]+@[^<>\s]+)>\s*$/.exec(s);
    if (m)
        return { name: m[1].replace(/^["']|["']$/g, "").trim(), email: m[2].trim().toLowerCase(), status: "NEEDS-ACTION", kept: null };
    if (s.includes("@") && !s.includes(" "))
        return { name: "", email: s.toLowerCase(), status: "NEEDS-ACTION", kept: null };
    return { name: s, email: "", status: "NEEDS-ACTION", kept: null };
}

export function addAttendee(each, raw) {
    const parsed = parseAttendeeInput(raw);
    if (parsed === null)
        return false;
    const list = (each.attendees ?? []).slice();
    const dup = list.some(a => (parsed.email && a.email.toLowerCase() === parsed.email) || (!parsed.email && a.name.toLowerCase() === parsed.name.toLowerCase()));
    if (dup)
        return false;
    list.push(parsed);
    each.attendees = list;
    return true;
}

export function removeAttendee(each, index) {
    const list = (each.attendees ?? []).slice();
    if (index < 0 || index >= list.length)
        return false;
    list.splice(index, 1);
    each.attendees = list;
    return true;
}

export function attendeeLabel(a) {
    return a.name ? (a.email ? a.name + " <" + a.email + ">" : a.name) : a.email;
}

// Pending calendar invitations across all calendars: events with an ORGANIZER
// and at least one ATTENDEE still in PARTSTAT=NEEDS-ACTION.
export function pendingInvitations(calendars) {
    const out = [];
    for (const cal of (calendars ?? [])) {
        for (const ev of (cal.events ?? [])) {
            if (!ev.organizer)
                continue;
            const waiting = (ev.attendees ?? []).some(a => a.status === "NEEDS-ACTION");
            if (!waiting)
                continue;
            out.push({
                key: keyOf(cal, ev, ev.start.date),
                calendarId: cal.id,
                calendarName: cal.name,
                color: cal.color,
                uid: ev.uid,
                title: ev.title || "Untitled Event",
                organizer: ev.organizer.name || ev.organizer.email || "Organizer",
                location: ev.location || "",
                start: ev.start,
                end: ev.end,
                allDay: ev.allDay,
            });
        }
    }
    out.sort((a, b) => order(a.start, b.start) || a.title.localeCompare(b.title));
    return out;
}

// Update pending ATTENDEE PARTSTAT to ACCEPTED, TENTATIVE, or DECLINED.
export function respondInvitation(ev, response) {
    const next = String(response ?? "").toUpperCase();
    if (!["ACCEPTED", "TENTATIVE", "DECLINED"].includes(next) || !ev || !Array.isArray(ev.attendees))
        return false;
    let changed = false;
    ev.attendees = ev.attendees.map(a => {
        if (a.status === "NEEDS-ACTION") {
            changed = true;
            return { email: a.email, name: a.name, status: next, kept: null };
        }
        return a;
    });
    return changed;
}

export function setAvailability(each, value) {
    each.availability = value === "free" ? "free" : "busy";
    each.availabilityKept = each.availability === "free" ? "TRANSPARENT" : "OPAQUE";
}

const calendarKnown = ["VERSION", "PRODID", "X-WR-CALNAME", "X-WR-CALDESC", "X-APPLE-CALENDAR-COLOR", "X-AMBROSIA-ORDER", "X-AMBROSIA-SUBSCRIPTION-URL", "X-AMBROSIA-IGNORE-ALERTS"];
const eventKnown = ["UID", "DTSTAMP", "CREATED", "LAST-MODIFIED", "SUMMARY", "LOCATION", "DESCRIPTION", "URL", "DTSTART", "DTEND", "DURATION",
                    "RRULE", "TRANSP", "ATTENDEE", "X-APPLE-TRAVEL-DURATION"];
const eventKnownSet = new Set(eventKnown);

// A DATE or DATE-TIME as this computer's day and time (none for a day):
// one written in UTC, or for another zone (`line`: the line it stands
// on, which names the zone), is turned to here.
function pointOf(value, line) {
    const read = Cal.readDate(value);
    if (read === null)
        return null;
    const zone = line === undefined ? "" : Cal.zoneOf({ value: value, params: line.params });
    if (!read.utc && zone === "")
        return { date: read.date, time: read.time };
    const at = zone === "" ? Cal.moment(value) : Cal.momentIn(value, zone);
    return { date: dayOf(at), time: timeOf(at) };
}

// A DURATION ("PT1H30M", "P1D", "P2W") in minutes.
function duration(value) {
    const read = /^[+-]?P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/.exec(String(value).trim().toUpperCase());
    if (read === null)
        return 0;
    return (Number(read[1] ?? 0) * 7 + Number(read[2] ?? 0)) * 1440 + Number(read[3] ?? 0) * 60 + Number(read[4] ?? 0);
}

function sameTimes(kept, event) {
    return kept.allDay === event.allDay && samePoint(kept.start, event.start) && samePoint(kept.end, event.end);
}

// A VEVENT read, or null where it says no start (kept as it came).
function event(part, fallback) {
    let uidProp = null, summaryProp = null, locationProp = null, descProp = null, urlProp = null;
    let startLine = null, endLine = null, lengthLine = null, ruleLine = null, idLine = null;
    let lastModProp = null, dtstampProp = null, createdProp = null, transpProp = null, travelProp = null, orgLine = null;
    let hasExdate = false, hasRdate = false, hasAttendee = false;
    const extra = [];
    const props = part.props;
    for (let i = 0; i < props.length; ++i) {
        const p = props[i];
        const name = p.name;
        if (!eventKnownSet.has(name))
            extra.push(p);
        switch (name) {
        case "DTSTART": if (startLine === null) startLine = p; break;
        case "DTEND": if (endLine === null) endLine = p; break;
        case "DURATION": if (lengthLine === null) lengthLine = p; break;
        case "SUMMARY": if (summaryProp === null) summaryProp = p; break;
        case "UID": if (uidProp === null) uidProp = p; break;
        case "LOCATION": if (locationProp === null) locationProp = p; break;
        case "DESCRIPTION": if (descProp === null) descProp = p; break;
        case "URL": if (urlProp === null) urlProp = p; break;
        case "RRULE": if (ruleLine === null) ruleLine = p; break;
        case "RECURRENCE-ID": if (idLine === null) idLine = p; break;
        case "LAST-MODIFIED": if (lastModProp === null) lastModProp = p; break;
        case "DTSTAMP": if (dtstampProp === null) dtstampProp = p; break;
        case "CREATED": if (createdProp === null) createdProp = p; break;
        case "TRANSP": if (transpProp === null) transpProp = p; break;
        case "X-APPLE-TRAVEL-DURATION": if (travelProp === null) travelProp = p; break;
        case "ORGANIZER": if (orgLine === null) orgLine = p; break;
        case "EXDATE": hasExdate = true; break;
        case "RDATE": hasRdate = true; break;
        case "ATTENDEE": hasAttendee = true; break;
        }
    }
    if (startLine === null)
        return null;
    const startRead = Cal.readDate(startLine.value);
    if (startRead === null)
        return null;
    const startZone = startLine.params.length === 0 ? "" : Cal.zoneOf(startLine);
    let start;
    if (!startRead.utc && startZone === "") {
        start = { date: startRead.date, time: startRead.time };
    } else {
        const at = startZone === "" ? Cal.moment(startLine.value) : Cal.momentIn(startLine.value, startZone);
        start = { date: dayOf(at), time: timeOf(at) };
    }
    const allDay = start.time === "";
    let end = endLine === null ? null : pointOf(endLine.value, endLine);
    if (end === null && lengthLine !== null) {
        const length = duration(lengthLine.value);
        end = allDay ? { date: addDays(start.date, Math.max(1, Math.round(length / 1440))), time: "" } : plus(start, length);
    }
    if (allDay) {
        // A file names the day after the last.
        const last = end === null ? start.date : addDays(end.date, -1);
        end = { date: last < start.date ? start.date : last, time: "" };
    } else if (end === null || end.time === "" || order(end, start) < 0) {
        end = { date: start.date, time: start.time };
    }
    const repeat = ruleLine === null ? null : readRule(ruleLine.value, start);
    // The days taken out of it (EXDATE) and explicit extra dates (RDATE).
    const excluded = [];
    const rdates = [];
    const attendees = [];
    if (hasExdate || hasRdate || hasAttendee) {
        for (let i = 0; i < props.length; ++i) {
            const line = props[i];
            if (line.name === "EXDATE") {
                for (const value of line.value.split(",")) {
                    const point = pointOf(value, line);
                    if (point !== null)
                        excluded.push(point.date);
                }
            } else if (line.name === "RDATE") {
                for (const value of line.value.split(",")) {
                    const point = pointOf(value, line);
                    if (point !== null && !rdates.includes(point.date))
                        rdates.push(point.date);
                }
            } else if (line.name === "ATTENDEE") {
                const val = String(line.value ?? "").trim();
                const email = val.replace(/^mailto:/i, "").trim();
                const cn = Cal.unescape(Cal.param(line, "CN")).trim();
                const status = (Cal.param(line, "PARTSTAT").trim().toUpperCase()) || "NEEDS-ACTION";
                attendees.push({ email: email, name: cn, status: status, kept: line });
            }
        }
    }
    // Collect all displayable VALARMs so multiple alerts are shown, edited,
    // and written back verbatim when unchanged.
    const alarmParts = [];
    let consumedAlarms = null;
    if (part.parts.length > 0) {
        consumedAlarms = new Set();
        for (const inner of part.parts) {
            const offset = alarmOffset(inner, start, end, repeat !== null);
            if (offset !== null) {
                alarmParts.push({ part: inner, alert: offset });
                consumedAlarms.add(inner);
            }
        }
    }
    const alarm = alarmParts.length > 0 ? alarmParts[0] : null;
    const extraAlerts = [];
    for (let i = 1; i < alarmParts.length; ++i) {
        if (alarmParts[i].alert !== alarm.alert && !extraAlerts.includes(alarmParts[i].alert))
            extraAlerts.push(alarmParts[i].alert);
    }
    const explicitStamp = (lastModProp !== null ? Cal.moment(lastModProp.value) : 0) || (dtstampProp !== null ? Cal.moment(dtstampProp.value) : 0);
    const modified = explicitStamp || fallback;
    const transpRaw = transpProp === null ? "" : Cal.unescape(transpProp.value).trim().toUpperCase();
    const travelRaw = travelProp === null ? "" : Cal.unescape(travelProp.value).trim();
    const travelMinutes = travelRaw !== "" ? duration(travelRaw) : 0;
    const organizer = orgLine === null ? null : {
        name: Cal.unescape(Cal.param(orgLine, "CN")).trim(),
        email: String(orgLine.value ?? "").trim().replace(/^mailto:/i, "").trim(),
    };
    const keptLines = [];
    keptLines.push(startLine);
    if (endLine !== null)
        keptLines.push(endLine);
    else if (lengthLine !== null)
        keptLines.push(lengthLine);
    const keptZone = allDay ? "" : (startRead.utc ? "UTC" : startZone);
    return {
        uid: (uidProp === null ? "" : Cal.unescape(uidProp.value)) || uid(fallback),
        title: summaryProp === null ? "" : Cal.unescape(summaryProp.value),
        location: locationProp === null ? "" : Cal.unescape(locationProp.value),
        notes: descProp === null ? "" : Cal.unescape(descProp.value),
        url: urlProp === null ? "" : Cal.unescape(urlProp.value),
        availability: transpRaw === "TRANSPARENT" ? "free" : "busy",
        availabilityKept: transpRaw,
        organizer: organizer,
        attendees: attendees,
        travelMinutes: travelMinutes,
        allDay: allDay,
        start: start,
        end: end,
        repeat: repeat,
        // The rule as it came, written back while it is unchanged.
        rule: repeat === null ? "" : ruleLine.value,
        excluded: excluded,
        rdates: rdates,
        // (Days taken out here, not yet a line of the file.)
        added: [],
        // A changed copy of one time a repeating event comes round: which.
        recurrence: idLine === null ? null : pointOf(idLine.value, idLine),
        // The lines as they came, written back while the times are
        // unchanged (their zone and all), and the zone they name where
        // it is another than here.
        kept: { allDay: allDay, start: start, end: end, lines: keptLines, zone: keptZone },
        zone: "",
        alert: alarm === null ? null : alarm.alert,
        extraAlerts: extraAlerts,
        // The alarms as they came, written back while unchanged.
        alarm: alarm,
        alarmParts: alarmParts,
        created: (createdProp !== null ? Cal.moment(createdProp.value) : 0) || modified,
        modified: modified,
        modifiedExplicit: explicitStamp > 0,
        extra: extra,
        parts: consumedAlarms === null ? [] : part.parts.filter(inner => !consumedAlarms.has(inner)),
    };
}

// A calendar's file read. `id` is the file's name; `stamp` when it last
// changed (for an event that doesn't say when it was made).
export function parseCalendar(text, id, stamp) {
    const top = Cal.parse(text);
    const calendar = top.find(part => part.name === "VCALENDAR") ?? Cal.component("VCALENDAR");
    const said = (name) => {
        const found = Cal.find(calendar, name);
        return found === null ? "" : Cal.unescape(found.value);
    };
    const made = freshCalendar(id, said("X-WR-CALNAME").trim() || id, colorOf(said("X-APPLE-CALENDAR-COLOR")), Number(said("X-AMBROSIA-ORDER")) || 0);
    made.description = said("X-WR-CALDESC");
    made.ignoreAlerts = said("X-AMBROSIA-IGNORE-ALERTS").trim().toUpperCase() === "TRUE";
    made.subscriptionUrl = said("X-AMBROSIA-SUBSCRIPTION-URL").trim();
    made.extra = calendar.props.filter(each => !calendarKnown.includes(each.name));
    for (const part of calendar.parts) {
        const read = part.name === "VEVENT" ? event(part, stamp ?? 0) : null;
        if (read !== null)
            made.events.push(read);
        else
            made.others.push(part);
    }
    return made;
}

function stampText(point, allDay) {
    return point.date.split("-").join("") + (allDay ? "" : "T" + point.time.split(":").join("") + "00");
}

function written(each) {
    const props = [];
    const add = (name, value, params) => props.push(Cal.prop(name, value, params));
    // A time made here is written for its explicit zone (if set) or this
    // computer's zone (where the window says which that is: else floating).
    const activeZone = each.zone ? each.zone : Cal.zoneHere();
    const here = activeZone === "" ? [] : [["TZID", activeZone]];
    const day = each.allDay ? [["VALUE", "DATE"]] : here;
    add("UID", Cal.escape(each.uid));
    add("DTSTAMP", Cal.stamp(each.modified));
    add("CREATED", Cal.stamp(each.created));
    add("LAST-MODIFIED", Cal.stamp(each.modified));
    add("SUMMARY", Cal.escape(each.title));
    if (each.kept !== null && sameTimes(each.kept, each)) {
        for (const line of each.kept.lines)
            props.push(line);
    } else {
        add("DTSTART", stampText(each.start, each.allDay), day);
        add("DTEND", stampText(each.allDay ? { date: addDays(each.end.date, 1), time: "" } : each.end, each.allDay), day);
    }
    if (each.repeat !== null)
        add("RRULE", each.rule !== "" ? each.rule : writeRule(each.repeat, each.allDay, here.length > 0));
    if (each.location !== "")
        add("LOCATION", Cal.escape(each.location));
    if (each.notes !== "")
        add("DESCRIPTION", Cal.escape(each.notes));
    if (each.url !== "")
        add("URL", each.url);
    if (each.availability === "free")
        add("TRANSP", "TRANSPARENT");
    else if (each.availabilityKept === "OPAQUE")
        add("TRANSP", "OPAQUE");
    if (!each.allDay && each.travelMinutes > 0)
        add("X-APPLE-TRAVEL-DURATION", formatTravelDuration(each.travelMinutes), [["VALUE", "DURATION"]]);
    for (const a of (each.attendees ?? [])) {
        if (a.kept) {
            props.push(a.kept);
        } else {
            const params = [];
            if (a.name)
                params.push(["CN", a.name]);
            if (a.status && a.status !== "NEEDS-ACTION")
                params.push(["PARTSTAT", a.status]);
            add("ATTENDEE", a.email ? "mailto:" + a.email : Cal.escape(a.name), params);
        }
    }
    // What else it came with: the days taken out and which time round it
    // stands for among it (EXDATE, RECURRENCE-ID), in their own words.
    for (const line of each.extra)
        props.push(line);
    for (const gone of each.added)
        add("EXDATE", stampText(each.allDay ? { date: gone, time: "" } : spanOn(each, gone).start, each.allDay), day);
    if (each.recurrence !== null && !each.extra.some(line => line.name === "RECURRENCE-ID"))
        add("RECURRENCE-ID", stampText(each.recurrence, each.recurrence.time === ""), each.recurrence.time === "" ? [["VALUE", "DATE"]] : here);
    const origAlarms = each.alarmParts ?? (each.alarm !== null ? [each.alarm] : []);
    const usedOrig = new Set();
    const alarms = eventAlerts(each).map(offset => {
        const match = origAlarms.find(a => a.alert === offset && !usedOrig.has(a));
        if (match) {
            usedOrig.add(match);
            return match.part;
        }
        return alarmFor(offset);
    });
    return Cal.component("VEVENT", props, alarms.concat(each.parts));
}

// A calendar as a file for elsewhere; with `uid`, that event alone (and
// the changed copies of its times round), under its title.
export function exportText(calendar, uid) {
    if (uid === undefined)
        return writeCalendar(calendar);
    const events = calendar.events.filter(each => each.uid === uid);
    const main = events.find(each => each.recurrence === null) ?? events[0];
    return writeCalendar(Object.assign({}, calendar, {
        name: main === undefined || main.title === "" ? calendar.name : main.title, events: events,
        others: calendar.others.filter(part => part.name === "VTIMEZONE"),
    }));
}

function formatUtcOffset(minutes) {
    const sign = minutes < 0 ? "-" : "+";
    const abs = Math.abs(Math.round(minutes));
    const hh = String(Math.floor(abs / 60)).padStart(2, "0");
    const mm = String(abs % 60).padStart(2, "0");
    return sign + hh + mm;
}

function tzOffsetMinutes(tzid, ms) {
    const native = Cal.zoneOffset(tzid, ms);
    if (native !== null)
        return native;
    if (typeof Intl === "undefined" || !Intl.DateTimeFormat)
        return null;
    try {
        const parts = new Intl.DateTimeFormat("en-US", {
            timeZone: tzid,
            timeZoneName: "shortOffset",
        }).formatToParts(new Date(ms));
        const label = parts.find(p => p.type === "timeZoneName")?.value ?? "";
        if (label === "GMT" || label === "UTC")
            return 0;
        const m = label.match(/^GMT([+-])(\d{1,2})(?::?(\d{2}))?$/);
        if (!m)
            return null;
        const sign = m[1] === "-" ? -1 : 1;
        return sign * (Number(m[2]) * 60 + Number(m[3] ?? 0));
    } catch (e) {
        return null;
    }
}

function localStampFromUtc(ms, offsetMinutes) {
    const d = new Date(ms + offsetMinutes * 60000);
    return String(d.getUTCFullYear()).padStart(4, "0")
        + String(d.getUTCMonth() + 1).padStart(2, "0")
        + String(d.getUTCDate()).padStart(2, "0")
        + "T"
        + String(d.getUTCHours()).padStart(2, "0")
        + String(d.getUTCMinutes()).padStart(2, "0")
        + String(d.getUTCSeconds()).padStart(2, "0");
}

// Synthesizes an RFC 5545 VTIMEZONE component for an IANA TZID using live
// zone offset probing (standard-only or standard + daylight transitions).
export function synthesizeVtimezone(tzid, year = new Date().getUTCFullYear()) {
    if (!tzid)
        return null;
    const y = Number.isFinite(year) && year >= 1970 && year <= 2100 ? Math.floor(year) : 2026;
    const jan = tzOffsetMinutes(tzid, Date.UTC(y, 0, 15, 12, 0, 0));
    const jul = tzOffsetMinutes(tzid, Date.UTC(y, 6, 15, 12, 0, 0));
    if (jan === null || jul === null)
        return null;
    if (jan === jul) {
        const off = formatUtcOffset(jan);
        return Cal.component("VTIMEZONE", [Cal.prop("TZID", tzid)], [
            Cal.component("STANDARD", [
                Cal.prop("DTSTART", "19700101T000000"),
                Cal.prop("TZOFFSETFROM", off),
                Cal.prop("TZOFFSETTO", off),
            ], []),
        ]);
    }
    const stdOff = Math.min(jan, jul);
    const dstOff = Math.max(jan, jul);
    const startMs = Date.UTC(y, 0, 1, 0, 0, 0);
    const endMs = Date.UTC(y + 1, 0, 1, 0, 0, 0);
    const stepMs = 12 * 3600 * 1000;
    let stdAt = null, dstAt = null;
    let prevMs = startMs;
    let prevOff = tzOffsetMinutes(tzid, prevMs);
    for (let t = startMs + stepMs; t <= endMs; t += stepMs) {
        const off = tzOffsetMinutes(tzid, t);
        if (off !== null && prevOff !== null && off !== prevOff) {
            let lo = prevMs, hi = t;
            while (hi - lo > 60000) {
                const mid = Math.floor((lo + hi) / 2);
                if (tzOffsetMinutes(tzid, mid) === prevOff) lo = mid;
                else hi = mid;
            }
            if (off === dstOff && dstAt === null) dstAt = hi;
            else if (off === stdOff && stdAt === null) stdAt = hi;
        }
        prevMs = t;
        prevOff = off;
    }
    const stdText = formatUtcOffset(stdOff);
    const dstText = formatUtcOffset(dstOff);
    const parts = [
        Cal.component("STANDARD", [
            Cal.prop("DTSTART", stdAt !== null ? localStampFromUtc(stdAt, dstOff) : `${y}1101T020000`),
            Cal.prop("TZOFFSETFROM", dstText),
            Cal.prop("TZOFFSETTO", stdText),
        ], []),
        Cal.component("DAYLIGHT", [
            Cal.prop("DTSTART", dstAt !== null ? localStampFromUtc(dstAt, stdOff) : `${y}0308T020000`),
            Cal.prop("TZOFFSETFROM", stdText),
            Cal.prop("TZOFFSETTO", dstText),
        ], []),
    ];
    return Cal.component("VTIMEZONE", [Cal.prop("TZID", tzid)], parts);
}

// Identity key for matching an imported VEVENT against an existing one in the
// same calendar: (UID, RECURRENCE-ID) so a repeating master and its detached
// exception stay paired under one UID, and re-importing the same file updates
// in place instead of making duplicates (matching macOS Calendar / RFC 5545).
function importEventKey(ev) {
    const rec = ev && ev.recurrence
        ? (String(ev.recurrence.date || "") + "T" + String(ev.recurrence.time || ""))
        : "";
    return String(ev && ev.uid ? ev.uid : "") + "\u0000" + rec;
}

function componentPropValue(part, propName) {
    if (!part || !Array.isArray(part.props))
        return "";
    const found = part.props.find(p => p && p.name === propName);
    return found ? String(found.value || "") : "";
}

function eventSequence(ev) {
    if (!ev || !Array.isArray(ev.extra))
        return 0;
    const found = ev.extra.find(p => p && p.name === "SEQUENCE");
    if (!found)
        return 0;
    const n = Number(String(found.value || "").trim());
    return Number.isFinite(n) && n >= 0 ? Math.floor(n) : 0;
}

// RFC 5545 / macOS Calendar conflict resolution: compare SEQUENCE first, then
// explicit LAST-MODIFIED/DTSTAMP. Re-importing an older or identical invite
// never overwrites a newer version or the user's own local edits.
function isIncomingEventNewer(existing, incoming) {
    const exSeq = eventSequence(existing);
    const inSeq = eventSequence(incoming);
    if (inSeq !== exSeq)
        return inSeq > exSeq;
    // If the incoming file carries neither LAST-MODIFIED nor DTSTAMP, do not
    // overwrite an existing event that already lives in the target calendar.
    if (incoming.modifiedExplicit === false)
        return false;
    return Number(incoming.modified || 0) > Number(existing.modified || 0);
}

// Merges a parsed .ics (`incoming`) into an existing writable calendar (`target`):
// - Keeps repeating series UIDs and their RECURRENCE-ID overrides linked together.
// - Upserts events by (UID, RECURRENCE-ID) only when incoming has higher SEQUENCE
//   or newer LAST-MODIFIED/DTSTAMP so re-importing an old invite never undoes edits.
// - Preserves custom VTIMEZONE and non-event components (e.g., VTODO) from
//   `incoming.others`, deduplicated by TZID / (component name + UID).
export function mergeImportedCalendar(target, incoming) {
    if (!target || !incoming)
        return { added: 0, updated: 0, skipped: 0, othersAdded: 0, othersUpdated: 0 };
    if (!Array.isArray(target.events))
        target.events = [];
    if (!Array.isArray(target.others))
        target.others = [];

    const byKey = new Map();
    for (let i = 0; i < target.events.length; i++)
        byKey.set(importEventKey(target.events[i]), i);

    let added = 0;
    let updated = 0;
    let skipped = 0;
    let anonSeq = 0;
    for (const ev of (incoming.events || [])) {
        const copy = Object.assign({}, ev);
        if (!copy.uid) {
            anonSeq += 1;
            copy.uid = "imp-" + Date.now() + "-" + anonSeq + "-" + Math.random().toString(36).slice(2, 8);
        }
        const key = importEventKey(copy);
        if (byKey.has(key)) {
            const idx = byKey.get(key);
            if (isIncomingEventNewer(target.events[idx], copy)) {
                target.events[idx] = copy;
                updated += 1;
            } else {
                skipped += 1;
            }
        } else {
            byKey.set(key, target.events.length);
            target.events.push(copy);
            added += 1;
        }
    }

    let othersAdded = 0;
    let othersUpdated = 0;
    for (const part of (incoming.others || [])) {
        if (!part || !part.name)
            continue;
        if (part.name === "VTIMEZONE") {
            const tzid = componentPropValue(part, "TZID");
            if (tzid !== "") {
                const idx = target.others.findIndex(o => o && o.name === "VTIMEZONE" && componentPropValue(o, "TZID") === tzid);
                if (idx >= 0) {
                    target.others[idx] = part;
                    othersUpdated += 1;
                    continue;
                }
            }
        } else {
            const uid = componentPropValue(part, "UID");
            if (uid !== "") {
                const idx = target.others.findIndex(o => o && o.name === part.name && componentPropValue(o, "UID") === uid);
                if (idx >= 0) {
                    target.others[idx] = part;
                    othersUpdated += 1;
                    continue;
                }
            } else {
                const serialized = Cal.write([part]);
                if (target.others.some(o => o && o.name === part.name && Cal.write([o]) === serialized))
                    continue;
            }
        }
        target.others.push(part);
        othersAdded += 1;
    }

    return { added, updated, skipped, othersAdded, othersUpdated };
}

export function writeCalendar(calendar) {
    const props = [Cal.prop("VERSION", "2.0"), Cal.prop("PRODID", "-//Ambrosia//Calendar//EN")].concat(calendar.extra);
    props.push(Cal.prop("X-WR-CALNAME", Cal.escape(calendar.name)));
    if (calendar.description)
        props.push(Cal.prop("X-WR-CALDESC", Cal.escape(calendar.description)));
    props.push(Cal.prop("X-APPLE-CALENDAR-COLOR", calendar.color));
    props.push(Cal.prop("X-AMBROSIA-ORDER", String(calendar.order)));
    if (calendar.ignoreAlerts)
        props.push(Cal.prop("X-AMBROSIA-IGNORE-ALERTS", "TRUE"));
    if (calendar.subscriptionUrl)
        props.push(Cal.prop("X-AMBROSIA-SUBSCRIPTION-URL", calendar.subscriptionUrl));
    const existingZones = new Set();
    for (const part of calendar.others) {
        if (part.name === "VTIMEZONE") {
            const id = part.props.find(p => p.name === "TZID")?.value ?? "";
            if (id !== "")
                existingZones.add(id);
        }
    }
    const synthesized = [];
    const seen = new Set(existingZones);
    const localZone = Cal.zoneHere();
    for (const each of calendar.events) {
        if (each.allDay)
            continue;
        const tz = zoneOf(each) || localZone;
        if (!tz || seen.has(tz))
            continue;
        seen.add(tz);
        const year = Number(each.start?.date?.slice(0, 4)) || new Date().getUTCFullYear();
        const vtz = synthesizeVtimezone(tz, year);
        if (vtz !== null)
            synthesized.push(vtz);
    }
    return Cal.write([Cal.component("VCALENDAR", props, calendar.others.concat(synthesized, calendar.events.map(written)))]);
}

// ---- what is where ----

export function sorted(calendars) {
    return calendars.slice().sort((a, b) => a.order - b.order || a.name.localeCompare(b.name) || (a.id < b.id ? -1 : 1));
}

// One time an event comes round: its calendar, its UID, which copy of it
// (the day a changed copy stands for, or none) and the day it starts.
// (A UID may hold a slash; a calendar's name on disk and a day don't.)
export function keyOf(calendar, each, day) {
    return calendar.id + "/" + each.uid + "/" + (each.recurrence === null ? "" : each.recurrence.date) + "/" + day;
}

// { calendar, event, day } for a key, or null.
export function locate(calendars, key) {
    const first = key.indexOf("/"), last = key.lastIndexOf("/");
    const before = key.lastIndexOf("/", last - 1);
    if (first < 0 || before <= first || last <= before)
        return null;
    const calendar = calendars.find(each => each.id === key.slice(0, first));
    if (calendar === undefined)
        return null;
    const id = key.slice(first + 1, before), copy = key.slice(before + 1, last);
    const found = calendar.events.find(each => each.uid === id && (each.recurrence === null ? "" : each.recurrence.date) === copy);
    return found === undefined ? null : { calendar: calendar, event: found, day: key.slice(last + 1) };
}

// The zone an event's times were written for, while they stand as they
// came; none: this computer's.
export function zoneOf(each) {
    if (!each || each.allDay)
        return "";
    if (each.zone)
        return each.zone;
    return each.kept !== null && each.kept.zone && sameTimes(each.kept, each) ? each.kept.zone : "";
}

// How many minutes the time round on `day` stands from the first's hour
// here: an event written for another place keeps its hour there, and
// two places don't change their clocks on the same day.
function turned(each, day) {
    const zone = each.repeat === null || each.allDay || day === each.start.date ? "" : zoneOf(each);
    if (zone === "")
        return 0;
    const gap = (point) => {
        const at = momentOf(point), by = Cal.zoneOffset(zone, at);
        return by === null ? null : by + new Date(at).getTimezoneOffset();
    };
    const first = gap(each.start), then = gap({ date: day, time: each.start.time });
    return first === null || then === null ? 0 : first - then;
}

// When the time round that starts on `day` starts and ends.
export function spanOn(each, day) {
    if (day === each.start.date)
        return { allDay: each.allDay, start: { date: each.start.date, time: each.start.time }, end: { date: each.end.date, time: each.end.time } };
    const by = turned(each, day);
    const start = { date: day, time: each.start.time };
    const end = { date: addDays(day, daysBetween(each.start.date, each.end.date)), time: each.end.time };
    return { allDay: each.allDay, start: by === 0 ? start : plus(start, by), end: by === 0 ? end : plus(end, by) };
}

function shownAs(calendar, each, day) {
    const span = spanOn(each, day);
    return {
        key: keyOf(calendar, each, day), calendar: calendar.id, color: calendar.color, uid: each.uid, title: each.title, location: each.location,
        allDay: each.allDay, start: span.start, end: span.end, last: lastDay(span), repeats: each.repeat !== null,
        travelMinutes: !each.allDay && each.travelMinutes > 0 ? each.travelMinutes : 0,
    };
}

function byStart(a, b) {
    return order(a.start, b.start) || (a.allDay === b.allDay ? 0 : a.allDay ? -1 : 1) || (a.title === b.title ? 0 : a.title.localeCompare(b.title)) || (a.key < b.key ? -1 : 1);
}

// Everything that shows from one day to another, in the calendars not
// hidden: { key, calendar, color, uid, title, location, allDay, start,
// end, last (the last day it shows on), repeats }, by when it starts.
export function shown(calendars, from, to, hidden) {
    const out = [];
    let fromWide = "", toWide = "";
    for (const calendar of calendars) {
        if (hidden !== undefined && hidden.includes(calendar.id))
            continue;
        // The times round that a changed copy stands for.
        let taken = null;
        const evs = calendar.events;
        for (let i = 0; i < evs.length; ++i) {
            const each = evs[i];
            if (each.recurrence !== null) {
                if (taken === null)
                    taken = Object.create(null);
                const list = taken[each.uid];
                if (list === undefined)
                    taken[each.uid] = [each.recurrence.date];
                else
                    list.push(each.recurrence.date);
            }
        }
        for (let i = 0; i < evs.length; ++i) {
            const each = evs[i];
            // Fast path for non-repeating events without RDATEs (~99% of events).
            if (each.repeat === null && (!each.rdates || each.rdates.length === 0)) {
                const startDate = each.start.date;
                if (startDate > to || each.end.date < from)
                    continue;
                if (each.excluded.length > 0 && each.excluded.includes(startDate))
                    continue;
                if (each.recurrence === null && taken !== null) {
                    const skip = taken[each.uid];
                    if (skip !== undefined && skip.includes(startDate))
                        continue;
                }
                const last = (!each.allDay && each.end.time === "00:00" && each.end.date > startDate)
                    ? addDays(each.end.date, -1) : each.end.date;
                out.push({
                    key: keyOf(calendar, each, startDate), calendar: calendar.id, color: calendar.color, uid: each.uid,
                    title: each.title, location: each.location, allDay: each.allDay,
                    start: each.start, end: each.end, last: last, repeats: false,
                    travelMinutes: !each.allDay && each.travelMinutes > 0 ? each.travelMinutes : 0,
                });
                continue;
            }
            // (One written for another zone may stand a day off its
            // own day, by the clocks: looked for a day wider.)
            const wide = each.repeat !== null && zoneOf(each) !== "" ? 1 : 0;
            let qFrom = from, qTo = to;
            if (wide !== 0) {
                if (fromWide === "") {
                    fromWide = addDays(from, -1);
                    toWide = addDays(to, 1);
                }
                qFrom = fromWide;
                qTo = toWide;
            }
            const skip = (each.recurrence === null && taken !== null) ? taken[each.uid] : undefined;
            for (const day of occurrences(each, qFrom, qTo, skip)) {
                const item = shownAs(calendar, each, day);
                if (wide === 0 || (item.start.date <= to && item.last >= from))
                    out.push(item);
            }
        }
    }
    return out.sort(byStart);
}

// ---- reminders among the events ----

// The calendar list's row for them, and the start of their keys (no
// calendar's file is named so).
export const remindersId = "@reminders";

// Reminders' lists, from their files ({ id, text, stamp } each).
export function readReminders(files) {
    return files.map(file => Rem.parseList(file.text, file.id, file.stamp));
}

export function isReminder(key) {
    return key.startsWith(remindersId + "/");
}

// { list (its file's name), uid } for a reminder's key, or null.
// Projected repeating occurrences append `@YYYY-MM-DD[THH:MM]` after the UID.
export function reminderAt(key) {
    const rest = isReminder(key) ? key.slice(remindersId.length + 1) : "";
    const cut = rest.indexOf("/");
    if (cut <= 0)
        return null;
    const rawUid = rest.slice(cut + 1);
    const atMark = rawUid.indexOf("@");
    return { list: rest.slice(0, cut), uid: atMark > 0 ? rawUid.slice(0, atMark) : rawUid };
}

// The reminders due from one day to another, shaped as what `shown`
// gives, each with `reminder` (true), `done` and `list` (its list's
// name), in its list's color: one with a time stands at its time, one
// with a day alone among what lasts the day. Incomplete repeating
// reminders expand across the visible span [from, to] using Rem.stepDue.
// Those done only with `done`.
export function shownReminders(lists, from, to, done) {
    const out = [];
    const unbounded = from === "0000-01-01" && to === "9999-12-31";
    const maxProjected = 400;
    for (const list of lists) {
        for (const each of list.reminders) {
            if (each.due === null || (each.completed !== 0 && !done))
                continue;
            const title = each.title === "" ? "New Reminder" : each.title;
            const repeats = each.repeat !== "none";
            const isDone = each.completed !== 0;
            const baseKey = remindersId + "/" + list.id + "/" + each.uid;
            const pushAt = (at, projected) => {
                out.push({
                    key: projected ? baseKey + "@" + at.date + (at.time ? "T" + at.time : "") : baseKey,
                    calendar: remindersId, color: list.color, uid: each.uid,
                    title: title, location: "", allDay: at.time === "", start: at, end: at, last: at.date,
                    repeats: repeats, reminder: true, done: isDone, list: list.name,
                    projected: projected,
                });
            };
            if (each.due.date >= from && each.due.date <= to)
                pushAt({ date: each.due.date, time: each.due.time }, false);
            if (!isDone && repeats && !unbounded && each.due.date <= to) {
                let cur = { date: each.due.date, time: each.due.time };
                for (let step = 0; step < maxProjected; ++step) {
                    const next = Rem.stepDue(cur, each.repeat, each.rule ?? "");
                    if (next === null || (next.date === cur.date && next.time === cur.time))
                        break;
                    if (next.date > to)
                        break;
                    if (next.date >= from)
                        pushAt({ date: next.date, time: next.time }, true);
                    cur = next;
                }
            }
        }
    }
    return out;
}

function mergeSorted(a, b) {
    const out = new Array(a.length + b.length);
    let i = 0, j = 0, k = 0;
    while (i < a.length && j < b.length)
        out[k++] = byStart(a[i], b[j]) <= 0 ? a[i++] : b[j++];
    while (i < a.length)
        out[k++] = a[i++];
    while (j < b.length)
        out[k++] = b[j++];
    return out;
}

// What shows, with the reminders among it.
export function withReminders(events, lists, from, to, done) {
    const rem = shownReminders(lists, from, to, done);
    if (rem.length === 0)
        return events;
    rem.sort(byStart);
    if (events.length === 0)
        return rem;
    return mergeSorted(events, rem);
}

// A list's file with a reminder ticked (one that repeats comes due
// again, as in Reminders), or not done again if it was; nothing when it
// isn't there.
export function reminderTicked(text, id, uid, now) {
    const list = Rem.parseList(text, id, now);
    const reminder = list.reminders.find(each => each.uid === uid);
    if (reminder === undefined)
        return "";
    if (reminder.completed === 0)
        Rem.complete(list, reminder, now);
    else
        Rem.setCompleted(reminder, false, now);
    return Rem.writeList(list);
}

// Create a new scheduled reminder directly inside a Reminders list .ics file.
export function reminderCreated(text, id, title, date, time, now) {
    const list = text ? Rem.parseList(text, id, now) : Rem.freshList(id, "Reminders", "#007aff", 0);
    const item = Rem.freshReminder(now, {
        title: (title ?? "").trim() || "New Reminder",
        due: { date: date, time: time ?? "" },
    });
    Rem.insert(list, item);
    return { text: Rem.writeList(list), uid: item.uid, key: remindersId + "/" + list.id + "/" + item.uid };
}

// Reschedule a reminder by shifting its due date and/or time (dragging in Month/Week/Day views).
export function reminderMoved(text, id, uid, days, minutesDelta, now) {
    const list = Rem.parseList(text, id, now);
    const reminder = list.reminders.find(each => each.uid === uid);
    if (reminder === undefined || reminder.due === null)
        return "";
    if (reminder.due.time === "") {
        reminder.due = { date: addDays(reminder.due.date, days), time: "" };
    } else {
        const shifted = plus({ date: addDays(reminder.due.date, days), time: reminder.due.time }, minutesDelta);
        reminder.due = { date: shifted.date, time: shifted.time };
    }
    Rem.touch(reminder, now);
    return Rem.writeList(list);
}

// Update a reminder's title, due date/time, or notes directly from Calendar.
export function reminderUpdated(text, id, uid, patch, now) {
    const list = Rem.parseList(text, id, now);
    const reminder = list.reminders.find(each => each.uid === uid);
    if (reminder === undefined)
        return "";
    if (patch.title !== undefined)
        reminder.title = String(patch.title).trim() || "New Reminder";
    if (patch.notes !== undefined)
        reminder.notes = String(patch.notes);
    if (patch.date !== undefined)
        reminder.due = { date: String(patch.date), time: patch.time !== undefined ? String(patch.time) : (reminder.due?.time ?? "") };
    else if (patch.time !== undefined && reminder.due !== null)
        reminder.due = { date: reminder.due.date, time: String(patch.time) };
    Rem.touch(reminder, now);
    return Rem.writeList(list);
}

// Delete a reminder (and its subtasks) directly from Calendar.
export function reminderDeleted(text, id, uid, now) {
    const list = Rem.parseList(text, id, now);
    if (!list.reminders.some(each => each.uid === uid))
        return "";
    Rem.removeWith(list, uid);
    return Rem.writeList(list);
}

// Snapshot a single reminder (and its descendant subtasks) inside a Reminders
// list .ics file so Undo/Redo in Calendar can apply a surgical single-reminder
// delta against the live file without overwriting unrelated reminders added
// in Reminders or via sync. Uses `Rem.reminderText` (everything `written()`
// emits) as the fingerprint and round-trips through iCalendar text so Maps on
// `extra`/`parts` params survive intact.
function reminderBranchUids(reminders, rootUid) {
    const set = new Set([rootUid]);
    let grew = true;
    while (grew) {
        grew = false;
        for (const r of reminders) {
            if (!set.has(r.uid) && r.parent && set.has(r.parent)) {
                set.add(r.uid);
                grew = true;
            }
        }
    }
    return set;
}
function reminderFingerprint(items) {
    return items.map(r => Rem.reminderText(r)).join("\n");
}
export function reminderSnapshot(text, id, uid, now) {
    if (!text)
        return null;
    const list = Rem.parseList(text, id, now);
    const firstIndex = list.reminders.findIndex(each => each.uid === uid);
    if (firstIndex < 0)
        return null;
    const branch = reminderBranchUids(list.reminders, uid);
    const items = list.reminders.filter(each => branch.has(each.uid));
    const holder = Rem.freshList(id, "Reminders", "#007aff", 0);
    holder.reminders = items;
    return { ics: Rem.writeList(holder), index: firstIndex, fingerprint: reminderFingerprint(items) };
}
// Apply a surgical reminder Undo/Redo against `currentText` (the live file on disk).
// Returns { status: "ok", text } or { status: "conflict", text: "" } if that same
// reminder was modified externally since our action.
export function reminderApplySnapshot(currentText, id, uid, expectedSnap, targetSnap, now) {
    if (expectedSnap === null && targetSnap === null)
        return { status: "conflict", text: "" };
    const list = currentText ? Rem.parseList(currentText, id, now) : Rem.freshList(id, "Reminders", "#007aff", 0);
    const curSnap = reminderSnapshot(currentText, id, uid, now);
    if (expectedSnap === null) {
        if (curSnap !== null)
            return { status: "conflict", text: "" };
    } else {
        if (curSnap === null || curSnap.fingerprint !== expectedSnap.fingerprint)
            return { status: "conflict", text: "" };
    }
    if (targetSnap === null) {
        if (curSnap !== null)
            Rem.removeWith(list, uid);
        const outText = Rem.writeList(list);
        if (outText === currentText)
            return { status: "conflict", text: "" };
        return { status: "ok", text: outText };
    }
    if (curSnap !== null)
        Rem.removeWith(list, uid);
    const at = Math.max(0, Math.min(list.reminders.length, Number(targetSnap.index ?? list.reminders.length)));
    const restored = Rem.parseList(targetSnap.ics, id, now).reminders;
    list.reminders.splice(at, 0, ...restored);
    const outText = Rem.writeList(list);
    if (outText === currentText)
        return { status: "conflict", text: "" };
    return { status: "ok", text: outText };
}

// How many events each day from one day to another has, for the days
// that have any: { "2026-12-10": 2 }.
export function busyDays(calendars, from, to, hidden) {
    const out = Object.create(null);
    for (const each of shown(calendars, from, to, hidden)) {
        for (let day = each.start.date < from ? from : each.start.date; day <= each.last && day <= to; day = addDays(day, 1))
            out[day] = (out[day] ?? 0) + 1;
    }
    return out;
}

// A week of a month laid out: what lasts whole days or more than one day
// is a bar across its days, the rest a line on its day; each in the first
// free place down. `rows` is how many places a day has: a day with more
// keeps its last for "2 more…". Says { items: [{ shown, column, span,
// slot, bar, head, tail }], more: [how many a day leaves out] }; `head`
// and `tail` say the bar starts and ends in this week.
export function weekLayout(days, all, rows) {
    const nDays = days.length;
    const first = days[0], last = days[nDays - 1];
    const dayIdx = Object.create(null);
    for (let c = 0; c < nDays; ++c)
        dayIdx[days[c]] = c;
    const bars = [], lines = [];
    let barsOrdered = true, linesOrdered = true;
    let prevBar = null, prevLine = null;
    for (let i = 0; i < all.length; ++i) {
        const each = all[i];
        const endDay = each.last || each.start.date;
        if (each.start.date > last || endDay < first)
            continue;
        if (!each.reminder && (each.allDay || endDay !== each.start.date)) {
            if (barsOrdered && prevBar !== null && byStart(prevBar, each) > 0)
                barsOrdered = false;
            prevBar = each;
            bars.push(each);
        } else {
            if (linesOrdered && prevLine !== null && byStart(prevLine, each) > 0)
                linesOrdered = false;
            prevLine = each;
            lines.push(each);
        }
    }
    if (!barsOrdered)
        bars.sort(byStart);
    if (!linesOrdered)
        lines.sort(byStart);
    const taken = new Array(nDays);
    const counts = new Array(nDays);
    const more = new Array(nDays);
    for (let c = 0; c < nDays; ++c) {
        taken[c] = [];
        counts[c] = 0;
        more[c] = 0;
    }
    const candidates = [];
    const placeList = (list, isBar) => {
        for (let i = 0; i < list.length; ++i) {
            const each = list[i];
            const endDay = each.last || each.start.date;
            const fromIdx = dayIdx[each.start.date];
            const toIdx = dayIdx[endDay];
            const from = fromIdx !== undefined ? fromIdx : (each.start.date < first ? 0 : Math.max(0, daysBetween(first, each.start.date)));
            const to = Math.max(from, toIdx !== undefined ? toIdx : (endDay > last ? nDays - 1 : Math.min(nDays - 1, daysBetween(first, endDay))));
            for (let column = from; column <= to; ++column)
                ++counts[column];
            // Only slots < rows can ever be rendered; anything beyond goes directly into `more`.
            let slot = 0;
            for (; slot < rows; ++slot) {
                let free = true;
                for (let column = from; column <= to; ++column) {
                    if (taken[column][slot]) {
                        free = false;
                        break;
                    }
                }
                if (free)
                    break;
            }
            if (slot < rows) {
                for (let column = from; column <= to; ++column)
                    taken[column][slot] = true;
                candidates.push({ shown: each, column: from, span: to - from + 1, slot: slot, bar: isBar, head: each.start.date >= first, tail: endDay <= last });
            } else {
                for (let column = from; column <= to; ++column)
                    ++more[column];
            }
        }
    };
    placeList(bars, true);
    placeList(lines, false);
    const kept = [];
    for (let i = 0; i < candidates.length; ++i) {
        const item = candidates[i];
        let fits = item.slot < rows - 1;
        if (!fits && item.slot === rows - 1) {
            fits = true;
            for (let column = item.column; column < item.column + item.span; ++column) {
                if (counts[column] > rows) {
                    fits = false;
                    break;
                }
            }
        }
        if (fits) {
            kept.push(item);
        } else {
            for (let column = item.column; column < item.column + item.span; ++column)
                ++more[column];
        }
    }
    return { items: kept, more: more };
}

// A day's events with times, as blocks down the day: { shown, from, to
// (minutes into the day), lane, lanes }: those at the same time stand
// side by side. One shorter than half an hour takes as much room.
export function dayBlocks(day, all) {
    const blocks = [];
    for (const each of all) {
        if (each.allDay || each.start.date > day || each.last < day)
            continue;
        const from = each.start.date < day ? 0 : minutes(each.start.time);
        const to = each.end.date > day ? 1440 : minutes(each.end.time);
        blocks.push({ shown: each, from: from, to: Math.max(to, from), room: Math.min(1440, Math.max(to, from + 30)), lane: 0, lanes: 1 });
    }
    blocks.sort((a, b) => a.from - b.from || b.room - a.room || (a.shown.key < b.shown.key ? -1 : 1));
    let group = [], groupEnd = 0;
    const close = () => {
        const lanes = group.reduce((most, block) => Math.max(most, block.lane + 1), 1);
        for (const block of group)
            block.lanes = lanes;
        group = [];
    };
    const ends = [];
    for (const block of blocks) {
        if (group.length > 0 && block.from >= groupEnd) {
            close();
            ends.length = 0;
        }
        let lane = 0;
        while (lane < ends.length && ends[lane] > block.from)
            ++lane;
        ends[lane] = block.room;
        block.lane = lane;
        group.push(block);
        groupEnd = Math.max(groupEnd, block.room);
    }
    if (group.length > 0)
        close();
    return blocks;
}

// Tokenizes a search query into plain/structured tokens, supporting
// double-quoted phrases ("design review") and -negation (-standup).
function splitSearchTokens(query) {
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

// What a search finds: each event matching every word, quoted phrase,
// -negated term, or structured filter (location:/attendee:/calendar:/is:allday/is:repeating),
// at the next time it comes round (or its first), by when.
export function found(calendars, query, now, hidden) {
    const words = splitSearchTokens(query);
    if (words.length === 0)
        return [];
    const today = dayOf(now);
    const out = [];
    for (const calendar of calendars) {
        if (hidden !== undefined && hidden.includes(calendar.id))
            continue;
        const calName = String(calendar.name ?? "").toLowerCase();
        for (const each of calendar.events) {
            const people = (each.attendees ?? []).map(a => (a.name || "") + " " + (a.email || "")).join(" ").toLowerCase();
            const loc = String(each.location ?? "").toLowerCase();
            const where = (each.title + "\n" + each.location + "\n" + each.notes + "\n" + (each.url ?? "") + "\n" + people).toLowerCase();
            let ok = true;
            for (const rawTok of words) {
                let neg = false;
                let tok = rawTok;
                if (tok.startsWith("-") && tok.length > 1) {
                    neg = true;
                    tok = tok.slice(1);
                }
                let hit = false;
                if (tok.startsWith("location:")) {
                    hit = loc.includes(tok.slice(9));
                } else if (tok.startsWith("attendee:")) {
                    hit = people.includes(tok.slice(9));
                } else if (tok.startsWith("calendar:")) {
                    hit = calName.includes(tok.slice(9));
                } else if (tok === "is:allday") {
                    hit = !!each.allDay;
                } else if (tok === "is:repeating") {
                    hit = each.repeat !== null;
                } else {
                    hit = where.includes(tok);
                }
                if (neg ? hit : !hit) {
                    ok = false;
                    break;
                }
            }
            if (!ok)
                continue;
            const coming = each.repeat === null ? [] : occurrences(each, today, addDays(today, 800));
            out.push(shownAs(calendar, each, coming.length > 0 ? coming[0] : each.start.date));
        }
    }
    return out.sort(byStart);
}

// ---- changes (each in place; the window writes the file) ----

export function touch(each, now) {
    each.modified = now;
}

export function insert(calendar, each) {
    calendar.events.push(each);
}

// An event gone: with it, the changed copies of its times round.
export function remove(calendar, each) {
    calendar.events = calendar.events.filter(other => other !== each && !(each.recurrence === null && other.uid === each.uid));
}

function copyOf(each, day, more) {
    const span = spanOn(each, day);
    return Object.assign({}, each, {
        start: span.start, end: span.end, repeat: null, rule: "", excluded: [], added: [], recurrence: null, kept: null,
        attendees: (each.attendees ?? []).map(a => Object.assign({}, a)),
        extra: each.extra.filter(line => line.name !== "EXDATE" && line.name !== "RECURRENCE-ID"), parts: each.parts.slice(),
    }, more);
}

// One time round of a repeating event, as an event of its own that
// stands for that time (the same UID and which time it was).
export function detach(calendar, each, day) {
    const copy = copyOf(each, day, { recurrence: { date: day, time: spanOn(each, day).start.time } });
    calendar.events.push(copy);
    return copy;
}

// A repeating event cut in two at one of its times round: the old one
// ends the day before, and a new one goes on from there (it is given
// back). Cut at its first time, it is the event itself.
export function splitAt(calendar, each, day, now) {
    if (each.repeat === null || day <= each.start.date)
        return each;
    const before = countBefore(each, day);
    const rule = Object.assign({}, each.repeat, { count: each.repeat.count > 0 ? Math.max(1, each.repeat.count - before) : 0 });
    const copy = copyOf(each, day, { uid: uid(now), repeat: rule, created: now ?? each.created });
    each.repeat = Object.assign({}, each.repeat, { count: 0, until: addDays(day, -1) });
    each.rule = "";
    calendar.events.push(copy);
    return copy;
}

// One time round taken out of a repeating event.
export function removeOne(calendar, each, day) {
    if (each.repeat === null) {
        remove(calendar, each);
        return;
    }
    each.excluded = each.excluded.concat([day]);
    each.added = each.added.concat([day]);
}

// That time and all after it.
export function removeFuture(calendar, each, day) {
    if (each.repeat === null || day <= each.start.date) {
        remove(calendar, each);
        return;
    }
    each.repeat = Object.assign({}, each.repeat, { count: 0, until: addDays(day, -1) });
    each.rule = "";
}

// The same event once more (the time round shown, on its own).
export function duplicate(calendar, each, day, now) {
    const copy = copyOf(each, day, { uid: uid(now), created: now, modified: now });
    calendar.events.push(copy);
    return copy;
}

// One time an event comes round, taken up to be put down elsewhere (cut
// or copied): an event of its own, in no calendar yet.
export function lifted(each, day) {
    return copyOf(each, day, {});
}

// What was taken up put down on a day, as long as it was and at its
// time: a new event each time.
export function dropped(calendar, taken, day, now) {
    const copy = copyOf(taken, taken.start.date, { uid: uid(now), created: now, modified: now });
    shift(copy, daysBetween(taken.start.date, day), 0);
    calendar.events.push(copy);
    return copy;
}

export function setRepeat(each, rule) {
    each.repeat = rule;
    each.rule = "";
}

// An event's times set. Whole days: `end` is its last day. With times
// that end before they start, it ends when it starts.
export function place(each, start, end, allDay) {
    each.allDay = allDay;
    each.start = { date: start.date, time: allDay ? "" : start.time };
    each.end = { date: end.date, time: allDay ? "" : end.time };
    if (order(each.end, each.start) < 0)
        each.end = { date: each.start.date, time: each.start.time };
}

// Whole days or not: turned to times, it starts at `time` for an hour;
// turned to days, it keeps the days it touched.
export function setAllDay(each, allDay, time) {
    if (each.allDay === allDay)
        return;
    if (allDay) {
        place(each, each.start, { date: lastDay(each), time: "" }, true);
    } else {
        const start = { date: each.start.date, time: time ?? "09:00" };
        const end = plus({ date: each.end.date, time: start.time }, 60);
        place(each, start, end, false);
    }
}

// An event moved by days and (with times) by minutes, as long as it was.
export function shift(each, days, by) {
    const start = { date: addDays(each.start.date, days), time: each.start.time };
    const end = { date: addDays(each.end.date, days), time: each.end.time };
    if (each.allDay || by === 0)
        place(each, start, end, each.allDay);
    else
        place(each, plus(start, by), plus(end, by), false);
}

// Its end moved by minutes: never shorter than a quarter of an hour.
export function stretch(each, by) {
    if (each.allDay)
        return;
    const length = Math.max(15, minutesBetween(each.start, each.end) + by);
    place(each, each.start, plus(each.start, length), false);
}

// When something shown is, in words: "Dec 10, 2026, 9:00 AM – 10:00 AM",
// "Dec 24, 2026 – Dec 26, 2026".
export function whenText(shown, hour24) {
    if (shown.reminder)
        return dayLabel(shown.start.date) + (shown.allDay ? "" : ", " + timeText(shown.start.time, hour24));
    if (shown.allDay)
        return dayLabel(shown.start.date) + (shown.end.date === shown.start.date ? "" : " – " + dayLabel(shown.end.date));
    const from = dayLabel(shown.start.date) + ", " + timeText(shown.start.time, hour24);
    return from + " – " + (shown.end.date === shown.start.date ? "" : dayLabel(shown.end.date) + ", ") + timeText(shown.end.time, hour24);
}

// Natural-language Quick Event parser (macOS Calendar "+" popover):
// understands relative days (today, tomorrow, next Friday, on Monday),
// explicit dates (Dec 25, December 25 2027, 2026-12-25, 12/25),
// single times & ranges (7pm, 12:30pm, 14:00, 2pm-3:30pm, from 9am to 10am),
// durations (for 45 min, for 2 hours), and locations (at <Place>).
export function parseQuickEvent(input, now, defaultDuration = 60, defaultTitle = "New Event") {
    let text = String(input ?? "").trim();
    if (text === "")
        return null;

    const todayStr = dayOf(now);
    const [curYear] = parts(todayStr);
    let day = todayStr;
    let time = "";
    let duration = defaultDuration;
    let location = "";

    const parseClock = (hStr, mStr, apStr) => {
        let h = Number(hStr);
        const m = mStr ? Number(mStr) : 0;
        const ap = (apStr ?? "").toLowerCase();
        if (ap === "am" || ap === "pm") {
            if (h < 1 || h > 12) return null;
            if (ap === "pm" && h < 12) h += 12;
            else if (ap === "am" && h === 12) h = 0;
        }
        if (h < 0 || h > 23 || m < 0 || m > 59) return null;
        return two(h) + ":" + two(m);
    };

    // 1. Duration ("for 45 min", "for 1.5 hours", "for 2 hrs")
    const durRe = /\bfor\s+(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|m)\b/i;
    const durM = text.match(durRe);
    if (durM) {
        const val = Number(durM[1]);
        const unit = durM[2].toLowerCase();
        if (Number.isFinite(val) && val > 0) {
            duration = Math.min(43200, Math.max(15, Math.round(unit.startsWith("h") ? val * 60 : val)));
            text = text.replace(durRe, " ");
        }
    }

    // 2. Time range ("from 2pm to 3:30pm", "9:00am-10:30am", "14:00 - 15:30")
    const rangeRe = /\b(?:from\s+)?(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\s*(?:-|–|to)\s*(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\b/i;
    const rangeM = text.match(rangeRe);
    if (rangeM && (rangeM[2] || rangeM[3] || rangeM[5] || rangeM[6])) {
        const ap2 = rangeM[6] || rangeM[3] || "";
        const ap1 = rangeM[3] || (Number(rangeM[1]) <= 12 && ap2 ? ap2 : "");
        const t1 = parseClock(rangeM[1], rangeM[2], ap1);
        const t2 = parseClock(rangeM[4], rangeM[5], ap2);
        if (t1 && t2) {
            time = t1;
            const mins = minutesBetween({ date: day, time: t1 }, { date: day, time: t2 });
            if (mins > 0) duration = mins;
            text = text.replace(rangeRe, " ");
        }
    }

    // 3. Single time ("at 7pm", "at 12:30 pm", "14:00", "7pm", "at noon", "at midnight")
    if (time === "") {
        const inTimeRe = /\bin\s+(\d+|an?)\s+(hours?|hrs?|minutes?|mins?)\b/i;
        const inTimeM = text.match(inTimeRe);
        if (inTimeM) {
            const amt = /^an?$/i.test(inTimeM[1]) ? 1 : Number(inTimeM[1]);
            if (Number.isFinite(amt) && amt > 0 && amt <= 1000) {
                const baseMs = now instanceof Date ? now.getTime() : Number(now);
                const isHr = inTimeM[2].toLowerCase().startsWith("h");
                const target = new Date((Number.isFinite(baseMs) ? baseMs : Date.now()) + amt * (isHr ? 3600000 : 60000));
                day = dayOf(target);
                time = two(target.getHours()) + ":" + two(target.getMinutes());
                text = text.replace(inTimeRe, " ");
            }
        }
    }
    if (time === "") {
        const singleRe = /\b(?:at\s+)?(?:(\d{1,2})(?::(\d{2}))\s*(am|pm)?|(\d{1,2})\s*(am|pm))\b/i;
        const singleM = text.match(singleRe);
        if (singleM) {
            const t = singleM[1] ? parseClock(singleM[1], singleM[2], singleM[3]) : parseClock(singleM[4], "00", singleM[5]);
            if (t) {
                time = t;
                text = text.replace(singleRe, " ");
            }
        } else {
            const atNoonRe = /\bat\s+(noon|midnight)\b/i;
            const bareNoonRe = /\b(noon|midnight)\b/i;
            const noonM = text.match(atNoonRe) || text.match(bareNoonRe);
            if (noonM) {
                time = noonM[1].toLowerCase() === "noon" ? "12:00" : "00:00";
                text = text.replace(atNoonRe.test(text) ? atNoonRe : bareNoonRe, " ");
            }
        }
    }

    // 4. Relative & weekday dates ("today", "tomorrow", "tonight", "in N days/weeks", "next Friday", "on Monday")
    const relRe = /\b(today|tomorrow|tonight)\b/i;
    const relM = text.match(relRe);
    if (relM) {
        const w = relM[1].toLowerCase();
        day = w === "tomorrow" ? addDays(todayStr, 1) : todayStr;
        if (w === "tonight" && time === "")
            time = "19:00";
        text = text.replace(relRe, " ");
    } else {
        const inDaysRe = /\bin\s+(\d+)\s+(days?|weeks?)\b/i;
        const inM = text.match(inDaysRe);
        if (inM) {
            const mult = inM[2].toLowerCase().startsWith("w") ? 7 : 1;
            const delta = Number(inM[1]) * mult;
            if (Number.isFinite(delta) && delta >= 0 && delta <= 36500) {
                day = addDays(todayStr, delta);
                text = text.replace(inDaysRe, " ");
            }
        } else {
            const wdNames = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"];
            const wdShort = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];
            const wdRe = /\b(?:(on|next|this)\s+)?(sunday|monday|tuesday|wednesday|thursday|friday|saturday|sun|mon|tue|wed|thu|fri|sat)\b/i;
            const wdM = text.match(wdRe);
            if (wdM) {
                const wLow = wdM[2].toLowerCase();
                const targetWd = wdNames.indexOf(wLow) >= 0 ? wdNames.indexOf(wLow) : wdShort.indexOf(wLow);
                const curWd = weekdayOf(todayStr);
                let delta = (targetWd - curWd + 7) % 7;
                if (delta === 0 || (wdM[1] && wdM[1].toLowerCase() === "next"))
                    delta = delta === 0 ? 7 : delta;
                day = addDays(todayStr, delta);
                text = text.replace(wdRe, " ");
            }
        }
    }

    // 5. Explicit ISO or Month-Day dates ("2026-12-25", "Dec 25", "December 25, 2027", "12/25")
    const isoRe = /\b(\d{4})-(\d{2})-(\d{2})\b/;
    const isoM = text.match(isoRe);
    const isoY = isoM ? Number(isoM[1]) : 0;
    const isoMo = isoM ? Number(isoM[2]) : 0;
    const isoD = isoM ? Number(isoM[3]) : 0;
    if (isoM && isoMo >= 1 && isoMo <= 12 && isoD >= 1 && isoD <= daysIn(isoY, isoMo)) {
        day = isoM[1] + "-" + isoM[2] + "-" + isoM[3];
        text = text.replace(isoRe, " ");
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
            if (mo && d >= 1 && d <= daysIn(y, mo)) {
                let cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                if (!mdM[3] && cand < todayStr) {
                    y = curYear + 1;
                    if (d <= daysIn(y, mo))
                        cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                }
                day = cand;
                text = text.replace(mdRe, " ");
            }
        } else {
            const slashRe = /\b(?:on\s+)?(\d{1,2})\/(\d{1,2})(?:\/(\d{4}))?\b/;
            const slashM = text.match(slashRe);
            if (slashM) {
                const mo = Number(slashM[1]), d = Number(slashM[2]);
                let y = slashM[3] ? Number(slashM[3]) : curYear;
                if (mo >= 1 && mo <= 12 && d >= 1 && d <= daysIn(y, mo)) {
                    let cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                    if (!slashM[3] && cand < todayStr) {
                        y = curYear + 1;
                        if (d <= daysIn(y, mo))
                            cand = String(y).padStart(4, "0") + "-" + two(mo) + "-" + two(d);
                    }
                    day = cand;
                    text = text.replace(slashRe, " ");
                }
            }
        }
    }

    // 6. Location ("at <Place>" remaining at end)
    const locRe = /\s+at\s+([^,]+?)\s*$/i;
    const locM = text.match(locRe);
    if (locM && locM[1].trim().length > 0) {
        location = locM[1].trim();
        text = text.replace(locRe, " ");
    }

    const title = text.replace(/\s+/g, " ").replace(/^\s*(?:on|at)\s+/i, "").replace(/\s+(?:on|at)\s*$/i, "").trim() || defaultTitle;
    return { title, day, time, duration, allDay: time === "", location };
}

// Build the payload written into a macOS-compatible Calendar Archive (.icbu):
// one entry per calendar with full VCALENDAR text.
export function buildArchiveEntries(calendars) {
    return sorted(calendars).map(cal => ({
        id: cal.id,
        name: cal.name,
        color: cal.color,
        text: exportText(cal),
    }));
}

// Build a serializable print model for App.makePrintPdf(model, target, paper)
// across Month, Week, Day, and Year views.
export function buildPrintModel(view, day, today, calendars, hidden, reminderLists, remindersShown, doneReminders, firstWeekday, hour24, weekNumbers, defaultTitle = "New Event", labels = null) {
    const loc = labels && labels.locale ? labels.locale : null;
    const hd = title(view, day, loc);
    const fullTitle = (hd.bold ? (hd.bold + " " + hd.light) : hd.light).trim();
    const calMap = Object.create(null);
    for (const c of calendars)
        calMap[c.id] = c.name;

    const collect = (from, to) => {
        const own = shown(calendars, from, to, hidden);
        return remindersShown ? withReminders(own, reminderLists, from, to, doneReminders) : own;
    };

    if (view === "month") {
        const wks = monthWeeks(day, firstWeekday);
        const all = collect(wks[0][0], wks[5][6]);
        const byDay = Object.create(null);
        for (const ev of all) {
            const first = ev.start.date < wks[0][0] ? wks[0][0] : ev.start.date;
            const last = lastDay(ev) > wks[5][6] ? wks[5][6] : lastDay(ev);
            for (let cur = first; cur <= last; cur = addDays(cur, 1)) {
                if (!byDay[cur]) byDay[cur] = [];
                byDay[cur].push({
                    title: ev.title || defaultTitle,
                    color: ev.color || blue,
                    allDay: !!ev.allDay,
                    time: ev.allDay ? "" : shortTime(ev.start.time, hour24, loc),
                });
            }
        }
        const wdBase = (labels && Array.isArray(labels.weekdays) && labels.weekdays.length === 7)
            ? labels.weekdays
            : ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        const weekdays = [];
        for (let i = 0; i < 7; ++i)
            weekdays.push(wdBase[(firstWeekday + i) % 7]);
        return {
            view: "month",
            title: fullTitle,
            day,
            today,
            weekNumbers: !!weekNumbers,
            weekdays,
            weeks: wks,
            weekNums: wks.map(w => weekNumber(w[0], firstWeekday)),
            byDay,
        };
    }

    if (view === "year") {
        const yr = Number(day.slice(0, 4));
        const from = String(yr).padStart(4, "0") + "-01-01";
        const to = String(yr).padStart(4, "0") + "-12-31";
        const busySet = busyDays(calendars, from, to, hidden);
        const busy = Object.create(null);
        for (const d of Object.keys(busySet))
            busy[d] = true;
        return {
            view: "year",
            title: fullTitle,
            day,
            today,
            year: yr,
            firstWeekday,
            busy,
        };
    }

    // Day or Week schedule sections
    const allDayLabel = (labels && labels.allDay) ? labels.allDay : "All-day";
    const remindersLabel = (labels && labels.reminders) ? labels.reminders : "Reminders";
    const days = view === "week" ? weekOf(day, firstWeekday) : [day];
    const all = collect(days[0], days[days.length - 1]);
    const sections = days.map(d => {
        const items = all
            .filter(ev => ev.start.date <= d && lastDay(ev) >= d)
            .sort((a, b) => (a.allDay === b.allDay ? (a.start.time || "").localeCompare(b.start.time || "") : (a.allDay ? -1 : 1)))
            .map(ev => ({
                title: ev.title || defaultTitle,
                color: ev.color || blue,
                timeRange: ev.allDay ? allDayLabel : (shortTime(ev.start.time, hour24, loc) + " – " + shortTime(ev.end.time, hour24, loc)),
                location: ev.location || "",
                calendar: ev.reminder ? remindersLabel : (calMap[ev.calendar] || ""),
            }));
        return { heading: dayLabel(d, loc), day: d, events: items };
    });
    return {
        view,
        title: fullTitle,
        day,
        today,
        sections,
    };
}

// ---- built-in US Holidays calendar ("Other > US Holidays") ----

export const holidaysId = ":holidays";
export const holidaysColor = "#5E5CE6";

export function isHoliday(key) {
    return typeof key === "string" && key.startsWith(holidaysId + "/");
}

function pad2(n) {
    return n < 10 ? "0" + n : String(n);
}

function ymd(y, m, d) {
    return y + "-" + pad2(m) + "-" + pad2(d);
}

// Nth weekday (0=Sun..6=Sat) of a 1-indexed month, or last weekday when nth < 0.
function holidayNthWeekday(year, month, weekday, nth) {
    if (nth > 0) {
        const first = new Date(year, month - 1, 1).getDay();
        const day = 1 + ((weekday - first + 7) % 7) + (nth - 1) * 7;
        return ymd(year, month, day);
    }
    const lastDayNum = new Date(year, month, 0).getDate();
    const lastDow = new Date(year, month - 1, lastDayNum).getDay();
    const day = lastDayNum - ((lastDow - weekday + 7) % 7);
    return ymd(year, month, day);
}

// Anonymous Gregorian algorithm for Easter Sunday.
function easterSunday(year) {
    const a = year % 19;
    const b = Math.floor(year / 100);
    const c = year % 100;
    const d = Math.floor(b / 4);
    const e = b % 4;
    const f = Math.floor((b + 8) / 25);
    const g = Math.floor((b - f + 1) / 3);
    const h = (19 * a + b - d - g + 15) % 30;
    const i = Math.floor(c / 4);
    const k = c % 4;
    const l = (32 + 2 * e + 2 * i - h - k) % 7;
    const m = Math.floor((a + 11 * h + 22 * l) / 451);
    const month = Math.floor((h + l - 7 * m + 114) / 31);
    const day = ((h + l - 7 * m + 114) % 31) + 1;
    return ymd(year, month, day);
}

export function holidayEvents(fromDay, toDay) {
    if (!fromDay || !toDay || toDay < fromDay)
        return [];
    const y0 = Number(fromDay.slice(0, 4));
    const y1 = Number(toDay.slice(0, 4));
    if (isNaN(y0) || isNaN(y1))
        return [];
    const out = [];
    for (let y = y0; y <= y1; ++y) {
        const list = [
            [ymd(y, 1, 1), "New Year’s Day"],
            [holidayNthWeekday(y, 1, 1, 3), "Martin Luther King Jr. Day"],
            [ymd(y, 2, 14), "Valentine’s Day"],
            [holidayNthWeekday(y, 2, 1, 3), "Presidents’ Day"],
            [easterSunday(y), "Easter Sunday"],
            [holidayNthWeekday(y, 5, 0, 2), "Mother’s Day"],
            [holidayNthWeekday(y, 5, 1, -1), "Memorial Day"],
            [ymd(y, 6, 19), "Juneteenth"],
            [holidayNthWeekday(y, 6, 0, 3), "Father’s Day"],
            [ymd(y, 7, 4), "Independence Day"],
            [holidayNthWeekday(y, 9, 1, 1), "Labor Day"],
            [holidayNthWeekday(y, 10, 1, 2), "Indigenous Peoples’ Day"],
            [ymd(y, 10, 31), "Halloween"],
            [ymd(y, 11, 11), "Veterans Day"],
            [holidayNthWeekday(y, 11, 4, 4), "Thanksgiving Day"],
            [ymd(y, 12, 24), "Christmas Eve"],
            [ymd(y, 12, 25), "Christmas Day"],
            [ymd(y, 12, 31), "New Year’s Eve"],
        ];
        for (const [date, title] of list) {
            if (date < fromDay || date > toDay)
                continue;
            out.push({
                key: holidaysId + "/" + date + "/" + title.toLowerCase().replace(/[^a-z0-9]+/g, "-"),
                calendar: holidaysId,
                uid: "holiday-" + date,
                title: title,
                location: "",
                notes: "US Holiday",
                url: "",
                allDay: true,
                start: { date: date, time: "" },
                end: { date: date, time: "" },
                last: date,
                color: holidaysColor,
                repeats: false,
                reminder: false,
                holiday: true,
                readOnly: true,
                completed: false,
                travelMinutes: 0,
            });
        }
    }
    return out;
}

export function withHolidays(events, fromDay, toDay) {
    const hols = holidayEvents(fromDay, toDay);
    if (hols.length === 0)
        return events;
    return events.concat(hols);
}

// ---- Built-in Birthdays calendar (parsed from vCard .vcf contacts) ----

export const birthdaysId = "@birthdays";
export const birthdaysColor = "#8E8E93";

export function isBirthday(key) {
    return typeof key === "string" && key.startsWith(birthdaysId + "/");
}

// Parse one or more vCard (2.1/3.0/4.0) texts into [{ name, month, day, birthYear }].
export function parseVcardBirthdays(vcards) {
    const out = [];
    const seen = new Set();
    const maxDay = [0, 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    const unescapeVcard = s => s.replace(/\\([\\,;nN])/g, (_, c) => (c === "n" || c === "N") ? " " : c);
    for (const raw of vcards || []) {
        const unfolded = String(raw || "").replace(/^\uFEFF/, "").replace(/\r\n?/g, "\n").replace(/\n[ \t]/g, "");
        const cards = unfolded.split(/BEGIN:VCARD/i).slice(1);
        for (const card of cards) {
            const lines = card.split("\n");
            let fn = "", nField = "", bday = "", omitYear = 0;
            for (const line of lines) {
                if (/^END:VCARD/i.test(line))
                    break;
                const cut = line.indexOf(":");
                if (cut <= 0)
                    continue;
                const head = line.slice(0, cut).toUpperCase();
                const headParts = head.split(";");
                let prop = headParts[0];
                const dot = prop.lastIndexOf(".");
                if (dot >= 0)
                    prop = prop.slice(dot + 1);
                const val = line.slice(cut + 1).trim();
                if (prop === "FN" && val !== "")
                    fn = unescapeVcard(val).trim();
                else if (prop === "N" && val !== "")
                    nField = val;
                else if (prop === "BDAY" && val !== "") {
                    bday = val;
                    for (let i = 1; i < headParts.length; ++i) {
                        const om = /^X-APPLE-OMIT-YEAR=(\d{4})$/.exec(headParts[i].trim());
                        if (om)
                            omitYear = Number(om[1]);
                    }
                }
            }
            if (!bday)
                continue;
            if (!fn && nField) {
                const parts = nField.split(";").map(p => unescapeVcard(p).trim());
                fn = [parts[1] || "", parts[0] || ""].join(" ").trim();
            }
            if (!fn)
                continue;
            // Support YYYY-MM-DD, YYYYMMDD, --MM-DD, --MMDD, and ISO timestamps YYYYMMDDTHHMMSSZ
            let year = 0, month = 0, day = 0;
            let m = /^(\d{4})-?(\d{2})-?(\d{2})/.exec(bday);
            if (m) {
                year = Number(m[1]);
                month = Number(m[2]);
                day = Number(m[3]);
                if (omitYear > 0 && year === omitYear)
                    year = 0;
            } else {
                m = /^--(\d{2})-?(\d{2})/.exec(bday);
                if (m) {
                    month = Number(m[1]);
                    day = Number(m[2]);
                }
            }
            if (month < 1 || month > 12 || day < 1 || day > maxDay[month])
                continue;
            const dedup = fn.toLowerCase() + "|" + month + "|" + day;
            if (seen.has(dedup))
                continue;
            seen.add(dedup);
            out.push({ name: fn, month: month, day: day, birthYear: year });
        }
    }
    return out;
}

export function birthdayEvents(birthdays, fromDay, toDay, defaultAlert) {
    if (!birthdays || birthdays.length === 0 || !fromDay || !toDay || toDay < fromDay)
        return [];
    const y0 = Number(fromDay.slice(0, 4));
    const y1 = Number(toDay.slice(0, 4));
    if (isNaN(y0) || isNaN(y1))
        return [];
    const alertVal = (defaultAlert !== undefined && defaultAlert !== null && defaultAlert !== "" && Number.isFinite(Number(defaultAlert)))
        ? Number(defaultAlert) : null;
    const out = [];
    for (let y = y0; y <= y1; ++y) {
        const leap = (y % 4 === 0 && y % 100 !== 0) || (y % 400 === 0);
        for (const b of birthdays) {
            const d = (b.month === 2 && b.day === 29 && !leap) ? 28 : b.day;
            const date = ymd(y, b.month, d);
            if (date < fromDay || date > toDay)
                continue;
            const age = (b.birthYear > 1850 && y > b.birthYear) ? (y - b.birthYear) : 0;
            const title = age > 0 ? (b.name + "’s " + ordinal(age) + " Birthday") : (b.name + "’s Birthday");
            const asciiSlug = b.name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
            const slug = asciiSlug !== "" ? asciiSlug : encodeURIComponent(b.name.toLowerCase());
            out.push({
                key: birthdaysId + "/" + date + "/" + slug,
                calendar: birthdaysId,
                uid: "birthday-" + date + "-" + slug,
                title: title,
                location: "",
                notes: "Birthday",
                url: "",
                allDay: true,
                start: { date: date, time: "" },
                end: { date: date, time: "" },
                last: date,
                color: birthdaysColor,
                repeats: true,
                reminder: false,
                holiday: false,
                birthday: true,
                readOnly: true,
                completed: false,
                travelMinutes: 0,
                alert: alertVal,
            });
        }
    }
    return out;
}

function ordinal(n) {
    const mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 13)
        return n + "th";
    const mod10 = n % 10;
    return n + (mod10 === 1 ? "st" : mod10 === 2 ? "nd" : mod10 === 3 ? "rd" : "th");
}

export function withBirthdays(events, birthdays, fromDay, toDay, defaultAlert) {
    const bdays = birthdayEvents(birthdays, fromDay, toDay, defaultAlert);
    if (bdays.length === 0)
        return events;
    return events.concat(bdays);
}

// Parse a single VEVENT from system clipboard RFC 5545 text for Paste (⌘V).
export function parseClipboardEvent(text, now) {
    const s = String(text || "");
    if (!s.includes("BEGIN:VEVENT"))
        return null;
    const cal = parseCalendar(s, "clip", now || Date.now());
    return cal.events.length > 0 ? cal.events[0] : null;
}

const ISLAMIC_MONTHS = ["Muh", "Saf", "Rab I", "Rab II", "Jum I", "Jum II", "Raj", "Sha", "Ram", "Shaw", "Dhu Q", "Dhu H"];
const HEBREW_MONTHS = ["Tish", "Hesh", "Kis", "Tev", "Shev", "Adar", "Nis", "Iyy", "Siv", "Tam", "Av", "Elul"];

function gregorianToJdn(y, m, d) {
    const a = Math.floor((14 - m) / 12);
    const y2 = y + 4800 - a;
    const m2 = m + 12 * a - 3;
    return d + Math.floor((153 * m2 + 2) / 5) + 365 * y2 + Math.floor(y2 / 4) - Math.floor(y2 / 100) + Math.floor(y2 / 400) - 32045;
}

function islamicCivilLabel(y, m, d) {
    const jdn = gregorianToJdn(y, m, d);
    let l = jdn - 1948440 + 10632;
    const n = Math.floor((l - 1) / 10631);
    l = l - 10631 * n + 354;
    const j = Math.floor((10985 - l) / 5316) * Math.floor((50 * l) / 17719)
        + Math.floor(l / 5670) * Math.floor((43 * l) / 15238);
    l = l - Math.floor((30 - j) / 15) * Math.floor((17719 * j) / 50)
        - Math.floor(j / 16) * Math.floor((15238 * j) / 43) + 29;
    const im = Math.floor((24 * l) / 709);
    const id = l - Math.floor((709 * im) / 24);
    const mon = ISLAMIC_MONTHS[Math.max(0, Math.min(11, im - 1))];
    return id === 1 ? (mon + " 1") : String(id);
}

function synodicLunarLabel(y, m, d, isKorean) {
    const jdn = gregorianToJdn(y, m, d);
    // Reference new moon: 2000-01-06 18:14 UTC (JDN 2451550.26), mean synodic month 29.530588853 days.
    const daysSince = (jdn - 2451550.26);
    const cycle = Math.floor(daysSince / 29.530588853);
    const dayInMonth = Math.floor(daysSince - cycle * 29.530588853) + 1;
    const lDay = Math.max(1, Math.min(30, dayInMonth));
    const lMonth = ((cycle % 12) + 12) % 12 + 1;
    if (isKorean)
        return lDay === 1 ? (lMonth + ".1") : String(lDay);
    return lDay === 1 ? ("M" + lMonth + " 1") : String(lDay);
}

// Secondary alternate calendar day label for Month View (macOS Calendar Settings ▸ General):
// "chinese", "hebrew", "islamic", or "korean". Uses Intl when available with
// deterministic pure-math fallbacks so Qt V4 and Bun always produce valid labels.
export function alternateDayLabel(dayIso, kind) {
    const k = String(kind || "").toLowerCase();
    if (!dayIso || (k !== "chinese" && k !== "hebrew" && k !== "islamic" && k !== "korean"))
        return "";
    const [y, m, d] = parts(dayIso);
    if (!y || !m || !d)
        return "";
    if (typeof Intl !== "undefined" && typeof Intl.DateTimeFormat === "function") {
        try {
            const loc = k === "chinese" ? "en-u-ca-chinese"
                : k === "hebrew" ? "en-u-ca-hebrew"
                : k === "islamic" ? "en-u-ca-islamic-civil"
                : "en-u-ca-dangi";
            const fmt = new Intl.DateTimeFormat(loc, { month: "short", day: "numeric" });
            const resolved = fmt.resolvedOptions ? fmt.resolvedOptions().calendar : "";
            if (resolved && resolved !== "gregory" && resolved !== "iso8601") {
                const dt = new Date(y, m - 1, d, 12, 0, 0);
                const ps = fmt.formatToParts ? fmt.formatToParts(dt) : null;
                if (ps) {
                    const dayPart = ps.find(p => p.type === "day")?.value ?? "";
                    const monPart = ps.find(p => p.type === "month")?.value ?? "";
                    if (dayPart)
                        return dayPart === "1" && monPart ? (monPart + " 1") : dayPart;
                }
                const formatted = fmt.format(dt);
                if (formatted) return formatted;
            }
        } catch (e) {}
    }
    if (k === "islamic")
        return islamicCivilLabel(y, m, d);
    if (k === "hebrew") {
        const jdn = gregorianToJdn(y, m, d);
        const days = jdn - 2451550;
        const cycle = Math.floor(days / 29.530588853);
        const hDay = Math.max(1, Math.min(30, Math.floor(days - cycle * 29.530588853) + 1));
        const hMon = HEBREW_MONTHS[((cycle + 3) % 12 + 12) % 12];
        return hDay === 1 ? (hMon + " 1") : String(hDay);
    }
    return synodicLunarLabel(y, m, d, k === "korean");
}

// Surgical single-calendar undo/redo diff: applies ONLY the delta between
// `afterText` and `beforeText` onto the live `curText` on disk so external
// events added by sync/another window survive Undo/Redo intact. Returns
// `{ status: "conflict" }` if the exact changed event or metadata was ALSO
// modified externally (leaving the external edit untouched).
export function calendarApplyDiff(curText, calId, beforeText, afterText, stamp) {
    const hasCur = curText !== null && curText !== undefined;
    const hasBefore = beforeText !== null && beforeText !== undefined;
    const hasAfter = afterText !== null && afterText !== undefined;

    // Undoing calendar creation (before was null, after existed): refuse if external events were added!
    if (!hasBefore && hasAfter) {
        if (!hasCur)
            return { status: "conflict" };
        if (curText !== afterText)
            return { status: "conflict" };
        return { status: "ok", text: null };
    }
    // Undoing calendar deletion (before existed, after was null): refuse if a calendar with same id was recreated!
    if (hasBefore && !hasAfter) {
        if (hasCur)
            return { status: "conflict" };
        return { status: "ok", text: beforeText };
    }
    if (!hasBefore && !hasAfter)
        return { status: "conflict" };
    // Normal event/metadata edit: calendar must still exist on disk.
    if (!hasCur)
        return { status: "conflict" };
    if (beforeText === afterText)
        return { status: "conflict" };
    if (curText === afterText)
        return { status: "ok", text: beforeText };

    const ts = stamp ?? Date.now();
    const beforeCal = parseCalendar(beforeText, calId, ts);
    const afterCal = parseCalendar(afterText, calId, ts);
    const curCal = parseCalendar(curText, calId, ts);

    const groupMap = (cal) => {
        const byUid = new Map();
        const uidOrder = [];
        for (const ev of (cal.events || [])) {
            const u = String(ev.uid || "");
            if (!byUid.has(u)) {
                byUid.set(u, []);
                uidOrder.push(u);
            }
            byUid.get(u).push(ev);
        }
        const sig = new Map();
        for (const [u, list] of byUid.entries())
            sig.set(u, list.map(e => Cal.write([written(e)])).sort().join("\n"));
        return { byUid, sig, uidOrder };
    };

    const bG = groupMap(beforeCal);
    const aG = groupMap(afterCal);
    const cG = groupMap(curCal);

    const allDeltaUids = new Set();
    for (const u of bG.uidOrder) allDeltaUids.add(u);
    for (const u of aG.uidOrder) allDeltaUids.add(u);

    const changedUids = [];
    for (const u of allDeltaUids) {
        if ((bG.sig.get(u) ?? null) !== (aG.sig.get(u) ?? null))
            changedUids.push(u);
    }

    for (const u of changedUids) {
        const curSig = cG.sig.get(u) ?? null;
        const afterSig = aG.sig.get(u) ?? null;
        if (curSig !== afterSig)
            return { status: "conflict" };
    }

    const metaFields = ["name", "color", "order", "description", "ignoreAlerts", "subscriptionUrl"];
    for (const f of metaFields) {
        if (beforeCal[f] !== afterCal[f]) {
            if (curCal[f] !== afterCal[f])
                return { status: "conflict" };
            curCal[f] = beforeCal[f];
        }
    }

    // Calendar-level unknown properties (`extra`) and non-VTIMEZONE `others`
    const extraSig = (cal) => Cal.write([Cal.component("VCALENDAR", cal.extra || [], [])]);
    if (extraSig(beforeCal) !== extraSig(afterCal)) {
        if (extraSig(curCal) !== extraSig(afterCal))
            return { status: "conflict" };
        curCal.extra = (beforeCal.extra || []).slice();
    }
    const nonTz = (cal) => (cal.others || []).filter(p => p.name !== "VTIMEZONE");
    const nonTzSig = (cal) => Cal.write([Cal.component("VCALENDAR", [], nonTz(cal))]);
    if (nonTzSig(beforeCal) !== nonTzSig(afterCal)) {
        if (nonTzSig(curCal) !== nonTzSig(afterCal))
            return { status: "conflict" };
        const curTz = (curCal.others || []).filter(p => p.name === "VTIMEZONE");
        curCal.others = curTz.concat(nonTz(beforeCal));
    }

    if (changedUids.length > 0) {
        const changedSet = new Set(changedUids);
        const kept = [];
        const emitted = new Set();
        for (const ev of (curCal.events || [])) {
            const u = String(ev.uid || "");
            if (!changedSet.has(u)) {
                kept.push(ev);
            } else if (!emitted.has(u) && bG.byUid.has(u)) {
                emitted.add(u);
                for (const prevEv of bG.byUid.get(u))
                    kept.push(prevEv);
            }
        }
        // Reinsert events deleted by the action at their original neighbor position.
        const deletedInAction = bG.uidOrder.filter(u => !aG.byUid.has(u));
        for (const u of deletedInAction) {
            const bIdx = bG.uidOrder.indexOf(u);
            let insertAt = -1;
            for (let j = bIdx + 1; j < bG.uidOrder.length; ++j) {
                const pos = kept.findIndex(e => String(e.uid || "") === bG.uidOrder[j]);
                if (pos >= 0) {
                    insertAt = pos;
                    break;
                }
            }
            if (insertAt < 0) {
                for (let j = bIdx - 1; j >= 0; --j) {
                    const pos = kept.findIndex(e => String(e.uid || "") === bG.uidOrder[j]);
                    if (pos >= 0) {
                        insertAt = pos + 1;
                        break;
                    }
                }
            }
            if (insertAt < 0)
                insertAt = bIdx === 0 ? 0 : kept.length;
            const prevList = bG.byUid.get(u) || [];
            for (let k = 0; k < prevList.length; ++k)
                kept.splice(insertAt + k, 0, prevList[k]);
        }
        curCal.events = kept;
    }

    const outText = writeCalendar(curCal);
    if (outText === curText)
        return { status: "conflict" };
    return { status: "ok", text: outText };
}
