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

function formatHour(hhmm, clock24, tr = null) {
    const h = ((Math.floor((parseInt(hhmm, 10) || 0) / 100) % 24) + 24) % 24;
    if (clock24) return String(h).padStart(2, "0");
    const h12 = h % 12 === 0 ? 12 : h % 12;
    const pm = h >= 12;
    const amLoc = _trW(tr, "AM");
    const pmLoc = _trW(tr, "PM");
    const isKo = Boolean(tr && (tr.isKorean || amLoc === "오전"));
    if (!tr || (!isKo && amLoc === "AM" && pmLoc === "PM"))
        return `${h12}${pm ? "PM" : "AM"}`;
    const period = pm ? pmLoc : amLoc;
    return isKo ? `${period} ${h12}` : `${h12} ${period}`;
}

function _trW(tr, s) {
    return (tr && typeof tr.t === "function") ? tr.t(s) : s;
}
function _fmtW(tr, s, ...args) {
    if (tr && typeof tr.fmt === "function")
        return tr.fmt(s, ...args);
    let out = String(s);
    for (let i = 0; i < args.length; ++i)
        out = out.replace("%" + (i + 1), String(args[i]));
    return out;
}

function formatWeekday(dateStr, index, tr = null) {
    if (index === 0) return _trW(tr, "Today");
    const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(String(dateStr || ""));
    if (!m) return _fmtW(tr, "Day %1", index + 1);
    const d = new Date(Date.UTC(parseInt(m[1], 10), parseInt(m[2], 10) - 1, parseInt(m[3], 10)));
    if (!Number.isFinite(d.getTime())) return _fmtW(tr, "Day %1", index + 1);
    const names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    return names[d.getUTCDay()] ? _trW(tr, names[d.getUTCDay()]) : _fmtW(tr, "Day %1", index + 1);
}

function formatAstroTime(raw, clock24, tr = null) {
    const s = String(raw || "").trim();
    if (!s) return s;
    const m = /^(\d{1,2}):(\d{2})\s*(AM|PM)$/i.exec(s);
    if (!m) return s;
    let h = parseInt(m[1], 10);
    const min = m[2];
    const pm = m[3].toUpperCase() === "PM";
    if (clock24) {
        if (pm && h < 12) h += 12;
        if (!pm && h === 12) h = 0;
        return `${String(h).padStart(2, "0")}:${min}`;
    }
    const amLoc = _trW(tr, "AM");
    const pmLoc = _trW(tr, "PM");
    const isKo = Boolean(tr && (tr.isKorean || amLoc === "오전"));
    if (!tr || (!isKo && amLoc === "AM" && pmLoc === "PM"))
        return s;
    const h12 = h % 12 === 0 ? 12 : h % 12;
    const period = pm ? pmLoc : amLoc;
    return isKo ? `${period} ${h12}:${min}` : `${h12}:${min} ${period}`;
}

function minutesOfClock(raw) {
    const m = /^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$/i.exec(String(raw || "").trim());
    if (!m) return -1;
    let h = parseInt(m[1], 10);
    const min = parseInt(m[2], 10);
    if (!Number.isFinite(h) || !Number.isFinite(min)) return -1;
    if (m[3]) {
        const pm = m[3].toUpperCase() === "PM";
        if (pm && h < 12) h += 12;
        if (!pm && h === 12) h = 0;
    }
    return h * 60 + min;
}

export function parseWttrJson(raw, useFahrenheit = false, clock24 = false, tr = null) {
    if (!raw || typeof raw !== "string") return null;
    let data;
    try {
        data = JSON.parse(raw);
    } catch (e) {
        return null;
    }
    const cur = data?.current_condition?.[0];
    if (!cur) return null;

    const area = data?.nearest_area?.[0];
    const city = area?.areaName?.[0]?.value || area?.region?.[0]?.value || _trW(tr, "Local Weather");
    const tempVal = parseInt(useFahrenheit ? cur.temp_F : cur.temp_C, 10);
    if (!Number.isFinite(tempVal)) return null;

    const feelsVal = parseInt(useFahrenheit ? cur.FeelsLikeF : cur.FeelsLikeC, 10);
    const humidityVal = parseInt(cur.humidity, 10);
    const uvVal = parseInt(cur.uvIndex, 10);
    const windVal = parseInt(useFahrenheit ? cur.windspeedMiles : cur.windspeedKmph, 10);

    const cond = _trW(tr, cur.weatherDesc?.[0]?.value || "Clear");
    const kind = weatherKind(cur.weatherCode);
    const daysRaw = Array.isArray(data?.weather) ? data.weather : [];
    const day0 = daysRaw[0];
    const highVal = day0 ? parseInt(useFahrenheit ? day0.maxtempF : day0.maxtempC, 10) : tempVal;
    const lowVal = day0 ? parseInt(useFahrenheit ? day0.mintempF : day0.mintempC, 10) : tempVal;

    const obs = String(cur.localObsDateTime || "");
    const pm = obs.toUpperCase().includes("PM");
    const am = obs.toUpperCase().includes("AM");
    const hmMatch = obs.match(/(\d{1,2}):(\d{2})/);
    let hour = hmMatch ? parseInt(hmMatch[1], 10) : 12;
    const obsMinute = hmMatch ? Math.max(0, Math.min(59, parseInt(hmMatch[2], 10) || 0)) : 0;
    if (pm && hour < 12) hour += 12;
    if (am && hour === 12) hour = 0;
    hour = Math.max(0, Math.min(23, Number.isFinite(hour) ? hour : 12));
    const obsTotalMin = hour * 60 + obsMinute;

    const astro = day0?.astronomy?.[0];
    const sunriseMin = minutesOfClock(astro?.sunrise);
    const sunsetMin = minutesOfClock(astro?.sunset);
    const night = sunriseMin >= 0 && sunsetMin > sunriseMin
        ? (obsTotalMin < sunriseMin || obsTotalMin >= sunsetMin)
        : (hour < 6 || hour >= 19);

    const hourlyRaw = Array.isArray(day0?.hourly) ? day0.hourly : [];
    let selectedSlots = hourlyRaw.slice(0, 5);
    if (hourlyRaw.length > 5) {
        const bucket = Math.floor(hour / 3) * 3;
        let startIdx = hourlyRaw.findIndex(slot => Math.floor((parseInt(slot.time, 10) || 0) / 100) >= bucket);
        if (startIdx < 0) startIdx = hourlyRaw.length;
        const day1Hourly = Array.isArray(daysRaw[1]?.hourly) ? daysRaw[1].hourly : [];
        selectedSlots = hourlyRaw.slice(startIdx).concat(day1Hourly).slice(0, 5);
    }
    const hourly = selectedSlots.filter(slot => slot && typeof slot === "object").map(slot => {
        const t = parseInt(useFahrenheit ? slot.tempF : slot.tempC, 10);
        const k = weatherKind(slot.weatherCode);
        const slotHour = ((Math.floor((parseInt(slot.time, 10) || 0) / 100) % 24) + 24) % 24;
        const slotMin = slotHour * 60;
        const slotNight = sunriseMin >= 0 && sunsetMin > sunriseMin
            ? (slotMin < sunriseMin || slotMin >= sunsetMin)
            : (slotHour < 6 || slotHour >= 19);
        return {
            label: formatHour(slot.time, clock24, tr),
            temp: Number.isFinite(t) ? `${t}°` : "--",
            kind: k,
            glyph: weatherGlyph(k, slotNight),
        };
    });

    const dailyParsed = daysRaw.slice(0, 3).filter(d => d && typeof d === "object").map((d, idx) => {
        const lo = parseInt(useFahrenheit ? d.mintempF : d.mintempC, 10);
        const hi = parseInt(useFahrenheit ? d.maxtempF : d.maxtempC, 10);
        const slots = Array.isArray(d.hourly) ? d.hourly : [];
        const mid = slots[Math.min(4, Math.max(0, slots.length - 1))] || slots[0];
        const dk = weatherKind(mid ? mid.weatherCode : cur.weatherCode);
        return {
            label: formatWeekday(d.date, idx, tr),
            low: Number.isFinite(lo) ? `${lo}°` : "--",
            high: Number.isFinite(hi) ? `${hi}°` : "--",
            lowVal: Number.isFinite(lo) ? lo : tempVal,
            highVal: Number.isFinite(hi) ? hi : tempVal,
            kind: dk,
            glyph: weatherGlyph(dk, false),
        };
    });
    let spanMin = Infinity;
    let spanMax = -Infinity;
    for (let i = 0; i < dailyParsed.length; ++i) {
        if (dailyParsed[i].lowVal < spanMin) spanMin = dailyParsed[i].lowVal;
        if (dailyParsed[i].highVal > spanMax) spanMax = dailyParsed[i].highVal;
    }
    if (!Number.isFinite(spanMin) || !Number.isFinite(spanMax) || spanMax <= spanMin) {
        spanMin = tempVal - 5;
        spanMax = tempVal + 5;
    }
    const daily = dailyParsed.map(d => ({
        label: d.label,
        low: d.low,
        high: d.high,
        kind: d.kind,
        glyph: d.glyph,
        barStart: Math.max(0, Math.min(1, (d.lowVal - spanMin) / (spanMax - spanMin))),
        barEnd: Math.max(0, Math.min(1, (d.highVal - spanMin) / (spanMax - spanMin))),
    }));

    const sunrise = formatAstroTime(astro?.sunrise, clock24, tr);
    const sunset = formatAstroTime(astro?.sunset, clock24, tr);
    const maxRain = hourlyRaw.reduce((best, slot) => {
        const p = parseInt(slot?.chanceofrain, 10);
        return Number.isFinite(p) && p > best ? p : best;
    }, -1);
    const precipChance = maxRain >= 0 ? `${maxRain}%` : "";

    return {
        city,
        temp: `${tempVal}°`,
        unit: useFahrenheit ? "°F" : "°C",
        feelsLike: Number.isFinite(feelsVal) ? `${feelsVal}°` : `${tempVal}°`,
        humidity: Number.isFinite(humidityVal) ? `${humidityVal}%` : "",
        uvIndex: Number.isFinite(uvVal) ? `${uvVal}` : "",
        wind: Number.isFinite(windVal) ? `${windVal} ${useFahrenheit ? "mph" : "km/h"}` : "",
        sunrise,
        sunset,
        precipChance,
        condition: cond,
        kind,
        glyph: weatherGlyph(kind, night),
        high: Number.isFinite(highVal) ? `H:${highVal}°` : "",
        low: Number.isFinite(lowVal) ? `L:${lowVal}°` : "",
        night,
        hourly,
        daily,
    };
}
