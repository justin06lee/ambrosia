// Days and times as Reminders and Calendar keep them: a day is
// "2026-12-10" and a time "09:30", this computer's (a reminder for nine
// is for nine wherever its owner is). Sums go by a day's noon, far from
// both midnights, so a changed clock (daylight time) never lands one on
// the wrong day. Also here: a new thing's UID, a file's name made from a
// title, and a color as a file may say it.

export function two(n) {
    return (n < 10 ? "0" : "") + n;
}

export function dayOf(ms) {
    const at = new Date(ms);
    if (!Number.isFinite(at.getTime()))
        return "";
    return at.getFullYear() + "-" + two(at.getMonth() + 1) + "-" + two(at.getDate());
}

export function timeOf(ms) {
    const at = new Date(ms);
    if (!Number.isFinite(at.getTime()))
        return "";
    return two(at.getHours()) + ":" + two(at.getMinutes());
}

export function parts(day) {
    if (typeof day !== "string")
        return [NaN, NaN, NaN];
    return day.split("-").map(Number);
}

export function noon(day) {
    const [year, month, date] = parts(day);
    if (!Number.isFinite(year) || !Number.isFinite(month) || !Number.isFinite(date))
        return new Date(NaN);
    const d = new Date(2000, 0, 1, 12, 0, 0, 0);
    d.setFullYear(year, month - 1, date);
    return d;
}

function parseIsoDay(day) {
    if (typeof day !== "string" || day.length !== 10 || day.charCodeAt(4) !== 45 || day.charCodeAt(7) !== 45)
        return null;
    const y = (day.charCodeAt(0) - 48) * 1000 + (day.charCodeAt(1) - 48) * 100 + (day.charCodeAt(2) - 48) * 10 + (day.charCodeAt(3) - 48);
    const m = (day.charCodeAt(5) - 48) * 10 + (day.charCodeAt(6) - 48);
    const d = (day.charCodeAt(8) - 48) * 10 + (day.charCodeAt(9) - 48);
    if (y < 0 || y > 9999 || m < 1 || m > 12 || d < 1 || d > 31)
        return null;
    // Validate digits were truly '0'..'9'
    for (let i = 0; i < 10; ++i) {
        if (i === 4 || i === 7)
            continue;
        const c = day.charCodeAt(i);
        if (c < 48 || c > 57)
            return null;
    }
    return [y, m, d];
}

// Howard Hinnant's exact Gregorian civil day number (1970-01-01 = 0).
function civilDays(year, month, date) {
    const y = month <= 2 ? year - 1 : year;
    const era = Math.floor(y / 400);
    const yoe = y - era * 400;
    const doy = Math.floor((153 * (month + (month > 2 ? -3 : 9)) + 2) / 5) + date - 1;
    const doe = yoe * 365 + Math.floor(yoe / 4) - Math.floor(yoe / 100) + doy;
    return era * 146097 + doe - 719468;
}

export function addDays(day, by) {
    if (typeof day !== "string" || !Number.isFinite(by) || Math.abs(by) > 3650000)
        return typeof day === "string" ? day : "";
    const step = Math.trunc(by);
    if (step === 0)
        return day;
    const at = noon(day);
    if (!Number.isFinite(at.getTime()))
        return day;
    at.setDate(at.getDate() + step);
    return Number.isFinite(at.getTime()) ? dayOf(at.getTime()) : day;
}

// Whole days from one day to another.
export function daysBetween(from, to) {
    if (from === to && typeof from === "string" && from.length === 10)
        return 0;
    const a = parseIsoDay(from), b = parseIsoDay(to);
    if (a !== null && b !== null)
        return civilDays(b[0], b[1], b[2]) - civilDays(a[0], a[1], a[2]);
    return Math.round((noon(to).getTime() - noon(from).getTime()) / 86400000);
}

// 0 is Sunday.
export function weekdayOf(day) {
    return noon(day).getDay();
}

// "9:30 AM", "오전 9:30", "9:30 ص", or "09:30" where the clock has twenty-four hours.
export function timeText(time, hour24, loc) {
    if (typeof time !== "string" || !time.includes(":"))
        return "";
    if (hour24)
        return time;
    const [hour, minute] = time.split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return "";
    const h12 = hour % 12 === 0 ? 12 : hour % 12;
    let code = "";
    if (loc && typeof loc.name === "string") {
        code = loc.name.toLowerCase();
    } else if (typeof Qt !== "undefined" && Qt && typeof Qt.locale === "function") {
        try {
            const ql = Qt.locale();
            code = ql && typeof ql.name === "string" ? ql.name.toLowerCase() : "";
        } catch (e) {}
    }
    if (code.startsWith("ko"))
        return (hour < 12 ? "오전 " : "오후 ") + h12 + ":" + two(minute);
    if (code.startsWith("ar"))
        return h12 + ":" + two(minute) + (hour < 12 ? "\u202Fص" : "\u202Fم");
    return h12 + ":" + two(minute) + (hour < 12 ? "\u202FAM" : "\u202FPM");
}

let made = 0;
export function uid(now) {
    const random = () => Math.floor(Math.random() * 0x100000000).toString(16).padStart(8, "0");
    return (now ?? Date.now()).toString(36) + "-" + (++made).toString(36) + "-" + random() + random() + "@ambrosia";
}

// A new file's name: a title in plain letters (`fallback` when it has
// none), told apart from the others' (`taken`).
export function fileId(name, taken, fallback) {
    let plain = "";
    for (const char of String(name).toLowerCase()) {
        if ((char >= "a" && char <= "z") || (char >= "0" && char <= "9"))
            plain += char;
        else if (plain !== "" && !plain.endsWith("-"))
            plain += "-";
    }
    while (plain.endsWith("-"))
        plain = plain.slice(0, -1);
    if (plain === "")
        plain = fallback;
    plain = plain.slice(0, 40);
    const used = Array.isArray(taken) ? taken : [];
    let free = plain;
    for (let n = 2; used.includes(free) && n < 100000; ++n)
        free = plain + "-" + n;
    return free;
}

// A color as #RRGGBB (a Mac writes #RRGGBBAA), or `fallback` when it is
// none.
export function colorOf(value, fallback) {
    const text = String(value).trim();
    return /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(text) ? text.slice(0, 7).toUpperCase() : fallback;
}
