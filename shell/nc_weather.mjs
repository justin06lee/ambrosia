// Pure ES parser for Notification Center's Weather widget (wttr.in/?format=j1).
// Respects System Settings › Language & Region › Temperature (Celsius / Fahrenheit).

export function weatherKind(code) {
    const n = parseInt(code, 10) || 0;
    if (n === 113) return "sun";
    if (n === 116) return "partly";
    if (n === 119 || n === 122) return "cloud";
    if (n === 143 || n === 248 || n === 260) return "fog";
    if (n === 200 || n === 386 || n === 389 || n === 392 || n === 395) return "storm";
    if ((n >= 227 && n <= 230) || (n >= 323 && n <= 338) || (n >= 368 && n <= 377)) return "snow";
    if (n >= 176 && n <= 365) return "rain";
    return "partly";
}

export function weatherGlyph(kind, night = false) {
    switch (kind) {
        case "sun": return night ? "☽" : "☀";
        case "partly": return night ? "☁" : "⛅";
        case "cloud": return "☁";
        case "fog": return "〰";
        case "rain": return "☂";
        case "snow": return "❄";
        case "storm": return "⚡";
        default: return "☀";
    }
}

function formatHour(hhmm, clock24) {
    const h = Math.floor((parseInt(hhmm, 10) || 0) / 100) % 24;
    if (clock24) return String(h).padStart(2, "0");
    if (h === 0) return "12AM";
    if (h < 12) return `${h}AM`;
    if (h === 12) return "12PM";
    return `${h - 12}PM`;
}

export function parseWttrJson(raw, useFahrenheit = false, clock24 = false) {
    if (!raw || typeof raw !== "string") return null;
    let data;
    try {
        data = JSON.parse(raw);
    } catch (_) {
        return null;
    }
    const cur = data?.current_condition?.[0];
    if (!cur) return null;

    const area = data?.nearest_area?.[0];
    const city = area?.areaName?.[0]?.value || area?.region?.[0]?.value || "Local Weather";
    const tempVal = parseInt(useFahrenheit ? cur.temp_F : cur.temp_C, 10);
    if (!Number.isFinite(tempVal)) return null;

    const cond = cur.weatherDesc?.[0]?.value || "Clear";
    const kind = weatherKind(cur.weatherCode);
    const day0 = data?.weather?.[0];
    const highVal = day0 ? parseInt(useFahrenheit ? day0.maxtempF : day0.maxtempC, 10) : tempVal;
    const lowVal = day0 ? parseInt(useFahrenheit ? day0.mintempF : day0.mintempC, 10) : tempVal;

    const hourlyRaw = Array.isArray(day0?.hourly) ? day0.hourly : [];
    const hourly = hourlyRaw.slice(0, 5).map(slot => {
        const t = parseInt(useFahrenheit ? slot.tempF : slot.tempC, 10);
        const k = weatherKind(slot.weatherCode);
        return {
            label: formatHour(slot.time, clock24),
            temp: Number.isFinite(t) ? `${t}°` : "--",
            kind: k,
            glyph: weatherGlyph(k, false),
        };
    });

    const obs = String(cur.localObsDateTime || "");
    const pm = obs.toUpperCase().includes("PM");
    const am = obs.toUpperCase().includes("AM");
    const hMatch = obs.match(/(\d{1,2}):\d{2}/);
    let hour = hMatch ? parseInt(hMatch[1], 10) : 12;
    if (pm && hour < 12) hour += 12;
    if (am && hour === 12) hour = 0;
    const night = hour < 6 || hour >= 19;

    return {
        city,
        temp: `${tempVal}°`,
        unit: useFahrenheit ? "°F" : "°C",
        condition: cond,
        kind,
        glyph: weatherGlyph(kind, night),
        high: Number.isFinite(highVal) ? `H:${highVal}°` : "",
        low: Number.isFinite(lowVal) ? `L:${lowVal}°` : "",
        night,
        hourly,
    };
}
