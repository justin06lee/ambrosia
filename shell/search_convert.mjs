// Pure Spotlight math evaluator and unit converter (no dependencies; runs in QML & Bun).

const LENGTH = {
    mm: { factor: 0.001, label: "mm" }, millimeter: { factor: 0.001, label: "mm" }, millimeters: { factor: 0.001, label: "mm" },
    cm: { factor: 0.01, label: "cm" }, centimeter: { factor: 0.01, label: "cm" }, centimeters: { factor: 0.01, label: "cm" },
    m: { factor: 1, label: "m" }, meter: { factor: 1, label: "m" }, meters: { factor: 1, label: "m" }, metre: { factor: 1, label: "m" }, metres: { factor: 1, label: "m" },
    km: { factor: 1000, label: "km" }, kilometer: { factor: 1000, label: "km" }, kilometers: { factor: 1000, label: "km" }, kilometre: { factor: 1000, label: "km" }, kilometres: { factor: 1000, label: "km" },
    in: { factor: 0.0254, label: "in" }, inch: { factor: 0.0254, label: "in" }, inches: { factor: 0.0254, label: "in" },
    ft: { factor: 0.3048, label: "ft" }, foot: { factor: 0.3048, label: "ft" }, feet: { factor: 0.3048, label: "ft" },
    yd: { factor: 0.9144, label: "yd" }, yard: { factor: 0.9144, label: "yd" }, yards: { factor: 0.9144, label: "yd" },
    mi: { factor: 1609.344, label: "mi" }, mile: { factor: 1609.344, label: "mi" }, miles: { factor: 1609.344, label: "mi" },
    nmi: { factor: 1852, label: "nmi" },
};

const MASS = {
    mg: { factor: 0.001, label: "mg" },
    g: { factor: 1, label: "g" }, gram: { factor: 1, label: "g" }, grams: { factor: 1, label: "g" },
    kg: { factor: 1000, label: "kg" }, kilogram: { factor: 1000, label: "kg" }, kilograms: { factor: 1000, label: "kg" },
    oz: { factor: 28.349523125, label: "oz" }, ounce: { factor: 28.349523125, label: "oz" }, ounces: { factor: 28.349523125, label: "oz" },
    lb: { factor: 453.59237, label: "lb" }, lbs: { factor: 453.59237, label: "lb" }, pound: { factor: 453.59237, label: "lb" }, pounds: { factor: 453.59237, label: "lb" },
    st: { factor: 6350.29318, label: "st" }, stone: { factor: 6350.29318, label: "st" },
    t: { factor: 1000000, label: "t" }, tonne: { factor: 1000000, label: "t" }, tonnes: { factor: 1000000, label: "t" },
    ton: { factor: 907184.74, label: "ton" }, tons: { factor: 907184.74, label: "ton" },
};

const VOLUME = {
    ml: { factor: 1, label: "mL" }, milliliter: { factor: 1, label: "mL" }, milliliters: { factor: 1, label: "mL" },
    l: { factor: 1000, label: "L" }, liter: { factor: 1000, label: "L" }, liters: { factor: 1000, label: "L" }, litre: { factor: 1000, label: "L" }, litres: { factor: 1000, label: "L" },
    tsp: { factor: 4.92892159375, label: "tsp" },
    tbsp: { factor: 14.78676478125, label: "tbsp" },
    floz: { factor: 29.5735295625, label: "fl oz" }, "fl oz": { factor: 29.5735295625, label: "fl oz" },
    cup: { factor: 236.5882365, label: "cups" }, cups: { factor: 236.5882365, label: "cups" },
    pt: { factor: 473.176473, label: "pt" }, pint: { factor: 473.176473, label: "pt" }, pints: { factor: 473.176473, label: "pt" },
    qt: { factor: 946.352946, label: "qt" }, quart: { factor: 946.352946, label: "qt" }, quarts: { factor: 946.352946, label: "qt" },
    gal: { factor: 3785.411784, label: "gal" }, gallon: { factor: 3785.411784, label: "gal" }, gallons: { factor: 3785.411784, label: "gal" },
};

const DATA = {
    b: { factor: 1, label: "B" }, byte: { factor: 1, label: "B" }, bytes: { factor: 1, label: "B" },
    kb: { factor: 1e3, label: "KB" }, mb: { factor: 1e6, label: "MB" }, gb: { factor: 1e9, label: "GB" }, tb: { factor: 1e12, label: "TB" }, pb: { factor: 1e15, label: "PB" },
    kib: { factor: 1024, label: "KiB" }, mib: { factor: 1024 ** 2, label: "MiB" }, gib: { factor: 1024 ** 3, label: "GiB" }, tib: { factor: 1024 ** 4, label: "TiB" },
};

const SPEED = {
    "m/s": { factor: 1, label: "m/s" }, mps: { factor: 1, label: "m/s" },
    "km/h": { factor: 1 / 3.6, label: "km/h" }, kph: { factor: 1 / 3.6, label: "km/h" }, kmh: { factor: 1 / 3.6, label: "km/h" },
    mph: { factor: 0.44704, label: "mph" },
    kn: { factor: 1852 / 3600, label: "kn" }, knot: { factor: 1852 / 3600, label: "kn" }, knots: { factor: 1852 / 3600, label: "kn" },
};

const AREA = {
    mm2: { factor: 1e-6, label: "mm²" }, cm2: { factor: 1e-4, label: "cm²" },
    m2: { factor: 1, label: "m²" }, sqm: { factor: 1, label: "m²" },
    km2: { factor: 1e6, label: "km²" },
    in2: { factor: 0.00064516, label: "in²" }, sqin: { factor: 0.00064516, label: "in²" },
    ft2: { factor: 0.09290304, label: "ft²" }, sqft: { factor: 0.09290304, label: "ft²" },
    yd2: { factor: 0.83612736, label: "yd²" },
    acre: { factor: 4046.8564224, label: "acres" }, acres: { factor: 4046.8564224, label: "acres" },
    ha: { factor: 10000, label: "ha" }, hectare: { factor: 10000, label: "ha" }, hectares: { factor: 10000, label: "ha" },
};

const TIME = {
    ms: { factor: 0.001, label: "ms" },
    s: { factor: 1, label: "s" }, sec: { factor: 1, label: "s" }, second: { factor: 1, label: "s" }, seconds: { factor: 1, label: "s" },
    min: { factor: 60, label: "min" }, minute: { factor: 60, label: "min" }, minutes: { factor: 60, label: "min" },
    h: { factor: 3600, label: "hr" }, hr: { factor: 3600, label: "hr" }, hour: { factor: 3600, label: "hr" }, hours: { factor: 3600, label: "hr" },
    d: { factor: 86400, label: "days" }, day: { factor: 86400, label: "days" }, days: { factor: 86400, label: "days" },
    wk: { factor: 604800, label: "weeks" }, week: { factor: 604800, label: "weeks" }, weeks: { factor: 604800, label: "weeks" },
    yr: { factor: 31557600, label: "years" }, year: { factor: 31557600, label: "years" }, years: { factor: 31557600, label: "years" },
};

const ANGLE = {
    deg: { factor: 1, label: "°" }, degree: { factor: 1, label: "°" }, degrees: { factor: 1, label: "°" },
    rad: { factor: 180 / Math.PI, label: "rad" }, radian: { factor: 180 / Math.PI, label: "rad" }, radians: { factor: 180 / Math.PI, label: "rad" },
};

const GROUPS = [LENGTH, MASS, VOLUME, DATA, SPEED, AREA, TIME, ANGLE];

const TEMP = {
    c: "c", "°c": "c", celsius: "c",
    f: "f", "°f": "f", fahrenheit: "f",
    k: "k", kelvin: "k",
};

const DEFAULT_RATES = {
    EUR: 1, USD: 1.08, GBP: 0.85, JPY: 162, KRW: 1480, CAD: 1.48, AUD: 1.65,
    CHF: 0.96, CNY: 7.82, HKD: 8.42, SGD: 1.45, TWD: 34.8, INR: 90.5,
    MXN: 18.6, BRL: 5.55, SEK: 11.3, NOK: 11.6, DKK: 7.46, NZD: 1.79,
};

const CURRENCY_ALIASES = {
    $: "USD", usd: "USD", dollar: "USD", dollars: "USD",
    "€": "EUR", eur: "EUR", euro: "EUR", euros: "EUR",
    "£": "GBP", gbp: "GBP",
    "¥": "JPY", jpy: "JPY", yen: "JPY",
    "₩": "KRW", krw: "KRW", won: "KRW",
    cad: "CAD", aud: "AUD", chf: "CHF", cny: "CNY", rmb: "CNY", yuan: "CNY",
    hkd: "HKD", sgd: "SGD", twd: "TWD", inr: "INR", rupee: "INR", rupees: "INR",
    mxn: "MXN", peso: "MXN", pesos: "MXN", brl: "BRL", sek: "SEK", nok: "NOK",
    dkk: "DKK", nzd: "NZD",
};

const ZERO_DECIMAL_CURRENCIES = { JPY: true, KRW: true };

function resolveCurrency(token, rates) {
    const t = String(token ?? "").trim();
    if (!t) return null;
    const low = t.toLowerCase();
    if (CURRENCY_ALIASES[low]) return CURRENCY_ALIASES[low];
    const up = t.toUpperCase();
    if (/^[A-Z]{3}$/.test(up) && ((rates && rates[up] > 0) || DEFAULT_RATES[up] > 0))
        return up;
    return null;
}

function formatMoney(value, code) {
    if (!Number.isFinite(value)) return "";
    if (ZERO_DECIMAL_CURRENCIES[code])
        return `${Math.round(value).toLocaleString("en-US")} ${code}`;
    return `${value.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} ${code}`;
}

function formatNum(value) {
    if (!Number.isFinite(value)) return "";
    const abs = Math.abs(value);
    if (abs === 0) return "0";
    if (abs >= 1e12 || (abs > 0 && abs < 1e-6))
        return value.toPrecision(6).replace(/\.?0+e/, "e");
    const rounded = Number(value.toFixed(abs >= 100 ? 2 : abs >= 1 ? 4 : 6));
    return String(rounded);
}

function convertTemp(value, fromKey, toKey) {
    let c = value;
    if (fromKey === "f") c = (value - 32) * 5 / 9;
    else if (fromKey === "k") c = value - 273.15;
    if (toKey === "c") return { out: c, label: "°C" };
    if (toKey === "f") return { out: c * 9 / 5 + 32, label: "°F" };
    return { out: c + 273.15, label: "K" };
}

export function convertUnits(raw, rates = null) {
    const s = String(raw ?? "").trim();
    if (!s) return null;

    // Prefix-symbol currency query: "$100 to eur", "€45 in £", "¥10000 to usd", "₩50000 in usd"
    const symCur = s.match(/^([$€£¥₩])\s*([-+]?\d[\d,]*(?:\.\d+)?)\s+(?:to|in|as|->)\s+([$€£¥₩]|[a-zA-Z]{3,10})$/i);
    if (symCur) {
        const fromCode = resolveCurrency(symCur[1], rates);
        const toCode = resolveCurrency(symCur[3], rates);
        const val = parseFloat(symCur[2].replace(/,/g, ""));
        const table = Object.assign({}, DEFAULT_RATES, rates || {});
        if (fromCode && toCode && fromCode !== toCode && Number.isFinite(val) && table[fromCode] > 0 && table[toCode] > 0) {
            const converted = (val / table[fromCode]) * table[toCode];
            const ans = formatMoney(converted, toCode);
            return { answer: ans, copyValue: ans, detail: `${formatMoney(val, fromCode)} =` };
        }
    }

    // Compound feet & inches: "5 ft 10 in to cm" or "5'10\" to cm"
    const comp = s.match(/^(\d+(?:\.\d+)?)\s*(?:ft|feet|foot|')\s*(\d+(?:\.\d+)?)\s*(?:in|inch|inches|")?\s+(?:to|in|as|->)\s+([a-zA-Z°/²2\s]+)$/i);
    if (comp) {
        const feet = parseFloat(comp[1]);
        const inches = parseFloat(comp[2]);
        const toKey = comp[3].trim().toLowerCase();
        const target = LENGTH[toKey];
        if (target) {
            const meters = (feet * 12 + inches) * 0.0254;
            const num = formatNum(meters / target.factor);
            return { answer: `${num} ${target.label}`, copyValue: num, detail: `${feet} ft ${inches} in =` };
        }
    }

    const m = s.match(/^([-+]?\d[\d,]*(?:\.\d+)?)\s*([$€£¥₩]|[a-zA-Z°/²2]+(?:\s+oz)?)\s+(?:to|in|as|->)\s+([$€£¥₩]|[a-zA-Z°/²2]+(?:\s+oz)?)$/i);
    if (!m) return null;
    const value = parseFloat(m[1].replace(/,/g, ""));
    if (!Number.isFinite(value)) return null;
    const fromKey = m[2].trim().toLowerCase().replace(/\s+/g, " ");
    const toKey = m[3].trim().toLowerCase().replace(/\s+/g, " ");
    if (fromKey === toKey) return null;

    if (TEMP[fromKey] && TEMP[toKey]) {
        const res = convertTemp(value, TEMP[fromKey], TEMP[toKey]);
        const num = formatNum(res.out);
        const fromSym = TEMP[fromKey] === "c" ? "°C" : TEMP[fromKey] === "f" ? "°F" : "K";
        return { answer: `${num} ${res.label}`, copyValue: num, detail: `${formatNum(value)} ${fromSym} =` };
    }

    for (const group of GROUPS) {
        const a = group[fromKey], b = group[toKey];
        if (a && b) {
            const num = formatNum((value * a.factor) / b.factor);
            return { answer: `${num} ${b.label}`, copyValue: num, detail: `${formatNum(value)} ${a.label} =` };
        }
    }

    const fromCode = resolveCurrency(m[2], rates);
    const toCode = resolveCurrency(m[3], rates);
    if (fromCode && toCode && fromCode !== toCode) {
        const table = Object.assign({}, DEFAULT_RATES, rates || {});
        if (table[fromCode] > 0 && table[toCode] > 0) {
            const converted = (value / table[fromCode]) * table[toCode];
            const ans = formatMoney(converted, toCode);
            return { answer: ans, copyValue: ans, detail: `${formatMoney(value, fromCode)} =` };
        }
    }
    return null;
}

export function parseWebTarget(raw) {
    const s = String(raw ?? "").trim();
    if (!s || /\s/.test(s)) return null;
    if (/^https?:\/\/[^\s/$.?#].[^\s]*$/i.test(s))
        return { url: s, display: s.replace(/^https?:\/\//i, "") };
    if (/^localhost(:\d+)?(\/\S*)?$/i.test(s))
        return { url: "http://" + s, display: s };
    if (/^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+(?:com|org|net|io|dev|edu|gov|ai|app|co|me|gg|uk|jp|kr|de|fr|ca|au)(?::\d+)?(?:\/\S*)?$/i.test(s))
        return { url: "https://" + s, display: s };
    return null;
}

export function parseLocalItems(text) {
    const out = [];
    for (const line of String(text ?? "").split(/\r?\n/)) {
        if (!line) continue;
        const parts = line.split("\t");
        if (parts.length < 3) continue;
        const kind = parts[0];
        const title = (parts[1] ?? "").trim();
        const detail = (parts[2] ?? "").trim();
        const extra = (parts[3] ?? "").trim();
        if (!title) continue;
        if (kind === "note" || kind === "event" || kind === "reminder")
            out.push({ kind, title, detail, extra });
    }
    return out;
}

const MATH_FUNCS = {
    sqrt: Math.sqrt, cbrt: Math.cbrt, abs: Math.abs,
    sin: Math.sin, cos: Math.cos, tan: Math.tan,
    asin: Math.asin, acos: Math.acos, atan: Math.atan,
    ln: Math.log, log: Math.log10, log10: Math.log10, log2: Math.log2,
    floor: Math.floor, ceil: Math.ceil, round: Math.round, exp: Math.exp,
};

export function evaluateMath(raw) {
    const trimmed = String(raw ?? "").trim();
    if (!trimmed) return undefined;

    // Natural percentage phrases: "20% of 85", "15% off 200", "20% tip on 64"
    const pctOf = trimmed.match(/^([-+]?\d+(?:\.\d+)?)\s*%\s+(?:of|tip\s+on)\s+([-+]?\d[\d,]*(?:\.\d+)?)$/i);
    if (pctOf) {
        const val = (parseFloat(pctOf[1]) / 100) * parseFloat(pctOf[2].replace(/,/g, ""));
        return Number.isFinite(val) ? String(parseFloat(val.toPrecision(12))) : undefined;
    }
    const pctOff = trimmed.match(/^([-+]?\d+(?:\.\d+)?)\s*%\s+off\s+([-+]?\d[\d,]*(?:\.\d+)?)$/i);
    if (pctOff) {
        const base = parseFloat(pctOff[2].replace(/,/g, ""));
        const val = base * (1 - parseFloat(pctOff[1]) / 100);
        return Number.isFinite(val) ? String(parseFloat(val.toPrecision(12))) : undefined;
    }

    const src = trimmed
        .replace(/[×]/g, "*")
        .replace(/÷/g, "/")
        .replace(/(\d)\s*[xX]\s*(\d)/g, "$1*$2")
        .replace(/[\s,]/g, "");

    // Must contain an operator or math function/constant so plain numbers ("42") don't trigger Calculator.
    const hasOp = /[-+*/%^]/.test(src.replace(/^[-+]/, "")) || /^[a-z]+\(/i.test(src) || /\b(pi|tau)\b/i.test(src);
    if (!hasOp || /[^a-zA-Z0-9.+\-*/%^()]/.test(src)) return undefined;

    let at = 0;
    const peek = () => src[at];
    function primary() {
        if (peek() === "(") {
            at++;
            const val = sum();
            if (peek() !== ")") throw 0;
            at++;
            return val;
        }
        const ident = /^[a-zA-Z][a-zA-Z0-9]*/.exec(src.slice(at));
        if (ident) {
            const name = ident[0].toLowerCase();
            at += ident[0].length;
            if (name === "pi") return Math.PI;
            if (name === "tau") return Math.PI * 2;
            if (name === "e") return Math.E;
            if (MATH_FUNCS[name] && peek() === "(") {
                at++;
                const arg = sum();
                if (peek() !== ")") throw 0;
                at++;
                return MATH_FUNCS[name](arg);
            }
            throw 0;
        }
        const num = /^(\d+\.?\d*|\.\d+)/.exec(src.slice(at));
        if (!num) throw 0;
        at += num[0].length;
        return parseFloat(num[0]);
    }
    function unary() {
        if (peek() === "-") { at++; return -unary(); }
        if (peek() === "+") { at++; return unary(); }
        const base = primary();
        if (peek() === "^") { at++; return Math.pow(base, unary()); }
        return base;
    }
    function product() {
        let val = unary();
        while (peek() === "*" || peek() === "/" || peek() === "%") {
            const op = src[at++];
            const right = unary();
            val = op === "*" ? val * right : op === "/" ? val / right : val % right;
        }
        return val;
    }
    function sum() {
        let val = product();
        while (peek() === "+" || peek() === "-") {
            const op = src[at++];
            const right = product();
            val = op === "+" ? val + right : val - right;
        }
        return val;
    }
    try {
        const val = sum();
        if (at !== src.length || !Number.isFinite(val)) return undefined;
        return String(parseFloat(val.toPrecision(12)));
    } catch (e) {
        return undefined;
    }
}

const WORLD_CITIES = {
    utc: { name: "UTC", tz: "UTC" }, gmt: { name: "GMT", tz: "UTC" },
    sf: { name: "San Francisco", tz: "America/Los_Angeles" },
    "san francisco": { name: "San Francisco", tz: "America/Los_Angeles" },
    cupertino: { name: "Cupertino", tz: "America/Los_Angeles" },
    la: { name: "Los Angeles", tz: "America/Los_Angeles" },
    "los angeles": { name: "Los Angeles", tz: "America/Los_Angeles" },
    seattle: { name: "Seattle", tz: "America/Los_Angeles" },
    chicago: { name: "Chicago", tz: "America/Chicago" },
    nyc: { name: "New York", tz: "America/New_York" },
    "new york": { name: "New York", tz: "America/New_York" },
    toronto: { name: "Toronto", tz: "America/Toronto" },
    london: { name: "London", tz: "Europe/London" },
    paris: { name: "Paris", tz: "Europe/Paris" },
    berlin: { name: "Berlin", tz: "Europe/Berlin" },
    zurich: { name: "Zurich", tz: "Europe/Zurich" },
    dubai: { name: "Dubai", tz: "Asia/Dubai" },
    singapore: { name: "Singapore", tz: "Asia/Singapore" },
    "hong kong": { name: "Hong Kong", tz: "Asia/Hong_Kong" },
    taipei: { name: "Taipei", tz: "Asia/Taipei" },
    shanghai: { name: "Shanghai", tz: "Asia/Shanghai" },
    seoul: { name: "Seoul", tz: "Asia/Seoul" },
    tokyo: { name: "Tokyo", tz: "Asia/Tokyo" },
    sydney: { name: "Sydney", tz: "Australia/Sydney" },
};

function rgbToHsl(r, g, b) {
    const rn = r / 255, gn = g / 255, bn = b / 255;
    const max = Math.max(rn, gn, bn), min = Math.min(rn, gn, bn);
    let h = 0, s = 0;
    const l = (max + min) / 2;
    if (max !== min) {
        const d = max - min;
        s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
        if (max === rn) h = (gn - bn) / d + (gn < bn ? 6 : 0);
        else if (max === gn) h = (bn - rn) / d + 2;
        else h = (rn - gn) / d + 4;
        h /= 6;
    }
    return `hsl(${Math.round(h * 360)}, ${Math.round(s * 100)}%, ${Math.round(l * 100)}%)`;
}

export function evaluateQuickInfo(raw, now = new Date()) {
    const s = String(raw ?? "").trim();
    if (!s) return null;
    const low = s.toLowerCase();

    // World clock queries: "time in tokyo", "what time in london"
    const timeM = low.match(/^(?:what\s+)?time\s+(?:in|at)\s+([a-z\s]+)$/);
    if (timeM) {
        const city = WORLD_CITIES[timeM[1].trim()];
        if (city) {
            try {
                const d = now instanceof Date ? now : new Date(now);
                const tStr = new Intl.DateTimeFormat("en-US", {
                    timeZone: city.tz, hour: "numeric", minute: "2-digit", hour12: true,
                }).format(d);
                const dStr = new Intl.DateTimeFormat("en-US", {
                    timeZone: city.tz, weekday: "short", month: "short", day: "numeric",
                }).format(d);
                return { answer: `${tStr} · ${dStr}`, copyValue: tStr, detail: `${city.name} (${city.tz})`, category: "World Clock", icon: "preferences-system-time" };
            } catch (_) {}
        }
    }

    // Hex / binary / octal literals & conversions: "0xff", "0b101010", "255 in hex", "42 to bin"
    const litHex = s.match(/^0x([0-9a-f]{1,12})$/i);
    if (litHex) {
        const n = parseInt(litHex[1], 16);
        return { answer: String(n), copyValue: String(n), detail: `${s} = ${n} (0b${n.toString(2)})`, category: "Conversion", icon: "accessories-calculator" };
    }
    const litBin = s.match(/^0b([01]{1,48})$/i);
    if (litBin) {
        const n = parseInt(litBin[1], 2);
        return { answer: String(n), copyValue: String(n), detail: `${s} = ${n} (0x${n.toString(16).toUpperCase()})`, category: "Conversion", icon: "accessories-calculator" };
    }
    const baseConv = low.match(/^(\d+)\s+(?:to|in|as)\s+(hex|hexadecimal|bin|binary|oct|octal)$/);
    if (baseConv) {
        const n = parseInt(baseConv[1], 10);
        if (Number.isSafeInteger(n)) {
            const target = baseConv[2];
            const ans = target.startsWith("hex") ? ("0x" + n.toString(16).toUpperCase())
                : target.startsWith("bin") ? ("0b" + n.toString(2))
                : ("0o" + n.toString(8));
            return { answer: ans, copyValue: ans, detail: `${n} in ${target}`, category: "Conversion", icon: "accessories-calculator" };
        }
    }

    // Color lookup: "#007aff" or "rgb(0, 122, 255)"
    const hexColor = s.match(/^#([0-9a-f]{6})$/i);
    if (hexColor) {
        const r = parseInt(hexColor[1].slice(0, 2), 16);
        const g = parseInt(hexColor[1].slice(2, 4), 16);
        const b = parseInt(hexColor[1].slice(4, 6), 16);
        const rgb = `rgb(${r}, ${g}, ${b})`;
        return { answer: rgb, copyValue: rgb, detail: `${s.toLowerCase()} · ${rgbToHsl(r, g, b)}`, category: "Color", icon: "color-management" };
    }
    const rgbColor = low.match(/^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$/);
    if (rgbColor) {
        const r = Number(rgbColor[1]), g = Number(rgbColor[2]), b = Number(rgbColor[3]);
        if (r <= 255 && g <= 255 && b <= 255) {
            const hex = "#" + [r, g, b].map(v => v.toString(16).padStart(2, "0")).join("");
            return { answer: hex, copyValue: hex, detail: `rgb(${r}, ${g}, ${b}) · ${rgbToHsl(r, g, b)}`, category: "Color", icon: "color-management" };
        }
    }

    // Calendar date distance: "days until 2027-01-01" / "days since 2026-01-01"
    const daysM = low.match(/^days\s+(until|since)\s+(\d{4}-\d{2}-\d{2})$/);
    if (daysM) {
        const d = now instanceof Date ? now : new Date(now);
        const todayUtc = Date.UTC(d.getFullYear(), d.getMonth(), d.getDate());
        const [y, m, day] = daysM[2].split("-").map(Number);
        const targetUtc = Date.UTC(y, m - 1, day);
        if (Number.isFinite(targetUtc)) {
            const diff = Math.round((daysM[1] === "until" ? (targetUtc - todayUtc) : (todayUtc - targetUtc)) / 86400000);
            const ans = `${diff} ${Math.abs(diff) === 1 ? "day" : "days"}`;
            const targetFmt = new Intl.DateTimeFormat("en-US", { timeZone: "UTC", weekday: "short", month: "short", day: "numeric", year: "numeric" }).format(new Date(targetUtc));
            return { answer: ans, copyValue: String(diff), detail: `${daysM[1] === "until" ? "Until" : "Since"} ${targetFmt}`, category: "Date", icon: "org.ambrosia.calendar" };
        }
    }

    // Quick UUID v4 generator
    if (low === "uuid" || low === "guid") {
        const hex = "0123456789abcdef";
        let out = "";
        for (let i = 0; i < 36; i++) {
            if (i === 8 || i === 13 || i === 18 || i === 23) out += "-";
            else if (i === 14) out += "4";
            else if (i === 19) out += hex[(Math.floor(Math.random() * 4) + 8)];
            else out += hex[Math.floor(Math.random() * 16)];
        }
        return { answer: out, copyValue: out, detail: "Generated UUID v4 (Return to copy)", category: "Conversion", icon: "accessories-calculator" };
    }
    return null;
}
