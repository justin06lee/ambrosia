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

export function addDays(day, by) {
    if (typeof day !== "string" || !Number.isFinite(by) || Math.abs(by) > 3650000)
        return typeof day === "string" ? day : "";
    const at = noon(day);
    if (!Number.isFinite(at.getTime()))
        return day;
    at.setDate(at.getDate() + Math.trunc(by));
    return Number.isFinite(at.getTime()) ? dayOf(at.getTime()) : day;
}

// Whole days from one day to another.
export function daysBetween(from, to) {
    return Math.round((noon(to).getTime() - noon(from).getTime()) / 86400000);
}

// 0 is Sunday.
export function weekdayOf(day) {
    return noon(day).getDay();
}

// "9:30 AM", or "09:30" where the clock has twenty-four hours.
export function timeText(time, hour24) {
    if (typeof time !== "string" || !time.includes(":"))
        return "";
    if (hour24)
        return time;
    const [hour, minute] = time.split(":").map(Number);
    if (!Number.isFinite(hour) || !Number.isFinite(minute))
        return "";
    return (hour % 12 === 0 ? 12 : hour % 12) + ":" + two(minute) + (hour < 12 ? "\u202FAM" : "\u202FPM");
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
