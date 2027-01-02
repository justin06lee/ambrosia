// What View ▸ Convert converts between, apart from the window so it can
// be tested (calculator/units.test.ts): the kinds of measure a Mac's
// Calculator lists (macOS 27, read from its picker 2026-12-03) and under
// each its units, in the Mac's order (by name).
//
// A unit is { id, name, symbol } and how it stands to its kind's base
// unit: `factor` (so many of the base in one of it), or `per` (the base is
// that number divided by it: kilometers per liter against liters per 100
// kilometers), or `factor` with `shift` and `offset` (temperatures: the
// base is (value + shift) × factor + offset, so that 32 °F is 0 °C to the
// last figure). A currency has none of these: its worth comes
// from `rates`, { CODE: how many of it one euro buys }, which the window
// gets from the European Central Bank's daily list (src/app.cpp).

const pi = Math.PI;

function unit(name, symbol, factor, more) {
    return Object.assign({ id: name.toLowerCase(), name: name, symbol: symbol, factor: factor }, more);
}

// World currencies (ISO 4217, macOS Calculator names in alphabetical order).
// Live rates against EUR are fetched from open.er-api.com with ECB XML fallback (src/app.cpp).
const currencies = [
    ["AFN", "Afghan Afghani"], ["ALL", "Albanian Lek"], ["DZD", "Algerian Dinar"], ["AOA", "Angolan Kwanza"],
    ["ARS", "Argentine Peso"], ["AMD", "Armenian Dram"], ["AWG", "Aruban Florin"], ["AUD", "Australian Dollar"],
    ["AZN", "Azerbaijani Manat"], ["BSD", "Bahamian Dollar"], ["BHD", "Bahraini Dinar"], ["BDT", "Bangladeshi Taka"],
    ["BBD", "Barbadian Dollar"], ["BYN", "Belarusian Ruble"], ["BZD", "Belize Dollar"], ["BMD", "Bermudan Dollar"],
    ["BTN", "Bhutanese Ngultrum"], ["BOB", "Bolivian Boliviano"], ["BAM", "Bosnia-Herzegovina Convertible Mark"],
    ["BWP", "Botswanan Pula"], ["BRL", "Brazilian Real"], ["GBP", "British Pound"], ["BND", "Brunei Dollar"],
    ["BGN", "Bulgarian Lev"], ["BIF", "Burundian Franc"], ["KHR", "Cambodian Riel"], ["CAD", "Canadian Dollar"],
    ["CVE", "Cape Verdean Escudo"], ["KYD", "Cayman Islands Dollar"], ["XAF", "Central African CFA Franc"],
    ["XPF", "CFP Franc"], ["CLP", "Chilean Peso"], ["CNY", "Chinese Yuan"], ["COP", "Colombian Peso"],
    ["KMF", "Comorian Franc"], ["CDF", "Congolese Franc"], ["CRC", "Costa Rican Colón"], ["CUP", "Cuban Peso"],
    ["CZK", "Czech Koruna"], ["DKK", "Danish Krone"], ["DJF", "Djiboutian Franc"], ["DOP", "Dominican Peso"],
    ["XCD", "East Caribbean Dollar"], ["EGP", "Egyptian Pound"], ["ERN", "Eritrean Nakfa"], ["SZL", "Swazi Lilangeni"],
    ["ETB", "Ethiopian Birr"], ["EUR", "Euro"], ["FKP", "Falkland Islands Pound"], ["FJD", "Fijian Dollar"],
    ["GMD", "Gambian Dalasi"], ["GEL", "Georgian Lari"], ["GHS", "Ghanaian Cedi"], ["GIP", "Gibraltar Pound"],
    ["GTQ", "Guatemalan Quetzal"], ["GNF", "Guinean Franc"], ["GYD", "Guyanaese Dollar"], ["HTG", "Haitian Gourde"],
    ["HNL", "Honduran Lempira"], ["HKD", "Hong Kong Dollar"], ["HUF", "Hungarian Forint"], ["ISK", "Icelandic Króna"],
    ["INR", "Indian Rupee"], ["IDR", "Indonesian Rupiah"], ["IRR", "Iranian Rial"], ["IQD", "Iraqi Dinar"],
    ["ILS", "Israeli New Shekel"], ["JMD", "Jamaican Dollar"], ["JPY", "Japanese Yen"], ["JOD", "Jordanian Dinar"],
    ["KZT", "Kazakhstani Tenge"], ["KES", "Kenyan Shilling"], ["KWD", "Kuwaiti Dinar"], ["KGS", "Kyrgystani Som"],
    ["LAK", "Laotian Kip"], ["LBP", "Lebanese Pound"], ["LSL", "Lesotho Loti"], ["LRD", "Liberian Dollar"],
    ["LYD", "Libyan Dinar"], ["MOP", "Macanese Pataca"], ["MKD", "Macedonian Denar"], ["MGA", "Malagasy Ariary"],
    ["MWK", "Malawian Kwacha"], ["MYR", "Malaysian Ringgit"], ["MVR", "Maldivian Rufiyaa"], ["MRU", "Mauritanian Ouguiya"],
    ["MUR", "Mauritian Rupee"], ["MXN", "Mexican Peso"], ["MDL", "Moldovan Leu"], ["MNT", "Mongolian Tugrik"],
    ["MAD", "Moroccan Dirham"], ["MZN", "Mozambican Metical"], ["MMK", "Myanmar Kyat"], ["NAD", "Namibian Dollar"],
    ["NPR", "Nepalese Rupee"], ["ANG", "Netherlands Antillean Guilder"], ["TWD", "New Taiwan Dollar"],
    ["NZD", "New Zealand Dollar"], ["NIO", "Nicaraguan Córdoba"], ["NGN", "Nigerian Naira"], ["NOK", "Norwegian Krone"],
    ["OMR", "Omani Rial"], ["PKR", "Pakistani Rupee"], ["PAB", "Panamanian Balboa"], ["PGK", "Papua New Guinean Kina"],
    ["PYG", "Paraguayan Guarani"], ["PEN", "Peruvian Sol"], ["PHP", "Philippine Peso"], ["PLN", "Polish Zloty"],
    ["QAR", "Qatari Riyal"], ["RON", "Romanian Leu"], ["RUB", "Russian Ruble"], ["RWF", "Rwandan Franc"],
    ["SHP", "Saint Helena Pound"], ["WST", "Samoan Tala"], ["STN", "São Tomé & Príncipe Dobra"], ["SAR", "Saudi Riyal"],
    ["RSD", "Serbian Dinar"], ["SCR", "Seychellois Rupee"], ["SLE", "Sierra Leonean Leone"], ["SGD", "Singapore Dollar"],
    ["SBD", "Solomon Islands Dollar"], ["SOS", "Somali Shilling"], ["ZAR", "South African Rand"], ["KRW", "South Korean Won"],
    ["SSP", "South Sudanese Pound"], ["LKR", "Sri Lankan Rupee"], ["SDG", "Sudanese Pound"], ["SRD", "Surinamese Dollar"],
    ["SEK", "Swedish Krona"], ["CHF", "Swiss Franc"], ["SYP", "Syrian Pound"], ["TJS", "Tajikistani Somoni"],
    ["TZS", "Tanzanian Shilling"], ["THB", "Thai Baht"], ["TOP", "Tongan Paʻanga"], ["TTD", "Trinidad & Tobago Dollar"],
    ["TND", "Tunisian Dinar"], ["TRY", "Turkish Lira"], ["TMT", "Turkmenistani Manat"], ["UGX", "Ugandan Shilling"],
    ["UAH", "Ukrainian Hryvnia"], ["AED", "United Arab Emirates Dirham"], ["USD", "US Dollar"], ["UYU", "Uruguayan Peso"],
    ["UZS", "Uzbekistani Som"], ["VUV", "Vanuatu Vatu"], ["VES", "Venezuelan Bolívar"], ["VND", "Vietnamese Dong"],
    ["XOF", "West African CFA Franc"], ["YER", "Yemeni Rial"], ["ZMW", "Zambian Kwacha"], ["ZWL", "Zimbabwean Dollar"],
];

export const categories = [
    { name: "Angle", units: [
        unit("Arcminute", "′", 1 / 60), unit("Arcsecond", "″", 1 / 3600), unit("Degree", "°", 1),
        unit("Microarcsecond", "µas", 1 / 3.6e9), unit("Microradian", "µrad", 180e-6 / pi), unit("Milliarcsecond", "mas", 1 / 3.6e6),
        unit("Milliradian", "mrad", 0.18 / pi), unit("Radian", "rad", 180 / pi),
    ] },
    { name: "Area", units: [
        unit("Acre", "ac", 4046.8564224), unit("Are", "a", 100), unit("Decare", "daa", 1000), unit("Hectare", "ha", 10000),
        unit("Square Centimeter", "cm²", 1e-4), unit("Square Foot", "ft²", 0.09290304), unit("Square Inch", "in²", 0.00064516),
        unit("Square Kilometer", "km²", 1e6), unit("Square Meter", "m²", 1), unit("Square Mile", "mi²", 2589988.110336),
        unit("Square Millimeter", "mm²", 1e-6), unit("Square Yard", "yd²", 0.83612736), unit("Stremma", "stremma", 1000),
    ] },
    { name: "Currency", units: currencies.map(([code, name]) => ({ id: code, name: name, symbol: code, currency: true })) },
    { name: "Data", units: [
        unit("Bit", "bit", 1), unit("Byte", "byte", 8), unit("Gibibyte", "GiB", 8 * 2 ** 30), unit("Gigabyte", "GB", 8e9),
        unit("Kibibyte", "KiB", 8 * 2 ** 10), unit("Kilobyte", "kB", 8e3), unit("Mebibyte", "MiB", 8 * 2 ** 20), unit("Megabyte", "MB", 8e6),
        unit("Pebibyte", "PiB", 8 * 2 ** 50), unit("Petabyte", "PB", 8e15), unit("Tebibyte", "TiB", 8 * 2 ** 40), unit("Terabyte", "TB", 8e12),
    ] },
    { name: "Energy", units: [
        unit("British Thermal Unit", "BTU", 1055.05585262), unit("Calorie", "cal", 4.184), unit("Erg", "erg", 1e-7),
        unit("Foot Pound", "ft⋅lbf", 1.3558179483314004), unit("Joule", "J", 1), unit("Kilocalorie", "kcal", 4184),
        unit("Kilojoule", "kJ", 1000), unit("Kilowatt Hour", "kWh", 3.6e6), unit("Newton Meter", "N⋅m", 1),
    ] },
    { name: "Force", units: [
        unit("Dyne", "dyn", 1e-5), unit("Kilogram-Force", "kgf", 9.80665), unit("Newton", "N", 1),
        unit("Pound-Force", "lbf", 4.4482216152605), unit("Poundal", "pdl", 0.138254954376),
    ] },
    // The base: liters per 100 kilometers.
    { name: "Fuel", units: [
        unit("Gallon per 100 Miles", "gal/100mi", 378.5411784 / 160.9344), unit("Kilometer per Liter", "km/L", undefined, { per: 100 }),
        unit("Liter per 100 Kilometers", "L/100km", 1), unit("Mile per Gallon", "mpg", undefined, { per: 378.5411784 / 1.609344 }),
    ] },
    { name: "Length", units: [
        unit("Astronomical Unit", "au", 149597870700), unit("Centimeter", "cm", 0.01), unit("Decimeter", "dm", 0.1), unit("Foot", "ft", 0.3048),
        unit("Inch", "in", 0.0254), unit("Kilometer", "km", 1000), unit("Light Year", "ly", 9460730472580800), unit("Meter", "m", 1),
        unit("Mile", "mi", 1609.344), unit("Millimeter", "mm", 0.001), unit("Nautical Mile", "nmi", 1852),
        unit("Parsec", "pc", 3.0856775814913673e16), unit("Yard", "yd", 0.9144),
    ] },
    { name: "Power", units: [
        unit("BTU per Minute", "BTU/min", 1055.05585262 / 60), unit("Horsepower", "hp", 745.69987158227022),
        unit("Kilowatt", "kW", 1000), unit("Watt", "W", 1),
    ] },
    { name: "Pressure", units: [
        unit("Atmosphere", "atm", 101325), unit("Bar", "bar", 1e5), unit("Inch of Mercury", "inHg", 3386.389), unit("Kilopascal", "kPa", 1000),
        unit("Pascal", "Pa", 1), unit("Pound per Square Inch", "psi", 6894.757293168), unit("Torr", "Torr", 101325 / 760),
    ] },
    { name: "Speed", units: [
        unit("Foot per Second", "ft/s", 0.3048), unit("Kilometer per Hour", "km/h", 1 / 3.6), unit("Knot", "kn", 1852 / 3600),
        unit("Meter per Second", "m/s", 1), unit("Mile per Hour", "mph", 0.44704),
    ] },
    // The base: kelvins.
    { name: "Temperature", units: [
        unit("Celsius", "°C", 1, { offset: 273.15 }), unit("Fahrenheit", "°F", 5 / 9, { shift: -32, offset: 273.15 }), unit("Kelvin", "K", 1),
    ] },
    { name: "Time", units: [
        unit("Day", "d", 86400), unit("Hour", "h", 3600), unit("Microsecond", "μs", 1e-6), unit("Millisecond", "ms", 1e-3), unit("Minute", "min", 60),
        unit("Nanosecond", "ns", 1e-9), unit("Second", "s", 1), unit("Week", "wk", 604800), unit("Year", "yr", 31557600),
    ] },
    // The base: liters.
    { name: "Volume", units: [
        unit("Centiliter", "cL", 0.01), unit("Cubic Centimeter", "cm³", 0.001), unit("Cubic Foot", "ft³", 28.316846592), unit("Cubic Meter", "m³", 1000),
        unit("Cup", "cup", 0.2365882365), unit("Fluid Dram", "fl dr", 0.0036966911953125), unit("Fluid Ounce", "fl oz", 0.0295735295625),
        unit("Gallon", "gal", 3.785411784), unit("Liter", "L", 1), unit("Milliliter", "mL", 0.001), unit("Pint", "pt", 0.473176473),
        unit("Quart", "qt", 0.946352946), unit("Tablespoon", "tbsp", 0.01478676478125), unit("Teaspoon", "tsp", 0.00492892159375),
        unit("UK Fluid Ounce", "UK fl oz", 0.0284130625), unit("UK Gallon", "UK gal", 4.54609), unit("UK Pint", "UK pt", 0.56826125),
        unit("UK Quart", "UK qt", 1.1365225),
    ] },
    // The base: kilograms.
    { name: "Weight", units: [
        unit("Dram", "dram", 0.0017718451953125), unit("Gram", "g", 0.001), unit("Kilogram", "kg", 1), unit("Long Ton", "lt", 1016.0469088),
        unit("Metric Ton", "t", 1000), unit("Milligram", "mg", 1e-6), unit("Ounce", "oz", 0.028349523125), unit("Pound", "lb", 0.45359237),
        unit("Short Ton", "tn", 907.18474), unit("Slug", "slug", 14.593903), unit("Stone", "st", 6.35029318),
    ] },
];

const byId = Object.create(null);
for (const category of categories)
    for (const one of category.units)
        byId[one.id] = Object.assign(one, { category: category.name });

export function unitOf(id) {
    return byId[id];
}

export function categoryOf(id) {
    return byId[id]?.category ?? "";
}

export function unitsOf(category) {
    return categories.find((one) => one.name === category)?.units ?? [];
}

function toBase(one, value, rates) {
    if (one.currency) {
        if (one.id === "EUR")
            return value;
        const rate = rates && Object.prototype.hasOwnProperty.call(rates, one.id) ? rates[one.id] : NaN;
        return rate > 0 ? value / rate : NaN;
    }
    if (one.per !== undefined)
        return one.per / value;
    return (value + (one.shift ?? 0)) * one.factor + (one.offset ?? 0);
}

function fromBase(one, value, rates) {
    if (one.currency) {
        if (one.id === "EUR")
            return value;
        const rate = rates && Object.prototype.hasOwnProperty.call(rates, one.id) ? rates[one.id] : NaN;
        return rate > 0 ? value * rate : NaN;
    }
    if (one.per !== undefined)
        return one.per / value;
    return (value - (one.offset ?? 0)) / one.factor - (one.shift ?? 0);
}

// So many of one unit, in another of its kind (not a number between two
// kinds, or for a currency no rate is known for).
export function converted(value, from, to, rates) {
    const a = byId[from], b = byId[to];
    if (a === undefined || b === undefined || a.category !== b.category)
        return NaN;
    if (from === to)
        return value;
    const out = fromBase(b, toBase(a, value, rates), rates);
    return Number.isFinite(out) ? Number(out.toPrecision(15)) : NaN;
}

// What a unit is usually wanted in: the one the other line takes when a
// unit of another kind is chosen (a Mac's gives pounds for kilograms).
const partners = Object.assign(Object.create(null), {
    degree: "radian", radian: "degree", "square meter": "square foot", "square foot": "square meter", "square kilometer": "square mile",
    "square mile": "square kilometer", hectare: "acre", acre: "hectare", megabyte: "gigabyte", gigabyte: "megabyte", byte: "bit", bit: "byte",
    joule: "calorie", calorie: "joule", kilocalorie: "kilojoule", kilojoule: "kilocalorie", newton: "pound-force", "pound-force": "newton",
    "liter per 100 kilometers": "mile per gallon", "mile per gallon": "liter per 100 kilometers", "kilometer per liter": "mile per gallon",
    meter: "foot", foot: "meter", kilometer: "mile", mile: "kilometer", centimeter: "inch", inch: "centimeter", millimeter: "inch", yard: "meter",
    kilowatt: "horsepower", horsepower: "kilowatt", watt: "horsepower", bar: "pound per square inch", "pound per square inch": "bar",
    pascal: "atmosphere", kilopascal: "pound per square inch", "kilometer per hour": "mile per hour", "mile per hour": "kilometer per hour",
    "meter per second": "kilometer per hour", knot: "kilometer per hour", celsius: "fahrenheit", fahrenheit: "celsius", kelvin: "celsius",
    hour: "minute", minute: "second", second: "minute", day: "hour", week: "day", year: "day", liter: "gallon", gallon: "liter",
    milliliter: "fluid ounce", "fluid ounce": "milliliter", cup: "milliliter", kilogram: "pound", pound: "kilogram", gram: "ounce", ounce: "gram",
    stone: "kilogram", "metric ton": "short ton", "short ton": "metric ton", EUR: "USD", USD: "EUR",
});

const ukPartners = Object.assign(Object.create(null), {
    liter: "uk gallon",
    milliliter: "uk fluid ounce",
    "uk gallon": "liter",
    "uk pint": "liter",
    "uk quart": "liter",
    "uk fluid ounce": "milliliter",
});

export function partnerOf(id, region) {
    if (region && region.measurement === "uk") {
        if (ukPartners[id] !== undefined)
            return ukPartners[id];
    }
    if (partners[id] !== undefined)
        return partners[id];
    const one = byId[id];
    if (one === undefined)
        return "";
    if (one.currency)
        return "EUR";
    const others = unitsOf(one.category).filter((other) => other.id !== id);
    return others.length > 0 ? others[0].id : id;
}

// Region-aware opening pair for a given Convert category (respecting
// Settings' regionTemperature & regionMeasurement preferences).
export function defaultPair(category, region = {}) {
    const temp = region?.temperature ?? "celsius";
    const meas = region?.measurement ?? "metric";
    switch (category) {
    case "Currency":
        return opening(region?.currency);
    case "Temperature":
        return temp === "fahrenheit"
            ? { from: "fahrenheit", to: "celsius" }
            : { from: "celsius", to: "fahrenheit" };
    case "Length":
        return (meas === "us" || meas === "uk")
            ? { from: "mile", to: "kilometer" }
            : { from: "kilometer", to: "mile" };
    case "Speed":
        return (meas === "us" || meas === "uk")
            ? { from: "mile per hour", to: "kilometer per hour" }
            : { from: "kilometer per hour", to: "mile per hour" };
    case "Weight":
        return meas === "us"
            ? { from: "pound", to: "kilogram" }
            : { from: "kilogram", to: "pound" };
    case "Volume":
        if (meas === "us")
            return { from: "gallon", to: "liter" };
        if (meas === "uk")
            return { from: "uk gallon", to: "liter" };
        return { from: "liter", to: "gallon" };
    default: {
        const list = unitsOf(category);
        if (list.length === 0)
            return opening(region?.currency);
        const first = list[0].id;
        return { from: first, to: partnerOf(first, region) };
    }
    }
}

// The two units Convert opens with: the money of where the machine says
// it is into euros (dollars for a euro country), as a Mac's opens.
export function opening(currency) {
    const from = byId[currency]?.currency ? currency : "USD";
    return { from: from, to: partnerOf(from) };
}

function foldText(s) {
    return String(s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}

// The units whose name, sign, or category has the words searched for, of any
// kind: exact name/symbol first, then prefix, then substring, then multi-word
// AND across name+symbol+category (accent-folded), then category matches.
export function found(text) {
    if (typeof text !== "string")
        return [];
    const wanted = foldText(text).trim();
    if (wanted === "")
        return [];
    const tokens = wanted.split(/\s+/).filter(Boolean);
    const ranked = [[], [], [], []];
    for (const category of categories) {
        const catLow = foldText(category.name);
        const catMatch = tokens.length === 1 && wanted.length >= 3 && catLow.includes(wanted);
        for (const one of category.units) {
            const name = foldText(one.name);
            const sym = foldText(one.symbol);
            if (name === wanted || sym === wanted)
                ranked[0].push(one);
            else if (name.startsWith(wanted))
                ranked[1].push(one);
            else if (name.includes(wanted) || (tokens.length > 1 && tokens.every(t => (name + " " + sym + " " + catLow).includes(t))))
                ranked[2].push(one);
            else if (catMatch)
                ranked[3].push(one);
        }
    }
    return ranked[0].concat(ranked[1], ranked[2], ranked[3]);
}

// One line's unit changed: the two lines' units after. Of another kind,
// the other line takes that unit's partner; the same as the other
// line's, the two change places.
export function chosen(pair, line, id, region) {
    const other = line === "from" ? pair.to : pair.from;
    let next = other;
    if (categoryOf(id) !== categoryOf(other))
        next = partnerOf(id, region);
    else if (id === other)
        next = line === "from" ? pair.from : pair.to;
    return line === "from" ? { from: id, to: next } : { from: next, to: id };
}

// How long ago the rates were fetched, as the picker's foot says it.
export function updated(at, now, labels) {
    const L = labels || {};
    const fmt = (tpl, n) => String(tpl).replace("%1", String(n));
    if (!(at > 0) || !Number.isFinite(at) || !Number.isFinite(now))
        return L.none || "No rates yet";
    const minutes = Math.floor((now - at) / 60000);
    if (minutes < 1)
        return L.justNow || "Updated just now";
    if (minutes < 60)
        return fmt(minutes === 1 ? (L.minOne || "Updated %1 minute ago") : (L.minMany || "Updated %1 minutes ago"), minutes);
    const hours = Math.floor(minutes / 60);
    if (hours < 24)
        return fmt(hours === 1 ? (L.hourOne || "Updated %1 hour ago") : (L.hourMany || "Updated %1 hours ago"), hours);
    const days = Math.floor(hours / 24);
    return fmt(days === 1 ? (L.dayOne || "Updated %1 day ago") : (L.dayMany || "Updated %1 days ago"), days);
}

// Recent units list (most recently used first, deduplicated, capped at `limit`).
export function pushRecentUnit(recents, id, limit) {
    if (!id || !unitOf(id))
        return Array.isArray(recents) ? recents.slice() : [];
    const max = limit > 0 ? limit : 8;
    const out = [id];
    for (const prev of recents || []) {
        if (prev !== id && unitOf(prev) && out.length < max)
            out.push(prev);
    }
    return out;
}

export function recentUnits(recents) {
    const out = [];
    for (const id of recents || []) {
        const u = unitOf(id);
        if (u)
            out.push(u);
    }
    return out;
}

// Count unclosed opening parentheses in a display expression (for pale closing hint).
export function unclosedParens(expr) {
    let depth = 0;
    for (const ch of String(expr ?? "")) {
        if (ch === "(") ++depth;
        else if (ch === ")") depth = Math.max(0, depth - 1);
    }
    return depth;
}
