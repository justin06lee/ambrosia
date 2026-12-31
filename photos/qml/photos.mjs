// What Photos says and where it puts things, apart from any window: how a
// day, a time and a stretch of days are written, how many pictures go
// across a grid, where an arrow key leads, how a picture fits its view.
// The pictures themselves, and what is kept about them, are the Library's
// (src/library.h).

export const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const short = months.map(name => name.slice(0, 3));

let _cachedLocale = undefined;
let _cachedCode = undefined;
function activeLocale() {
    if (_cachedLocale !== undefined)
        return _cachedLocale;
    try {
        if (typeof Qt !== "undefined" && Qt.locale) {
            _cachedLocale = Qt.locale();
            _cachedCode = String(_cachedLocale.name || "").toLowerCase();
            return _cachedLocale;
        }
    } catch (_e) {}
    _cachedLocale = null;
    _cachedCode = "";
    return null;
}
function localeCode() {
    if (_cachedCode === undefined)
        activeLocale();
    return _cachedCode || "";
}

// 1234567 as "1,234,567".
export function grouped(count) {
    if (!Number.isFinite(count))
        return "0";
    return String(Math.round(count)).replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

// "1 Photo", "1,234 Photos"; with films among them, "12 Photos, 1 Video";
// of films alone, "3 Videos". `count` is all of them, `videos` how many
// of those are films.
export function countText(count, videos = 0) {
    const safeVideos = Math.max(0, Number(videos) || 0);
    const photos = Math.max(0, (Number(count) || 0) - safeVideos);
    const films = grouped(safeVideos) + (safeVideos === 1 ? " Video" : " Videos");
    if (safeVideos > 0 && photos <= 0)
        return films;
    return grouped(photos) + (photos === 1 ? " Photo" : " Photos") + (safeVideos > 0 ? ", " + films : "");
}

// A film's length, or how far into it: "0:07", "1:05", "1:02:03".
export function clock(ms) {
    if (!Number.isFinite(ms) || ms <= 0)
        return "0:00";
    const all = Math.max(0, Math.round(ms / 1000));
    const hours = Math.floor(all / 3600), minutes = Math.floor(all % 3600 / 60), seconds = all % 60;
    const two = number => String(number).padStart(2, "0");
    return hours > 0 ? hours + ":" + two(minutes) + ":" + two(seconds) : minutes + ":" + two(seconds);
}

// "December 10, 2026".
export function dayTitle(stamp) {
    const when = new Date(stamp);
    if (!Number.isFinite(when.getTime()))
        return "";
    return months[when.getMonth()] + " " + when.getDate() + ", " + when.getFullYear();
}

export function localeDayTitle(stamp) {
    const when = new Date(stamp);
    if (!Number.isFinite(when.getTime()))
        return "";
    const code = localeCode();
    if (code.startsWith("ko"))
        return when.getFullYear() + "년 " + (when.getMonth() + 1) + "월 " + when.getDate() + "일";
    if (code.startsWith("ar")) {
        const loc = activeLocale();
        if (loc && loc.toString)
            return loc.toString(when, "d MMMM yyyy");
    }
    return dayTitle(stamp);
}

// "3:41 PM", or "15:41" where the clock has twenty-four hours.
export function timeText(stamp, hour24) {
    const when = new Date(stamp);
    if (!Number.isFinite(when.getTime()))
        return "";
    const minutes = String(when.getMinutes()).padStart(2, "0");
    if (hour24)
        return String(when.getHours()).padStart(2, "0") + ":" + minutes;
    const hours = when.getHours() % 12 === 0 ? 12 : when.getHours() % 12;
    return hours + ":" + minutes + (when.getHours() < 12 ? "\u202FAM" : "\u202FPM");
}

export function localeTimeText(stamp, hour24) {
    const when = new Date(stamp);
    if (!Number.isFinite(when.getTime()))
        return "";
    if (hour24)
        return timeText(stamp, true);
    const code = localeCode();
    if (code.startsWith("ko")) {
        const minutes = String(when.getMinutes()).padStart(2, "0");
        const hours = when.getHours() % 12 === 0 ? 12 : when.getHours() % 12;
        return (when.getHours() < 12 ? "오전 " : "오후 ") + hours + ":" + minutes;
    }
    if (code.startsWith("ar")) {
        const loc = activeLocale();
        if (loc && loc.toString)
            return loc.toString(when, "h:mm AP");
    }
    return timeText(stamp, false);
}

// The days a view's pictures were taken on, from the first to the last:
// "Dec 10, 2026", "Dec 8 – 10, 2026", "Nov 28 – Dec 3, 2026",
// "Dec 30, 2025 – Jan 2, 2026".
export function rangeTitle(first, last) {
    const a = new Date(Math.min(first, last)), b = new Date(Math.max(first, last));
    if (!Number.isFinite(a.getTime()) || !Number.isFinite(b.getTime()))
        return "";
    const day = when => short[when.getMonth()] + " " + when.getDate();
    if (a.getFullYear() !== b.getFullYear())
        return day(a) + ", " + a.getFullYear() + " – " + day(b) + ", " + b.getFullYear();
    if (a.getMonth() !== b.getMonth())
        return day(a) + " – " + day(b) + ", " + b.getFullYear();
    if (a.getDate() !== b.getDate())
        return day(a) + " – " + b.getDate() + ", " + b.getFullYear();
    return day(a) + ", " + a.getFullYear();
}

export function localeRangeTitle(first, last) {
    const a = new Date(Math.min(first, last)), b = new Date(Math.max(first, last));
    if (!Number.isFinite(a.getTime()) || !Number.isFinite(b.getTime()))
        return "";
    const code = localeCode();
    if (code.startsWith("ko")) {
        if (a.getFullYear() !== b.getFullYear())
            return a.getFullYear() + "년 " + (a.getMonth() + 1) + "월 " + a.getDate() + "일 – "
                + b.getFullYear() + "년 " + (b.getMonth() + 1) + "월 " + b.getDate() + "일";
        if (a.getMonth() !== b.getMonth())
            return a.getFullYear() + "년 " + (a.getMonth() + 1) + "월 " + a.getDate() + "일 – "
                + (b.getMonth() + 1) + "월 " + b.getDate() + "일";
        if (a.getDate() !== b.getDate())
            return a.getFullYear() + "년 " + (a.getMonth() + 1) + "월 " + a.getDate() + "일 – " + b.getDate() + "일";
        return a.getFullYear() + "년 " + (a.getMonth() + 1) + "월 " + a.getDate() + "일";
    }
    if (code.startsWith("ar")) {
        const loc = activeLocale();
        if (loc && loc.toString) {
            if (a.getFullYear() !== b.getFullYear())
                return loc.toString(a, "d MMM yyyy") + " – " + loc.toString(b, "d MMM yyyy");
            if (a.getMonth() !== b.getMonth())
                return loc.toString(a, "d MMM") + " – " + loc.toString(b, "d MMM yyyy");
            if (a.getDate() !== b.getDate())
                return a.getDate() + " – " + loc.toString(b, "d MMM yyyy");
            return loc.toString(a, "d MMM yyyy");
        }
    }
    return rangeTitle(first, last);
}

// A picture's size in millions of pixels: "12 MP", "0.3 MP".
export function megapixels(width, height) {
    const millions = width * height / 1e6;
    if (!Number.isFinite(millions) || millions <= 0)
        return "";
    return (millions >= 1 ? String(Math.round(millions)) : (Math.round(millions * 10) / 10).toFixed(1)) + " MP";
}

// How wide a grid's pictures are at each step of the slider, about.
export const zooms = [56, 84, 120, 168, 236, 340];

// A grid `width` across at a step of the slider, its pictures `gap`
// apart: how many go across, and how wide each whole-pixel cell is (a
// cell is a picture and the gap after it), with what is left over put
// before the first.
export function layout(width, zoom, gap) {
    const w = Number.isFinite(width) && width > 0 ? width : 1;
    const g = Number.isFinite(gap) && gap >= 0 ? gap : 0;
    const z = Number.isFinite(zoom) ? Math.round(zoom) : 0;
    const want = zooms[Math.max(0, Math.min(zooms.length - 1, z))];
    const columns = Math.max(1, Math.round((w + g) / (want + g)));
    const cell = Math.max(1, Math.floor((w + g) / columns));
    return { columns: columns, cell: cell, size: Math.max(1, cell - g), left: Math.floor((w + g - columns * cell) / 2) };
}

// The thumbnails kept come in three sizes, by their shorter side: the
// smallest that is no smaller than a cell's pixels.
export function tier(pixels) {
    return pixels <= 256 ? 256 : pixels <= 512 ? 512 : 1024;
}

// Where an arrow leads from a row of `count` laid `columns` across:
// "left", "right", "up", "down", "home", "end". At an edge it stays.
export function step(row, key, columns, count) {
    if (count <= 0)
        return -1;
    if (row < 0)
        return key === "left" || key === "up" || key === "end" ? count - 1 : 0;
    switch (key) {
    case "left": return Math.max(0, row - 1);
    case "right": return Math.min(count - 1, row + 1);
    case "up": return row - columns >= 0 ? row - columns : row;
    case "down": return row + columns < count ? row + columns : (Math.floor(row / columns) < Math.floor((count - 1) / columns) ? count - 1 : row);
    case "home": return 0;
    case "end": return count - 1;
    }
    return row;
}

// The pictures a rectangle dragged over a grid crosses: `count` of them
// laid `columns` across, each in the corner of a cell `cell` wide and
// tall, itself `size` across (the rest is the gap after it). The corners
// are measured from the first picture's. A run [first, last] for each
// line of pictures crossed.
export function banded(x0, y0, x1, y1, columns, cell, size, count) {
    if (columns <= 0 || cell <= 0 || count <= 0)
        return [];
    const left = Math.min(x0, x1), right = Math.max(x0, x1), top = Math.min(y0, y1), bottom = Math.max(y0, y1);
    // The first whose picture reaches past the near edge, the last that
    // starts before the far one.
    const firstColumn = Math.max(0, Math.floor((left - size) / cell) + 1);
    const lastColumn = Math.min(columns - 1, Math.floor(right / cell));
    const firstLine = Math.max(0, Math.floor((top - size) / cell) + 1);
    const lastLine = Math.min(Math.ceil(count / columns) - 1, Math.floor(bottom / cell));
    const runs = [];
    if (firstColumn > lastColumn)
        return runs;
    for (let line = firstLine; line <= lastLine; ++line) {
        const first = line * columns + firstColumn, last = Math.min(count - 1, line * columns + lastColumn);
        if (first <= last)
            runs.push([first, last]);
    }
    return runs;
}

// What is chosen while a rectangle is dragged: the pictures it crosses;
// with Shift held, those and what was chosen before; with Command, what
// was chosen before with the crossed ones turned over. `before` and the
// answer are objects by path.
export function bandChoice(before, crossed, mode) {
    const src = before || Object.create(null);
    const next = Object.create(null);
    let count = 0;
    if (mode === "add" || mode === "toggle") {
        for (const path of Object.keys(src)) {
            if (src[path] === true) {
                next[path] = true;
                ++count;
            }
        }
    }
    for (const path of crossed || []) {
        if (mode === "toggle" && Object.prototype.hasOwnProperty.call(src, path) && src[path] === true) {
            if (next[path] === true) {
                delete next[path];
                --count;
            }
        } else if (next[path] !== true) {
            next[path] = true;
            ++count;
        }
    }
    return { picked: next, count: count };
}

// The slide after (or before) the one at `at` of `count`: round again
// from the first after the last.
export function slideAfter(at, by, count) {
    if (count <= 0)
        return -1;
    return ((at + by) % count + count) % count;
}

// A picture `width` by `height` in a view: as large as fits, and no
// larger than it is.
export function fit(width, height, viewWidth, viewHeight) {
    if (width <= 0 || height <= 0 || viewWidth <= 0 || viewHeight <= 0)
        return { width: 0, height: 0 };
    const scale = Math.min(1, viewWidth / width, viewHeight / height);
    return { width: width * scale, height: height * scale };
}

// A name no album has yet: "Untitled Album", then "Untitled Album 2".
export function freshName(taken, wanted) {
    const set = new Set(taken || []);
    if (!set.has(wanted))
        return wanted;
    for (let n = 2; n < 100000; ++n) {
        const candidate = wanted + " " + n;
        if (!set.has(candidate))
            return candidate;
    }
    return wanted + " " + Date.now();
}

// The slider's place (0 to 1) for a zoom between 1 and `most`, and back:
// each step along it multiplies, as a Mac's does.
export function zoomAt(place, most) {
    return Math.pow(Math.max(1, most), Math.max(0, Math.min(1, place)));
}
export function placeOf(zoom, most) {
    return most <= 1 ? 0 : Math.max(0, Math.min(1, Math.log(Math.max(1, zoom)) / Math.log(most)));
}

// Parse comma/semicolon-separated keywords, deduplicating case-insensitively.
export function parseKeywords(raw) {
    const out = [];
    const seen = new Set();
    for (const part of String(raw ?? "").split(/[,;]+/)) {
        const clean = part.trim();
        const low = clean.toLowerCase();
        if (clean !== "" && !seen.has(low)) {
            seen.add(low);
            out.push(clean);
        }
    }
    return out;
}

export function formatKeywords(list) {
    return (list ?? []).join(", ");
}

export const slideshowTransitions = ["Dissolve", "Slide", "Push", "Fade"];
export const slideshowSpeeds = [3000, 4500, 7000];
export const videoSpeeds = [0.5, 1, 1.5, 2];

export function formatSpeed(rate) {
    const n = Number(rate);
    const r = (Number.isFinite(n) && n > 0) ? n : 1;
    return (Number.isInteger(r) ? String(r) : r.toFixed(1)) + "×";
}

export function clampTrimRange(startMs, endMs, durationMs) {
    const dur = Math.max(0, Math.round(Number(durationMs) || 0));
    if (dur <= 0)
        return { start: 0, end: 0 };
    const minSpan = Math.min(250, dur);
    let s = Math.max(0, Math.min(dur - minSpan, Math.round(Number(startMs) || 0)));
    let e = Math.max(s + minSpan, Math.min(dur, Math.round(Number(endMs) || dur)));
    return { start: s, end: e };
}

export function nextChoice(list, current) {
    if (!list || list.length === 0)
        return current;
    const idx = list.indexOf(current);
    return list[(idx + 1) % list.length];
}

export function slideshowTargetName(title) {
    let clean = String(title ?? "")
        .replace(/[\x00-\x1f\x7f]/g, "")
        .replace(/[\/\\:*?"<>|]/g, " ")
        .trim()
        .replace(/^\.+/, "")
        .trim();
    if (clean === "." || clean === "..")
        clean = "";
    return (clean !== "" ? clean : "Slideshow") + ".mp4";
}

export function slideshowMusicLabel(path) {
    const raw = String(path ?? "").trim();
    if (raw === "")
        return "Music";
    const base = raw.split("/").pop().replace(/\.[^.]+$/, "");
    return base.length > 18 ? base.slice(0, 17) + "…" : (base || "Music");
}

export function formatSlideshowDuration(count, holdMs) {
    const c = Number(count);
    const h = Number(holdMs);
    const safeCount = Number.isFinite(c) && c > 0 ? c : 0;
    const safeHold = Number.isFinite(h) && h >= 1000 ? h : 4500;
    const totalSec = Math.max(0, Math.round((safeCount * safeHold) / 1000));
    if (!Number.isFinite(totalSec))
        return "0:00";
    const hours = Math.floor(totalSec / 3600);
    const mins = Math.floor((totalSec % 3600) / 60);
    const secs = totalSec % 60;
    if (hours > 0)
        return hours + ":" + String(mins).padStart(2, "0") + ":" + String(secs).padStart(2, "0");
    return mins + ":" + String(secs).padStart(2, "0");
}
