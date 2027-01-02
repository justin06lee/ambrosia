// Pure Spotlight math evaluator and unit converter (no dependencies; runs in QML & Bun).

function nullMap(obj) {
    return Object.assign(Object.create(null), obj);
}

const LENGTH = nullMap({
    nm: { factor: 1e-9, label: "nm" }, nanometer: { factor: 1e-9, label: "nm" }, nanometers: { factor: 1e-9, label: "nm" },
    um: { factor: 1e-6, label: "µm" }, "µm": { factor: 1e-6, label: "µm" }, micrometer: { factor: 1e-6, label: "µm" }, micrometers: { factor: 1e-6, label: "µm" },
    mm: { factor: 0.001, label: "mm" }, millimeter: { factor: 0.001, label: "mm" }, millimeters: { factor: 0.001, label: "mm" },
    cm: { factor: 0.01, label: "cm" }, centimeter: { factor: 0.01, label: "cm" }, centimeters: { factor: 0.01, label: "cm" },
    m: { factor: 1, label: "m" }, meter: { factor: 1, label: "m" }, meters: { factor: 1, label: "m" }, metre: { factor: 1, label: "m" }, metres: { factor: 1, label: "m" },
    km: { factor: 1000, label: "km" }, kilometer: { factor: 1000, label: "km" }, kilometers: { factor: 1000, label: "km" }, kilometre: { factor: 1000, label: "km" }, kilometres: { factor: 1000, label: "km" },
    in: { factor: 0.0254, label: "in" }, inch: { factor: 0.0254, label: "in" }, inches: { factor: 0.0254, label: "in" },
    ft: { factor: 0.3048, label: "ft" }, foot: { factor: 0.3048, label: "ft" }, feet: { factor: 0.3048, label: "ft" },
    yd: { factor: 0.9144, label: "yd" }, yard: { factor: 0.9144, label: "yd" }, yards: { factor: 0.9144, label: "yd" },
    mi: { factor: 1609.344, label: "mi" }, mile: { factor: 1609.344, label: "mi" }, miles: { factor: 1609.344, label: "mi" },
    nmi: { factor: 1852, label: "nmi" },
    au: { factor: 149597870700, label: "AU" },
    ly: { factor: 9460730472580800, label: "ly" },
});

const MASS = nullMap({
    ug: { factor: 1e-6, label: "µg" }, mcg: { factor: 1e-6, label: "µg" }, "µg": { factor: 1e-6, label: "µg" },
    mg: { factor: 0.001, label: "mg" },
    ct: { factor: 0.2, label: "ct" }, carat: { factor: 0.2, label: "ct" }, carats: { factor: 0.2, label: "ct" },
    g: { factor: 1, label: "g" }, gram: { factor: 1, label: "g" }, grams: { factor: 1, label: "g" },
    kg: { factor: 1000, label: "kg" }, kilogram: { factor: 1000, label: "kg" }, kilograms: { factor: 1000, label: "kg" },
    oz: { factor: 28.349523125, label: "oz" }, ounce: { factor: 28.349523125, label: "oz" }, ounces: { factor: 28.349523125, label: "oz" },
    lb: { factor: 453.59237, label: "lb" }, lbs: { factor: 453.59237, label: "lb" }, pound: { factor: 453.59237, label: "lb" }, pounds: { factor: 453.59237, label: "lb" },
    geun: { factor: 600, label: "geun" }, "근": { factor: 600, label: "근" },
    st: { factor: 6350.29318, label: "st" }, stone: { factor: 6350.29318, label: "st" },
    t: { factor: 1000000, label: "t" }, tonne: { factor: 1000000, label: "t" }, tonnes: { factor: 1000000, label: "t" },
    ton: { factor: 907184.74, label: "ton" }, tons: { factor: 907184.74, label: "ton" },
});

const VOLUME = nullMap({
    ml: { factor: 1, label: "mL" }, cc: { factor: 1, label: "mL" }, milliliter: { factor: 1, label: "mL" }, milliliters: { factor: 1, label: "mL" },
    l: { factor: 1000, label: "L" }, liter: { factor: 1000, label: "L" }, liters: { factor: 1000, label: "L" }, litre: { factor: 1000, label: "L" }, litres: { factor: 1000, label: "L" },
    tsp: { factor: 4.92892159375, label: "tsp" }, teaspoon: { factor: 4.92892159375, label: "tsp" }, teaspoons: { factor: 4.92892159375, label: "tsp" },
    tbsp: { factor: 14.78676478125, label: "tbsp" }, tablespoon: { factor: 14.78676478125, label: "tbsp" }, tablespoons: { factor: 14.78676478125, label: "tbsp" },
    floz: { factor: 29.5735295625, label: "fl oz" }, "fl oz": { factor: 29.5735295625, label: "fl oz" },
    cup: { factor: 236.5882365, label: "cups" }, cups: { factor: 236.5882365, label: "cups" },
    pt: { factor: 473.176473, label: "pt" }, pint: { factor: 473.176473, label: "pt" }, pints: { factor: 473.176473, label: "pt" },
    qt: { factor: 946.352946, label: "qt" }, quart: { factor: 946.352946, label: "qt" }, quarts: { factor: 946.352946, label: "qt" },
    gal: { factor: 3785.411784, label: "gal" }, gallon: { factor: 3785.411784, label: "gal" }, gallons: { factor: 3785.411784, label: "gal" },
});

const DATA = nullMap({
    bit: { factor: 0.125, label: "bit" }, bits: { factor: 0.125, label: "bits" },
    kbit: { factor: 125, label: "kbit" }, mbit: { factor: 125000, label: "Mbit" }, gbit: { factor: 125000000, label: "Gbit" },
    b: { factor: 1, label: "B" }, byte: { factor: 1, label: "B" }, bytes: { factor: 1, label: "B" },
    kb: { factor: 1e3, label: "KB" }, mb: { factor: 1e6, label: "MB" }, gb: { factor: 1e9, label: "GB" }, tb: { factor: 1e12, label: "TB" }, pb: { factor: 1e15, label: "PB" },
    kib: { factor: 1024, label: "KiB" }, mib: { factor: 1024 ** 2, label: "MiB" }, gib: { factor: 1024 ** 3, label: "GiB" }, tib: { factor: 1024 ** 4, label: "TiB" }, pib: { factor: 1024 ** 5, label: "PiB" },
});

const SPEED = nullMap({
    "m/s": { factor: 1, label: "m/s" }, mps: { factor: 1, label: "m/s" },
    "ft/s": { factor: 0.3048, label: "ft/s" }, fps: { factor: 0.3048, label: "ft/s" },
    "km/h": { factor: 1 / 3.6, label: "km/h" }, kph: { factor: 1 / 3.6, label: "km/h" }, kmh: { factor: 1 / 3.6, label: "km/h" },
    mph: { factor: 0.44704, label: "mph" },
    kn: { factor: 1852 / 3600, label: "kn" }, knot: { factor: 1852 / 3600, label: "kn" }, knots: { factor: 1852 / 3600, label: "kn" },
    mach: { factor: 340.29, label: "Mach" },
});

const AREA = nullMap({
    mm2: { factor: 1e-6, label: "mm²" }, cm2: { factor: 1e-4, label: "cm²" },
    m2: { factor: 1, label: "m²" }, sqm: { factor: 1, label: "m²" }, "sq m": { factor: 1, label: "m²" },
    km2: { factor: 1e6, label: "km²" }, "sq km": { factor: 1e6, label: "km²" },
    in2: { factor: 0.00064516, label: "in²" }, sqin: { factor: 0.00064516, label: "in²" },
    ft2: { factor: 0.09290304, label: "ft²" }, sqft: { factor: 0.09290304, label: "ft²" }, "sq ft": { factor: 0.09290304, label: "ft²" },
    yd2: { factor: 0.83612736, label: "yd²" },
    mi2: { factor: 2589988.110336, label: "mi²" }, "sq mi": { factor: 2589988.110336, label: "mi²" },
    pyeong: { factor: 3.305785124, label: "pyeong" }, "평": { factor: 3.305785124, label: "평" },
    acre: { factor: 4046.8564224, label: "acres" }, acres: { factor: 4046.8564224, label: "acres" },
    ha: { factor: 10000, label: "ha" }, hectare: { factor: 10000, label: "ha" }, hectares: { factor: 10000, label: "ha" },
});

const TIME = nullMap({
    ns: { factor: 1e-9, label: "ns" }, nanosecond: { factor: 1e-9, label: "ns" }, nanoseconds: { factor: 1e-9, label: "ns" },
    us: { factor: 1e-6, label: "µs" }, "µs": { factor: 1e-6, label: "µs" }, microsecond: { factor: 1e-6, label: "µs" }, microseconds: { factor: 1e-6, label: "µs" },
    ms: { factor: 0.001, label: "ms" }, millisecond: { factor: 0.001, label: "ms" }, milliseconds: { factor: 0.001, label: "ms" },
    s: { factor: 1, label: "s" }, sec: { factor: 1, label: "s" }, second: { factor: 1, label: "s" }, seconds: { factor: 1, label: "s" },
    min: { factor: 60, label: "min" }, minute: { factor: 60, label: "min" }, minutes: { factor: 60, label: "min" },
    h: { factor: 3600, label: "hr" }, hr: { factor: 3600, label: "hr" }, hour: { factor: 3600, label: "hr" }, hours: { factor: 3600, label: "hr" },
    d: { factor: 86400, label: "days" }, day: { factor: 86400, label: "days" }, days: { factor: 86400, label: "days" },
    wk: { factor: 604800, label: "weeks" }, week: { factor: 604800, label: "weeks" }, weeks: { factor: 604800, label: "weeks" },
    mo: { factor: 2629746, label: "months" }, month: { factor: 2629746, label: "months" }, months: { factor: 2629746, label: "months" },
    yr: { factor: 31557600, label: "years" }, year: { factor: 31557600, label: "years" }, years: { factor: 31557600, label: "years" },
});

const ANGLE = nullMap({
    deg: { factor: 1, label: "°" }, degree: { factor: 1, label: "°" }, degrees: { factor: 1, label: "°" },
    rad: { factor: 180 / Math.PI, label: "rad" }, radian: { factor: 180 / Math.PI, label: "rad" }, radians: { factor: 180 / Math.PI, label: "rad" },
    grad: { factor: 0.9, label: "grad" }, gon: { factor: 0.9, label: "grad" },
    turn: { factor: 360, label: "turns" }, turns: { factor: 360, label: "turns" }, rev: { factor: 360, label: "rev" },
});

const ENERGY = nullMap({
    j: { factor: 1, label: "J" }, joule: { factor: 1, label: "J" }, joules: { factor: 1, label: "J" },
    kj: { factor: 1000, label: "kJ" }, kilojoule: { factor: 1000, label: "kJ" }, kilojoules: { factor: 1000, label: "kJ" },
    mj: { factor: 1e6, label: "MJ" },
    cal: { factor: 4.184, label: "cal" },
    kcal: { factor: 4184, label: "kcal" }, calorie: { factor: 4184, label: "kcal" }, calories: { factor: 4184, label: "kcal" },
    wh: { factor: 3600, label: "Wh" },
    kwh: { factor: 3600000, label: "kWh" },
    btu: { factor: 1055.05585, label: "BTU" },
    ev: { factor: 1.602176634e-19, label: "eV" },
});

const PRESSURE = nullMap({
    pa: { factor: 1, label: "Pa" },
    hpa: { factor: 100, label: "hPa" }, mbar: { factor: 100, label: "mbar" },
    kpa: { factor: 1000, label: "kPa" },
    mpa: { factor: 1e6, label: "MPa" },
    bar: { factor: 100000, label: "bar" },
    psi: { factor: 6894.757293, label: "psi" },
    atm: { factor: 101325, label: "atm" },
    mmhg: { factor: 133.322368, label: "mmHg" }, torr: { factor: 133.322368, label: "mmHg" },
    inhg: { factor: 3386.389, label: "inHg" },
});

const POWER = nullMap({
    w: { factor: 1, label: "W" }, watt: { factor: 1, label: "W" }, watts: { factor: 1, label: "W" },
    kw: { factor: 1000, label: "kW" }, kilowatt: { factor: 1000, label: "kW" }, kilowatts: { factor: 1000, label: "kW" },
    mw: { factor: 1000000, label: "MW" },
    gw: { factor: 1e9, label: "GW" },
    hp: { factor: 745.699872, label: "hp" }, horsepower: { factor: 745.699872, label: "hp" },
    "btu/h": { factor: 0.29307107, label: "BTU/h" },
});

const FREQUENCY = nullMap({
    hz: { factor: 1, label: "Hz" }, hertz: { factor: 1, label: "Hz" },
    khz: { factor: 1e3, label: "kHz" },
    mhz: { factor: 1e6, label: "MHz" },
    ghz: { factor: 1e9, label: "GHz" },
    thz: { factor: 1e12, label: "THz" },
    rpm: { factor: 1 / 60, label: "RPM" },
});

const DATA_RATE = nullMap({
    bps: { factor: 0.125, label: "bps" },
    kbps: { factor: 125, label: "kbps" },
    mbps: { factor: 125000, label: "Mbps" },
    gbps: { factor: 125000000, label: "Gbps" },
    tbps: { factor: 125000000000, label: "Tbps" },
    "b/s": { factor: 1, label: "B/s" },
    "kb/s": { factor: 1e3, label: "KB/s" },
    "mb/s": { factor: 1e6, label: "MB/s" },
    "gb/s": { factor: 1e9, label: "GB/s" },
    "tb/s": { factor: 1e12, label: "TB/s" },
});

const GROUPS = [LENGTH, MASS, VOLUME, DATA, DATA_RATE, SPEED, AREA, TIME, ANGLE, ENERGY, PRESSURE, POWER, FREQUENCY];

const TEMP = nullMap({
    c: "c", "°c": "c", celsius: "c",
    f: "f", "°f": "f", fahrenheit: "f",
    k: "k", kelvin: "k",
});

const DEFAULT_RATES = nullMap({
    EUR: 1, USD: 1.08, GBP: 0.85, JPY: 162, KRW: 1480, CAD: 1.48, AUD: 1.65,
    CHF: 0.96, CNY: 7.82, HKD: 8.42, SGD: 1.45, TWD: 34.8, INR: 90.5,
    MXN: 18.6, BRL: 5.55, SEK: 11.3, NOK: 11.6, DKK: 7.46, NZD: 1.79,
    THB: 37.2, VND: 27400, PHP: 62.5, IDR: 17100, MYR: 4.82, PLN: 4.28,
    TRY: 37.5, AED: 3.97, SAR: 4.05, ZAR: 19.6, ILS: 3.95, CZK: 25.1, HUF: 405,
});

const CURRENCY_ALIASES = nullMap({
    $: "USD", usd: "USD", dollar: "USD", dollars: "USD",
    "€": "EUR", eur: "EUR", euro: "EUR", euros: "EUR",
    "£": "GBP", gbp: "GBP",
    "¥": "JPY", jpy: "JPY", yen: "JPY",
    "₩": "KRW", krw: "KRW", won: "KRW",
    cad: "CAD", aud: "AUD", chf: "CHF", cny: "CNY", rmb: "CNY", yuan: "CNY",
    hkd: "HKD", sgd: "SGD", twd: "TWD", inr: "INR", rupee: "INR", rupees: "INR",
    mxn: "MXN", peso: "MXN", pesos: "MXN", brl: "BRL", sek: "SEK", nok: "NOK",
    dkk: "DKK", nzd: "NZD", thb: "THB", baht: "THB", vnd: "VND", dong: "VND",
    php: "PHP", idr: "IDR", rupiah: "IDR", myr: "MYR", ringgit: "MYR",
    pln: "PLN", zloty: "PLN", try: "TRY", lira: "TRY", aed: "AED", dirham: "AED",
    sar: "SAR", riyal: "SAR", zar: "ZAR", rand: "ZAR", ils: "ILS", shekel: "ILS",
    czk: "CZK", koruna: "CZK", huf: "HUF", forint: "HUF",
});

const ZERO_DECIMAL_CURRENCIES = nullMap({ JPY: true, KRW: true, VND: true, IDR: true, HUF: true });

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

const IMPLICIT_TARGET = nullMap({
    km: "mi", kilometers: "mi", kilometer: "mi",
    mi: "km", miles: "km", mile: "km",
    m: "ft", meters: "ft", meter: "ft",
    ft: "m", feet: "m", foot: "m",
    cm: "in", centimeters: "in", centimeter: "in",
    mm: "in", millimeters: "in", millimeter: "in",
    in: "cm", inches: "cm", inch: "cm",
    yd: "m", yards: "m", yard: "m",
    kg: "lb", kilograms: "lb", kilogram: "lb",
    lb: "kg", lbs: "kg", pounds: "kg", pound: "kg",
    g: "oz", grams: "oz", gram: "oz",
    oz: "g", ounces: "g", ounce: "g",
    l: "gal", liter: "gal", liters: "gal", litre: "gal", litres: "gal",
    ml: "fl oz", milliliters: "fl oz", milliliter: "fl oz",
    gal: "l", gallon: "l", gallons: "l",
    qt: "l", quart: "l", quarts: "l",
    pt: "ml", pint: "ml", pints: "ml",
    "fl oz": "ml",
    "km/h": "mph", kph: "mph", kmh: "mph",
    mph: "km/h",
    pyeong: "m2", "평": "m2",
    m2: "ft2", sqm: "ft2", ft2: "m2", sqft: "m2",
    ha: "acres", hectare: "acres", hectares: "acres",
    acre: "ha", acres: "ha",
    mach: "km/h",
    gbps: "mb/s",
    mbps: "mb/s",
    psi: "bar",
    bar: "psi",
    hpa: "inhg",
});

export function convertUnits(raw, rates = null, prefs = null) {
    const s = String(raw ?? "").trim();
    if (!s || s.length > 256) return null;

    // Prefix-symbol currency query: "$100 to eur", "€45 in £", "¥10000 to usd", "₩50000 in usd"
    const symCur = s.match(/^([$€£¥₩])\s*([-+]?\d[\d,]*(?:\.\d+)?)\s+(?:to|in|as|->)\s+([$€£¥₩]|[a-zA-Z]{3,10})$/i);
    if (symCur) {
        const fromCode = resolveCurrency(symCur[1], rates);
        const toCode = resolveCurrency(symCur[3], rates);
        const val = parseFloat(symCur[2].replace(/,/g, ""));
        const table = Object.assign(Object.create(null), DEFAULT_RATES, rates || {});
        if (fromCode && toCode && fromCode !== toCode && Number.isFinite(val) && table[fromCode] > 0 && table[toCode] > 0) {
            const converted = (val / table[fromCode]) * table[toCode];
            const ans = formatMoney(converted, toCode);
            return { answer: ans, copyValue: ans, detail: `${formatMoney(val, fromCode)} =` };
        }
    }

    // Implicit single-currency prefix query: "€50", "£80", "¥10000", "₩50000", "$100"
    const symSingle = s.match(/^([$€£¥₩])\s*([-+]?\d[\d,]*(?:\.\d+)?)$/);
    if (symSingle) {
        const fromCode = resolveCurrency(symSingle[1], rates);
        const prefCur = prefs && typeof prefs.currency === "string" ? resolveCurrency(prefs.currency, rates) : null;
        const toCode = (prefCur && prefCur !== fromCode) ? prefCur : (fromCode === "USD" ? "EUR" : "USD");
        const val = parseFloat(symSingle[2].replace(/,/g, ""));
        const table = Object.assign(Object.create(null), DEFAULT_RATES, rates || {});
        if (fromCode && toCode && fromCode !== toCode && Number.isFinite(val) && table[fromCode] > 0 && table[toCode] > 0) {
            const converted = (val / table[fromCode]) * table[toCode];
            if (Number.isFinite(converted)) {
                const ans = formatMoney(converted, toCode);
                return { answer: ans, copyValue: ans, detail: `${formatMoney(val, fromCode)} =` };
            }
        }
    }

    // Compound feet & inches: "5 ft 10 in to cm" or "5'10\" to cm" or implicit "5 ft 10 in"
    const comp = s.match(/^(\d+(?:\.\d+)?)\s*(?:ft|feet|foot|')\s*(\d+(?:\.\d+)?)\s*(?:in|inch|inches|")?(?:\s+(?:to|in|as|->)\s+([a-zA-Z°/²2\s]+))?$/i);
    if (comp) {
        const feet = parseFloat(comp[1]);
        const inches = parseFloat(comp[2]);
        const toKey = (comp[3] ? comp[3].trim().toLowerCase() : "cm");
        const target = LENGTH[toKey];
        if (target && Number.isFinite(feet) && Number.isFinite(inches)) {
            const meters = (feet * 12 + inches) * 0.0254;
            const outVal = meters / target.factor;
            if (Number.isFinite(outVal)) {
                const num = formatNum(outVal);
                return { answer: `${num} ${target.label}`, copyValue: num, detail: `${feet} ft ${inches} in =` };
            }
        }
    }

    const m = s.match(/^([-+]?\d[\d,]*(?:\.\d+)?)\s*([$€£¥₩]|sq\s+[a-z]{1,2}|[a-zA-Zµ°/²2평근]+(?:\s+oz)?)\s+(?:to|in|as|->)\s+([$€£¥₩]|sq\s+[a-z]{1,2}|[a-zA-Zµ°/²2평근]+(?:\s+oz)?)$/i);
    if (!m) {
        // Implicit single-unit Spotlight conversion (e.g. "72 f", "22 c", "300 k", "10 km", "150 lb", "60 mph", "32 pyeong", "100 m2").
        const single = s.match(/^([-+]?\d[\d,]*(?:\.\d+)?)\s*(°?[cfk]|celsius|fahrenheit|kelvin|[a-zA-Z/²2평근]+(?:\s+oz)?)$/i);
        if (!single) return null;
        const value = parseFloat(single[1].replace(/,/g, ""));
        if (!Number.isFinite(value)) return null;
        const fromKey = single[2].trim().toLowerCase().replace(/\s+/g, " ");
        if (TEMP[fromKey]) {
            const fromT = TEMP[fromKey];
            const prefTemp = prefs?.temperature === "fahrenheit" ? "f" : "c";
            const toT = fromT === "c" ? "f" : fromT === "f" ? "c" : prefTemp;
            const res = convertTemp(value, fromT, toT);
            const num = formatNum(res.out);
            const fromSym = fromT === "c" ? "°C" : fromT === "f" ? "°F" : "K";
            return { answer: `${num} ${res.label}`, copyValue: num, detail: `${formatNum(value)} ${fromSym} =` };
        }
        const toKey = IMPLICIT_TARGET[fromKey];
        if (!toKey) {
            const fromCode = resolveCurrency(single[2], rates);
            if (fromCode) {
                const prefCur = prefs && typeof prefs.currency === "string" ? resolveCurrency(prefs.currency, rates) : null;
                const toCode = (prefCur && prefCur !== fromCode) ? prefCur : (fromCode === "USD" ? "EUR" : "USD");
                const table = Object.assign(Object.create(null), DEFAULT_RATES, rates || {});
                if (toCode && toCode !== fromCode && table[fromCode] > 0 && table[toCode] > 0) {
                    const converted = (value / table[fromCode]) * table[toCode];
                    if (Number.isFinite(converted)) {
                        const ans = formatMoney(converted, toCode);
                        return { answer: ans, copyValue: ans, detail: `${formatMoney(value, fromCode)} =` };
                    }
                }
            }
            return null;
        }
        for (const group of GROUPS) {
            const a = group[fromKey], b = group[toKey];
            if (a && b) {
                const num = formatNum((value * a.factor) / b.factor);
                return { answer: `${num} ${b.label}`, copyValue: num, detail: `${formatNum(value)} ${a.label} =` };
            }
        }
        return null;
    }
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
        const table = Object.assign(Object.create(null), DEFAULT_RATES, rates || {});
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
        if (kind === "note" || kind === "event" || kind === "reminder" || kind === "mail" || kind === "contact" || kind === "music")
            out.push({ kind, title, detail, extra });
    }
    return out;
}

// Spotlight relevance scoring:
// 3.0 = exact name prefix
// 2.2 = exact multi-word acronym / initials (e.g. "am" -> "Activity Monitor", "du" -> "Disk Utility")
// 2.0 = any word prefix in name or keywords
// 1.8 = acronym prefix (e.g. "vs" -> "Visual Studio Code")
// 1.6 / 1.1 = multi-word AND query (all tokens match word-prefix / substring across name + keywords)
// 1.0 = single-token substring match
// 0   = no match
export function scoreQuery(rawQuery, rawName, words) {
    const q = String(rawQuery ?? "").trim().toLowerCase();
    if (!q) return 0;
    const name = String(rawName ?? "").toLowerCase();
    const list = Array.isArray(words) ? words.map(w => String(w ?? "").toLowerCase()).filter(Boolean) : [name];
    if (name.startsWith(q)) return 3;
    const allParts = [];
    for (const w of list) {
        const split = w.split(/[\s&_.()\[\]-]+/);
        for (const p of split)
            if (p) allParts.push(p);
    }
    if (allParts.some(p => p.startsWith(q))) return 2;
    if (/^[a-z0-9]{2,6}$/.test(q)) {
        const nameParts = name.split(/[\s&_.()\[\]-]+/).filter(Boolean);
        if (nameParts.length >= 2) {
            const initials = nameParts.map(p => p[0]).join("");
            if (initials === q) return 2.2;
            if (initials.startsWith(q)) return 1.8;
        }
    }
    if (/\s/.test(q)) {
        const tokens = q.split(/\s+/).filter(Boolean);
        if (tokens.length >= 2) {
            const hay = list.join(" ");
            if (tokens.every(t => hay.includes(t))) {
                const allPrefix = tokens.every(t => allParts.some(p => p.startsWith(t)));
                return allPrefix ? 1.6 : 1.1;
            }
        }
        return 0;
    }
    return list.some(w => w.includes(q)) ? 1 : 0;
}

const MATH_FUNCS = nullMap({
    sqrt: Math.sqrt, cbrt: Math.cbrt, abs: Math.abs,
    sin: Math.sin, cos: Math.cos, tan: Math.tan,
    asin: Math.asin, acos: Math.acos, atan: Math.atan,
    ln: Math.log, log: Math.log10, log10: Math.log10, log2: Math.log2,
    floor: Math.floor, ceil: Math.ceil, round: Math.round, exp: Math.exp,
});

export function evaluateMath(raw) {
    const trimmed = String(raw ?? "").trim();
    if (!trimmed || trimmed.length > 1024) return undefined;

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
    const pctAddSub = trimmed.match(/^\$?([-+]?\d[\d,]*(?:\.\d+)?)\s*([+-])\s*(\d+(?:\.\d+)?)\s*%$/);
    if (pctAddSub) {
        const base = parseFloat(pctAddSub[1].replace(/,/g, ""));
        const pct = parseFloat(pctAddSub[3]);
        const val = pctAddSub[2] === "+" ? base * (1 + pct / 100) : base * (1 - pct / 100);
        return Number.isFinite(val) ? String(parseFloat(val.toPrecision(12))) : undefined;
    }

    const src = trimmed
        .replace(/[−–]/g, "-")
        .replace(/[×]/g, "*")
        .replace(/÷/g, "/")
        .replace(/²/g, "^2")
        .replace(/³/g, "^3")
        .replace(/(\d)\s*[xX]\s*(\d)/g, "$1*$2")
        .replace(/[\s,]/g, "")
        .replace(/\)(?=\(|\d)/g, ")*")
        .replace(/(^|[^a-zA-Z0-9_])(\d+(?:\.\d+)?)(?=\()/g, "$1$2*")
        .replace(/(^|[^a-zA-Z0-9_])(\d+(?:\.\d+)?)(?=(?:pi|tau|sqrt|cbrt|abs|sin|cos|tan|asin|acos|atan|ln|log|log10|log2|floor|ceil|round|exp)\b)/gi, "$1$2*");

    // Must contain an operator, factorial, or math function/constant so plain numbers ("42") don't trigger Calculator.
    const hasOp = /[-+*/%^!]/.test(src.replace(/^[-+]/, "")) || /^[a-z]+\(/i.test(src) || /\b(pi|tau)\b/i.test(src);
    if (!hasOp || /[^a-zA-Z0-9.+\-*/%^!()]/.test(src)) return undefined;

    function factorial(n) {
        if (!Number.isInteger(n) || n < 0 || n > 170) throw 0;
        let r = 1;
        for (let i = 2; i <= n; i++) r *= i;
        return r;
    }

    let at = 0;
    let recDepth = 0;
    const MAX_DEPTH = 64;
    const peek = () => src[at];
    function atom() {
        if (++recDepth > MAX_DEPTH) throw 0;
        try {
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
        } finally {
            --recDepth;
        }
    }
    function primary() {
        let val = atom();
        while (peek() === "!") {
            at++;
            val = factorial(val);
        }
        return val;
    }
    function unary() {
        if (++recDepth > MAX_DEPTH) throw 0;
        try {
            if (peek() === "-") { at++; return -unary(); }
            if (peek() === "+") { at++; return unary(); }
            const base = primary();
            if (peek() === "^") { at++; return Math.pow(base, unary()); }
            return base;
        } finally {
            --recDepth;
        }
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

const WORLD_CITIES = nullMap({
    utc: { name: "UTC", tz: "UTC" }, gmt: { name: "GMT", tz: "UTC" },
    pst: { name: "Pacific Time", tz: "America/Los_Angeles" }, pdt: { name: "Pacific Time", tz: "America/Los_Angeles" }, pt: { name: "Pacific Time", tz: "America/Los_Angeles" },
    mst: { name: "Mountain Time", tz: "America/Denver" }, mdt: { name: "Mountain Time", tz: "America/Denver" }, mt: { name: "Mountain Time", tz: "America/Denver" },
    cst: { name: "Central Time", tz: "America/Chicago" }, cdt: { name: "Central Time", tz: "America/Chicago" }, ct: { name: "Central Time", tz: "America/Chicago" },
    est: { name: "Eastern Time", tz: "America/New_York" }, edt: { name: "Eastern Time", tz: "America/New_York" }, et: { name: "Eastern Time", tz: "America/New_York" },
    bst: { name: "London", tz: "Europe/London" },
    cet: { name: "Central European Time", tz: "Europe/Paris" }, cest: { name: "Central European Time", tz: "Europe/Paris" },
    ist: { name: "India Standard Time", tz: "Asia/Kolkata" },
    kst: { name: "Korea Standard Time", tz: "Asia/Seoul" },
    jst: { name: "Japan Standard Time", tz: "Asia/Tokyo" },
    sgt: { name: "Singapore", tz: "Asia/Singapore" },
    hkt: { name: "Hong Kong", tz: "Asia/Hong_Kong" },
    aest: { name: "Sydney", tz: "Australia/Sydney" }, aedt: { name: "Sydney", tz: "Australia/Sydney" },
    sf: { name: "San Francisco", tz: "America/Los_Angeles" },
    "san francisco": { name: "San Francisco", tz: "America/Los_Angeles" },
    cupertino: { name: "Cupertino", tz: "America/Los_Angeles" },
    la: { name: "Los Angeles", tz: "America/Los_Angeles" },
    "los angeles": { name: "Los Angeles", tz: "America/Los_Angeles" },
    seattle: { name: "Seattle", tz: "America/Los_Angeles" },
    vancouver: { name: "Vancouver", tz: "America/Vancouver" },
    denver: { name: "Denver", tz: "America/Denver" },
    austin: { name: "Austin", tz: "America/Chicago" },
    chicago: { name: "Chicago", tz: "America/Chicago" },
    boston: { name: "Boston", tz: "America/New_York" },
    nyc: { name: "New York", tz: "America/New_York" },
    "new york": { name: "New York", tz: "America/New_York" },
    toronto: { name: "Toronto", tz: "America/Toronto" },
    montreal: { name: "Montréal", tz: "America/Toronto" },
    london: { name: "London", tz: "Europe/London" },
    paris: { name: "Paris", tz: "Europe/Paris" },
    amsterdam: { name: "Amsterdam", tz: "Europe/Amsterdam" },
    berlin: { name: "Berlin", tz: "Europe/Berlin" },
    madrid: { name: "Madrid", tz: "Europe/Madrid" },
    rome: { name: "Rome", tz: "Europe/Rome" },
    stockholm: { name: "Stockholm", tz: "Europe/Stockholm" },
    zurich: { name: "Zurich", tz: "Europe/Zurich" },
    dubai: { name: "Dubai", tz: "Asia/Dubai" },
    mumbai: { name: "Mumbai", tz: "Asia/Kolkata" },
    bangalore: { name: "Bangalore", tz: "Asia/Kolkata" },
    singapore: { name: "Singapore", tz: "Asia/Singapore" },
    "hong kong": { name: "Hong Kong", tz: "Asia/Hong_Kong" },
    taipei: { name: "Taipei", tz: "Asia/Taipei" },
    beijing: { name: "Beijing", tz: "Asia/Shanghai" },
    shanghai: { name: "Shanghai", tz: "Asia/Shanghai" },
    seoul: { name: "Seoul", tz: "Asia/Seoul" },
    busan: { name: "Busan", tz: "Asia/Seoul" },
    tokyo: { name: "Tokyo", tz: "Asia/Tokyo" },
    osaka: { name: "Osaka", tz: "Asia/Tokyo" },
    sydney: { name: "Sydney", tz: "Australia/Sydney" },
    melbourne: { name: "Melbourne", tz: "Australia/Melbourne" },
    auckland: { name: "Auckland", tz: "Pacific/Auckland" },
    honolulu: { name: "Honolulu", tz: "Pacific/Honolulu" },
    anchorage: { name: "Anchorage", tz: "America/Anchorage" },
    miami: { name: "Miami", tz: "America/New_York" },
    "mexico city": { name: "Mexico City", tz: "America/Mexico_City" },
    "sao paulo": { name: "São Paulo", tz: "America/Sao_Paulo" },
    "buenos aires": { name: "Buenos Aires", tz: "America/Argentina/Buenos_Aires" },
    dublin: { name: "Dublin", tz: "Europe/Dublin" },
    lisbon: { name: "Lisbon", tz: "Europe/Lisbon" },
    warsaw: { name: "Warsaw", tz: "Europe/Warsaw" },
    istanbul: { name: "Istanbul", tz: "Europe/Istanbul" },
    cairo: { name: "Cairo", tz: "Africa/Cairo" },
    johannesburg: { name: "Johannesburg", tz: "Africa/Johannesburg" },
    "tel aviv": { name: "Tel Aviv", tz: "Asia/Jerusalem" },
    delhi: { name: "New Delhi", tz: "Asia/Kolkata" },
    "new delhi": { name: "New Delhi", tz: "Asia/Kolkata" },
    bangkok: { name: "Bangkok", tz: "Asia/Bangkok" },
    "kuala lumpur": { name: "Kuala Lumpur", tz: "Asia/Kuala_Lumpur" },
    jakarta: { name: "Jakarta", tz: "Asia/Jakarta" },
    manila: { name: "Manila", tz: "Asia/Manila" },
    hst: { name: "Hawaii Time", tz: "Pacific/Honolulu" },
    akst: { name: "Alaska Time", tz: "America/Anchorage" }, akdt: { name: "Alaska Time", tz: "America/Anchorage" },
    nzst: { name: "New Zealand Time", tz: "Pacific/Auckland" }, nzdt: { name: "New Zealand Time", tz: "Pacific/Auckland" },
    eet: { name: "Eastern European Time", tz: "Europe/Athens" },
    wet: { name: "Western European Time", tz: "Europe/Lisbon" },
});

const QUICK_SHORT_WEEKDAYS = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
const QUICK_LONG_WEEKDAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
const QUICK_SHORT_MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const QUICK_LONG_MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];

// Standard UTC offsets (minutes) and DST rules for Qt V4 fallback when Intl.DateTimeFormat is absent.
const QUICK_TZ_RULES = nullMap({
    "UTC": { std: 0, dst: "none" },
    "America/Los_Angeles": { std: -480, dst: "us" },
    "America/Vancouver": { std: -480, dst: "us" },
    "America/Denver": { std: -420, dst: "us" },
    "America/Chicago": { std: -360, dst: "us" },
    "America/New_York": { std: -300, dst: "us" },
    "America/Toronto": { std: -300, dst: "us" },
    "America/Anchorage": { std: -540, dst: "us" },
    "America/Mexico_City": { std: -360, dst: "none" },
    "America/Sao_Paulo": { std: -180, dst: "none" },
    "America/Argentina/Buenos_Aires": { std: -180, dst: "none" },
    "Pacific/Honolulu": { std: -600, dst: "none" },
    "Pacific/Auckland": { std: 720, dst: "nz" },
    "Europe/London": { std: 0, dst: "eu" },
    "Europe/Dublin": { std: 0, dst: "eu" },
    "Europe/Lisbon": { std: 0, dst: "eu" },
    "Europe/Paris": { std: 60, dst: "eu" },
    "Europe/Amsterdam": { std: 60, dst: "eu" },
    "Europe/Berlin": { std: 60, dst: "eu" },
    "Europe/Madrid": { std: 60, dst: "eu" },
    "Europe/Rome": { std: 60, dst: "eu" },
    "Europe/Stockholm": { std: 60, dst: "eu" },
    "Europe/Zurich": { std: 60, dst: "eu" },
    "Europe/Warsaw": { std: 60, dst: "eu" },
    "Europe/Athens": { std: 120, dst: "eu" },
    "Europe/Istanbul": { std: 180, dst: "none" },
    "Africa/Cairo": { std: 120, dst: "eg" },
    "Africa/Johannesburg": { std: 120, dst: "none" },
    "Asia/Jerusalem": { std: 120, dst: "il" },
    "Asia/Dubai": { std: 240, dst: "none" },
    "Asia/Kolkata": { std: 330, dst: "none" },
    "Asia/Bangkok": { std: 420, dst: "none" },
    "Asia/Jakarta": { std: 420, dst: "none" },
    "Asia/Singapore": { std: 480, dst: "none" },
    "Asia/Hong_Kong": { std: 480, dst: "none" },
    "Asia/Taipei": { std: 480, dst: "none" },
    "Asia/Shanghai": { std: 480, dst: "none" },
    "Asia/Kuala_Lumpur": { std: 480, dst: "none" },
    "Asia/Manila": { std: 480, dst: "none" },
    "Asia/Seoul": { std: 540, dst: "none" },
    "Asia/Tokyo": { std: 540, dst: "none" },
    "Australia/Sydney": { std: 600, dst: "au" },
    "Australia/Melbourne": { std: 600, dst: "au" },
});

function quickTr(tr, key) {
    return (tr && typeof tr.t === "function") ? tr.t(key) : key;
}

function quickFmt(tr, key, ...args) {
    if (tr && typeof tr.fmt === "function")
        return tr.fmt(key, ...args);
    let out = key;
    for (let i = 0; i < args.length; i++)
        out = out.replace("%" + (i + 1), String(args[i]));
    return out;
}

function isQuickKorean(tr) {
    return !!(tr && (tr.isKorean === true || (typeof tr.t === "function" && tr.t("AM") === "오전")));
}

function isQuickArabic(tr) {
    return !!(tr && (tr.isArabic === true || (typeof tr.t === "function" && tr.t("AM") === "ص")));
}

function quickNthWeekdayUtcMs(year, month0, weekday, n, hour) {
    const firstDow = new Date(Date.UTC(year, month0, 1)).getUTCDay();
    const delta = (weekday - firstDow + 7) % 7;
    return Date.UTC(year, month0, 1 + delta + (n - 1) * 7, hour, 0, 0);
}

function quickLastWeekdayUtcMs(year, month0, weekday, hour) {
    const lastDay = new Date(Date.UTC(year, month0 + 1, 0)).getUTCDate();
    const lastDow = new Date(Date.UTC(year, month0, lastDay)).getUTCDay();
    const delta = (lastDow - weekday + 7) % 7;
    return Date.UTC(year, month0, lastDay - delta, hour, 0, 0);
}

function fallbackZonedParts(date, timeZone) {
    const rule = QUICK_TZ_RULES[timeZone] || { std: 0, dst: "none" };
    const ms = date.getTime();
    const y = date.getUTCFullYear();
    let offsetMin = rule.std;
    if (rule.dst === "us") {
        const start = quickNthWeekdayUtcMs(y, 2, 0, 2, 2) - rule.std * 60000;
        const end = quickNthWeekdayUtcMs(y, 10, 0, 1, 2) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "eu") {
        const start = quickLastWeekdayUtcMs(y, 2, 0, 1);
        const end = quickLastWeekdayUtcMs(y, 9, 0, 1);
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "au") {
        const end = quickNthWeekdayUtcMs(y, 3, 0, 1, 3) - (rule.std + 60) * 60000;
        const start = quickNthWeekdayUtcMs(y, 9, 0, 1, 2) - rule.std * 60000;
        if (ms < end || ms >= start) offsetMin += 60;
    } else if (rule.dst === "nz") {
        const end = quickNthWeekdayUtcMs(y, 3, 0, 1, 3) - (rule.std + 60) * 60000;
        const start = quickLastWeekdayUtcMs(y, 8, 0, 2) - rule.std * 60000;
        if (ms < end || ms >= start) offsetMin += 60;
    } else if (rule.dst === "il") {
        const lastSunMar = quickLastWeekdayUtcMs(y, 2, 0, 2);
        const start = lastSunMar - 2 * 86400000 - rule.std * 60000;
        const end = quickLastWeekdayUtcMs(y, 9, 0, 2) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    } else if (rule.dst === "eg") {
        const start = quickNthWeekdayUtcMs(y, 3, 5, 4, 0) - rule.std * 60000;
        const end = quickLastWeekdayUtcMs(y, 9, 4, 24) - (rule.std + 60) * 60000;
        if (ms >= start && ms < end) offsetMin += 60;
    }
    const shifted = new Date(ms + offsetMin * 60000);
    return {
        year: shifted.getUTCFullYear(),
        month: shifted.getUTCMonth() + 1,
        day: shifted.getUTCDate(),
        weekday: shifted.getUTCDay(),
        hour: shifted.getUTCHours(),
        minute: shifted.getUTCMinutes(),
        second: shifted.getUTCSeconds(),
    };
}

function zonedDateParts(date, timeZone) {
    if (typeof Intl !== "undefined" && typeof Intl.DateTimeFormat === "function") {
        try {
            const parts = Object.create(null);
            for (const p of new Intl.DateTimeFormat("en-US", {
                timeZone, year: "numeric", month: "2-digit", day: "2-digit",
                hour: "2-digit", minute: "2-digit", second: "2-digit", hour12: false,
            }).formatToParts(date)) {
                if (p.type !== "literal") parts[p.type] = Number(p.value);
            }
            const year = parts.year || 1970;
            const month = parts.month || 1;
            const day = parts.day || 1;
            const hour = parts.hour === 24 ? 0 : (parts.hour || 0);
            const minute = parts.minute || 0;
            const second = parts.second || 0;
            const weekday = new Date(Date.UTC(year, month - 1, day)).getUTCDay();
            return { year, month, day, weekday, hour, minute, second };
        } catch (e) {}
    }
    return fallbackZonedParts(date, timeZone);
}

function utcDateParts(date) {
    return {
        year: date.getUTCFullYear(),
        month: date.getUTCMonth() + 1,
        day: date.getUTCDate(),
        weekday: date.getUTCDay(),
        hour: date.getUTCHours(),
        minute: date.getUTCMinutes(),
        second: date.getUTCSeconds(),
    };
}

function localDateParts(date) {
    return {
        year: date.getFullYear(),
        month: date.getMonth() + 1,
        day: date.getDate(),
        weekday: date.getDay(),
        hour: date.getHours(),
        minute: date.getMinutes(),
        second: date.getSeconds(),
    };
}

function formatShortDateLocalized(parts, includeYear, tr) {
    const wd = quickTr(tr, QUICK_SHORT_WEEKDAYS[parts.weekday]);
    const mo = quickTr(tr, QUICK_SHORT_MONTHS[parts.month - 1]);
    if (isQuickKorean(tr)) {
        return includeYear
            ? `${parts.year}년 ${mo} ${parts.day}일 (${wd})`
            : `${mo} ${parts.day}일 (${wd})`;
    }
    if (isQuickArabic(tr)) {
        return includeYear
            ? `${wd}، ${parts.day} ${mo} ${parts.year}`
            : `${wd}، ${parts.day} ${mo}`;
    }
    return includeYear
        ? `${wd}, ${mo} ${parts.day}, ${parts.year}`
        : `${wd}, ${mo} ${parts.day}`;
}

function formatLongDateLocalized(parts, tr) {
    const mo = quickTr(tr, QUICK_LONG_MONTHS[parts.month - 1]);
    if (isQuickKorean(tr))
        return `${parts.year}년 ${mo} ${parts.day}일`;
    if (isQuickArabic(tr))
        return `${parts.day} ${mo} ${parts.year}`;
    return `${mo} ${parts.day}, ${parts.year}`;
}

function tzOffsetMinutes(date, timeZone) {
    const p = zonedDateParts(date, timeZone);
    const asUtc = Date.UTC(p.year, p.month - 1, p.day, p.hour, p.minute);
    return Math.round((asUtc - Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate(), date.getUTCHours(), date.getUTCMinutes())) / 60000);
}

function formatClockTime(hour, minute, clock24, tr = null) {
    const mm = String(minute).padStart(2, "0");
    if (clock24) return `${String(hour).padStart(2, "0")}:${mm}`;
    const ap = quickTr(tr, hour >= 12 ? "PM" : "AM");
    const h12 = hour % 12 === 0 ? 12 : hour % 12;
    if (isQuickKorean(tr)) return `${ap} ${h12}:${mm}`;
    return `${h12}:${mm} ${ap}`;
}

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

function hslToRgb(h, sPct, lPct) {
    const hn = ((h % 360) + 360) % 360 / 360;
    const s = Math.max(0, Math.min(1, sPct / 100));
    const l = Math.max(0, Math.min(1, lPct / 100));
    if (s === 0) {
        const v = Math.round(l * 255);
        return [v, v, v];
    }
    const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
    const p = 2 * l - q;
    const hue2rgb = (t) => {
        if (t < 0) t += 1;
        if (t > 1) t -= 1;
        if (t < 1 / 6) return p + (q - p) * 6 * t;
        if (t < 1 / 2) return q;
        if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
        return p;
    };
    return [Math.round(hue2rgb(hn + 1 / 3) * 255), Math.round(hue2rgb(hn) * 255), Math.round(hue2rgb(hn - 1 / 3) * 255)];
}

function isoWeekNumber(date) {
    const d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
    const dayNum = d.getUTCDay() || 7;
    d.setUTCDate(d.getUTCDate() + 4 - dayNum);
    const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
    return Math.ceil((((d.getTime() - yearStart.getTime()) / 86400000) + 1) / 7);
}

const MONTH_MAP = nullMap({
    jan: 1, january: 1, feb: 2, february: 2, mar: 3, march: 3,
    apr: 4, april: 4, may: 5, jun: 6, june: 6,
    jul: 7, july: 7, aug: 8, august: 8, sep: 9, sept: 9, september: 9,
    oct: 10, october: 10, nov: 11, november: 11, dec: 12, december: 12,
});

function validUtcDate(year, month, day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return NaN;
    const ms = Date.UTC(year, month - 1, day);
    const dt = new Date(ms);
    if (dt.getUTCFullYear() !== year || dt.getUTCMonth() !== month - 1 || dt.getUTCDate() !== day)
        return NaN;
    return ms;
}

function stripLatinAccents(s) {
    return String(s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "");
}

function parseNaturalDateUtc(expr, mode, todayDate) {
    const iso = expr.match(/^(\d{4})-(\d{2})-(\d{2})$/);
    if (iso)
        return validUtcDate(Number(iso[1]), Number(iso[2]), Number(iso[3]));
    const todayUtc = Date.UTC(todayDate.getFullYear(), todayDate.getMonth(), todayDate.getDate());
    let month = 0, day = 0, year = todayDate.getFullYear();
    if (expr === "christmas" || expr === "xmas") { month = 12; day = 25; }
    else if (expr === "new year" || expr === "new years" || expr === "new year's") { month = 1; day = 1; }
    else if (expr === "halloween") { month = 10; day = 31; }
    else {
        const md = expr.match(/^([a-z]+)\s+(\d{1,2})(?:,?\s+(\d{4}))?$/);
        if (!md || !MONTH_MAP[md[1]]) return NaN;
        month = MONTH_MAP[md[1]];
        day = Number(md[2]);
        if (md[3]) return validUtcDate(Number(md[3]), month, day);
    }
    let cand = validUtcDate(year, month, day);
    if (!Number.isFinite(cand)) {
        // Allow Feb 29 to resolve to the next/previous leap year when no year was given
        if (month === 2 && day === 29) {
            const step = mode === "since" ? -1 : 1;
            for (let k = 1; k <= 8; k++) {
                cand = validUtcDate(year + k * step, 2, 29);
                if (Number.isFinite(cand)) return cand;
            }
        }
        return NaN;
    }
    if (mode === "until" && cand < todayUtc) {
        const next = validUtcDate(year + 1, month, day);
        if (Number.isFinite(next)) cand = next;
    }
    if (mode === "since" && cand > todayUtc) {
        const prev = validUtcDate(year - 1, month, day);
        if (Number.isFinite(prev)) cand = prev;
    }
    return cand;
}

export function evaluateQuickInfo(raw, now = new Date(), prefs = null) {
    const s = String(raw ?? "").trim();
    if (!s || s.length > 8192) return null;
    const low = s.toLowerCase();
    const lowAscii = stripLatinAccents(low);
    const clock24 = !!(prefs && prefs.clock24 === true);
    const tr = (prefs && prefs.tr) ? prefs.tr : null;

    // Timezone conversion: "3pm pst in kst", "9:30 am est to tokyo", "14:00 utc in zürich"
    const tzConvM = lowAscii.match(/^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\s+([a-z][a-z\s]*?)\s+(?:to|in)\s+([a-z][a-z\s]*)$/);
    if (tzConvM) {
        const rawH = parseInt(tzConvM[1], 10);
        const rawMin = tzConvM[2] ? parseInt(tzConvM[2], 10) : 0;
        const ap = tzConvM[3] || "";
        const srcCity = WORLD_CITIES[tzConvM[4].trim()];
        const dstCity = WORLD_CITIES[tzConvM[5].trim()];
        if (srcCity && dstCity && rawMin >= 0 && rawMin < 60 && (ap ? (rawH >= 1 && rawH <= 12) : (rawH >= 0 && rawH <= 23))) {
            let srcH = rawH;
            if (ap === "am") srcH = rawH === 12 ? 0 : rawH;
            else if (ap === "pm") srcH = rawH === 12 ? 12 : rawH + 12;
            try {
                const ref = now instanceof Date ? now : new Date(now);
                const diffMin = tzOffsetMinutes(ref, dstCity.tz) - tzOffsetMinutes(ref, srcCity.tz);
                const total = srcH * 60 + rawMin + diffMin;
                const dayDelta = Math.floor(total / 1440);
                const mod = ((total % 1440) + 1440) % 1440;
                const dstH = Math.floor(mod / 60);
                const dstM = mod % 60;
                const ansTime = formatClockTime(dstH, dstM, clock24, tr);
                const dayTag = dayDelta > 0
                    ? ` (${quickFmt(tr, "+%1d", dayDelta)})`
                    : dayDelta < 0 ? ` (${quickFmt(tr, "%1d", dayDelta)})` : "";
                const srcLabel = formatClockTime(srcH, rawMin, clock24, tr);
                return {
                    answer: ansTime + dayTag,
                    copyValue: ansTime + dayTag,
                    detail: `${srcLabel} ${quickTr(tr, srcCity.name)} → ${quickTr(tr, dstCity.name)}`,
                    category: "World Clock",
                    icon: "org.kde.kclock",
                };
            } catch (e) {}
        }
    }

    // World clock queries: "time in tokyo", "what time in london", "time são paulo", "zürich time"
    const timeM = lowAscii.match(/^(?:what\s+)?time(?:\s+(?:in|at))?\s+([a-z\s]+)$/) || lowAscii.match(/^([a-z\s]+)\s+time$/);
    if (timeM) {
        const city = WORLD_CITIES[timeM[1].trim()];
        if (city) {
            try {
                const d = now instanceof Date ? now : new Date(now);
                const p = zonedDateParts(d, city.tz);
                const tStr = formatClockTime(p.hour, p.minute, clock24, tr);
                const dStr = formatShortDateLocalized(p, false, tr);
                return { answer: `${tStr} · ${dStr}`, copyValue: tStr, detail: `${quickTr(tr, city.name)} (${city.tz})`, category: "World Clock", icon: "org.kde.kclock" };
            } catch (e) {}
        }
    }

    // Hex / binary / octal literals & cross-base conversions: "0xff", "0b101010", "0o755", "0xff to dec", "255 in hex", "42 to bin"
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
    const litOct = s.match(/^0o([0-7]{1,16})$/i);
    if (litOct) {
        const n = parseInt(litOct[1], 8);
        if (Number.isSafeInteger(n))
            return { answer: String(n), copyValue: String(n), detail: `${s} = ${n} (0x${n.toString(16).toUpperCase()})`, category: "Conversion", icon: "accessories-calculator" };
    }
    const baseConv = low.match(/^(0x[0-9a-f]{1,12}|0b[01]{1,48}|0o[0-7]{1,16}|\d+)\s+(?:to|in|as)\s+(dec|decimal|hex|hexadecimal|bin|binary|oct|octal)$/);
    if (baseConv) {
        const rawTok = baseConv[1];
        const n = rawTok.startsWith("0x") ? parseInt(rawTok.slice(2), 16)
            : rawTok.startsWith("0b") ? parseInt(rawTok.slice(2), 2)
            : rawTok.startsWith("0o") ? parseInt(rawTok.slice(2), 8)
            : parseInt(rawTok, 10);
        if (Number.isSafeInteger(n)) {
            const target = baseConv[2];
            const ans = target.startsWith("dec") ? String(n)
                : target.startsWith("hex") ? ("0x" + n.toString(16).toUpperCase())
                : target.startsWith("bin") ? ("0b" + n.toString(2))
                : ("0o" + n.toString(8));
            return { answer: ans, copyValue: ans, detail: quickFmt(tr, "%1 in %2", rawTok, target), category: "Conversion", icon: "accessories-calculator" };
        }
    }

    // Color lookup: "#007aff", "color #007aff", "#07f", "rgb(0, 122, 255)", or "hsl(211, 100%, 50%)"
    const colorRaw = s.replace(/^colou?r\s+/i, "");
    const colorLow = colorRaw.toLowerCase();
    const hexColor = colorRaw.match(/^#([0-9a-f]{6}|[0-9a-f]{3})$/i);
    if (hexColor) {
        const h6 = hexColor[1].length === 3
            ? hexColor[1].split("").map(c => c + c).join("")
            : hexColor[1];
        const r = parseInt(h6.slice(0, 2), 16);
        const g = parseInt(h6.slice(2, 4), 16);
        const b = parseInt(h6.slice(4, 6), 16);
        const rgb = `rgb(${r}, ${g}, ${b})`;
        const swatch = "#" + h6.toLowerCase();
        return { answer: rgb, copyValue: rgb, detail: `${swatch} · ${rgbToHsl(r, g, b)}`, category: "Color", icon: "org.kde.krita", swatch };
    }
    const rgbColor = colorLow.match(/^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$/);
    if (rgbColor) {
        const r = Number(rgbColor[1]), g = Number(rgbColor[2]), b = Number(rgbColor[3]);
        if (r <= 255 && g <= 255 && b <= 255) {
            const hex = "#" + [r, g, b].map(v => v.toString(16).padStart(2, "0")).join("");
            return { answer: hex, copyValue: hex, detail: `rgb(${r}, ${g}, ${b}) · ${rgbToHsl(r, g, b)}`, category: "Color", icon: "org.kde.krita", swatch: hex };
        }
    }
    const hslColor = colorLow.match(/^hsl\(\s*(\d{1,3})\s*,\s*(\d{1,3})%\s*,\s*(\d{1,3})%\s*\)$/);
    if (hslColor) {
        const h = Number(hslColor[1]), sat = Number(hslColor[2]), lig = Number(hslColor[3]);
        if (sat <= 100 && lig <= 100) {
            const [r, g, b] = hslToRgb(h, sat, lig);
            const hex = "#" + [r, g, b].map(v => v.toString(16).padStart(2, "0")).join("");
            return { answer: hex, copyValue: hex, detail: `rgb(${r}, ${g}, ${b}) · hsl(${h}, ${sat}%, ${lig}%)`, category: "Color", icon: "org.kde.krita", swatch: hex };
        }
    }

    // Calendar date distance: "days until 2027-01-01" / "days to dec 25" / "days since jan 1"
    const daysM = low.match(/^days\s+(until|to|since)\s+(.+)$/);
    if (daysM) {
        const mode = daysM[1] === "to" ? "until" : daysM[1];
        const d = now instanceof Date ? now : new Date(now);
        const todayUtc = Date.UTC(d.getFullYear(), d.getMonth(), d.getDate());
        const targetUtc = parseNaturalDateUtc(daysM[2].trim(), mode, d);
        if (Number.isFinite(targetUtc)) {
            const diff = Math.round((mode === "until" ? (targetUtc - todayUtc) : (todayUtc - targetUtc)) / 86400000);
            const ans = quickFmt(tr, Math.abs(diff) === 1 ? "%1 day" : "%1 days", diff);
            const targetFmt = formatShortDateLocalized(utcDateParts(new Date(targetUtc)), true, tr);
            return { answer: ans, copyValue: String(diff), detail: quickFmt(tr, mode === "until" ? "Until %1" : "Since %1", targetFmt), category: "Date", icon: "org.ambrosia.calendar" };
        }
    }

    // Date offset arithmetic: "today + 30 days", "today - 2 weeks", "100 days from now", "3 weeks ago"
    const dateOff = low.match(/^today\s*([+-])\s*(\d+)\s*(d|day|days|w|wk|week|weeks|mo|month|months|y|yr|year|years)$/);
    const relOff = !dateOff ? low.match(/^(\d+)\s*(d|day|days|w|wk|week|weeks|mo|month|months|y|yr|year|years)\s+(from\s+now|from\s+today|ago)$/) : null;
    if (dateOff || relOff) {
        const d = now instanceof Date ? now : new Date(now);
        const sign = dateOff ? (dateOff[1] === "+" ? 1 : -1) : (relOff[3] === "ago" ? -1 : 1);
        const n = Number(dateOff ? dateOff[2] : relOff[1]) * sign;
        const unit = dateOff ? dateOff[3] : relOff[2];
        const target = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        if (unit.startsWith("d")) target.setUTCDate(target.getUTCDate() + n);
        else if (unit.startsWith("w")) target.setUTCDate(target.getUTCDate() + n * 7);
        else if (unit.startsWith("mo")) target.setUTCMonth(target.getUTCMonth() + n);
        else target.setUTCFullYear(target.getUTCFullYear() + n);
        if (Number.isFinite(target.getTime()) && target.getUTCFullYear() >= 1 && target.getUTCFullYear() <= 9999) {
            const ans = formatShortDateLocalized(utcDateParts(target), true, tr);
            const isoOut = target.toISOString().slice(0, 10);
            return { answer: ans, copyValue: isoOut, detail: isoOut, category: "Date", icon: "org.ambrosia.calendar" };
        }
    }

    // Weekday lookup: "what day is 2027-01-01" / "what day is dec 25" / "day of week 2026-12-25"
    const dowM = low.match(/^(?:what\s+day\s+(?:is|was|will\s+be)|day\s+of\s+week(?:\s+(?:for|of))?)\s+(.+?)[\s?]*$/);
    if (dowM) {
        const d = now instanceof Date ? now : new Date(now);
        const targetUtc = parseNaturalDateUtc(dowM[1].trim(), "until", d);
        if (Number.isFinite(targetUtc)) {
            const dt = new Date(targetUtc);
            const p = utcDateParts(dt);
            const weekday = quickTr(tr, QUICK_LONG_WEEKDAYS[p.weekday]);
            const fullFmt = formatLongDateLocalized(p, tr);
            return { answer: weekday, copyValue: weekday, detail: fullFmt, category: "Date", icon: "org.ambrosia.calendar" };
        }
    }

    // Current ISO week number, day of year, and days remaining in year
    if (low === "week number" || low === "what week is it" || low === "iso week") {
        const d = now instanceof Date ? now : new Date(now);
        const wk = isoWeekNumber(d);
        const fmt = formatShortDateLocalized(localDateParts(d), true, tr);
        return { answer: quickFmt(tr, "Week %1", wk), copyValue: String(wk), detail: fmt, category: "Date", icon: "org.ambrosia.calendar" };
    }
    if (low === "day of year" || low === "what day of the year is it" || low === "days left in year" || low === "days left in the year") {
        const d = now instanceof Date ? now : new Date(now);
        const yr = d.getFullYear();
        const isLeap = (yr % 4 === 0 && yr % 100 !== 0) || (yr % 400 === 0);
        const totalDays = isLeap ? 366 : 365;
        const startUtc = Date.UTC(yr, 0, 1);
        const todayUtc = Date.UTC(yr, d.getMonth(), d.getDate());
        const doy = Math.floor((todayUtc - startUtc) / 86400000) + 1;
        const left = totalDays - doy;
        if (low.startsWith("days left")) {
            const ans = quickFmt(tr, left === 1 ? "%1 day left" : "%1 days left", left);
            return { answer: ans, copyValue: String(left), detail: quickFmt(tr, "Day %1 of %2 in %3", doy, totalDays, yr), category: "Date", icon: "org.ambrosia.calendar" };
        }
        return { answer: quickFmt(tr, "Day %1 of %2", doy, totalDays), copyValue: String(doy), detail: quickFmt(tr, left === 1 ? "%1 day remaining in %2" : "%1 days remaining in %2", left, yr), category: "Date", icon: "org.ambrosia.calendar" };
    }
    const leapM = low.match(/^(?:is\s+(\d{4})\s+a\s+leap\s+year\??|leap\s+year\s+(\d{4}))$/);
    if (leapM) {
        const yr = Number(leapM[1] || leapM[2]);
        const isLeap = (yr % 4 === 0 && yr % 100 !== 0) || (yr % 400 === 0);
        return {
            answer: isLeap ? quickFmt(tr, "Yes · %1 is a leap year", yr) : quickFmt(tr, "No · %1 is not a leap year", yr),
            copyValue: quickTr(tr, isLeap ? "Yes" : "No"),
            detail: isLeap ? quickFmt(tr, "%1 has 366 days (Feb 29)", yr) : quickFmt(tr, "%1 has 365 days", yr),
            category: "Date",
            icon: "org.ambrosia.calendar",
        };
    }

    // Unicode / ASCII lookup: "u+2318", "ascii A", "char 65"
    const uniM = low.match(/^u\+([0-9a-f]{4,6})$/);
    if (uniM) {
        const cp = parseInt(uniM[1], 16);
        if (cp >= 0x20 && cp <= 0x10FFFF && (cp < 0xD800 || cp > 0xDFFF)) {
            const ch = String.fromCodePoint(cp);
            return { answer: ch, copyValue: ch, detail: quickFmt(tr, "%1 · decimal %2", `U+${cp.toString(16).toUpperCase().padStart(4, "0")}`, cp), category: "Character", icon: "accessories-character-map" };
        }
    }
    const asciiM = s.match(/^ascii\s+(.)$/iu);
    if (asciiM) {
        const cp = asciiM[1].codePointAt(0);
        return { answer: String(cp), copyValue: String(cp), detail: `‘${asciiM[1]}’ · U+${cp.toString(16).toUpperCase().padStart(4, "0")} · 0x${cp.toString(16).toUpperCase()}`, category: "Character", icon: "accessories-character-map" };
    }
    const charM = low.match(/^char\s+(\d{2,7})$/);
    if (charM) {
        const cp = Number(charM[1]);
        if (cp >= 32 && cp <= 0x10FFFF && (cp < 0xD800 || cp > 0xDFFF)) {
            const ch = String.fromCodePoint(cp);
            return { answer: ch, copyValue: ch, detail: quickFmt(tr, "Code point %1 · %2", cp, `U+${cp.toString(16).toUpperCase().padStart(4, "0")}`), category: "Character", icon: "accessories-character-map" };
        }
    }

    // Unix epoch timestamps: "epoch", "unix time", "epoch 1700000000"
    if (low === "epoch" || low === "unix" || low === "unix time" || low === "timestamp") {
        const d = now instanceof Date ? now : new Date(now);
        if (Number.isFinite(d.getTime())) {
            const secs = Math.floor(d.getTime() / 1000);
            return { answer: String(secs), copyValue: String(secs), detail: d.toISOString(), category: "Date", icon: "org.kde.kclock" };
        }
        return null;
    }
    const epochM = low.match(/^(?:epoch|unix|timestamp)\s+(-?\d{1,13})$/);
    if (epochM) {
        const rawNum = Number(epochM[1]);
        const ms = Math.abs(rawNum) >= 1e11 ? rawNum : rawNum * 1000;
        const d = new Date(ms);
        if (!isNaN(d.getTime())) {
            const iso = d.toISOString();
            const p = utcDateParts(d);
            const hms = `${String(p.hour).padStart(2, "0")}:${String(p.minute).padStart(2, "0")}:${String(p.second).padStart(2, "0")}`;
            const dateStr = formatShortDateLocalized(p, true, tr);
            const sep = (isQuickKorean(tr) || isQuickArabic(tr)) ? " " : ", ";
            const fmt = `${dateStr}${sep}${hms} UTC`;
            return { answer: fmt, copyValue: iso, detail: iso, category: "Date", icon: "org.kde.kclock" };
        }
    }
    const epochDateM = low.match(/^(?:epoch|unix|timestamp)\s+(\d{4})-(\d{2})-(\d{2})$/);
    if (epochDateM) {
        const ms = validUtcDate(Number(epochDateM[1]), Number(epochDateM[2]), Number(epochDateM[3]));
        if (Number.isFinite(ms)) {
            const secs = Math.floor(ms / 1000);
            return { answer: String(secs), copyValue: String(secs), detail: new Date(ms).toISOString(), category: "Date", icon: "org.kde.kclock" };
        }
    }

    // Roman numerals: "roman 2026" or "from roman MMXXVI" / "MMXXVI to dec"
    const toRomanM = low.match(/^roman\s+(\d{1,4})$/);
    if (toRomanM) {
        let n = Number(toRomanM[1]);
        if (n >= 1 && n <= 3999) {
            const tbl = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]];
            let out = "";
            for (const [v, sym] of tbl) {
                while (n >= v) { out += sym; n -= v; }
            }
            return { answer: out, copyValue: out, detail: quickFmt(tr, "%1 in Roman numerals", toRomanM[1]), category: "Conversion", icon: "accessories-calculator" };
        }
    }
    const fromRomanM = low.match(/^(?:from\s+roman\s+([ivxlcdm]+)|([ivxlcdm]+)\s+(?:to|in)\s+(?:dec|decimal|number))$/);
    if (fromRomanM) {
        const r = (fromRomanM[1] || fromRomanM[2]).toUpperCase();
        const vals = nullMap({ I: 1, V: 5, X: 10, L: 50, C: 100, D: 500, M: 1000 });
        let sum = 0, valid = true;
        for (let i = 0; i < r.length; i++) {
            const cur = vals[r[i]], nxt = vals[r[i + 1]] ?? 0;
            if (!cur) { valid = false; break; }
            sum += cur < nxt ? -cur : cur;
        }
        if (valid && sum > 0)
            return { answer: String(sum), copyValue: String(sum), detail: quickFmt(tr, "Roman numeral %1", r), category: "Conversion", icon: "accessories-calculator" };
    }

    // Tip & bill split calculator: "18% tip on 85", "tip 20% on 120", "split 120 by 4"
    const tipM = low.match(/^(?:(\d+(?:\.\d+)?)%\s+tip\s+(?:on|of)\s+\$?(\d+(?:\.\d+)?)|tip\s+(\d+(?:\.\d+)?)%\s+(?:on|of)\s+\$?(\d+(?:\.\d+)?))$/);
    if (tipM) {
        const pct = parseFloat(tipM[1] ?? tipM[3]);
        const bill = parseFloat(tipM[2] ?? tipM[4]);
        if (Number.isFinite(pct) && Number.isFinite(bill) && bill >= 0) {
            const tip = bill * (pct / 100);
            const total = bill + tip;
            return {
                answer: `$${total.toFixed(2)}`,
                copyValue: total.toFixed(2),
                detail: quickFmt(tr, "%1% tip on %2 = %3 tip", pct, `$${bill.toFixed(2)}`, `$${tip.toFixed(2)}`),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }
    const splitM = low.match(/^split\s+\$?(\d+(?:\.\d+)?)\s+(?:by|between|among|\/)\s+(\d+)(?:\s+(?:with|\+)\s+(\d+(?:\.\d+)?)%\s*tip)?$/);
    if (splitM) {
        const base = parseFloat(splitM[1]);
        const people = parseInt(splitM[2], 10);
        const tipPct = splitM[3] !== undefined ? parseFloat(splitM[3]) : 0;
        if (Number.isFinite(base) && people > 0 && Number.isFinite(tipPct)) {
            const tip = base * (tipPct / 100);
            const total = base + tip;
            const each = total / people;
            return {
                answer: quickFmt(tr, "%1 each", `$${each.toFixed(2)}`),
                copyValue: each.toFixed(2),
                detail: tipPct > 0
                    ? quickFmt(tr, "%1 total (incl. %2 %3% tip) · %4 ways", `$${total.toFixed(2)}`, `$${tip.toFixed(2)}`, tipPct, people)
                    : quickFmt(tr, "%1 split %2 ways", `$${total.toFixed(2)}`, people),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }

    // Percentage discounts, increases, and ratios:
    // "25% off 80", "25% off $80", "increase 80 by 15%", "40 is what % of 250", "what percent of 250 is 40"
    const cleanNum = (v) => String(Number(v.toFixed(4)));
    const discM = low.match(/^(\d+(?:\.\d+)?)%\s+off\s+(\$?)(\d+(?:\.\d+)?)$/);
    if (discM) {
        const pct = parseFloat(discM[1]);
        const hasDollar = discM[2] === "$";
        const orig = parseFloat(discM[3]);
        if (Number.isFinite(pct) && Number.isFinite(orig) && orig >= 0) {
            const saved = orig * (pct / 100);
            const finalVal = orig - saved;
            const fmtMoney = (v) => hasDollar ? `$${v.toFixed(2)}` : cleanNum(v);
            return {
                answer: fmtMoney(finalVal),
                copyValue: hasDollar ? finalVal.toFixed(2) : cleanNum(finalVal),
                detail: quickFmt(tr, "Save %1 (%2% off %3)", fmtMoney(saved), pct, fmtMoney(orig)),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }
    const incM = low.match(/^(?:increase\s+(\$?)(\d+(?:\.\d+)?)\s+by\s+(\d+(?:\.\d+)?)%|add\s+(\d+(?:\.\d+)?)%\s+to\s+(\$?)(\d+(?:\.\d+)?))$/);
    if (incM) {
        const hasDollar = (incM[1] || incM[5]) === "$";
        const orig = parseFloat(incM[2] ?? incM[6]);
        const pct = parseFloat(incM[3] ?? incM[4]);
        if (Number.isFinite(pct) && Number.isFinite(orig)) {
            const delta = orig * (pct / 100);
            const finalVal = orig + delta;
            const fmtVal = (v) => hasDollar ? `$${v.toFixed(2)}` : cleanNum(v);
            return {
                answer: fmtVal(finalVal),
                copyValue: hasDollar ? finalVal.toFixed(2) : cleanNum(finalVal),
                detail: quickFmt(tr, "+%1 (+%2% on %3)", fmtVal(delta), pct, fmtVal(orig)),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }
    const whatPctM = low.match(/^(?:what\s+(?:%|percent)\s+of\s+(\d+(?:\.\d+)?)\s+is\s+(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)\s+is\s+what\s+(?:%|percent)\s+of\s+(\d+(?:\.\d+)?))[\s?]*$/);
    if (whatPctM) {
        const whole = parseFloat(whatPctM[1] ?? whatPctM[4]);
        const part = parseFloat(whatPctM[2] ?? whatPctM[3]);
        if (Number.isFinite(whole) && whole !== 0 && Number.isFinite(part)) {
            const pct = (part / whole) * 100;
            const ans = `${cleanNum(pct)}%`;
            return {
                answer: ans,
                copyValue: ans,
                detail: `${cleanNum(part)} / ${cleanNum(whole)} = ${ans}`,
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }

    // IPv4 CIDR subnet calculator: "192.168.1.0/24", "cidr 192.168.1.0/24", "subnet 10.0.0.1/16"
    const cidrM = s.match(/^(?:(?:cidr|subnet)\s+)?(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})\/(\d{1,2})$/i);
    if (cidrM) {
        const octs = [Number(cidrM[1]), Number(cidrM[2]), Number(cidrM[3]), Number(cidrM[4])];
        const prefix = Number(cidrM[5]);
        if (octs.every(o => o >= 0 && o <= 255) && prefix >= 0 && prefix <= 32) {
            const ip = (((octs[0] << 24) | (octs[1] << 16) | (octs[2] << 8) | octs[3]) >>> 0);
            const mask = prefix === 0 ? 0 : ((0xFFFFFFFF << (32 - prefix)) >>> 0);
            const net = (ip & mask) >>> 0;
            const bcast = (net | (~mask >>> 0)) >>> 0;
            const toIp = (n) => `${(n >>> 24) & 255}.${(n >>> 16) & 255}.${(n >>> 8) & 255}.${n & 255}`;
            const total = Math.pow(2, 32 - prefix);
            const usable = prefix >= 31 ? total : Math.max(0, total - 2);
            const first = prefix >= 31 ? toIp(net) : toIp((net + 1) >>> 0);
            const last = prefix >= 31 ? toIp(bcast) : toIp((bcast - 1) >>> 0);
            return {
                answer: quickFmt(tr, usable === 1 ? "%1 host" : "%1 hosts", usable.toLocaleString("en-US")),
                copyValue: `${toIp(net)}/${prefix} (${first} - ${last})`,
                detail: quickFmt(tr, "%1 – %2 · mask %3 · bcast %4", first, last, toIp(mask), toIp(bcast)),
                category: "Network",
                icon: "network-server",
            };
        }
    }

    // Pure-JS Base64 encode/decode (works identically in QML & Bun)
    const b64M = s.match(/^(?:b64|base64)\s+(?:(encode|decode)\s+)?(.+)$/i);
    if (b64M) {
        const mode = (b64M[1] || "encode").toLowerCase();
        const payload = b64M[2];
        const alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
        if (mode === "encode") {
            const bytes = [];
            for (let i = 0; i < payload.length; i++) {
                const c = payload.codePointAt(i);
                if (c > 0xFFFF) i++;
                if (c < 0x80) bytes.push(c);
                else if (c < 0x800) bytes.push(0xC0 | (c >> 6), 0x80 | (c & 0x3F));
                else if (c < 0x10000) bytes.push(0xE0 | (c >> 12), 0x80 | ((c >> 6) & 0x3F), 0x80 | (c & 0x3F));
                else bytes.push(0xF0 | (c >> 18), 0x80 | ((c >> 12) & 0x3F), 0x80 | ((c >> 6) & 0x3F), 0x80 | (c & 0x3F));
            }
            let out = "";
            for (let i = 0; i < bytes.length; i += 3) {
                const a = bytes[i], b = bytes[i + 1], c = bytes[i + 2];
                out += alpha[a >> 2];
                out += alpha[((a & 3) << 4) | ((b ?? 0) >> 4)];
                out += b !== undefined ? alpha[((b & 15) << 2) | ((c ?? 0) >> 6)] : "=";
                out += c !== undefined ? alpha[c & 63] : "=";
            }
            return { answer: out, copyValue: out, detail: quickFmt(tr, "Base64 encoded (%1 bytes)", bytes.length), category: "Conversion", icon: "accessories-calculator" };
        } else {
            const clean = payload.trim().replace(/\s+/g, "");
            if (clean.length > 0 && clean.length % 4 === 0 && /^[A-Za-z0-9+/]+={0,2}$/.test(clean)) {
                const bytes = [];
                for (let i = 0; i < clean.length; i += 4) {
                    const v0 = alpha.indexOf(clean[i]);
                    const v1 = alpha.indexOf(clean[i + 1]);
                    const v2 = clean[i + 2] === "=" ? -1 : alpha.indexOf(clean[i + 2]);
                    const v3 = clean[i + 3] === "=" ? -1 : alpha.indexOf(clean[i + 3]);
                    bytes.push((v0 << 2) | (v1 >> 4));
                    if (v2 >= 0) bytes.push(((v1 & 15) << 4) | (v2 >> 2));
                    if (v3 >= 0) bytes.push(((v2 & 3) << 6) | v3);
                }
                let out = "";
                for (let i = 0; i < bytes.length; ) {
                    const b0 = bytes[i++];
                    if (b0 < 0x80) out += String.fromCharCode(b0);
                    else if ((b0 & 0xE0) === 0xC0 && i < bytes.length) out += String.fromCharCode(((b0 & 0x1F) << 6) | (bytes[i++] & 0x3F));
                    else if ((b0 & 0xF0) === 0xE0 && i + 1 < bytes.length) out += String.fromCharCode(((b0 & 0x0F) << 12) | ((bytes[i++] & 0x3F) << 6) | (bytes[i++] & 0x3F));
                    else if ((b0 & 0xF8) === 0xF0 && i + 2 < bytes.length) {
                        const cp = ((b0 & 0x07) << 18) | ((bytes[i++] & 0x3F) << 12) | ((bytes[i++] & 0x3F) << 6) | (bytes[i++] & 0x3F);
                        out += (cp >= 0x10000 && cp <= 0x10FFFF) ? String.fromCodePoint(cp) : "?";
                    } else out += "?";
                }
                return { answer: out, copyValue: out, detail: quickFmt(tr, "Base64 decoded (%1 bytes)", bytes.length), category: "Conversion", icon: "accessories-calculator" };
            }
        }
    }

    // URL encode / decode
    const urlM = s.match(/^(?:url(?:encode|decode)|url\s+(encode|decode))\s+(.+)$/i);
    if (urlM) {
        const isDecode = /^urldecode/i.test(s) || (urlM[1] || "").toLowerCase() === "decode";
        const payload = urlM[2];
        try {
            const out = isDecode ? decodeURIComponent(payload) : encodeURIComponent(payload);
            return { answer: out, copyValue: out, detail: quickTr(tr, isDecode ? "URL decoded" : "URL encoded"), category: "Conversion", icon: "accessories-calculator" };
        } catch (e) {
            return null;
        }
    }

    // Unix chmod octal <-> symbolic permission calculator (e.g. "chmod 755", "chmod rwxr-x---")
    const chmodOct = s.match(/^chmod\s+0?([0-7]{3,4})$/i);
    if (chmodOct) {
        const digits = chmodOct[1].padStart(4, "0");
        const sp = parseInt(digits[0], 8);
        const tri = (d, sBit, sCh) => {
            const v = parseInt(d, 8);
            const r = (v & 4) ? "r" : "-";
            const w = (v & 2) ? "w" : "-";
            const x = (v & 1) ? (sBit ? sCh : "x") : (sBit ? sCh.toUpperCase() : "-");
            return r + w + x;
        };
        const sym = tri(digits[1], !!(sp & 4), "s") + tri(digits[2], !!(sp & 2), "s") + tri(digits[3], !!(sp & 1), "t");
        const oct = digits[0] === "0" ? digits.slice(1) : digits;
        return { answer: sym, copyValue: sym, detail: `chmod ${oct} · u=${sym.slice(0, 3)} g=${sym.slice(3, 6)} o=${sym.slice(6, 9)}`, category: "Conversion", icon: "utilities-terminal" };
    }
    const chmodSym = s.match(/^chmod\s+([r-][w-][xsStT-][r-][w-][xsStT-][r-][w-][xsStT-])$/i);
    if (chmodSym) {
        const sym = chmodSym[1];
        const parseTri = (a, b, c) => ((a === "r" ? 4 : 0) + (b === "w" ? 2 : 0) + (c === "x" || c === "s" || c === "t" ? 1 : 0));
        const sp = ((sym[2] === "s" || sym[2] === "S") ? 4 : 0) + ((sym[5] === "s" || sym[5] === "S") ? 2 : 0) + ((sym[8] === "t" || sym[8] === "T") ? 1 : 0);
        const oct = `${sp}${parseTri(sym[0], sym[1], sym[2])}${parseTri(sym[3], sym[4], sym[5])}${parseTri(sym[6], sym[7], sym[8])}`;
        return { answer: oct, copyValue: oct, detail: quickFmt(tr, "Symbolic %1 -> octal chmod %2", sym, oct), category: "Conversion", icon: "utilities-terminal" };
    }

    // HTTP status code quick lookup (e.g. "http 418", "http 429", "http 502")
    const httpM = s.match(/^http\s+(\d{3})$/i);
    if (httpM) {
        const HTTP_STATUS = nullMap({
            "100": ["Continue", "Informational"], "101": ["Switching Protocols", "Informational"],
            "200": ["OK", "Success"], "201": ["Created", "Success"], "202": ["Accepted", "Success"], "204": ["No Content", "Success"], "206": ["Partial Content", "Success"],
            "301": ["Moved Permanently", "Redirection"], "302": ["Found", "Redirection"], "304": ["Not Modified", "Redirection"], "307": ["Temporary Redirect", "Redirection"], "308": ["Permanent Redirect", "Redirection"],
            "400": ["Bad Request", "Client Error"], "401": ["Unauthorized", "Client Error"], "403": ["Forbidden", "Client Error"], "404": ["Not Found", "Client Error"],
            "405": ["Method Not Allowed", "Client Error"], "408": ["Request Timeout", "Client Error"], "409": ["Conflict", "Client Error"], "410": ["Gone", "Client Error"],
            "413": ["Payload Too Large", "Client Error"], "415": ["Unsupported Media Type", "Client Error"], "418": ["I'm a Teapot", "Client Error"], "422": ["Unprocessable Content", "Client Error"], "429": ["Too Many Requests", "Client Error"],
            "500": ["Internal Server Error", "Server Error"], "501": ["Not Implemented", "Server Error"], "502": ["Bad Gateway", "Server Error"], "503": ["Service Unavailable", "Server Error"], "504": ["Gateway Timeout", "Server Error"],
        });
        const info = HTTP_STATUS[httpM[1]];
        if (info) {
            return { answer: `${httpM[1]} ${info[0]}`, copyValue: `${httpM[1]} ${info[0]}`, detail: quickFmt(tr, "HTTP %1", quickTr(tr, info[1])), category: "Reference", icon: "network-server" };
        }
    }

    // Common TCP/UDP port quick lookup (e.g. "port 22", "port 443", "port 5432", "port ssh", "port postgres")
    const portM = s.match(/^port\s+([a-z0-9\-_]{1,20})$/i);
    if (portM) {
        const WELL_KNOWN_PORTS = nullMap({
            "20": ["FTP Data", "TCP"], "21": ["FTP Control", "TCP"], "22": ["SSH / SFTP", "TCP"],
            "23": ["Telnet", "TCP"], "25": ["SMTP", "TCP"], "53": ["DNS", "TCP/UDP"],
            "67": ["DHCP Server", "UDP"], "68": ["DHCP Client", "UDP"], "80": ["HTTP", "TCP"],
            "110": ["POP3", "TCP"], "123": ["NTP", "UDP"], "143": ["IMAP", "TCP"],
            "161": ["SNMP", "UDP"], "389": ["LDAP", "TCP/UDP"], "443": ["HTTPS / QUIC", "TCP/UDP"],
            "445": ["SMB", "TCP"], "465": ["SMTPS", "TCP"], "587": ["SMTP Submission", "TCP"],
            "631": ["IPP / CUPS", "TCP/UDP"], "636": ["LDAPS", "TCP"], "853": ["DNS over TLS", "TCP"],
            "993": ["IMAPS", "TCP"], "995": ["POP3S", "TCP"], "1433": ["SQL Server", "TCP"],
            "1883": ["MQTT", "TCP"], "2049": ["NFS", "TCP/UDP"], "3000": ["Dev HTTP Server", "TCP"],
            "3306": ["MySQL / MariaDB", "TCP"], "3389": ["RDP", "TCP/UDP"], "5000": ["Dev HTTP / UPnP", "TCP"],
            "5173": ["Vite Dev Server", "TCP"], "5353": ["mDNS / Bonjour", "UDP"], "5432": ["PostgreSQL", "TCP"],
            "5672": ["AMQP / RabbitMQ", "TCP"], "5900": ["VNC / Screen Sharing", "TCP"],
            "6379": ["Redis / Valkey", "TCP"], "6443": ["Kubernetes API", "TCP"],
            "8000": ["HTTP Alt / Dev", "TCP"], "8080": ["HTTP Proxy / Alt", "TCP"],
            "8443": ["HTTPS Alt", "TCP"], "9090": ["Prometheus", "TCP"], "9092": ["Kafka", "TCP"],
            "11434": ["Ollama", "TCP"], "27017": ["MongoDB", "TCP"], "51820": ["WireGuard", "UDP"],
        });
        const q = portM[1].toLowerCase();
        const portAliases = nullMap({
            ssh: "22", sftp: "22", ftp: "21", smtp: "25", dns: "53", http: "80", https: "443",
            ntp: "123", imap: "143", imaps: "993", smb: "445", samba: "445", cups: "631",
            mysql: "3306", mariadb: "3306", rdp: "3389", mdns: "5353", bonjour: "5353",
            postgres: "5432", postgresql: "5432", amqp: "5672", rabbitmq: "5672", vnc: "5900",
            redis: "6379", valkey: "6379", k8s: "6443", kubernetes: "6443", kafka: "9092",
            ollama: "11434", mongo: "27017", mongodb: "27017", wireguard: "51820", wg: "51820",
        });
        const portNum = /^\d+$/.test(q) ? q : (portAliases[q] || "");
        const pInfo = portNum ? WELL_KNOWN_PORTS[portNum] : null;
        if (pInfo) {
            return { answer: `${portNum} · ${pInfo[0]}`, copyValue: `${portNum} ${pInfo[0]}`, detail: quickFmt(tr, "%1 port %2", pInfo[1], portNum), category: "Network", icon: "network-server" };
        }
    }

    // Aspect ratio simplifier (e.g. "ratio 1920x1080", "aspect 2560x1600")
    const ratioM = low.match(/^(?:ratio|aspect)\s+(\d+)\s*[x×:/]\s*(\d+)$/);
    if (ratioM) {
        const w = parseInt(ratioM[1], 10), h = parseInt(ratioM[2], 10);
        if (w > 0 && h > 0) {
            let a = w, b = h;
            while (b !== 0) { const t = a % b; a = b; b = t; }
            const rw = w / a, rh = h / a;
            const dec = (w / h).toFixed(3).replace(/\.?0+$/, "");
            const alias = (rw === 8 && rh === 5) ? " · 16:10" : "";
            return { answer: `${rw}:${rh}`, copyValue: `${rw}:${rh}`, detail: quickFmt(tr, "%1 × %2 · %3:1%4 (GCD %5)", w, h, dec, alias, a), category: "Conversion", icon: "accessories-calculator" };
        }
    }

    // File transfer time estimator (e.g. "5 GB at 100 Mbps", "2 GiB at 50 MB/s")
    const xferM = s.match(/^(\d+(?:\.\d+)?)\s*(B|KB|MB|GB|TB|KiB|MiB|GiB|TiB)\s+(?:at|@|over)\s+(\d+(?:\.\d+)?)\s*(bps|kbps|Mbps|Gbps|B\/s|KB\/s|MB\/s|GB\/s)$/i);
    if (xferM) {
        const sizeVal = parseFloat(xferM[1]);
        const sizeUnit = xferM[2];
        const rateVal = parseFloat(xferM[3]);
        const rateUnit = xferM[4];
        const sizeMap = nullMap({ b: 1, kb: 1e3, mb: 1e6, gb: 1e9, tb: 1e12, kib: 1024, mib: 1024 ** 2, gib: 1024 ** 3, tib: 1024 ** 4 });
        const rateBytesPerSecMap = nullMap({
            bps: 1 / 8, kbps: 1e3 / 8, mbps: 1e6 / 8, gbps: 1e9 / 8,
            "b/s": 1, "kb/s": 1e3, "mb/s": 1e6, "gb/s": 1e9,
        });
        const totalBytes = sizeVal * sizeMap[sizeUnit.toLowerCase()];
        const bps = rateVal * rateBytesPerSecMap[rateUnit.toLowerCase()];
        if (totalBytes > 0 && bps > 0) {
            const secs = totalBytes / bps;
            let ans;
            if (secs < 60) {
                ans = `${secs < 10 ? secs.toFixed(1) : Math.round(secs)}s`;
            } else if (secs < 3600) {
                const m = Math.floor(secs / 60), rem = Math.round(secs % 60);
                ans = rem > 0 ? `${m}m ${rem}s` : `${m}m`;
            } else {
                const hr = Math.floor(secs / 3600), m = Math.round((secs % 3600) / 60);
                ans = m > 0 ? `${hr}h ${m}m` : `${hr}h`;
            }
            return { answer: ans, copyValue: ans, detail: quickFmt(tr, "%1 %2 at %3 %4", xferM[1], sizeUnit, xferM[3], rateUnit), category: "Network", icon: "network-server" };
        }
    }

    // Days between two ISO dates: "days between 2026-01-01 and 2026-12-23"
    const betweenM = low.match(/^days?\s+between\s+(\d{4})-(\d{2})-(\d{2})\s+(?:and|to|-)\s+(\d{4})-(\d{2})-(\d{2})$/);
    if (betweenM) {
        const d1 = validUtcDate(Number(betweenM[1]), Number(betweenM[2]), Number(betweenM[3]));
        const d2 = validUtcDate(Number(betweenM[4]), Number(betweenM[5]), Number(betweenM[6]));
        if (Number.isFinite(d1) && Number.isFinite(d2)) {
            const diff = Math.abs(Math.round((d2 - d1) / 86400000));
            const weeks = Math.floor(diff / 7), rem = diff % 7;
            const wk = weeks > 0
                ? (rem > 0 ? ` · ${quickFmt(tr, "%1w %2d", weeks, rem)}` : ` · ${quickFmt(tr, weeks === 1 ? "%1 week" : "%1 weeks", weeks)}`)
                : "";
            const ans = quickFmt(tr, diff === 1 ? "%1 day" : "%1 days", diff);
            const s1 = `${betweenM[1]}-${betweenM[2]}-${betweenM[3]}`;
            const s2 = `${betweenM[4]}-${betweenM[5]}-${betweenM[6]}`;
            return { answer: ans, copyValue: String(diff), detail: `${quickFmt(tr, "%1 to %2", s1, s2)}${wk}`, category: "Date", icon: "org.ambrosia.calendar" };
        }
    }

    // ISO date to Unix epoch timestamp: "unix 2026-12-25" or "timestamp 2026-12-25 14:30"
    const toEpochM = low.match(/^(?:unix|timestamp|epoch)\s+(\d{4})-(\d{2})-(\d{2})(?:[t\s](\d{2}):(\d{2})(?::(\d{2}))?)?$/);
    if (toEpochM) {
        const dayMs = validUtcDate(Number(toEpochM[1]), Number(toEpochM[2]), Number(toEpochM[3]));
        const hh = toEpochM[4] ? Number(toEpochM[4]) : 0;
        const mm = toEpochM[5] ? Number(toEpochM[5]) : 0;
        const ss = toEpochM[6] ? Number(toEpochM[6]) : 0;
        if (Number.isFinite(dayMs) && hh <= 23 && mm <= 59 && ss <= 59) {
            const ms = dayMs + ((hh * 3600 + mm * 60 + ss) * 1000);
            const sec = String(Math.floor(ms / 1000));
            const iso = new Date(ms).toISOString().replace(".000Z", "Z");
            return { answer: sec, copyValue: sec, detail: quickFmt(tr, "%1 -> Unix timestamp", iso), category: "Date", icon: "org.kde.kclock" };
        }
    }

    // Cron expression human decoder: "cron 0 9 * * 1-5" or "cron */15 * * * *"
    const cronM = s.match(/^cron\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)$/i);
    if (cronM) {
        const [, min, hr, dom, mon, dow] = cronM;
        const validCronField = (tok, lo, hi) => {
            if (!tok) return false;
            for (const part of tok.split(",")) {
                if (part === "*") continue;
                const stepM = part.match(/^(\*|(\d+)(?:-(\d+))?)\/(\d+)$/);
                if (stepM) {
                    const step = Number(stepM[4]);
                    if (!(step >= 1 && step <= Math.max(1, hi - lo + 1))) return false;
                    if (stepM[2] !== undefined) {
                        const a = Number(stepM[2]);
                        const b = stepM[3] !== undefined ? Number(stepM[3]) : hi;
                        if (a < lo || a > hi || b < a || b > hi) return false;
                    }
                    continue;
                }
                const rangeM = part.match(/^(\d+)-(\d+)$/);
                if (rangeM) {
                    const a = Number(rangeM[1]), b = Number(rangeM[2]);
                    if (a < lo || a > hi || b < a || b > hi) return false;
                    continue;
                }
                if (/^\d+$/.test(part)) {
                    const n = Number(part);
                    if (n < lo || n > hi) return false;
                    continue;
                }
                return false;
            }
            return true;
        };
        if (validCronField(min, 0, 59) && validCronField(hr, 0, 23) && validCronField(dom, 1, 31) && validCronField(mon, 1, 12) && validCronField(dow, 0, 7)) {
            const DOW = nullMap({ "0": "Sun", "1": "Mon", "2": "Tue", "3": "Wed", "4": "Thu", "5": "Fri", "6": "Sat", "7": "Sun" });
            const fmtDow = (v) => {
                if (v === "*") return "";
                if (v === "1-5") return quickTr(tr, "Mon–Fri");
                if (v === "0,6" || v === "6,0" || v === "6-7") return quickTr(tr, "Weekends");
                if (v.includes("-")) {
                    const [a, b] = v.split("-");
                    if (DOW[a] && DOW[b]) return `${quickTr(tr, DOW[a])}–${quickTr(tr, DOW[b])}`;
                }
                if (DOW[v]) return quickTr(tr, DOW[v]);
                return quickFmt(tr, "DOW %1", v);
            };
            let timeStr = "";
            if (min.startsWith("*/") && hr === "*") {
                const n = Number(min.slice(2));
                timeStr = n === 1 ? quickTr(tr, "Every minute") : quickFmt(tr, "Every %1 minutes", n);
            } else if (min === "0" && hr.startsWith("*/")) {
                const n = Number(hr.slice(2));
                timeStr = n === 1 ? quickTr(tr, "Every hour") : quickFmt(tr, "Every %1 hours", n);
            } else if (/^\d+$/.test(min) && /^\d+$/.test(hr)) {
                timeStr = quickFmt(tr, "At %1:%2", hr.padStart(2, "0"), min.padStart(2, "0"));
            } else if (min === "*" && hr === "*") {
                timeStr = quickTr(tr, "Every minute");
            } else {
                timeStr = quickFmt(tr, "min %1, hr %2", min, hr);
            }
            const extras = [];
            if (dom !== "*") extras.push(quickFmt(tr, "day %1", dom));
            if (mon !== "*") extras.push(quickFmt(tr, "month %1", mon));
            const dStr = fmtDow(dow);
            if (dStr) extras.push(dStr);
            const ans = extras.length > 0 ? `${timeStr} · ${extras.join(", ")}` : timeStr;
            return { answer: ans, copyValue: ans, detail: quickFmt(tr, "Cron: %1", `${min} ${hr} ${dom} ${mon} ${dow}`), category: "Reference", icon: "org.kde.kclock" };
        }
    }

    // CSPRNG byte stream for passwords & UUIDs: uses OS /dev/urandom hex
    // supplied by Search.qml (in Qt QML V4) or Web Crypto getRandomValues()
    // when available, with unbiased rejection sampling (zero modulo bias).
    const makeByteSource = () => {
        const pool = [];
        const hexStr = String(prefs?.entropyHex ?? "").replace(/[^0-9a-fA-F]/g, "");
        for (let i = 0; i + 1 < hexStr.length; i += 2)
            pool.push(parseInt(hexStr.slice(i, i + 2), 16));
        let cursor = 0;
        return () => {
            if (cursor < pool.length) return pool[cursor++];
            if (typeof crypto !== "undefined" && typeof crypto.getRandomValues === "function") {
                const buf = new Uint8Array(1);
                crypto.getRandomValues(buf);
                return buf[0];
            }
            return Math.floor(Math.random() * 256);
        };
    };
    const nextUnbiased = (nextByte, max) => {
        const limit = Math.floor(256 / max) * max;
        for (let tries = 0; tries < 64; tries++) {
            const b = nextByte();
            if (b < limit) return b % max;
        }
        return nextByte() % max;
    };

    // Random strong password generator: "password" or "pass 20"
    const passM = low.match(/^(?:pass|password|pw)(?:\s+(\d{1,2}))?$/);
    if (passM) {
        const len = Math.max(8, Math.min(64, parseInt(passM[1] || "16", 10)));
        const upper = "ABCDEFGHJKLMNPQRSTUVWXYZ";
        const lower = "abcdefghijkmnopqrstuvwxyz";
        const digits = "23456789";
        const symbols = "!@#$%^&*_-";
        const all = upper + lower + digits + symbols;
        const nextByte = makeByteSource();
        const picked = [
            upper[nextUnbiased(nextByte, upper.length)],
            lower[nextUnbiased(nextByte, lower.length)],
            digits[nextUnbiased(nextByte, digits.length)],
            symbols[nextUnbiased(nextByte, symbols.length)],
        ];
        while (picked.length < len)
            picked.push(all[nextUnbiased(nextByte, all.length)]);
        for (let i = picked.length - 1; i > 0; i--) {
            const j = nextUnbiased(nextByte, i + 1);
            const tmp = picked[i];
            picked[i] = picked[j];
            picked[j] = tmp;
        }
        const out = picked.join("");
        return { answer: out, copyValue: out, sensitive: true, detail: quickFmt(tr, "Generated %1-character password (Return to copy)", len), category: "Conversion", icon: "org.kde.kwalletmanager" };
    }

    // Quick RFC 4122 UUID v4 generator
    if (low === "uuid" || low === "guid") {
        const nextByte = makeByteSource();
        const bytes = [];
        for (let i = 0; i < 16; i++) bytes.push(nextByte());
        bytes[6] = (bytes[6] & 0x0f) | 0x40;
        bytes[8] = (bytes[8] & 0x3f) | 0x80;
        const hex = bytes.map(b => b.toString(16).padStart(2, "0")).join("");
        const out = `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20, 32)}`;
        return { answer: out, copyValue: out, detail: quickTr(tr, "Generated UUID v4 (Return to copy)"), category: "Conversion", icon: "accessories-calculator" };
    }

    // Quick text utilities: wc, upper, lower, title, slug, camel, snake, reverse
    const wcM = s.match(/^(?:wc|count|word\s*count)\s+(.+)$/i);
    if (wcM) {
        const payload = wcM[1];
        const words = payload.trim() ? payload.trim().split(/\s+/).length : 0;
        const chars = payload.length;
        const wPart = quickFmt(tr, words === 1 ? "%1 word" : "%1 words", words);
        const cPart = quickFmt(tr, chars === 1 ? "%1 char" : "%1 chars", chars);
        const ans = `${wPart} · ${cPart}`;
        return { answer: ans, copyValue: String(words), detail: quickTr(tr, "Word & character count (Return to copy word count)"), category: "Text", icon: "accessories-text-editor" };
    }
    const textOpM = s.match(/^(upper(?:case)?|lower(?:case)?|title(?:case)?|slug(?:ify)?|camel(?:case)?|snake(?:case)?|reverse)\s+(.+)$/i);
    if (textOpM) {
        const op = textOpM[1].toLowerCase();
        const payload = textOpM[2];
        let out = "";
        let label = "";
        if (op.startsWith("upper")) {
            out = payload.toUpperCase();
            label = quickTr(tr, "Uppercase");
        } else if (op.startsWith("lower")) {
            out = payload.toLowerCase();
            label = quickTr(tr, "Lowercase");
        } else if (op.startsWith("title")) {
            out = payload.toLowerCase().replace(/(^|[\s\-_/])(\S)/g, (_, pre, ch) => pre + ch.toUpperCase());
            label = quickTr(tr, "Title Case");
        } else if (op.startsWith("slug")) {
            out = payload.normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
            label = quickTr(tr, "URL Slug");
        } else if (op.startsWith("camel")) {
            const parts = payload.trim().split(/[^a-zA-Z0-9]+/).filter(Boolean);
            out = parts.map((w, idx) => idx === 0 ? w.toLowerCase() : (w[0].toUpperCase() + w.slice(1).toLowerCase())).join("");
            label = "camelCase";
        } else if (op.startsWith("snake")) {
            const parts = payload.replace(/([a-z0-9])([A-Z])/g, "$1 $2").trim().split(/[^a-zA-Z0-9]+/).filter(Boolean);
            out = parts.map(w => w.toLowerCase()).join("_");
            label = "snake_case";
        } else {
            out = Array.from(payload).reverse().join("");
            label = quickTr(tr, "Reversed");
        }
        if (out !== "")
            return { answer: out, copyValue: out, detail: quickFmt(tr, "%1 (Return to copy)", label), category: "Text", icon: "accessories-text-editor" };
    }

    // CSS & typography conversions: "24px to rem", "1.5rem to px", "16pt to px", "32px to pt"
    const cssM = low.match(/^(-?\d+(?:\.\d+)?)\s*(px|rem|em|pt)\s+(?:to|in|as)\s+(px|rem|em|pt)$/);
    if (cssM) {
        const val = parseFloat(cssM[1]);
        const fromU = cssM[2];
        const toU = cssM[3];
        if (Number.isFinite(val) && fromU !== toU) {
            const toPx = (v, u) => u === "px" ? v : (u === "pt" ? v * (96 / 72) : v * 16);
            const fromPx = (p, u) => u === "px" ? p : (u === "pt" ? p * (72 / 96) : p / 16);
            const px = toPx(val, fromU);
            const outVal = fromPx(px, toU);
            const fmtVal = String(Number(outVal.toFixed(4)));
            const ans = `${fmtVal}${toU}`;
            return {
                answer: ans,
                copyValue: ans,
                detail: quickFmt(tr, "%1 = %2 (16px root · 72pt = 96px)", `${cssM[1]}${fromU}`, ans),
                category: "Conversion",
                icon: "accessories-calculator",
            };
        }
    }

    // Display PPI & Retina density calculator: "ppi 3840x2160 27" / "dpi 2560x1600 13.3"
    const ppiM = low.match(/^(?:ppi|dpi)\s+(\d{3,5})\s*[x×]\s*(\d{3,5})\s+(?:at\s+|on\s+)?(\d+(?:\.\d+)?)\s*(?:in|inch|inches|")?$/);
    if (ppiM) {
        const w = parseInt(ppiM[1], 10);
        const h = parseInt(ppiM[2], 10);
        const diag = parseFloat(ppiM[3]);
        if (w > 0 && h > 0 && diag > 0) {
            const ppi = Math.sqrt(w * w + h * h) / diag;
            const mp = (w * h) / 1e6;
            const ans = `${ppi.toFixed(1)} PPI`;
            return {
                answer: ans,
                copyValue: ppi.toFixed(1),
                detail: quickFmt(tr, "%1×%2 on %3\" (%4 MP · 2× logical %5×%6)", w, h, diag, mp.toFixed(2), Math.round(w / 2), Math.round(h / 2)),
                category: "Conversion",
                icon: "video-display",
            };
        }
    }

    // MIME type quick lookup: "mime pdf", "mime .webp", "mime json"
    const mimeM = low.match(/^mime\s+\.?([a-z0-9]{1,8})$/);
    if (mimeM) {
        const ext = mimeM[1];
        const mimes = nullMap({
            pdf: "application/pdf", json: "application/json", xml: "application/xml",
            zip: "application/zip", gz: "application/gzip", tar: "application/x-tar",
            wasm: "application/wasm", js: "text/javascript", mjs: "text/javascript",
            ts: "text/typescript", html: "text/html", css: "text/css", csv: "text/csv",
            txt: "text/plain", md: "text/markdown", ics: "text/calendar", vcf: "text/vcard",
            png: "image/png", jpg: "image/jpeg", jpeg: "image/jpeg", gif: "image/gif",
            webp: "image/webp", avif: "image/avif", heic: "image/heic", svg: "image/svg+xml",
            ico: "image/x-icon", tiff: "image/tiff",
            mp3: "audio/mpeg", flac: "audio/flac", wav: "audio/wav", ogg: "audio/ogg",
            m4a: "audio/mp4", aac: "audio/aac", opus: "audio/opus",
            mp4: "video/mp4", webm: "video/webm", mov: "video/quicktime", mkv: "video/x-matroska",
            woff2: "font/woff2", ttf: "font/ttf", otf: "font/otf",
        });
        const hit = mimes[ext];
        if (hit) {
            return {
                answer: hit,
                copyValue: hit,
                detail: quickFmt(tr, "MIME type for .%1 (Return to copy)", ext),
                category: "Reference",
                icon: "text-plain",
            };
        }
    }

    // WCAG 2.1 color contrast ratio: "contrast #ffffff #007aff" / "wcag #1d1d1f #f5f5f7"
    const contrastM = low.match(/^(?:contrast|wcag)\s+#?([0-9a-f]{3}|[0-9a-f]{6})\s+(?:on|vs|and|against)?\s*#?([0-9a-f]{3}|[0-9a-f]{6})$/);
    if (contrastM) {
        const parseHex = (h) => {
            const full = h.length === 3 ? h[0] + h[0] + h[1] + h[1] + h[2] + h[2] : h;
            return [parseInt(full.slice(0, 2), 16), parseInt(full.slice(2, 4), 16), parseInt(full.slice(4, 6), 16)];
        };
        const lum = (rgb) => {
            const lin = rgb.map((c) => {
                const v = c / 255;
                return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
            });
            return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
        };
        const l1 = lum(parseHex(contrastM[1]));
        const l2 = lum(parseHex(contrastM[2]));
        const ratio = (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
        const grade = quickTr(tr, ratio >= 7 ? "AAA Normal & Large"
            : ratio >= 4.5 ? "AA Normal · AAA Large"
            : ratio >= 3 ? "AA Large Only"
            : "Fail WCAG AA");
        const ans = `${ratio.toFixed(2)}:1`;
        return {
            answer: ans,
            copyValue: ans,
            detail: quickFmt(tr, "%1 (#%2 vs #%3)", grade, contrastM[1].toUpperCase(), contrastM[2].toUpperCase()),
            category: "Color",
            icon: "org.kde.krita",
            swatch: `#${contrastM[1].length === 3 ? contrastM[1][0] + contrastM[1][0] + contrastM[1][1] + contrastM[1][1] + contrastM[1][2] + contrastM[1][2] : contrastM[1]}`,
        };
    }

    // Pure-JS FIPS 180-4 SHA-256 digest: "sha256 hello world"
    const shaM = s.match(/^sha-?256\s+(.+)$/i);
    if (shaM) {
        const msg = shaM[1];
        const utf8 = [];
        for (let i = 0; i < msg.length; i++) {
            let cp = msg.charCodeAt(i);
            if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < msg.length) {
                const lo = msg.charCodeAt(++i);
                cp = 0x10000 + ((cp - 0xD800) << 10) + (lo - 0xDC00);
            }
            if (cp < 0x80) utf8.push(cp);
            else if (cp < 0x800) utf8.push(0xC0 | (cp >> 6), 0x80 | (cp & 0x3F));
            else if (cp < 0x10000) utf8.push(0xE0 | (cp >> 12), 0x80 | ((cp >> 6) & 0x3F), 0x80 | (cp & 0x3F));
            else utf8.push(0xF0 | (cp >> 18), 0x80 | ((cp >> 12) & 0x3F), 0x80 | ((cp >> 6) & 0x3F), 0x80 | (cp & 0x3F));
        }
        const bitLen = utf8.length * 8;
        utf8.push(0x80);
        while ((utf8.length % 64) !== 56) utf8.push(0);
        const hi = Math.floor(bitLen / 0x100000000);
        const lo = bitLen >>> 0;
        utf8.push((hi >>> 24) & 0xFF, (hi >>> 16) & 0xFF, (hi >>> 8) & 0xFF, hi & 0xFF,
                  (lo >>> 24) & 0xFF, (lo >>> 16) & 0xFF, (lo >>> 8) & 0xFF, lo & 0xFF);
        const K = [
            0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
            0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
            0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
            0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
            0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
            0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
            0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
            0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
        ];
        let h0 = 0x6a09e667, h1 = 0xbb67ae85, h2 = 0x3c6ef372, h3 = 0xa54ff53a;
        let h4 = 0x510e527f, h5 = 0x9b05688c, h6 = 0x1f83d9ab, h7 = 0x5be0cd19;
        const W = new Array(64);
        const rotr = (v, n) => (v >>> n) | (v << (32 - n));
        for (let off = 0; off < utf8.length; off += 64) {
            for (let i = 0; i < 16; i++) {
                W[i] = ((utf8[off + i * 4] << 24) | (utf8[off + i * 4 + 1] << 16) | (utf8[off + i * 4 + 2] << 8) | utf8[off + i * 4 + 3]) >>> 0;
            }
            for (let i = 16; i < 64; i++) {
                const s0 = (rotr(W[i - 15], 7) ^ rotr(W[i - 15], 18) ^ (W[i - 15] >>> 3)) >>> 0;
                const s1 = (rotr(W[i - 2], 17) ^ rotr(W[i - 2], 19) ^ (W[i - 2] >>> 10)) >>> 0;
                W[i] = (W[i - 16] + s0 + W[i - 7] + s1) >>> 0;
            }
            let a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
            for (let i = 0; i < 64; i++) {
                const S1 = (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) >>> 0;
                const ch = ((e & f) ^ ((~e) & g)) >>> 0;
                const temp1 = (h + S1 + ch + K[i] + W[i]) >>> 0;
                const S0 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) >>> 0;
                const maj = ((a & b) ^ (a & c) ^ (b & c)) >>> 0;
                const temp2 = (S0 + maj) >>> 0;
                h = g; g = f; f = e; e = (d + temp1) >>> 0;
                d = c; c = b; b = a; a = (temp1 + temp2) >>> 0;
            }
            h0 = (h0 + a) >>> 0; h1 = (h1 + b) >>> 0; h2 = (h2 + c) >>> 0; h3 = (h3 + d) >>> 0;
            h4 = (h4 + e) >>> 0; h5 = (h5 + f) >>> 0; h6 = (h6 + g) >>> 0; h7 = (h7 + h) >>> 0;
        }
        const hex32 = (n) => n.toString(16).padStart(8, "0");
        const digest = hex32(h0) + hex32(h1) + hex32(h2) + hex32(h3) + hex32(h4) + hex32(h5) + hex32(h6) + hex32(h7);
        return {
            answer: digest.slice(0, 16) + "…",
            copyValue: digest,
            detail: quickFmt(tr, "SHA-256 (%1… · Return to copy full 64 hex)", digest.slice(0, 32)),
            category: "Conversion",
            icon: "org.kde.kwalletmanager",
        };
    }

    // Offline JWT payload inspector: "jwt eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig"
    const jwtM = s.match(/^jwt\s+([A-Za-z0-9_-]+\.[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]*)?)$/i);
    if (jwtM) {
        try {
            const parts = jwtM[1].split(".");
            const b64 = parts[1].replace(/-/g, "+").replace(/_/g, "/");
            const pad = b64 + "===".slice((b64.length + 3) % 4);
            const alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
            const bytes = [];
            for (let i = 0; i < pad.length; i += 4) {
                const c0 = alpha.indexOf(pad[i]);
                const c1 = alpha.indexOf(pad[i + 1]);
                const c2 = pad[i + 2] === "=" ? -1 : alpha.indexOf(pad[i + 2]);
                const c3 = pad[i + 3] === "=" ? -1 : alpha.indexOf(pad[i + 3]);
                if (c0 < 0 || c1 < 0) break;
                bytes.push((c0 << 2) | (c1 >> 4));
                if (c2 >= 0) bytes.push(((c1 & 15) << 4) | (c2 >> 2));
                if (c3 >= 0) bytes.push(((c2 & 3) << 6) | c3);
            }
            const jsonText = decodeURIComponent(bytes.map((b) => "%" + b.toString(16).padStart(2, "0")).join(""));
            const payload = JSON.parse(jsonText);
            if (payload && typeof payload === "object") {
                const bits = [];
                if (payload.sub !== undefined) bits.push(`sub=${payload.sub}`);
                if (payload.iss !== undefined) bits.push(`iss=${payload.iss}`);
                if (typeof payload.exp === "number" && Number.isFinite(payload.exp)) {
                    const expMs = payload.exp * 1000;
                    const expDate = new Date(expMs);
                    if (Number.isFinite(expDate.getTime())) {
                        const diffSec = Math.round((expMs - now.getTime()) / 1000);
                        bits.push(diffSec < 0 ? quickTr(tr, "expired") : `exp ${expDate.toISOString().slice(0, 10)}`);
                    }
                }
                const summary = bits.length > 0 ? bits.join(" · ") : quickFmt(tr, "%1 claims", Object.keys(payload).length);
                return {
                    answer: summary,
                    copyValue: JSON.stringify(payload, null, 2),
                    detail: quickTr(tr, "JWT payload decoded offline (Return to copy JSON)"),
                    category: "Reference",
                    icon: "org.kde.kwalletmanager",
                };
            }
        } catch (e) {}
    }

    // Compound interest / savings quick calculator: "compound $10000 at 7% for 10 years"
    const compM = low.match(/^compound\s+(\$|€|£)?\s*(\d+(?:\.\d+)?)\s+(?:at\s+)?(\d+(?:\.\d+)?)\s*%\s+(?:for\s+)?(\d+(?:\.\d+)?)\s*(?:y|yr|yrs|year|years)$/);
    if (compM) {
        const cur = compM[1] || "";
        const principal = parseFloat(compM[2]);
        const rate = parseFloat(compM[3]) / 100;
        const years = parseFloat(compM[4]);
        if (principal > 0 && rate >= 0 && years > 0 && years <= 200) {
            const total = principal * Math.pow(1 + rate, years);
            const gain = total - principal;
            if (Number.isFinite(total) && Number.isFinite(gain)) {
                const fmtVal = (n) => cur ? `${cur}${n.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}` : formatNum(n);
                const ans = fmtVal(total);
                return {
                    answer: ans,
                    copyValue: ans,
                    detail: quickFmt(tr, "+%1 interest (%2% compounded annually for %3y)", fmtVal(gain), compM[3], compM[4]),
                    category: "Calculator",
                    icon: "accessories-calculator",
                };
            }
        }
    }

    // Mortgage / loan amortized monthly payment:
    // "mortgage $400000 at 6.5% for 30 years", "loan 25000 at 5% for 5y"
    const loanM = low.match(/^(?:mortgage|loan)\s+(\$|€|£)?\s*(\d+(?:,\d{3})*(?:\.\d+)?)(k)?\s+(?:at\s+)?(\d+(?:\.\d+)?)\s*%\s+(?:for\s+)?(\d+(?:\.\d+)?)\s*(?:y|yr|yrs|year|years)$/);
    if (loanM) {
        const cur = loanM[1] || "$";
        const principal = parseFloat(loanM[2].replace(/,/g, "")) * (loanM[3] ? 1000 : 1);
        const annualRate = parseFloat(loanM[4]) / 100;
        const years = parseFloat(loanM[5]);
        const months = Math.round(years * 12);
        if (principal > 0 && annualRate >= 0 && months > 0 && months <= 1200) {
            const r = annualRate / 12;
            const factor = r === 0 ? 1 : Math.pow(1 + r, months);
            const monthly = r === 0
                ? principal / months
                : (Number.isFinite(factor) && factor > 1 ? principal * (r * factor) / (factor - 1) : NaN);
            const totalPaid = monthly * months;
            const totalInterest = totalPaid - principal;
            if (Number.isFinite(monthly) && Number.isFinite(totalPaid) && Number.isFinite(totalInterest)) {
                const fmtCur = (n) => `${cur}${n.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
                return {
                    answer: quickFmt(tr, "%1/mo", fmtCur(monthly)),
                    copyValue: monthly.toFixed(2),
                    detail: quickFmt(tr, "Total %1 · %2 interest (%3% · %4 mo)", fmtCur(totalPaid), fmtCur(totalInterest), loanM[4], months),
                    category: "Calculator",
                    icon: "accessories-calculator",
                };
            }
        }
    }

    // Proportional resolution scaling:
    // "scale 1920x1080 to width 1280", "scale 3840x2160 to height 1080"
    const scaleM = low.match(/^scale\s+(\d+)\s*[x×]\s*(\d+)\s+(?:to\s+)?(w|width|h|height)\s+(\d+)$/);
    if (scaleM) {
        const w = parseInt(scaleM[1], 10);
        const h = parseInt(scaleM[2], 10);
        const byWidth = scaleM[3].startsWith("w");
        const target = parseInt(scaleM[4], 10);
        if (w > 0 && h > 0 && target > 0) {
            const factor = byWidth ? (target / w) : (target / h);
            const outW = byWidth ? target : Math.round(w * factor);
            const outH = byWidth ? Math.round(h * factor) : target;
            const pct = (factor * 100).toFixed(1).replace(/\.0$/, "");
            return {
                answer: `${outW}×${outH}`,
                copyValue: `${outW}x${outH}`,
                detail: quickFmt(tr, "%1% scale of %2×%3 (aspect preserved)", pct, w, h),
                category: "Conversion",
                icon: "video-display",
            };
        }
    }

    // Annual salary <-> hourly wage converter (2080 work hours/year):
    // "$120k salary to hourly", "120000/yr to hourly", "$50/hr to yearly"
    const salToHrM = low.match(/^(\$|€|£)?\s*(\d+(?:,\d{3})*(?:\.\d+)?)(k)?\s*(?:\/?\s*(?:yr|year|annual|salary))\s+(?:to|in)\s+(?:hr|hour|hourly)$/);
    if (salToHrM) {
        const cur = salToHrM[1] || "$";
        const annual = parseFloat(salToHrM[2].replace(/,/g, "")) * (salToHrM[3] ? 1000 : 1);
        if (annual > 0) {
            const hourly = annual / 2080;
            const monthly = annual / 12;
            const fmtCur = (n) => `${cur}${n.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
            return {
                answer: quickFmt(tr, "%1/hr", fmtCur(hourly)),
                copyValue: hourly.toFixed(2),
                detail: quickFmt(tr, "%1/mo · based on 40 hr/wk (2,080 hr/yr)", fmtCur(monthly)),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }
    const hrToSalM = low.match(/^(\$|€|£)?\s*(\d+(?:\.\d+)?)\s*(?:\/?\s*(?:hr|hour|hourly))\s+(?:to|in)\s+(?:yr|year|yearly|annual|salary)$/);
    if (hrToSalM) {
        const cur = hrToSalM[1] || "$";
        const hourly = parseFloat(hrToSalM[2]);
        if (hourly > 0) {
            const annual = hourly * 2080;
            const monthly = annual / 12;
            const fmtCur = (n) => `${cur}${n.toLocaleString("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
            return {
                answer: quickFmt(tr, "%1/yr", fmtCur(annual)),
                copyValue: annual.toFixed(2),
                detail: quickFmt(tr, "%1/mo · based on 40 hr/wk (2,080 hr/yr)", fmtCur(monthly)),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }

    // Coin flip, dice roller ("roll 2d6", "roll d20+3"), and random integer ("random 1-100"):
    if (low === "flip coin" || low === "flip a coin" || low === "coin flip" || low === "toss coin") {
        const side = quickTr(tr, Math.random() < 0.5 ? "Heads" : "Tails");
        return {
            answer: side,
            copyValue: side,
            detail: quickTr(tr, "Fair 50/50 coin toss"),
            category: "Utility",
            icon: "accessories-calculator",
        };
    }
    const diceM = low.match(/^roll\s+(\d{1,2})?d(\d{1,4})(?:\s*([+-])\s*(\d{1,4}))?$/);
    if (diceM) {
        const count = diceM[1] ? parseInt(diceM[1], 10) : 1;
        const sides = parseInt(diceM[2], 10);
        const mod = diceM[4] ? (diceM[3] === "-" ? -parseInt(diceM[4], 10) : parseInt(diceM[4], 10)) : 0;
        if (count >= 1 && count <= 20 && sides >= 2 && sides <= 1000) {
            const rolls = [];
            let sum = mod;
            for (let i = 0; i < count; i++) {
                const v = 1 + Math.floor(Math.random() * sides);
                rolls.push(v);
                sum += v;
            }
            const modStr = mod !== 0 ? (mod > 0 ? ` + ${mod}` : ` − ${Math.abs(mod)}`) : "";
            return {
                answer: String(sum),
                copyValue: String(sum),
                detail: `${count}d${sides}${modStr} → [${rolls.join(", ")}]`,
                category: "Utility",
                icon: "accessories-calculator",
            };
        }
    }
    const randM = low.match(/^(?:random|rand)\s+(-?\d+)\s*(?:to|-|\.\.)\s*(-?\d+)$/);
    if (randM) {
        const lo = parseInt(randM[1], 10);
        const hi = parseInt(randM[2], 10);
        if (Number.isFinite(lo) && Number.isFinite(hi) && hi > lo && (hi - lo) <= 1000000000) {
            const v = lo + Math.floor(Math.random() * (hi - lo + 1));
            return {
                answer: String(v),
                copyValue: String(v),
                detail: quickFmt(tr, "Random integer in [%1, %2]", lo, hi),
                category: "Utility",
                icon: "accessories-calculator",
            };
        }
    }

    // Body Mass Index (BMI) calculator: "bmi 70kg 175cm", "bmi 160lb 5'10\"", "bmi 160 lbs 70 in"
    const bmiM = low.match(/^bmi\s+(\d+(?:\.\d+)?)\s*(kg|kgs|kilograms?|lb|lbs|pounds?)\s+(?:(\d+)\s*'\s*(\d+(?:\.\d+)?)\s*"?|(\d+(?:\.\d+)?)\s*(cm|m|in|inch|inches))$/);
    if (bmiM) {
        const wRaw = parseFloat(bmiM[1]);
        const wUnit = bmiM[2];
        const kg = wUnit.startsWith("kg") || wUnit.startsWith("kilogram") ? wRaw : wRaw * 0.45359237;
        let meters = 0;
        if (bmiM[3] !== undefined) {
            const ft = parseInt(bmiM[3], 10);
            const inch = parseFloat(bmiM[4]);
            meters = (ft * 12 + inch) * 0.0254;
        } else {
            const hRaw = parseFloat(bmiM[5]);
            const hUnit = bmiM[6];
            meters = hUnit === "cm" ? hRaw / 100 : hUnit === "m" ? hRaw : hRaw * 0.0254;
        }
        if (kg > 0 && meters > 0.3 && meters < 3.0) {
            const bmi = kg / (meters * meters);
            const cat = quickTr(tr, bmi < 18.5 ? "Underweight"
                : bmi < 25 ? "Normal weight"
                : bmi < 30 ? "Overweight"
                : "Obese");
            const ans = bmi.toFixed(1);
            return {
                answer: `${ans} (${cat})`,
                copyValue: ans,
                detail: quickFmt(tr, "BMI · %1 kg, %2 cm", kg.toFixed(1), (meters * 100).toFixed(0)),
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }

    // Running / Cycling Pace calculator: "pace 5km in 25m", "pace 10k in 48:30", "pace 26.2 mi in 3h 30m"
    const paceM = low.match(/^pace\s+(\d+(?:\.\d+)?)\s*(k|km|kilometers?|mi|mile|miles)\s+(?:in|for)\s+(.+)$/);
    if (paceM) {
        const distVal = parseFloat(paceM[1]);
        const distUnit = paceM[2];
        const timeStr = paceM[3].trim();
        let totalSec = 0;
        const colonM = timeStr.match(/^(\d+):(\d{1,2})(?::(\d{1,2}))?$/);
        if (colonM) {
            if (colonM[3] !== undefined) {
                totalSec = parseInt(colonM[1], 10) * 3600 + parseInt(colonM[2], 10) * 60 + parseInt(colonM[3], 10);
            } else {
                totalSec = parseInt(colonM[1], 10) * 60 + parseInt(colonM[2], 10);
            }
        } else {
            const hM = timeStr.match(/(\d+(?:\.\d+)?)\s*(?:h|hr|hrs|hour|hours)/);
            const mM = timeStr.match(/(\d+(?:\.\d+)?)\s*(?:m|min|mins|minute|minutes)/);
            const sM = timeStr.match(/(\d+(?:\.\d+)?)\s*(?:s|sec|secs|second|seconds)/);
            if (hM || mM || sM) {
                totalSec = (hM ? parseFloat(hM[1]) * 3600 : 0)
                    + (mM ? parseFloat(mM[1]) * 60 : 0)
                    + (sM ? parseFloat(sM[1]) : 0);
            }
        }
        const km = distUnit.startsWith("m") ? distVal * 1.609344 : distVal;
        if (km > 0 && totalSec > 0) {
            const secPerKm = totalSec / km;
            const secPerMi = secPerKm * 1.609344;
            const kmh = km / (totalSec / 3600);
            const mph = kmh / 1.609344;
            const fmtPace = (sp) => {
                const m = Math.floor(sp / 60);
                const sec = Math.round(sp % 60);
                return sec === 60 ? `${m + 1}:00` : `${m}:${String(sec).padStart(2, "0")}`;
            };
            const ans = `${fmtPace(secPerKm)} /km`;
            return {
                answer: ans,
                copyValue: ans,
                detail: `${fmtPace(secPerMi)} /mi · ${kmh.toFixed(1)} km/h (${mph.toFixed(1)} mph)`,
                category: "Calculator",
                icon: "accessories-calculator",
            };
        }
    }

    // SemVer comparison: "semver 2.1.0 vs 2.1.10", "compare 1.10.0 vs 1.2.9"
    const semM = s.match(/^(?:semver|version|compare)\s+v?(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)\s+(?:vs|to|and)\s+v?(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)$/i);
    if (semM) {
        const parseSem = (v) => {
            const dash = v.indexOf("-");
            const core = (dash >= 0 ? v.slice(0, dash) : v).split(".").map((n) => parseInt(n, 10));
            const pre = dash >= 0 ? v.slice(dash + 1) : "";
            return { core, pre };
        };
        const a = parseSem(semM[1]);
        const b = parseSem(semM[2]);
        let cmp = 0;
        for (let i = 0; i < 3 && cmp === 0; i++) {
            if (a.core[i] !== b.core[i]) cmp = a.core[i] < b.core[i] ? -1 : 1;
        }
        if (cmp === 0 && a.pre !== b.pre) {
            if (!a.pre) cmp = 1;
            else if (!b.pre) cmp = -1;
            else cmp = a.pre < b.pre ? -1 : 1;
        }
        const sym = cmp < 0 ? "<" : cmp > 0 ? ">" : "=";
        const word = cmp < 0 ? quickFmt(tr, "%1 is newer", semM[2]) : cmp > 0 ? quickFmt(tr, "%1 is newer", semM[1]) : quickTr(tr, "Identical versions");
        const ans = `${semM[1]} ${sym} ${semM[2]}`;
        return {
            answer: ans,
            copyValue: ans,
            detail: quickFmt(tr, "SemVer · %1", word),
            category: "Reference",
            icon: "utilities-terminal",
        };
    }

    // Bidirectional International Morse Code: "morse SOS", "morse ... --- ..."
    const morseM = s.match(/^morse\s+(.+)$/i);
    if (morseM) {
        const TO_MORSE = nullMap({
            A: ".-", B: "-...", C: "-.-.", D: "-..", E: ".", F: "..-.", G: "--.", H: "....",
            I: "..", J: ".---", K: "-.-", L: ".-..", M: "--", N: "-.", O: "---", P: ".--.",
            Q: "--.-", R: ".-.", S: "...", T: "-", U: "..-", V: "...-", W: ".--", X: "-..-",
            Y: "-.--", Z: "--..", "0": "-----", "1": ".----", "2": "..---", "3": "...--",
            "4": "....-", "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----.",
        });
        const FROM_MORSE = Object.create(null);
        for (const k of Object.keys(TO_MORSE)) FROM_MORSE[TO_MORSE[k]] = k;
        const body = morseM[1].trim();
        if (/^[.\-/\s]+$/.test(body) && /[.-]/.test(body)) {
            const decoded = body.split(/\s*\/\s*|\s{3,}/).map((word) =>
                word.trim().split(/\s+/).map((sym) => FROM_MORSE[sym] || "?").join("")
            ).join(" ");
            return {
                answer: decoded,
                copyValue: decoded,
                detail: quickFmt(tr, "Morse decoded (%1)", body),
                category: "Conversion",
                icon: "utilities-terminal",
            };
        }
        const encoded = body.toUpperCase().split(/\s+/).map((word) =>
            word.split("").map((ch) => TO_MORSE[ch] || "").filter(Boolean).join(" ")
        ).filter(Boolean).join(" / ");
        if (encoded) {
            return {
                answer: encoded,
                copyValue: encoded,
                detail: quickFmt(tr, "International Morse for “%1”", body),
                category: "Conversion",
                icon: "utilities-terminal",
            };
        }
    }

    // Direct Roman numeral decoding: "roman MMXXVI" -> 2026
    const romanStrM = s.match(/^roman\s+([IVXLCDM]+)$/i);
    if (romanStrM) {
        const str = romanStrM[1].toUpperCase();
        const vals = nullMap({ I: 1, V: 5, X: 10, L: 50, C: 100, D: 500, M: 1000 });
        let sum = 0;
        for (let i = 0; i < str.length; i++) {
            const cur = vals[str[i]];
            const nxt = i + 1 < str.length ? vals[str[i + 1]] : 0;
            sum += cur < nxt ? -cur : cur;
        }
        if (sum >= 1 && sum <= 3999) {
            return {
                answer: String(sum),
                copyValue: String(sum),
                detail: quickFmt(tr, "Arabic value of Roman %1", str),
                category: "Conversion",
                icon: "accessories-calculator",
            };
        }
    }

    // Unicode / codepoint lookup: "unicode U+2318", "unicode ⌘", "ascii 65"
    const uniHexM = s.match(/^(?:unicode|uni|codepoint)\s+(?:u\+|0x)?([0-9a-f]{2,6})$/i);
    if (uniHexM) {
        const cp = parseInt(uniHexM[1], 16);
        if (cp >= 0x20 && cp <= 0x10FFFF && !(cp >= 0xD800 && cp <= 0xDFFF)) {
            const ch = String.fromCodePoint(cp);
            const hex = "U+" + cp.toString(16).toUpperCase().padStart(4, "0");
            return {
                answer: ch,
                copyValue: ch,
                detail: quickFmt(tr, "%1 · Decimal %2 · HTML &#%3;", hex, cp, cp),
                category: "Reference",
                icon: "accessories-character-map",
            };
        }
    }
    const asciiDecM = low.match(/^ascii\s+(\d{2,3})$/);
    if (asciiDecM) {
        const cp = parseInt(asciiDecM[1], 10);
        if (cp >= 32 && cp <= 126) {
            const ch = String.fromCodePoint(cp);
            const hex = "U+" + cp.toString(16).toUpperCase().padStart(4, "0");
            return {
                answer: ch,
                copyValue: ch,
                detail: `ASCII ${cp} · ${hex} · 0x${cp.toString(16).toUpperCase()}`,
                category: "Reference",
                icon: "accessories-character-map",
            };
        }
    }
    const uniCharM = s.match(/^(?:unicode|uni|codepoint)\s+(.)$/u);
    if (uniCharM) {
        const ch = uniCharM[1];
        const cp = ch.codePointAt(0);
        if (cp !== undefined) {
            const hex = "U+" + cp.toString(16).toUpperCase().padStart(4, "0");
            return {
                answer: `${cp} (${hex})`,
                copyValue: hex,
                detail: quickFmt(tr, "Character “%1” · %2 · HTML &#%3;", ch, `0x${cp.toString(16).toUpperCase()}`, cp),
                category: "Reference",
                icon: "accessories-character-map",
            };
        }
    }

    // IPv4 <-> 32-bit integer / hex: "ip2int 192.168.1.1", "int2ip 3232235777", "int2ip 0xC0A80101"
    const ip2intM = low.match(/^ip2int\s+(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/);
    if (ip2intM) {
        const octs = [1, 2, 3, 4].map((i) => parseInt(ip2intM[i], 10));
        if (octs.every((o) => o >= 0 && o <= 255)) {
            const val = (((octs[0] << 24) | (octs[1] << 16) | (octs[2] << 8) | octs[3]) >>> 0);
            const hex = "0x" + val.toString(16).toUpperCase().padStart(8, "0");
            return {
                answer: String(val),
                copyValue: String(val),
                detail: `IPv4 ${octs.join(".")} · ${hex}`,
                category: "Network",
                icon: "network-server",
            };
        }
    }
    const int2ipM = low.match(/^int2ip\s+(0x[0-9a-f]{1,8}|\d{1,10})$/);
    if (int2ipM) {
        const val = int2ipM[1].startsWith("0x") ? parseInt(int2ipM[1], 16) : parseInt(int2ipM[1], 10);
        if (Number.isFinite(val) && val >= 0 && val <= 0xFFFFFFFF) {
            const ip = `${(val >>> 24) & 255}.${(val >>> 16) & 255}.${(val >>> 8) & 255}.${val & 255}`;
            const hex = "0x" + (val >>> 0).toString(16).toUpperCase().padStart(8, "0");
            return {
                answer: ip,
                copyValue: ip,
                detail: quickFmt(tr, "Decimal %1 · %2", val, hex),
                category: "Network",
                icon: "network-server",
            };
        }
    }

    // Audio / Video bitrate file size estimator: "bitrate 8 Mbps for 10m", "bitrate 320 kbps for 1h"
    const brM = low.match(/^bitrate\s+(\d+(?:\.\d+)?)\s*(kbps|mbps|gbps)\s+(?:for|over)\s+(\d+(?:\.\d+)?)\s*(s|sec|secs|m|min|mins|h|hr|hrs)$/);
    if (brM) {
        const rate = parseFloat(brM[1]);
        const rMult = brM[2] === "gbps" ? 1e9 : brM[2] === "mbps" ? 1e6 : 1e3;
        const dur = parseFloat(brM[3]);
        const dUnit = brM[4];
        const secs = dUnit.startsWith("h") ? dur * 3600 : dUnit.startsWith("m") ? dur * 60 : dur;
        if (rate > 0 && secs > 0) {
            const bytes = (rate * rMult / 8) * secs;
            const fmtSize = (b) => b >= 1e9 ? `${(b / 1e9).toFixed(2).replace(/\.?0+$/, "")} GB`
                : b >= 1e6 ? `${(b / 1e6).toFixed(1).replace(/\.0$/, "")} MB`
                : `${(b / 1e3).toFixed(1).replace(/\.0$/, "")} KB`;
            const ans = fmtSize(bytes);
            return {
                answer: ans,
                copyValue: ans,
                detail: quickFmt(tr, "%1 %2 for %3 %4 (%5 MiB)", brM[1], brM[2].toUpperCase(), brM[3], brM[4], (bytes / (1024 * 1024)).toFixed(1)),
                category: "Conversion",
                icon: "accessories-calculator",
            };
        }
    }

    // RAID usable capacity & fault tolerance: "raid5 4x4TB", "raid10 4x2TB", "raid1 2x4TB"
    const raidM = low.match(/^raid\s*(0|1|5|6|10)\s+(\d+)\s*[x×]\s*(\d+(?:\.\d+)?)\s*(gb|tb)$/);
    if (raidM) {
        const lvl = raidM[1];
        const n = parseInt(raidM[2], 10);
        const cap = parseFloat(raidM[3]);
        const unit = raidM[4].toUpperCase();
        const valid = (lvl === "0" && n >= 2) || (lvl === "1" && n >= 2)
            || (lvl === "5" && n >= 3) || (lvl === "6" && n >= 4)
            || (lvl === "10" && n >= 4 && n % 2 === 0);
        if (valid && cap > 0) {
            const usable = lvl === "0" ? n * cap
                : lvl === "1" ? cap
                : lvl === "5" ? (n - 1) * cap
                : lvl === "6" ? (n - 2) * cap
                : (n / 2) * cap;
            const tol = lvl === "0" ? quickTr(tr, "0 drive fault tolerance")
                : lvl === "1" ? quickFmt(tr, "%1 drive fault tolerance", n - 1)
                : lvl === "5" ? quickTr(tr, "1 drive fault tolerance")
                : lvl === "6" ? quickTr(tr, "2 drives fault tolerance")
                : quickTr(tr, "1 drive per mirror fault tolerance");
            const uStr = `${Number(usable.toFixed(2))} ${unit}`;
            return {
                answer: quickFmt(tr, "%1 usable", uStr),
                copyValue: uStr,
                detail: quickFmt(tr, "RAID %1 (%2×%3 %4 raw = %5 %6) · %7", lvl, n, cap, unit, Number((n * cap).toFixed(2)), unit, tol),
                category: "Storage",
                icon: "drive-harddisk",
            };
        }
    }

    // Ohm's Law & Electrical Power: "12V 2A", "5V 220 ohm", "120V 15A"
    const ohmVaM = low.match(/^(\d+(?:\.\d+)?)\s*v(?:olts?)?\s+(\d+(?:\.\d+)?)\s*(ma|a|amps?)$/);
    if (ohmVaM) {
        const v = parseFloat(ohmVaM[1]);
        const a = ohmVaM[3] === "ma" ? parseFloat(ohmVaM[2]) / 1000 : parseFloat(ohmVaM[2]);
        if (v > 0 && a > 0) {
            const w = v * a;
            const r = v / a;
            const wStr = w >= 1000 ? `${(w / 1000).toFixed(2).replace(/\.?0+$/, "")} kW` : `${Number(w.toFixed(2))} W`;
            const rStr = `${Number(r.toFixed(2))} Ω`;
            return {
                answer: wStr,
                copyValue: wStr,
                detail: quickFmt(tr, "Ohm’s Law: %1 V × %2 A = %3 · Resistance %4", v, a, wStr, rStr),
                category: "Engineering",
                icon: "accessories-calculator",
            };
        }
    }
    const ohmVrM = low.match(/^(\d+(?:\.\d+)?)\s*v(?:olts?)?\s+(\d+(?:\.\d+)?)\s*(?:k?ohm|k?ohms|k?ω)$/);
    if (ohmVrM) {
        const v = parseFloat(ohmVrM[1]);
        const isKilo = /\bk(?:ohm|ohms|ω)$/.test(low);
        const r = parseFloat(ohmVrM[2]) * (isKilo ? 1000 : 1);
        if (v > 0 && r > 0) {
            const a = v / r;
            const w = v * a;
            const aStr = a < 1 ? `${Number((a * 1000).toFixed(2))} mA` : `${Number(a.toFixed(3))} A`;
            const wStr = w < 1 ? `${Number((w * 1000).toFixed(1))} mW` : `${Number(w.toFixed(2))} W`;
            return {
                answer: aStr,
                copyValue: aStr,
                detail: quickFmt(tr, "Ohm’s Law: %1 V / %2 Ω = %3 · Power %4", v, r, aStr, wStr),
                category: "Engineering",
                icon: "accessories-calculator",
            };
        }
    }

    // POSIX Unix Signal reference: "sig 9", "signal SIGTERM", "sig 11"
    const sigM = s.match(/^(?:sig|signal)\s+(?:sig)?([a-z0-9]+)$/i);
    if (sigM) {
        const sigTable = [
            [1, "SIGHUP", "Hangup / reload configuration"],
            [2, "SIGINT", "Interrupt from keyboard (Ctrl+C)"],
            [3, "SIGQUIT", "Quit from keyboard with core dump"],
            [4, "SIGILL", "Illegal instruction"],
            [5, "SIGTRAP", "Trace / breakpoint trap"],
            [6, "SIGABRT", "Abort signal from abort(3)"],
            [7, "SIGBUS", "Bus error (bad memory access)"],
            [8, "SIGFPE", "Floating-point arithmetic exception"],
            [9, "SIGKILL", "Kill immediately (cannot be caught)"],
            [10, "SIGUSR1", "User-defined signal 1"],
            [11, "SIGSEGV", "Invalid memory reference (segfault)"],
            [12, "SIGUSR2", "User-defined signal 2"],
            [13, "SIGPIPE", "Broken pipe (write with no readers)"],
            [14, "SIGALRM", "Timer signal from alarm(2)"],
            [15, "SIGTERM", "Graceful termination request"],
            [17, "SIGCHLD", "Child process stopped or terminated"],
            [18, "SIGCONT", "Continue stopped process"],
            [19, "SIGSTOP", "Stop process (cannot be caught)"],
            [20, "SIGTSTP", "Stop typed at terminal (Ctrl+Z)"],
            [28, "SIGWINCH", "Window resize signal"],
        ];
        const tok = sigM[1].toUpperCase();
        const num = /^\d+$/.test(tok) ? parseInt(tok, 10) : -1;
        const found = sigTable.find((row) => (num >= 0 ? row[0] === num : (row[1] === tok || row[1] === "SIG" + tok)));
        if (found) {
            return {
                answer: `${found[1]} (${found[0]})`,
                copyValue: String(found[1]),
                detail: String(found[2]),
                category: "Developer",
                icon: "utilities-terminal",
            };
        }
    }

    // POSIX errno reference: "errno 2", "errno EACCES", "errno 28"
    const errM = s.match(/^errno\s+([a-z0-9]+)$/i);
    if (errM) {
        const errTable = [
            [1, "EPERM", "Operation not permitted"],
            [2, "ENOENT", "No such file or directory"],
            [3, "ESRCH", "No such process"],
            [4, "EINTR", "Interrupted system call"],
            [5, "EIO", "Input/output error"],
            [9, "EBADF", "Bad file descriptor"],
            [11, "EAGAIN", "Resource temporarily unavailable (EWOULDBLOCK)"],
            [12, "ENOMEM", "Cannot allocate memory"],
            [13, "EACCES", "Permission denied"],
            [14, "EFAULT", "Bad address"],
            [16, "EBUSY", "Device or resource busy"],
            [17, "EEXIST", "File exists"],
            [20, "ENOTDIR", "Not a directory"],
            [21, "EISDIR", "Is a directory"],
            [22, "EINVAL", "Invalid argument"],
            [24, "EMFILE", "Too many open files"],
            [28, "ENOSPC", "No space left on device"],
            [30, "EROFS", "Read-only file system"],
            [32, "EPIPE", "Broken pipe"],
            [36, "ENAMETOOLONG", "File name too long"],
            [38, "ENOSYS", "Function not implemented"],
            [39, "ENOTEMPTY", "Directory not empty"],
            [98, "EADDRINUSE", "Address already in use"],
            [104, "ECONNRESET", "Connection reset by peer"],
            [110, "ETIMEDOUT", "Connection timed out"],
            [111, "ECONNREFUSED", "Connection refused"],
            [113, "EHOSTUNREACH", "No route to host"],
        ];
        const tok = errM[1].toUpperCase();
        const num = /^\d+$/.test(tok) ? parseInt(tok, 10) : -1;
        const found = errTable.find((row) => (num >= 0 ? row[0] === num : row[1] === tok));
        if (found) {
            return {
                answer: `${found[1]} (${found[0]})`,
                copyValue: String(found[1]),
                detail: String(found[2]),
                category: "Developer",
                icon: "utilities-terminal",
            };
        }
    }

    // ISO week number of a specific date: "week of 2026-12-25", "iso week 2027-01-04"
    const isoWkDateM = low.match(/^(?:iso\s+week|week\s+of|week\s+number\s+(?:of|for))\s+(\d{4})-(\d{2})-(\d{2})$/);
    if (isoWkDateM) {
        const y = parseInt(isoWkDateM[1], 10);
        const mo = parseInt(isoWkDateM[2], 10);
        const da = parseInt(isoWkDateM[3], 10);
        const dt = new Date(Date.UTC(y, mo - 1, da));
        if (dt.getUTCFullYear() === y && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === da) {
            const tmp = new Date(dt.getTime());
            const dayNum = tmp.getUTCDay() || 7;
            tmp.setUTCDate(tmp.getUTCDate() + 4 - dayNum);
            const yrStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1));
            const weekNo = Math.ceil((((tmp - yrStart) / 86400000) + 1) / 7);
            const isoYear = tmp.getUTCFullYear();
            return {
                answer: quickFmt(tr, "Week %1", weekNo),
                copyValue: `W${String(weekNo).padStart(2, "0")}`,
                detail: `${isoWkDateM[1]}-${isoWkDateM[2]}-${isoWkDateM[3]} · ISO ${isoYear}-W${String(weekNo).padStart(2, "0")}`,
                category: "Date",
                icon: "org.ambrosia.calendar",
            };
        }
    }

    // Unix umask calculator: "umask 022", "umask 0027"
    const umaskM = low.match(/^umask\s+0?([0-7]{3})$/);
    if (umaskM) {
        const mask = parseInt(umaskM[1], 8);
        const dirMode = 0o777 & ~mask;
        const fileMode = 0o666 & ~mask;
        const toSym = (m) => {
            const p = (v) => ((v & 4) ? "r" : "-") + ((v & 2) ? "w" : "-") + ((v & 1) ? "x" : "-");
            return p((m >> 6) & 7) + p((m >> 3) & 7) + p(m & 7);
        };
        const dirOct = dirMode.toString(8).padStart(3, "0");
        const fileOct = fileMode.toString(8).padStart(3, "0");
        return {
            answer: quickFmt(tr, "Files %1 · Dirs %2", fileOct, dirOct),
            copyValue: `0${umaskM[1]}`,
            detail: quickFmt(tr, "umask 0%1 → file -%2 · dir d%3", umaskM[1], toSym(fileMode), toSym(dirMode)),
            category: "Permissions",
            icon: "utilities-terminal",
        };
    }

    // Musical pitch <-> frequency & MIDI note: "note A4", "note C#4", "midi 69", "440 hz to note"
    const noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
    const noteToMidiM = s.match(/^note\s+([A-Ga-g])([#b]?)(-?\d)$/i);
    if (noteToMidiM) {
        const baseMap = nullMap({ C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 });
        let semi = baseMap[noteToMidiM[1].toUpperCase()];
        if (noteToMidiM[2] === "#") semi += 1;
        else if (noteToMidiM[2] === "b") semi -= 1;
        const oct = parseInt(noteToMidiM[3], 10);
        const midi = (oct + 1) * 12 + semi;
        if (midi >= 0 && midi <= 127) {
            const hz = 440 * Math.pow(2, (midi - 69) / 12);
            const canon = `${noteNames[((midi % 12) + 12) % 12]}${Math.floor(midi / 12) - 1}`;
            return {
                answer: `${hz.toFixed(2)} Hz`,
                copyValue: `${hz.toFixed(2)}`,
                detail: `${canon} · MIDI ${midi} (A4 = 440 Hz)`,
                category: "Audio",
                icon: "org.ambrosia.music",
            };
        }
    }
    const midiM = low.match(/^midi\s+(\d{1,3})$/);
    if (midiM) {
        const midi = parseInt(midiM[1], 10);
        if (midi >= 0 && midi <= 127) {
            const hz = 440 * Math.pow(2, (midi - 69) / 12);
            const canon = `${noteNames[midi % 12]}${Math.floor(midi / 12) - 1}`;
            return {
                answer: `${canon} (${hz.toFixed(2)} Hz)`,
                copyValue: canon,
                detail: quickFmt(tr, "MIDI note %1 · A4 = 440 Hz", midi),
                category: "Audio",
                icon: "org.ambrosia.music",
            };
        }
    }
    const hzNoteM = low.match(/^(\d+(?:\.\d+)?)\s*hz\s+(?:to|in)\s+note$/);
    if (hzNoteM) {
        const hz = parseFloat(hzNoteM[1]);
        if (hz > 15 && hz < 20000) {
            const exactMidi = 69 + 12 * (Math.log(hz / 440) / Math.LN2);
            const midi = Math.round(exactMidi);
            const cents = Math.round((exactMidi - midi) * 100);
            const canon = `${noteNames[((midi % 12) + 12) % 12]}${Math.floor(midi / 12) - 1}`;
            const centTxt = cents === 0 ? quickTr(tr, "0¢ (in tune)") : `${cents > 0 ? "+" : ""}${cents}¢`;
            return {
                answer: `${canon} (${centTxt})`,
                copyValue: canon,
                detail: `${hz} Hz · MIDI ${midi}`,
                category: "Audio",
                icon: "org.ambrosia.music",
            };
        }
    }

    // Fuel economy conversion: "30 mpg to l/100km", "7.5 l/100km in mpg"
    const mpgToLM = low.match(/^(\d+(?:\.\d+)?)\s*mpg\s+(?:to|in)\s+l\/100\s*km$/);
    if (mpgToLM) {
        const mpg = parseFloat(mpgToLM[1]);
        if (mpg > 0) {
            const l100 = 235.214583 / mpg;
            const kml = mpg * 0.425143707;
            return {
                answer: `${l100.toFixed(2)} L/100km`,
                copyValue: l100.toFixed(2),
                detail: `${mpg} mpg (US) · ${kml.toFixed(2)} km/L`,
                category: "Conversion",
                icon: "org.ambrosia.calculator",
            };
        }
    }
    const lToMpgM = low.match(/^(\d+(?:\.\d+)?)\s*l\/100\s*km\s+(?:to|in)\s+mpg$/);
    if (lToMpgM) {
        const l100 = parseFloat(lToMpgM[1]);
        if (l100 > 0) {
            const mpg = 235.214583 / l100;
            const kml = 100 / l100;
            return {
                answer: `${mpg.toFixed(2)} mpg`,
                copyValue: mpg.toFixed(2),
                detail: `${l100} L/100km · ${kml.toFixed(2)} km/L`,
                category: "Conversion",
                icon: "org.ambrosia.calculator",
            };
        }
    }

    // Periodic table element lookup: "element 79", "element Au", "element Gold"
    const elemM = s.match(/^(?:element|atom)\s+([a-z0-9]+)$/i);
    if (elemM) {
        const elems = [
            [1, "H", "Hydrogen", "1.008"], [2, "He", "Helium", "4.0026"], [3, "Li", "Lithium", "6.94"],
            [6, "C", "Carbon", "12.011"], [7, "N", "Nitrogen", "14.007"], [8, "O", "Oxygen", "15.999"],
            [9, "F", "Fluorine", "18.998"], [10, "Ne", "Neon", "20.180"], [11, "Na", "Sodium", "22.990"],
            [12, "Mg", "Magnesium", "24.305"], [13, "Al", "Aluminum", "26.982"], [14, "Si", "Silicon", "28.085"],
            [15, "P", "Phosphorus", "30.974"], [16, "S", "Sulfur", "32.06"], [17, "Cl", "Chlorine", "35.45"],
            [18, "Ar", "Argon", "39.948"], [19, "K", "Potassium", "39.098"], [20, "Ca", "Calcium", "40.078"],
            [22, "Ti", "Titanium", "47.867"], [24, "Cr", "Chromium", "51.996"], [26, "Fe", "Iron", "55.845"],
            [28, "Ni", "Nickel", "58.693"], [29, "Cu", "Copper", "63.546"], [30, "Zn", "Zinc", "65.38"],
            [31, "Ga", "Gallium", "69.723"], [32, "Ge", "Germanium", "72.630"], [47, "Ag", "Silver", "107.87"],
            [50, "Sn", "Tin", "118.71"], [53, "I", "Iodine", "126.90"], [74, "W", "Tungsten", "183.84"],
            [78, "Pt", "Platinum", "195.08"], [79, "Au", "Gold", "196.97"], [80, "Hg", "Mercury", "200.59"],
            [82, "Pb", "Lead", "207.2"], [92, "U", "Uranium", "238.03"],
        ];
        const q = elemM[1].toLowerCase();
        const num = /^\d+$/.test(q) ? parseInt(q, 10) : -1;
        const found = elems.find((e) => (num > 0 ? e[0] === num : (e[1].toLowerCase() === q || e[2].toLowerCase() === q)));
        if (found) {
            return {
                answer: `${found[2]} (${found[1]})`,
                copyValue: found[1],
                detail: quickFmt(tr, "Atomic #%1 · Atomic mass %2 u", found[0], found[3]),
                category: "Science",
                icon: "accessories-dictionary",
            };
        }
    }

    // Major world airport IATA lookup: "iata SFO", "airport ICN"
    const iataM = s.match(/^(?:iata|airport)\s+([a-z]{3})$/i);
    if (iataM) {
        const airports = nullMap({
            SFO: ["San Francisco International", "San Francisco, CA, US"],
            SJC: ["San Jose Mineta International", "San Jose, CA, US"],
            LAX: ["Los Angeles International", "Los Angeles, CA, US"],
            SEA: ["Seattle-Tacoma International", "Seattle, WA, US"],
            JFK: ["John F. Kennedy International", "New York, NY, US"],
            EWR: ["Newark Liberty International", "Newark, NJ, US"],
            ORD: ["O'Hare International", "Chicago, IL, US"],
            DFW: ["Dallas/Fort Worth International", "Dallas, TX, US"],
            ATL: ["Hartsfield-Jackson Atlanta", "Atlanta, GA, US"],
            BOS: ["Logan International", "Boston, MA, US"],
            YYZ: ["Toronto Pearson International", "Toronto, CA"],
            YVR: ["Vancouver International", "Vancouver, CA"],
            LHR: ["London Heathrow", "London, UK"],
            CDG: ["Paris Charles de Gaulle", "Paris, FR"],
            FRA: ["Frankfurt Airport", "Frankfurt, DE"],
            AMS: ["Amsterdam Schiphol", "Amsterdam, NL"],
            ZRH: ["Zurich Airport", "Zurich, CH"],
            ICN: ["Incheon International", "Seoul, KR"],
            GMP: ["Gimpo International", "Seoul, KR"],
            HND: ["Tokyo Haneda", "Tokyo, JP"],
            NRT: ["Narita International", "Tokyo, JP"],
            KIX: ["Kansai International", "Osaka, JP"],
            TPE: ["Taiwan Taoyuan International", "Taipei, TW"],
            HKG: ["Hong Kong International", "Hong Kong"],
            SIN: ["Singapore Changi", "Singapore, SG"],
            SYD: ["Sydney Kingsford Smith", "Sydney, AU"],
            DXB: ["Dubai International", "Dubai, AE"],
        });
        const code = iataM[1].toUpperCase();
        const hit = airports[code];
        if (hit) {
            return {
                answer: `${code} — ${hit[0]}`,
                copyValue: `${code} (${hit[0]})`,
                detail: hit[1],
                category: "Travel",
                icon: "org.gnome.Maps",
            };
        }
    }

    // Standard paper dimensions: "paper A4", "paper Letter", "paper B5", "paper Legal"
    const paperM = s.match(/^paper\s+([a-z0-9]+)$/i);
    if (paperM) {
        const papers = nullMap({
            A0: ["A0", 841, 1189], A1: ["A1", 594, 841], A2: ["A2", 420, 594],
            A3: ["A3", 297, 420], A4: ["A4", 210, 297], A5: ["A5", 148, 210], A6: ["A6", 105, 148],
            B4: ["B4 (ISO)", 250, 353], B5: ["B5 (ISO)", 176, 250],
            LETTER: ["US Letter", 215.9, 279.4], LEGAL: ["US Legal", 215.9, 355.6],
            TABLOID: ["US Tabloid", 279.4, 431.8], LEDGER: ["US Ledger", 431.8, 279.4],
            EXECUTIVE: ["US Executive", 184.15, 266.7],
        });
        const hit = papers[paperM[1].toUpperCase()];
        if (hit) {
            const [name, wMm, hMm] = hit;
            const wIn = wMm / 25.4;
            const hIn = hMm / 25.4;
            const wPx = Math.round(wIn * 300);
            const hPx = Math.round(hIn * 300);
            const mmStr = `${Number(wMm.toFixed(1))} × ${Number(hMm.toFixed(1))} mm`;
            return {
                answer: `${name}: ${mmStr}`,
                copyValue: mmStr,
                detail: `${wIn.toFixed(2)} × ${hIn.toFixed(2)} in · ${wPx} × ${hPx} px @ 300 DPI`,
                category: "Reference",
                icon: "org.ambrosia.preview",
            };
        }
    }

    // Country ISO-3166 & international dialing code lookup: "country KR", "country +82", "dial +81"
    const countryM = s.match(/^(?:country|dial|iso)\s+(\+?\d{1,3}|[a-z]{2,3})$/i);
    if (countryM) {
        const countries = [
            ["US", "USA", "+1", "United States", "USD", "Washington, D.C."],
            ["CA", "CAN", "+1", "Canada", "CAD", "Ottawa"],
            ["GB", "GBR", "+44", "United Kingdom", "GBP", "London"],
            ["UK", "GBR", "+44", "United Kingdom", "GBP", "London"],
            ["KR", "KOR", "+82", "South Korea", "KRW", "Seoul"],
            ["JP", "JPN", "+81", "Japan", "JPY", "Tokyo"],
            ["CN", "CHN", "+86", "China", "CNY", "Beijing"],
            ["TW", "TWN", "+886", "Taiwan", "TWD", "Taipei"],
            ["HK", "HKG", "+852", "Hong Kong", "HKD", "Hong Kong"],
            ["SG", "SGP", "+65", "Singapore", "SGD", "Singapore"],
            ["AU", "AUS", "+61", "Australia", "AUD", "Canberra"],
            ["NZ", "NZL", "+64", "New Zealand", "NZD", "Wellington"],
            ["DE", "DEU", "+49", "Germany", "EUR", "Berlin"],
            ["FR", "FRA", "+33", "France", "EUR", "Paris"],
            ["IT", "ITA", "+39", "Italy", "EUR", "Rome"],
            ["ES", "ESP", "+34", "Spain", "EUR", "Madrid"],
            ["NL", "NLD", "+31", "Netherlands", "EUR", "Amsterdam"],
            ["CH", "CHE", "+41", "Switzerland", "CHF", "Bern"],
            ["SE", "SWE", "+46", "Sweden", "SEK", "Stockholm"],
            ["NO", "NOR", "+47", "Norway", "NOK", "Oslo"],
            ["IN", "IND", "+91", "India", "INR", "New Delhi"],
            ["BR", "BRA", "+55", "Brazil", "BRL", "Brasília"],
            ["MX", "MEX", "+52", "Mexico", "MXN", "Mexico City"],
            ["AE", "ARE", "+971", "United Arab Emirates", "AED", "Abu Dhabi"],
        ];
        const q = countryM[1].toUpperCase();
        const dialQ = /^\d+$/.test(q) ? "+" + q : q;
        const hit = countries.find(c => c[0] === q || c[1] === q || c[2] === dialQ);
        if (hit) {
            return {
                answer: `${hit[3]} (${hit[2]})`,
                copyValue: `${hit[3]} (${hit[2]})`,
                detail: quickFmt(tr, "%1 / %2 · %3 · Capital: %4", hit[0], hit[1], hit[4], hit[5]),
                category: "Reference",
                icon: "org.gnome.Maps",
            };
        }
    }

    // Color temperature (Kelvin / CCT) to RGB hex swatch: "kelvin 2700k", "cct 6500"
    const cctM = low.match(/^(?:kelvin|cct|temp\s+color)\s+(\d{3,5})\s*k?$/);
    if (cctM) {
        const k = parseInt(cctM[1], 10);
        if (k >= 1000 && k <= 40000) {
            const t = k / 100;
            const clamp = (v) => Math.max(0, Math.min(255, Math.round(v)));
            const r = t <= 66 ? 255 : clamp(329.698727446 * Math.pow(t - 60, -0.1332047592));
            const g = t <= 66
                ? clamp(99.4708025861 * Math.log(t) - 161.1195681661)
                : clamp(288.1221695283 * Math.pow(t - 60, -0.0755148492));
            const b = t >= 66 ? 255 : (t <= 19 ? 0 : clamp(138.5177312231 * Math.log(t - 10) - 305.0447927307));
            const hex = "#" + [r, g, b].map(v => v.toString(16).padStart(2, "0")).join("");
            const desc = quickTr(tr, k <= 2000 ? "Candlelight"
                : k <= 3000 ? "Warm Incandescent"
                : k <= 4200 ? "Warm White"
                : k <= 5500 ? "Neutral Daylight"
                : k <= 6800 ? "Daylight D65"
                : "Cool Blue Sky");
            return {
                answer: `${hex} · ${desc}`,
                copyValue: hex,
                detail: `${k} K · rgb(${r}, ${g}, ${b})`,
                category: "Color",
                icon: "org.kde.krita",
                swatch: hex,
            };
        }
    }

    // Battery capacity Wh <-> mAh converter: "10000 mah at 3.7v", "70 wh at 11.4v"
    const mahWhM = low.match(/^(\d+(?:\.\d+)?)\s*mah\s+(?:at|@)\s*(\d+(?:\.\d+)?)\s*v$/);
    if (mahWhM) {
        const mah = parseFloat(mahWhM[1]);
        const v = parseFloat(mahWhM[2]);
        if (mah > 0 && v > 0) {
            const wh = (mah * v) / 1000;
            const ans = `${wh.toFixed(2)} Wh`;
            return {
                answer: ans,
                copyValue: ans,
                detail: `${mah} mAh @ ${v} V · ${quickTr(tr, wh <= 100 ? "FAA carry-on OK (≤100 Wh)" : "Exceeds 100 Wh FAA carry-on limit")}`,
                category: "Conversion",
                icon: "org.ambrosia.calculator",
            };
        }
    }
    const whMahM = low.match(/^(\d+(?:\.\d+)?)\s*wh\s+(?:at|@)\s*(\d+(?:\.\d+)?)\s*v$/);
    if (whMahM) {
        const wh = parseFloat(whMahM[1]);
        const v = parseFloat(whMahM[2]);
        if (wh > 0 && v > 0) {
            const mah = Math.round((wh * 1000) / v);
            const ans = `${mah} mAh`;
            return {
                answer: ans,
                copyValue: ans,
                detail: `${wh} Wh @ ${v} V`,
                category: "Conversion",
                icon: "org.ambrosia.calculator",
            };
        }
    }

    // NATO phonetic alphabet spelling: "nato SFO", "phonetic ambrosia"
    const natoM = s.match(/^(?:nato|phonetic)\s+([a-z0-9\- ]{1,24})$/i);
    if (natoM) {
        const table = nullMap({
            A: "Alfa", B: "Bravo", C: "Charlie", D: "Delta", E: "Echo", F: "Foxtrot",
            G: "Golf", H: "Hotel", I: "India", J: "Juliett", K: "Kilo", L: "Lima",
            M: "Mike", N: "November", O: "Oscar", P: "Papa", Q: "Quebec", R: "Romeo",
            S: "Sierra", T: "Tango", U: "Uniform", V: "Victor", W: "Whiskey", X: "X-ray",
            Y: "Yankee", Z: "Zulu",
            0: "Zero", 1: "One", 2: "Two", 3: "Three", 4: "Four",
            5: "Five", 6: "Six", 7: "Seven", 8: "Eight", 9: "Niner",
        });
        const chars = natoM[1].toUpperCase().replace(/[^A-Z0-9]/g, "").split("");
        if (chars.length > 0) {
            const words = chars.map(ch => table[ch]).filter(Boolean);
            const out = words.join(" · ");
            return {
                answer: out,
                copyValue: words.join(" "),
                detail: quickFmt(tr, "NATO phonetic spelling for “%1”", natoM[1].trim()),
                category: "Reference",
                icon: "accessories-dictionary",
            };
        }
    }

    // Audio / RF decibel gain converter: "db 6", "db -3", "gain +10db"
    const dbM = low.match(/^(?:db|gain)\s+([+\-]?\d+(?:\.\d+)?)\s*(?:db)?$/);
    if (dbM) {
        const db = parseFloat(dbM[1]);
        if (Number.isFinite(db) && db >= -120 && db <= 120) {
            const amp = Math.pow(10, db / 20);
            const pwr = Math.pow(10, db / 10);
            const fmt = (v) => v >= 100 ? v.toFixed(1) : v >= 1 ? v.toFixed(3).replace(/\.?0+$/, "") : v.toPrecision(3);
            const sign = db > 0 ? "+" : "";
            const ans = quickFmt(tr, "%1× amplitude · %2× power", fmt(amp), fmt(pwr));
            return {
                answer: ans,
                copyValue: `${fmt(amp)}x`,
                detail: quickFmt(tr, "%1%2 dB gain (voltage/SPL ×%3, power ×%4)", sign, db, fmt(amp), fmt(pwr)),
                category: "Science",
                icon: "org.ambrosia.calculator",
            };
        }
    }

    // File download / transfer time estimator: "download 50 GB at 500 Mbps", "transfer 100 GB at 1 GB/s"
    const dlM = low.match(/^(?:download|transfer|copy)\s+(\d+(?:\.\d+)?)\s*(kb|mb|gb|tb)\s+(?:at|@|over)\s+(\d+(?:\.\d+)?)\s*(kbps|mbps|gbps|kb\/s|mb\/s|gb\/s)$/);
    if (dlM) {
        const sizeVal = parseFloat(dlM[1]);
        const sizeUnit = dlM[2];
        const rateVal = parseFloat(dlM[3]);
        const rateUnit = dlM[4];
        const sizeMult = sizeUnit === "tb" ? 1e12 : sizeUnit === "gb" ? 1e9 : sizeUnit === "mb" ? 1e6 : 1e3;
        const rateBytesPerSec = rateUnit.endsWith("/s")
            ? rateVal * (rateUnit.startsWith("gb") ? 1e9 : rateUnit.startsWith("mb") ? 1e6 : 1e3)
            : (rateVal * (rateUnit === "gbps" ? 1e9 : rateUnit === "mbps" ? 1e6 : 1e3)) / 8;
        if (sizeVal > 0 && rateBytesPerSec > 0) {
            const totalSec = Math.round((sizeVal * sizeMult) / rateBytesPerSec);
            const h = Math.floor(totalSec / 3600);
            const m = Math.floor((totalSec % 3600) / 60);
            const sec = totalSec % 60;
            const chunks = [];
            if (h > 0) chunks.push(`${h}h`);
            if (m > 0 || h > 0) chunks.push(`${m}m`);
            if (h === 0) chunks.push(`${sec}s`);
            const ans = chunks.join(" ") || "< 1s";
            const mbps = ((rateBytesPerSec * 8) / 1e6).toFixed(1).replace(/\.0$/, "");
            const mbs = (rateBytesPerSec / 1e6).toFixed(1).replace(/\.0$/, "");
            return {
                answer: ans,
                copyValue: ans,
                detail: `${dlM[1]} ${sizeUnit.toUpperCase()} @ ${mbs} MB/s (${mbps} Mbps)`,
                category: "Network",
                icon: "network-server",
            };
        }
    }

    // Prime factorization & primality check: "factor 360", "isprime 997"
    const facM = low.match(/^(?:factor|factors|prime|isprime)\s+(\d{1,12})$/);
    if (facM) {
        const orig = parseInt(facM[1], 10);
        if (orig >= 2 && orig <= 1e12) {
            let n = orig;
            const counts = [];
            let d = 2;
            while (d * d <= n) {
                let c = 0;
                while (n % d === 0) { n = Math.floor(n / d); c++; }
                if (c > 0) counts.push([d, c]);
                d += d === 2 ? 1 : 2;
            }
            if (n > 1) counts.push([n, 1]);
            const sup = (e) => String(e).replace(/[0-9]/g, ch => "⁰¹²³⁴⁵⁶⁷⁸⁹"[+ch]);
            const isPrime = counts.length === 1 && counts[0][1] === 1;
            const expr = counts.map(([p, e]) => e === 1 ? String(p) : `${p}${sup(e)}`).join(" × ");
            const divisors = counts.reduce((acc, [, e]) => acc * (e + 1), 1);
            return {
                answer: isPrime ? quickFmt(tr, "%1 is prime", orig) : expr,
                copyValue: isPrime ? `${orig} is prime` : expr,
                detail: isPrime ? quickFmt(tr, "Prime number (divisors: 1, %1)", orig) : quickFmt(tr, "Prime factorization of %1 · %2 divisors", orig, divisors),
                category: "Calculator",
                icon: "org.ambrosia.calculator",
            };
        }
    }

    // Greatest Common Divisor & Least Common Multiple: "gcd 48 18", "lcm 12 18"
    const gcdM = low.length <= 160 ? low.match(/^(gcd|lcm)\s+(\d{1,10}(?:[\s,]+\d{1,10}){1,11})$/) : null;
    if (gcdM) {
        const op = gcdM[1];
        const nums = gcdM[2].trim().split(/[\s,]+/).map(x => parseInt(x, 10)).filter(x => Number.isSafeInteger(x) && x > 0);
        if (nums.length >= 2) {
            const gcd2 = (a, b) => { while (b !== 0) { const t = b; b = a % b; a = t; } return a; };
            const mulDec = (decStr, mult) => {
                let carry = 0;
                const digits = [];
                for (let i = decStr.length - 1; i >= 0; --i) {
                    const prod = (decStr.charCodeAt(i) - 48) * mult + carry;
                    digits.push(String(prod % 10));
                    carry = Math.floor(prod / 10);
                }
                while (carry > 0) {
                    digits.push(String(carry % 10));
                    carry = Math.floor(carry / 10);
                }
                return digits.reverse().join("");
            };
            const modDec = (decStr, mod) => {
                let rem = 0;
                for (let i = 0; i < decStr.length; ++i)
                    rem = (rem * 10 + (decStr.charCodeAt(i) - 48)) % mod;
                return rem;
            };
            const g = nums.reduce((a, b) => gcd2(a, b));
            let lStr = String(nums[0]);
            for (let i = 1; i < nums.length; ++i) {
                const b = nums[i];
                const d = gcd2(b, modDec(lStr, b));
                lStr = mulDec(lStr, Math.floor(b / d));
            }
            const ans = op === "gcd" ? String(g) : lStr;
            return {
                answer: `${op.toUpperCase()} = ${ans}`,
                copyValue: ans,
                detail: quickFmt(tr, "For (%1) · GCD = %2 · LCM = %3", nums.join(", "), g, lStr),
                category: "Calculator",
                icon: "org.ambrosia.calculator",
            };
        }
    }

    // Time duration arithmetic (linear-time parser, ReDoS-free): "2h 45m + 1h 35m", "2d 4h - 12h", "1h 20m 30s + 40m 45s"
    const durOpM = (low.length <= 128 && /[+\-]/.test(low) && /[dhms]/.test(low)) ? low.search(/[+\-]/) : -1;
    if (durOpM > 0 && low.indexOf("+", durOpM + 1) < 0 && low.indexOf("-", durOpM + 1) < 0) {
        const opChar = low[durOpM];
        const parseDurLinear = (part) => {
            const segs = part.trim().split(/\s+/).filter(Boolean);
            if (segs.length === 0 || segs.length > 8) return NaN;
            let total = 0;
            for (let i = 0; i < segs.length; ++i) {
                const tok = segs[i];
                let m = tok.match(/^(\d+(?:\.\d+)?)(days?|d|hrs?|h|mins?|m|secs?|s)$/);
                if (!m && i + 1 < segs.length && /^\d+(?:\.\d+)?$/.test(tok)) {
                    const next = segs[i + 1];
                    if (/^(?:days?|d|hrs?|h|mins?|m|secs?|s)$/.test(next)) {
                        m = [tok + next, tok, next];
                        i++;
                    }
                }
                if (!m) return NaN;
                const v = parseFloat(m[1]);
                if (!Number.isFinite(v)) return NaN;
                const u = m[2];
                total += u.startsWith("d") ? v * 86400 : u.startsWith("h") ? v * 3600 : u.startsWith("m") ? v * 60 : v;
            }
            return total;
        };
        const a = parseDurLinear(low.slice(0, durOpM));
        const b = parseDurLinear(low.slice(durOpM + 1));
        if (Number.isFinite(a) && Number.isFinite(b) && Math.abs(a) < 1e12 && Math.abs(b) < 1e12) {
            const rawSec = Math.round(opChar === "+" ? a + b : a - b);
            const neg = rawSec < 0;
            const absSec = Math.abs(rawSec);
            const h = Math.floor(absSec / 3600);
            const m = Math.floor((absSec % 3600) / 60);
            const sec = absSec % 60;
            const parts = [];
            if (h > 0) parts.push(`${h}h`);
            if (m > 0) parts.push(`${m}m`);
            if (sec > 0 || parts.length === 0) parts.push(`${sec}s`);
            const ans = (neg ? "-" : "") + parts.join(" ");
            const totalMin = Number((rawSec / 60).toFixed(2));
            return {
                answer: ans,
                copyValue: ans,
                detail: quickFmt(tr, "%1 min · %2 sec", totalMin, rawSec.toLocaleString("en-US")),
                category: "Time",
                icon: "org.kde.kclock",
            };
        }
    }
    return null;
}

// Recognize direct filesystem paths typed into Spotlight ("~/Documents",
// "~/.config/ambrosia", "/etc/hosts", "/usr/share"). Returns { path, name,
// parent, display } or null if the query is not a path.
export function parseFilePath(query, homeDir = "") {
    const raw = String(query ?? "").trim();
    if (!raw || /[\r\n\0]/.test(raw))
        return null;
    if (raw !== "~" && !raw.startsWith("~/") && !raw.startsWith("/"))
        return null;
    // Reject protocol-relative URLs ("//example.com") or bare "/" math confusion
    if (raw.startsWith("//") || raw.includes("://"))
        return null;
    const cleanHome = String(homeDir ?? "").replace(/\/+$/, "");
    let expanded;
    if (raw === "~") {
        if (!cleanHome)
            return null;
        expanded = cleanHome;
    } else if (raw.startsWith("~/")) {
        if (!cleanHome)
            return null;
        expanded = cleanHome + "/" + raw.slice(2);
    } else {
        expanded = raw;
    }
    // Collapse duplicate slashes, resolve "." and ".." path segments, and strip trailing slash except root "/".
    const rawParts = expanded.split("/");
    const resolved = [];
    for (let i = 0; i < rawParts.length; i++) {
        const seg = rawParts[i];
        if (!seg || seg === ".")
            continue;
        if (seg === "..") {
            if (resolved.length > 0) resolved.pop();
            continue;
        }
        resolved.push(seg);
    }
    const normalized = "/" + resolved.join("/");
    const slash = normalized.lastIndexOf("/");
    const name = normalized === "/" ? "/" : normalized.slice(slash + 1);
    const parent = normalized === "/" ? "/" : (slash === 0 ? "/" : normalized.slice(0, slash));
    const display = (cleanHome && (normalized === cleanHome || normalized.startsWith(cleanHome + "/")))
        ? "~" + normalized.slice(cleanHome.length)
        : normalized;
    return { path: normalized, name, parent, display };
}

// Parse macOS Spotlight dictionary queries: "define <word>", "definition of <word>", "meaning of <word>".
export function parseDefineQuery(raw) {
    const s = String(raw ?? "").trim();
    const m = s.match(/^(?:define|definition(?:\s+of)?|meaning(?:\s+of)?)\s+([a-zA-Z\u00C0-\u024F][a-zA-Z\u00C0-\u024F'-]{1,39})$/i);
    return m ? m[1].toLowerCase() : "";
}

// Parse Free Dictionary API JSON payload into a concise Spotlight Definition card object.
export function parseDictionaryJson(word, rawJson) {
    if (!rawJson || typeof rawJson !== "string")
        return null;
    let parsed;
    try {
        parsed = JSON.parse(rawJson);
    } catch (e) {
        return null;
    }
    if (!Array.isArray(parsed) || parsed.length === 0)
        return null;
    const first = parsed[0];
    if (!first || typeof first !== "object")
        return null;
    let phonetic = String(first.phonetic || "").trim();
    if (!phonetic && Array.isArray(first.phonetics)) {
        for (let i = 0; i < first.phonetics.length; i++) {
            const t = String(first.phonetics[i]?.text || "").trim();
            if (t) { phonetic = t; break; }
        }
    }
    const entries = [];
    const synSet = [];
    const meanings = Array.isArray(first.meanings) ? first.meanings : [];
    for (let i = 0; i < meanings.length; i++) {
        const mn = meanings[i];
        if (!mn || typeof mn !== "object") continue;
        const pos = String(mn.partOfSpeech || "").trim();
        if (Array.isArray(mn.synonyms)) {
            for (let s = 0; s < mn.synonyms.length && synSet.length < 5; s++) {
                const sw = String(mn.synonyms[s] || "").trim();
                if (sw && !synSet.includes(sw)) synSet.push(sw);
            }
        }
        const defs = Array.isArray(mn.definitions) ? mn.definitions : [];
        for (let j = 0; j < defs.length && entries.length < 4; j++) {
            const def = String(defs[j]?.definition || "").trim();
            if (!def) continue;
            entries.push({
                partOfSpeech: pos,
                definition: def,
                example: String(defs[j]?.example || "").trim(),
            });
        }
    }
    if (entries.length === 0)
        return null;
    return {
        word: String(first.word || word || "").trim(),
        phonetic: phonetic,
        partOfSpeech: entries[0].partOfSpeech,
        definition: entries[0].definition,
        synonyms: synSet,
        entries: entries,
    };
}

// Parse local WordNet CLI (`wn <word> -over`) output as an offline fallback.
export function parseWordNetText(word, text) {
    if (!text || typeof text !== "string")
        return null;
    const lines = text.split(/\r?\n/);
    const entries = [];
    let pos = "";
    for (let i = 0; i < lines.length && entries.length < 4; i++) {
        const line = lines[i].trim();
        const head = line.match(/^Overview of (noun|verb|adj|adv)\b/i);
        if (head) {
            const p = head[1].toLowerCase();
            pos = p === "adj" ? "adjective" : p === "adv" ? "adverb" : p;
            continue;
        }
        const m = line.match(/^\d+\.\s+(?:\(\d+\)\s+)?[^-]+--\s*\(([^)]+)\)/);
        if (m) {
            const def = m[1].trim();
            if (def) entries.push({ partOfSpeech: pos, definition: def, example: "" });
        }
    }
    if (entries.length === 0)
        return null;
    return {
        word: String(word || "").trim(),
        phonetic: "",
        partOfSpeech: entries[0].partOfSpeech,
        definition: entries[0].definition,
        synonyms: [],
        entries: entries,
    };
}

// Parse Spotlight live timer queries: "timer 5m", "timer 25 min focus",
// "timer 1h 30m", "timer 90s", "timer 1:30 tea", "set timer for 10 minutes".
export function parseTimerQuery(raw) {
    const s = String(raw ?? "").trim();
    const m = s.match(/^(?:set\s+(?:a\s+)?)?(?:timer|countdown)(?:\s+for)?\s+(.+)$/i);
    if (!m)
        return null;
    let rest = m[1].trim();
    let total = 0;

    // Support hh:mm:ss or mm:ss shorthand at start (e.g. "timer 1:30 tea")
    const colonM = rest.match(/^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s+(.*))?$/);
    if (colonM) {
        const a = parseInt(colonM[1], 10);
        const b = parseInt(colonM[2], 10);
        if (colonM[3] !== undefined) {
            const c = parseInt(colonM[3], 10);
            if (b >= 60 || c >= 60)
                return null;
            total = a * 3600 + b * 60 + c;
        } else {
            if (b >= 60)
                return null;
            total = a * 60 + b;
        }
        rest = String(colonM[4] || "").trim();
    } else {
        // Parse sequence of "<num> <unit>" pairs (supports both "1h 30m" and compact "1h30m")
        const re = /^(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|m|seconds?|secs?|s)(?=\s|$|\d)\s*/i;
        let matchedAny = false;
        while (true) {
            const um = rest.match(re);
            if (!um) break;
            matchedAny = true;
            const val = parseFloat(um[1]);
            if (!Number.isFinite(val)) return null;
            const unit = um[2].toLowerCase();
            if (unit.startsWith("h")) total += Math.round(val * 3600);
            else if (unit.startsWith("m")) total += Math.round(val * 60);
            else total += Math.round(val);
            rest = rest.slice(um[0].length).trim();
        }
        if (!matchedAny) {
            // Bare number defaults to minutes (e.g. "timer 5" -> 5 min)
            const bare = rest.match(/^(\d{1,3})(?:\s+(.*))?$/);
            if (!bare) return null;
            total = parseInt(bare[1], 10) * 60;
            rest = String(bare[2] || "").trim();
        }
    }
    if (total <= 0 || total > 86400)
        return null;
    const h = Math.floor(total / 3600);
    const min = Math.floor((total % 3600) / 60);
    const sec = total % 60;
    const parts = [];
    if (h > 0) parts.push(`${h} hr`);
    if (min > 0) parts.push(`${min} min`);
    if (sec > 0) parts.push(`${sec} sec`);
    return {
        seconds: total,
        label: rest,
        display: parts.join(" "),
    };
}

export function formatCountdown(seconds) {
    const s = Math.max(0, Math.floor(Number(seconds) || 0));
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const r = s % 60;
    const pad = (n) => (n < 10 ? "0" : "") + n;
    return h > 0 ? `${h}:${pad(m)}:${pad(r)}` : `${pad(m)}:${pad(r)}`;
}

// Parse macOS Spotlight city weather queries:
// "weather Tokyo", "weather in San Francisco", "forecast Paris", "Seoul weather".
export function parseWeatherQuery(raw) {
    const s = String(raw ?? "").trim();
    if (s.length < 4 || s.length > 64)
        return "";
    let city = "";
    const prefix = s.match(/^(?:weather|forecast|temp(?:erature)?)(?:\s+(?:in|for|at))?\s+([a-zA-Z\u00C0-\u024F][a-zA-Z\u00C0-\u024F\s,.'-]{1,46})$/i);
    if (prefix) {
        city = prefix[1].trim();
    } else {
        const suffix = s.match(/^([a-zA-Z\u00C0-\u024F][a-zA-Z\u00C0-\u024F\s,.'-]{1,46})\s+(?:weather|forecast|temp(?:erature)?)$/i);
        if (suffix)
            city = suffix[1].trim();
    }
    if (!city || /^(?:local|today|tomorrow|now|here|current)$/i.test(city))
        return "";
    return city.replace(/\s+/g, " ");
}

// Parse key=value system status lines from Search.qml's fast sysStatusReader.
export function parseSystemStatus(raw, tr = null) {
    const out = {
        host: "",
        ip: "",
        uptime: "",
        memSummary: "",
        memDetail: "",
        diskSummary: "",
        diskDetail: "",
    };
    const kv = Object.create(null);
    for (const line of String(raw ?? "").split(/\r?\n/)) {
        const eq = line.indexOf("=");
        if (eq <= 0) continue;
        kv[line.slice(0, eq).trim()] = line.slice(eq + 1).trim();
    }
    if (kv.host) out.host = kv.host;
    if (kv.ip) out.ip = kv.ip;
    const up = Number(kv.uptimeSec);
    if (Number.isFinite(up) && up >= 0 && kv.uptimeSec !== undefined && kv.uptimeSec !== "") {
        const totalMin = Math.floor(up / 60);
        const days = Math.floor(totalMin / 1440);
        const hrs = Math.floor((totalMin % 1440) / 60);
        const mins = totalMin % 60;
        const parts = [];
        if (days > 0) parts.push(quickFmt(tr, "%1d", days));
        if (hrs > 0 || days > 0) parts.push(quickFmt(tr, "%1h", hrs));
        parts.push(quickFmt(tr, "%1m", mins));
        out.uptime = parts.join(" ");
    }
    const usedMb = Number(kv.memUsedMb);
    const totalMb = Number(kv.memTotalMb);
    if (Number.isFinite(usedMb) && Number.isFinite(totalMb) && totalMb > 0) {
        const usedGb = (Math.max(0, usedMb) / 1024).toFixed(1);
        const totalGb = (totalMb / 1024).toFixed(1);
        const pct = Math.max(0, Math.min(100, Math.round((usedMb / totalMb) * 100)));
        out.memSummary = `${usedGb} GB / ${totalGb} GB (${pct}%)`;
        const freeGb = Math.max(0, (totalMb - usedMb) / 1024).toFixed(1);
        out.memDetail = quickFmt(tr, "%1 GB available · Open Activity Monitor", freeGb);
    }
    const availGb = Number(kv.diskAvailGb);
    const diskTotalGb = Number(kv.diskTotalGb);
    if (Number.isFinite(availGb) && Number.isFinite(diskTotalGb) && diskTotalGb > 0) {
        const fmtGb = (g) => g >= 1024 ? `${(g / 1024).toFixed(1)} TB` : `${g} GB`;
        const usedGb = Math.round(Math.max(0, diskTotalGb - availGb) * 10) / 10;
        const pct = Math.max(0, Math.min(100, Math.round((usedGb / diskTotalGb) * 100)));
        out.diskSummary = quickFmt(tr, "%1 available of %2", fmtGb(availGb), fmtGb(diskTotalGb));
        out.diskDetail = quickFmt(tr, "%1 used (%2%) · Open Storage Settings", fmtGb(usedGb), pct);
    }
    return out;
}

// Match live Spotlight system status queries: ip, hostname, uptime, ram/memory, disk/storage.
export function matchSystemStatusQuery(raw, status, tr = null) {
    if (!status) return null;
    const q = String(raw ?? "").trim().toLowerCase();
    if (!q) return null;
    if ((q === "hostname" || q === "host" || q === "computer name" || q === "my hostname") && status.host) {
        return {
            kind: "host",
            answer: status.host,
            copyValue: status.host,
            detail: status.ip ? quickFmt(tr, "Hostname · %1 · Click to copy", status.ip) : quickTr(tr, "Hostname · Click to copy"),
            category: "System",
            icon: "computer",
        };
    }
    if ((q === "ip" || q === "my ip" || q === "local ip" || q === "ip address") && status.ip) {
        return {
            kind: "ip",
            answer: status.ip,
            copyValue: status.ip,
            detail: status.host ? quickFmt(tr, "Local IP · %1 · Click to copy", status.host) : quickTr(tr, "Local IP Address · Click to copy"),
            category: "System",
            icon: "network-server",
        };
    }
    if ((q === "uptime" || q === "system uptime") && status.uptime) {
        return {
            kind: "uptime",
            answer: status.uptime,
            copyValue: status.uptime,
            detail: status.host ? quickFmt(tr, "System Uptime · %1", status.host) : quickTr(tr, "System Uptime"),
            category: "System",
            icon: "org.kde.kclock",
        };
    }
    if ((q === "ram" || q === "memory" || q === "memory usage" || q === "ram usage") && status.memSummary) {
        return {
            kind: "memory",
            answer: status.memSummary,
            copyValue: status.memSummary,
            detail: status.memDetail || quickTr(tr, "Memory Usage"),
            category: "System",
            icon: "org.ambrosia.activitymonitor",
        };
    }
    if ((q === "disk" || q === "disk space" || q === "storage" || q === "free space") && status.diskSummary) {
        return {
            kind: "disk",
            answer: status.diskSummary,
            copyValue: status.diskSummary,
            detail: status.diskDetail || quickTr(tr, "Disk Space"),
            category: "System",
            icon: "drive-harddisk",
        };
    }
    return null;
}
