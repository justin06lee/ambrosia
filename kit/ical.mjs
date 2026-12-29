// iCalendar (RFC 5545), as much as a list of reminders needs and no less
// than a file may hold: a file is read into components (BEGIN … END), each
// with its properties in the order written and the components inside it,
// and written back the same, so what this program doesn't know about is
// kept as it came. Lines are folded at 75 octets and end CR LF, as the
// format asks. Reminders reads VTODOs through this; a calendar's VEVENTs
// are the same components.
//
// (No regular expression here reads text with `.`: a title may hold
// U+2028, which it doesn't match.)

// { name, props: [{ name, params: [[name, value]…], value }], parts: [component…] }
export function component(name, props, parts) {
    return { name: name, props: props ?? [], parts: parts ?? [] };
}

export function prop(name, value, params) {
    return { name: name, params: params ?? [], value: value };
}

// RFC 6868 caret decoding for parameter values (^n -> LF, ^' -> ", ^^ -> ^).
function unescapeParam(text) {
    if (!text.includes("^"))
        return text;
    let out = "";
    for (let i = 0; i < text.length; ++i) {
        if (text[i] === "^" && i + 1 < text.length) {
            const next = text[i + 1];
            if (next === "n") {
                out += "\n";
                ++i;
                continue;
            }
            if (next === "'") {
                out += "\"";
                ++i;
                continue;
            }
            if (next === "^") {
                out += "^";
                ++i;
                continue;
            }
        }
        out += text[i];
    }
    return out;
}

// One content line: NAME;PARAM=value;PARAM="quoted: value":the value.
function line(text) {
    const colon = text.indexOf(":");
    if (colon <= 0)
        return null;
    const semi = text.indexOf(";");
    // Fast path (~95% of iCalendar lines have no parameters before ':').
    if (semi < 0 || semi > colon) {
        return { name: text.slice(0, colon).toUpperCase(), params: [], value: text.slice(colon + 1) };
    }
    let at = semi;
    const end = text.length;
    const name = text.slice(0, semi).toUpperCase();
    const stop = (chars) => {
        const from = at;
        while (at < end && !chars.includes(text[at]))
            ++at;
        return text.slice(from, at);
    };
    const params = [];
    while (at < end && text[at] === ";") {
        ++at;
        const key = stop("=;:").toUpperCase();
        let value = "";
        if (text[at] === "=") {
            ++at;
            // One or more values, each bare or in quotes, joined by commas.
            for (;;) {
                if (text[at] === "\"") {
                    const close = text.indexOf("\"", at + 1);
                    const to = close < 0 ? end : close;
                    value += unescapeParam(text.slice(at + 1, to));
                    at = Math.min(end, to + 1);
                } else {
                    value += unescapeParam(stop(",;:"));
                }
                if (text[at] !== ",")
                    break;
                value += ",";
                ++at;
            }
        }
        params.push([key, value]);
    }
    if (text[at] !== ":" || name === "")
        return null;
    return { name: name, params: params, value: text.slice(at + 1) };
}

// A whole file: the components at its top (one VCALENDAR, as a rule).
// Lines that are no content line, and an END with no BEGIN, are dropped.
export function parse(text) {
    const cleanText = String(text ?? "").replace(/^\uFEFF/, "");
    const lines = [];
    for (const raw of cleanText.split(/\r\n|\n|\r/)) {
        // A line that starts with a space or a tab goes on from the last.
        if ((raw.startsWith(" ") || raw.startsWith("\t")) && lines.length > 0)
            lines[lines.length - 1] += raw.slice(1);
        else if (raw !== "")
            lines.push(raw);
    }
    const top = [];
    const open = [];
    for (const raw of lines) {
        const read = line(raw);
        if (read === null)
            continue;
        if (read.name === "BEGIN") {
            if (open.length >= 64)
                continue;
            const made = component(read.value.trim().toUpperCase());
            (open.length > 0 ? open[open.length - 1].parts : top).push(made);
            open.push(made);
        } else if (read.name === "END") {
            // Closes the nearest of its name (and what was left open in it).
            const name = read.value.trim().toUpperCase();
            for (let i = open.length - 1; i >= 0; --i) {
                if (open[i].name === name) {
                    open.length = i;
                    break;
                }
            }
        } else if (open.length > 0) {
            open[open.length - 1].props.push(read);
        }
    }
    return top;
}

// How many octets a character takes in UTF-8.
function octets(code) {
    return code < 0x80 ? 1 : code < 0x800 ? 2 : code < 0x10000 ? 3 : 4;
}

// A line folded: no piece longer than 75 octets, none cut inside a
// character; each piece after the first starts with a space.
export function fold(text) {
    const flat = String(text ?? "").replace(/\r\n|\r|\n/g, " ");
    let out = "", used = 0;
    for (const char of flat) {
        const size = octets(char.codePointAt(0));
        if (used + size > 75) {
            out += "\r\n ";
            used = 1;
        }
        out += char;
        used += size;
    }
    return out;
}

function parameter(value) {
    // RFC 6868 caret-encoding preserves double quotes, carets and newlines;
    // values containing delimiters are wrapped in double quotes.
    const clean = String(value).replace(/\^/g, "^^").replace(/"/g, "^'").replace(/\r\n|\r|\n/g, "^n");
    return [":", ";", ","].some(char => clean.includes(char)) ? "\"" + clean + "\"" : clean;
}

function written(part, out) {
    out.push("BEGIN:" + part.name);
    for (const each of part.props) {
        let head = each.name;
        for (const [key, value] of each.params)
            head += ";" + key + (value === "" ? "" : "=" + parameter(value));
        out.push(fold(head + ":" + each.value));
    }
    for (const inner of part.parts)
        written(inner, out);
    out.push("END:" + part.name);
}

export function write(parts) {
    const out = [];
    for (const part of parts)
        written(part, out);
    return out.join("\r\n") + "\r\n";
}

// A TEXT value as words, and words as a TEXT value.
export function unescape(value) {
    let out = "";
    for (let i = 0; i < value.length; ++i) {
        const char = value[i];
        if (char !== "\\" || i + 1 >= value.length) {
            out += char;
            continue;
        }
        const next = value[++i];
        out += next === "n" || next === "N" ? "\n" : next;
    }
    return out;
}

export function escape(text) {
    let out = "";
    for (const char of String(text)) {
        if (char === "\\" || char === ";" || char === ",")
            out += "\\" + char;
        else if (char === "\n")
            out += "\\n";
        else if (char !== "\r")
            out += char;
    }
    return out;
}

export function find(part, name) {
    return part.props.find(each => each.name === name) ?? null;
}

export function param(each, name) {
    const found = each === null ? undefined : each.params.find(pair => pair[0] === name);
    return found === undefined ? "" : found[1];
}

function two(n) {
    return (n < 10 ? "0" : "") + n;
}

function daysInMonth(year, month) {
    const d = new Date(0);
    d.setUTCFullYear(year, month, 0);
    return d.getUTCDate();
}

// A DATE or DATE-TIME value: { date: "2026-12-10", time: "09:30" (none for
// a day), utc } as written, or null when it is neither.
export function readDate(value) {
    const text = String(value ?? "").trim();
    const day = /^(\d{4})(\d{2})(\d{2})$/.exec(text);
    if (day !== null) {
        const yr = Number(day[1]), mo = Number(day[2]), da = Number(day[3]);
        if (mo < 1 || mo > 12 || da < 1 || da > daysInMonth(yr, mo))
            return null;
        return { date: day[1] + "-" + day[2] + "-" + day[3], time: "", utc: false };
    }
    const moment = /^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})?(Z?)$/i.exec(text);
    if (moment === null)
        return null;
    const yr = Number(moment[1]), mo = Number(moment[2]), da = Number(moment[3]);
    const hh = Number(moment[4]), mm = Number(moment[5]);
    const ss = moment[6] !== undefined ? Number(moment[6]) : 0;
    if (mo < 1 || mo > 12 || da < 1 || da > daysInMonth(yr, mo) || hh > 23 || mm > 59 || ss > 60)
        return null;
    return { date: moment[1] + "-" + moment[2] + "-" + moment[3], time: moment[4] + ":" + moment[5], utc: moment[7] !== "" };
}

// A moment as UTC, as CREATED and COMPLETED are written.
export function stamp(ms) {
    const at = new Date(Number.isFinite(Number(ms)) ? Number(ms) : 0);
    if (!Number.isFinite(at.getTime()))
        return "19700101T000000Z";
    return String(at.getUTCFullYear()).padStart(4, "0") + two(at.getUTCMonth() + 1) + two(at.getUTCDate()) + "T" + two(at.getUTCHours()) + two(at.getUTCMinutes()) + two(at.getUTCSeconds()) + "Z";
}

// Named zones. The engine these run in knows this computer's zone and
// no other, so what knows them is given from outside (Calendar's App, by
// Qt's zones): { here: "Europe/Berlin", offset(name, ms) } says how many
// minutes east of UTC the named zone stands at a moment (not a number
// for a name it doesn't know). With none given, a time written for a
// named zone is taken as said here.
let zones = null;
export function useZones(source) {
    zones = source ?? null;
}

// This computer's zone by name; none: not known.
export function zoneHere() {
    return zones === null ? "" : String(zones.here ?? "");
}

// Minutes east of UTC a named zone stands at a moment; null: not known.
export function zoneOffset(name, at) {
    if (name === "UTC")
        return 0;
    if (zones === null || name === "")
        return null;
    const by = Number(zones.offset(name, at));
    return Number.isFinite(by) ? by : null;
}

// The zone a line's time is written for (its TZID), where that is a
// known one other than this computer's; else none: the time is as said
// here, or the line says UTC, or a day.
export function zoneOf(line) {
    const name = line === null ? "" : param(line, "TZID");
    if (name === "" || name === zoneHere())
        return "";
    const read = readDate(line.value);
    if (read === null || read.time === "" || read.utc)
        return "";
    return zoneOffset(name, Date.now()) === null ? "" : name;
}

// A time as said in a named zone, as a moment.
export function momentIn(value, zone) {
    const text = String(value).trim();
    const read = readDate(text);
    if (read === null)
        return 0;
    const [year, month, day] = read.date.split("-").map(Number);
    const seconds = /T\d{4}(\d{2})/.exec(text);
    const [hour, minute] = read.time === "" ? [0, 0] : read.time.split(":").map(Number);
    const wall = Date.UTC(year, month - 1, day, hour, minute, seconds === null ? 0 : Number(seconds[1]));
    // (Twice: how far the zone stands depends on the moment itself.)
    const first = zoneOffset(zone, wall);
    if (first === null)
        return moment(value);
    const second = zoneOffset(zone, wall - first * 60000) ?? first;
    return wall - second * 60000;
}

// A value as a moment (milliseconds): UTC where it says so, else this
// computer's time; a day is its midnight here. 0 when it can't be read.
export function moment(value) {
    const text = String(value).trim();
    const read = readDate(text);
    if (read === null)
        return 0;
    const [year, month, day] = read.date.split("-").map(Number);
    const seconds = /T\d{4}(\d{2})/.exec(text);
    const [hour, minute] = read.time === "" ? [0, 0] : read.time.split(":").map(Number);
    const second = seconds === null ? 0 : Number(seconds[1]);
    return read.utc ? Date.UTC(year, month - 1, day, hour, minute, second) : new Date(year, month - 1, day, hour, minute, second).getTime();
}
