// Pure World Clock computation for Notification Center's macOS-style analog
// World Clock widget (DST-aware via IANA time zones, day/night dial detection,
// and relative hour offset formatting).

export const DEFAULT_CITIES = [
    { label: "CUP", name: "Cupertino", tz: "America/Los_Angeles" },
    { label: "NYC", name: "New York", tz: "America/New_York" },
    { label: "LON", name: "London", tz: "Europe/London" },
    { label: "TYO", name: "Tokyo", tz: "Asia/Tokyo" },
];

function zonedParts(date, timeZone) {
    const fmt = new Intl.DateTimeFormat("en-US", {
        timeZone,
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
        hour: "2-digit",
        minute: "2-digit",
        hour12: false,
    });
    const parts = {};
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
}

function asUtcMinutes(p) {
    return Math.round(Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute) / 60000);
}

export function formatHourDelta(diffMinutes) {
    const hrs = Math.round(diffMinutes / 60);
    if (hrs === 0) return "+0HRS";
    return (hrs > 0 ? "+" : "") + hrs + "HRS";
}

export function worldClocksFor(now, cities = DEFAULT_CITIES, localTz = undefined) {
    const d = now instanceof Date ? now : new Date(now || Date.now());
    const local = localTz
        ? zonedParts(d, localTz)
        : {
            year: d.getFullYear(),
            month: d.getMonth() + 1,
            day: d.getDate(),
            hour: d.getHours(),
            minute: d.getMinutes(),
        };
    const localMin = asUtcMinutes(local);

    return cities.map(city => {
        let p = local;
        try {
            p = zonedParts(d, city.tz);
        } catch (_) {
            p = local;
        }
        const diffMin = asUtcMinutes(p) - localMin;
        const night = p.hour < 6 || p.hour >= 18;
        const hourAngle = ((p.hour % 12) + p.minute / 60) * 30;
        const minuteAngle = p.minute * 6;
        return {
            label: city.label,
            name: city.name,
            tz: city.tz,
            hour: p.hour,
            minute: p.minute,
            night,
            hourAngle,
            minuteAngle,
            offset: formatHourDelta(diffMin),
        };
    });
}
