// Pure World Clock computation for Notification Center's macOS-style analog
// World Clock widget (DST-aware via IANA time zones, day/night dial detection,
// and relative hour offset formatting).

export const CITY_PRESETS = [
    { label: "CUP", name: "Cupertino",     tz: "America/Los_Angeles" },
    { label: "NYC", name: "New York",      tz: "America/New_York" },
    { label: "LON", name: "London",        tz: "Europe/London" },
    { label: "TYO", name: "Tokyo",         tz: "Asia/Tokyo" },
    { label: "SEL", name: "Seoul",         tz: "Asia/Seoul" },
    { label: "PAR", name: "Paris",         tz: "Europe/Paris" },
    { label: "BER", name: "Berlin",        tz: "Europe/Berlin" },
    { label: "SYD", name: "Sydney",        tz: "Australia/Sydney" },
    { label: "SIN", name: "Singapore",     tz: "Asia/Singapore" },
    { label: "HKG", name: "Hong Kong",     tz: "Asia/Hong_Kong" },
    { label: "CHI", name: "Chicago",       tz: "America/Chicago" },
    { label: "TOR", name: "Toronto",       tz: "America/Toronto" },
    { label: "DXB", name: "Dubai",         tz: "Asia/Dubai" },
    { label: "BOM", name: "Mumbai",        tz: "Asia/Kolkata" },
    { label: "SFO", name: "San Francisco", tz: "America/Los_Angeles" },
    { label: "SEA", name: "Seattle",       tz: "America/Los_Angeles" },
    { label: "LAX", name: "Los Angeles",   tz: "America/Los_Angeles" },
    { label: "TPE", name: "Taipei",        tz: "Asia/Taipei" },
    { label: "BKK", name: "Bangkok",       tz: "Asia/Bangkok" },
    { label: "AMS", name: "Amsterdam",     tz: "Europe/Amsterdam" },
    { label: "ZRH", name: "Zurich",        tz: "Europe/Zurich" },
    { label: "IST", name: "Istanbul",      tz: "Europe/Istanbul" },
    { label: "SAO", name: "São Paulo",     tz: "America/Sao_Paulo" },
    { label: "AKL", name: "Auckland",      tz: "Pacific/Auckland" },
    { label: "UTC", name: "UTC",           tz: "UTC" },
    { label: "HNL", name: "Honolulu",      tz: "Pacific/Honolulu" },
    { label: "YVR", name: "Vancouver",     tz: "America/Vancouver" },
    { label: "MEX", name: "Mexico City",   tz: "America/Mexico_City" },
    { label: "MAD", name: "Madrid",        tz: "Europe/Madrid" },
    { label: "CAI", name: "Cairo",         tz: "Africa/Cairo" },
    { label: "DEN", name: "Denver",        tz: "America/Denver" },
    { label: "AUS", name: "Austin",        tz: "America/Chicago" },
    { label: "BOS", name: "Boston",        tz: "America/New_York" },
    { label: "MIA", name: "Miami",         tz: "America/New_York" },
    { label: "ANC", name: "Anchorage",     tz: "America/Anchorage" },
    { label: "BUE", name: "Buenos Aires",  tz: "America/Argentina/Buenos_Aires" },
    { label: "DUB", name: "Dublin",        tz: "Europe/Dublin" },
    { label: "LIS", name: "Lisbon",        tz: "Europe/Lisbon" },
    { label: "ROM", name: "Rome",          tz: "Europe/Rome" },
    { label: "STO", name: "Stockholm",     tz: "Europe/Stockholm" },
    { label: "WAR", name: "Warsaw",        tz: "Europe/Warsaw" },
    { label: "TLV", name: "Tel Aviv",      tz: "Asia/Jerusalem" },
    { label: "JNB", name: "Johannesburg",  tz: "Africa/Johannesburg" },
    { label: "DEL", name: "New Delhi",     tz: "Asia/Kolkata" },
    { label: "SHA", name: "Shanghai",      tz: "Asia/Shanghai" },
    { label: "BJS", name: "Beijing",       tz: "Asia/Shanghai" },
    { label: "KUL", name: "Kuala Lumpur",  tz: "Asia/Kuala_Lumpur" },
    { label: "JKT", name: "Jakarta",       tz: "Asia/Jakarta" },
    { label: "MNL", name: "Manila",        tz: "Asia/Manila" },
    { label: "MEL", name: "Melbourne",     tz: "Australia/Melbourne" },
];

export const DEFAULT_CITIES = CITY_PRESETS.slice(0, 4);

export function resolveCities(codes) {
    if (!Array.isArray(codes) || codes.length === 0) return DEFAULT_CITIES;
    const out = [];
    for (const raw of codes) {
        const trimmed = String(raw || "").trim();
        if (!trimmed) continue;
        const upper = trimmed.toUpperCase();
        const lower = trimmed.toLowerCase();
        const found = CITY_PRESETS.find(c => c.label === upper || c.name.toLowerCase() === lower);
        if (found && !out.some(c => c.label === found.label)) out.push(found);
        if (out.length === 4) break;
    }
    for (const fallback of DEFAULT_CITIES) {
        if (out.length >= 4) break;
        if (!out.some(c => c.label === fallback.label)) out.push(fallback);
    }
    return out;
}

// Pure-JS DST-aware UTC offset rules (standard offset in minutes + DST rule)
// for Qt QML V4 engines where Intl.DateTimeFormat is absent.
const TZ_RULES = {
    "UTC":                            { std: 0,    dst: "none" },
    "America/Los_Angeles":            { std: -480, dst: "us" },
    "America/Vancouver":              { std: -420, dst: "none" },
    "America/Denver":                 { std: -420, dst: "us" },
    "America/Chicago":                { std: -360, dst: "us" },
    "America/New_York":               { std: -300, dst: "us" },
    "America/Toronto":                { std: -300, dst: "us" },
    "America/Anchorage":              { std: -540, dst: "us" },
    "Pacific/Honolulu":               { std: -600, dst: "none" },
    "America/Mexico_City":            { std: -360, dst: "none" },
    "America/Sao_Paulo":              { std: -180, dst: "none" },
    "America/Argentina/Buenos_Aires": { std: -180, dst: "none" },
    "Europe/London":                  { std: 0,    dst: "eu" },
    "Europe/Dublin":                  { std: 0,    dst: "eu" },
    "Europe/Lisbon":                  { std: 0,    dst: "eu" },
    "Europe/Paris":                   { std: 60,   dst: "eu" },
    "Europe/Berlin":                  { std: 60,   dst: "eu" },
    "Europe/Amsterdam":               { std: 60,   dst: "eu" },
    "Europe/Zurich":                  { std: 60,   dst: "eu" },
    "Europe/Madrid":                  { std: 60,   dst: "eu" },
    "Europe/Rome":                    { std: 60,   dst: "eu" },
    "Europe/Stockholm":               { std: 60,   dst: "eu" },
    "Europe/Warsaw":                  { std: 60,   dst: "eu" },
    "Europe/Istanbul":                { std: 180,  dst: "none" },
    "Africa/Cairo":                   { std: 120,  dst: "eg" },
    "Africa/Johannesburg":            { std: 120,  dst: "none" },
    "Asia/Jerusalem":                 { std: 120,  dst: "il" },
    "Asia/Dubai":                     { std: 240,  dst: "none" },
    "Asia/Kolkata":                   { std: 330,  dst: "none" },
    "Asia/Bangkok":                   { std: 420,  dst: "none" },
    "Asia/Jakarta":                   { std: 420,  dst: "none" },
    "Asia/Singapore":                 { std: 480,  dst: "none" },
    "Asia/Hong_Kong":                 { std: 480,  dst: "none" },
    "Asia/Taipei":                    { std: 480,  dst: "none" },
    "Asia/Shanghai":                  { std: 480,  dst: "none" },
    "Asia/Kuala_Lumpur":              { std: 480,  dst: "none" },
    "Asia/Manila":                    { std: 480,  dst: "none" },
    "Asia/Tokyo":                     { std: 540,  dst: "none" },
    "Asia/Seoul":                     { std: 540,  dst: "none" },
    "Australia/Sydney":               { std: 600,  dst: "au" },
    "Australia/Melbourne":            { std: 600,  dst: "au" },
    "Pacific/Auckland":               { std: 720,  dst: "nz" },
};

function nthWeekdayUtcMs(year, month0, weekday, nth, utcHour) {
    const first = new Date(Date.UTC(year, month0, 1)).getUTCDay();
    const day = 1 + ((weekday - first + 7) % 7) + (nth - 1) * 7;
    return Date.UTC(year, month0, day, utcHour, 0, 0);
}

function lastWeekdayUtcMs(year, month0, weekday, utcHour) {
    const lastDay = new Date(Date.UTC(year, month0 + 1, 0)).getUTCDate();
    const dow = new Date(Date.UTC(year, month0, lastDay)).getUTCDay();
    const day = lastDay - ((dow - weekday + 7) % 7);
    return Date.UTC(year, month0, day, utcHour, 0, 0);
}

export function pureZonedParts(date, timeZone) {
    if (!Object.prototype.hasOwnProperty.call(TZ_RULES, timeZone))
        throw new Error("Unknown timezone: " + timeZone);
    const rule = TZ_RULES[timeZone];
    const ms = date.getTime();
    const y = date.getUTCFullYear();
    let offsetMin = rule.std;
    if (rule.dst === "us") {
        // 2nd Sunday of March 02:00 standard -> 1st Sunday of November 02:00 DST
        const start = nthWeekdayUtcMs(y, 2, 0, 2, 2) - rule.std * 60000;
        const end = nthWeekdayUtcMs(y, 10, 0, 1, 2) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "eu") {
        // Last Sunday of March 01:00 UTC -> Last Sunday of October 01:00 UTC
        const start = lastWeekdayUtcMs(y, 2, 0, 1);
        const end = lastWeekdayUtcMs(y, 9, 0, 1);
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "au") {
        // 1st Sunday of October 02:00 std -> 1st Sunday of April 03:00 dst
        const end = nthWeekdayUtcMs(y, 3, 0, 1, 3) - (rule.std + 60) * 60000;
        const start = nthWeekdayUtcMs(y, 9, 0, 1, 2) - rule.std * 60000;
        if (ms < end || ms >= start) offsetMin += 60;
    } else if (rule.dst === "nz") {
        // Last Sunday of September 02:00 std -> 1st Sunday of April 03:00 dst
        const end = nthWeekdayUtcMs(y, 3, 0, 1, 3) - (rule.std + 60) * 60000;
        const start = lastWeekdayUtcMs(y, 8, 0, 2) - rule.std * 60000;
        if (ms < end || ms >= start) offsetMin += 60;
    } else if (rule.dst === "il") {
        // Friday before last Sunday of March 02:00 std -> Last Sunday of October 02:00 dst
        const lastSunMar = lastWeekdayUtcMs(y, 2, 0, 2);
        const start = lastSunMar - 2 * 86400000 - rule.std * 60000;
        const end = lastWeekdayUtcMs(y, 9, 0, 2) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "eg") {
        // Last Friday of April 00:00 std -> Last Thursday of October 24:00 dst
        const start = lastWeekdayUtcMs(y, 3, 5, 0) - rule.std * 60000;
        const end = lastWeekdayUtcMs(y, 9, 4, 24) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    }
    const shifted = new Date(ms + offsetMin * 60000);
    return {
        year: shifted.getUTCFullYear(),
        month: shifted.getUTCMonth() + 1,
        day: shifted.getUTCDate(),
        hour: shifted.getUTCHours(),
        minute: shifted.getUTCMinutes(),
    };
}

function zonedParts(date, timeZone) {
    if (typeof Intl !== "undefined" && typeof Intl.DateTimeFormat === "function") {
        try {
            const fmt = new Intl.DateTimeFormat("en-US", {
                timeZone,
                year: "numeric",
                month: "2-digit",
                day: "2-digit",
                hour: "2-digit",
                minute: "2-digit",
                hour12: false,
            });
            const parts = Object.create(null);
            for (const p of fmt.formatToParts(date)) {
                if (p.type !== "literal") parts[p.type] = Number(p.value);
            }
            const hour = parts.hour === 24 ? 0 : (parts.hour || 0);
            return {
                year: parts.year || 1970,
                month: parts.month || 1,
                day: parts.day || 1,
                hour,
                minute: parts.minute || 0,
            };
        } catch (e) {}
    }
    return pureZonedParts(date, timeZone);
}

function asUtcMinutes(p) {
    return Math.round(Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute) / 60000);
}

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

export function cityDisplayName(city, tr = null) {
    const raw = (city && typeof city === "object") ? String(city.name || "") : String(city || "");
    return raw ? trText(tr, raw) : "";
}

export function formatHourDelta(diffMinutes, tr = null) {
    const mins = Math.round(Number(diffMinutes) || 0);
    if (mins === 0) return trText(tr, "+0HRS");
    const sign = mins > 0 ? "+" : "-";
    const abs = Math.abs(mins);
    const h = Math.floor(abs / 60);
    const rem = abs % 60;
    if (rem !== 0)
        return `${sign}${h}:${String(rem).padStart(2, "0")}`;
    if (mins > 0)
        return h === 1 ? trText(tr, "+1HR") : trFmt(tr, "+%1HRS", h);
    return h === 1 ? trText(tr, "-1HR") : trFmt(tr, "-%1HRS", h);
}

export function formatDigitalTime(hour, minute, clock24 = false, tr = null) {
    const h = ((Math.floor(Number(hour) || 0) % 24) + 24) % 24;
    const m = String(Math.max(0, Math.min(59, Math.floor(Number(minute) || 0)))).padStart(2, "0");
    if (clock24)
        return `${String(h).padStart(2, "0")}:${m}`;
    const period = h >= 12 ? trText(tr, "PM") : trText(tr, "AM");
    const h12 = h % 12 === 0 ? 12 : h % 12;
    const isKo = Boolean(tr && (tr.isKorean || trText(tr, "AM") === "오전"));
    return isKo ? `${period} ${h12}:${m}` : `${h12}:${m} ${period}`;
}

export function worldClocksFor(now, cities = DEFAULT_CITIES, localTz = undefined, tr = null) {
    const parsed = now instanceof Date ? now : new Date(now || Date.now());
    const d = Number.isFinite(parsed.getTime()) ? parsed : new Date();
    const sysLocal = {
        year: d.getFullYear(),
        month: d.getMonth() + 1,
        day: d.getDate(),
        hour: d.getHours(),
        minute: d.getMinutes(),
    };
    let local = sysLocal;
    if (localTz) {
        try {
            local = zonedParts(d, localTz);
        } catch (_) {
            local = sysLocal;
        }
    }
    const localMin = asUtcMinutes(local);

    const safeCities = Array.isArray(cities) ? cities.filter(c => c && typeof c === "object") : DEFAULT_CITIES;
    return safeCities.map(city => {
        let p = local;
        if (typeof city.tz === "string" && city.tz.trim() !== "") {
            try {
                p = zonedParts(d, city.tz);
            } catch (_) {
                p = local;
            }
        }
        const diffMin = asUtcMinutes(p) - localMin;
        const localDay = Date.UTC(local.year, local.month - 1, local.day);
        const cityDay = Date.UTC(p.year, p.month - 1, p.day);
        const dayDelta = Math.round((cityDay - localDay) / 86400000);
        const dayRel = dayDelta > 0 ? "Tomorrow" : dayDelta < 0 ? "Yesterday" : "Today";
        const night = p.hour < 6 || p.hour >= 18;
        const hourAngle = ((p.hour % 12) + p.minute / 60) * 30;
        const minuteAngle = p.minute * 6;
        return {
            label: city.label,
            name: city.name,
            displayName: trText(tr, city.name),
            tz: city.tz,
            hour: p.hour,
            minute: p.minute,
            night,
            hourAngle,
            minuteAngle,
            dayRel,
            offset: formatHourDelta(diffMin, tr),
        };
    });
}
