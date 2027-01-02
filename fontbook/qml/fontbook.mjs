// What Font Book lists, in what order and in what words: the sidebar's
// places, which typefaces each holds, the letters that stand for a
// typeface, and what the info pane says of one. Plain values in and out,
// so `bun test fontbook/` can check it; the C++ Library only reads the
// fonts. Kept to what QML's JavaScript runs (no object spread, no ??=).

// What a font can write (the Library's keys), by name, with the letters
// that stand for it on a card and a line of it for a sample.
export const scripts = Object.assign(Object.create(null), {
    latin: { name: "Latin", sample: "Aa", line: "The quick brown fox jumps over the lazy dog and runs away." },
    cyrillic: { name: "Cyrillic", sample: "Жж", line: "Съешь же ещё этих мягких французских булок, да выпей чаю." },
    greek: { name: "Greek", sample: "Αα", line: "Ξεσκεπάζω την ψυχοφθόρα βδελυγμία." },
    armenian: { name: "Armenian", sample: "Աա", line: "Աբգդեզէըթժ իլխծկհձղճմ" },
    georgian: { name: "Georgian", sample: "ა", line: "აბგდევზთიკლმნოპჟრსტუ" },
    hebrew: { name: "Hebrew", sample: "א", line: "אבגדהוזחטיכלמנסעפצקרשת" },
    arabic: { name: "Arabic", sample: "ع", line: "أبجد هوز حطي كلمن سعفص قرشت ثخذ ضظغ" },
    devanagari: { name: "Devanagari", sample: "क", line: "अआइईउऊ कखगघङ चछजझञ" },
    bengali: { name: "Bangla", sample: "ক", line: "অআইঈউঊ কখগঘঙ চছজঝঞ" },
    gurmukhi: { name: "Gurmukhi", sample: "ਕ", line: "ਅਆਇਈਉਊ ਕਖਗਘਙ ਚਛਜਝਞ" },
    gujarati: { name: "Gujarati", sample: "ક", line: "અઆઇઈઉઊ કખગઘઙ ચછજઝઞ" },
    oriya: { name: "Odia", sample: "କ", line: "ଅଆଇଈଉଊ କଖଗଘଙ ଚଛଜଝଞ" },
    tamil: { name: "Tamil", sample: "க", line: "அஆஇஈஉஊ கஙசஞடண தநபம" },
    telugu: { name: "Telugu", sample: "క", line: "అఆఇఈఉఊ కఖగఘఙ చఛజఝఞ" },
    kannada: { name: "Kannada", sample: "ಕ", line: "ಅಆಇಈಉಊ ಕಖಗಘಙ ಚಛಜಝಞ" },
    malayalam: { name: "Malayalam", sample: "ക", line: "അആഇഈഉഊ കഖഗഘങ ചഛജഝഞ" },
    sinhala: { name: "Sinhala", sample: "ක", line: "අආඇඈඉඊ කඛගඝඞ චඡජඣඤ" },
    thai: { name: "Thai", sample: "ก", line: "กขคฆงจฉชซฌญฎฏฐฑฒณดต" },
    lao: { name: "Lao", sample: "ກ", line: "ກຂຄງຈສຊຍດຕຖທນບປຜຝພຟ" },
    tibetan: { name: "Tibetan", sample: "ཀ", line: "ཀཁགངཅཆཇཉཏཐདནཔཕབམ" },
    myanmar: { name: "Myanmar", sample: "က", line: "ကခဂဃငစဆဇဈညဋဌဍဎဏ" },
    khmer: { name: "Khmer", sample: "ក", line: "កខគឃងចឆជឈញដឋឌឍណ" },
    ethiopic: { name: "Ethiopic", sample: "አ", line: "ሀለሐመሠረሰሸቀበተቸኀነኘአ" },
    cherokee: { name: "Cherokee", sample: "Ꭰ", line: "ᎠᎡᎢᎣᎤᎥᎦᎧᎨᎩᎪᎫᎬᎭᎮᎯ" },
    mongolian: { name: "Mongolian", sample: "ᠠ", line: "ᠠᠡᠢᠣᠤᠥᠦᠨᠩᠪᠫᠬᠭᠮᠯᠰ" },
    hangul: { name: "Hangul", sample: "한", line: "다람쥐 헌 쳇바퀴에 타고파" },
    hiragana: { name: "Hiragana", sample: "あ", line: "いろはにほへと ちりぬるを わかよたれそ" },
    katakana: { name: "Katakana", sample: "ア", line: "イロハニホヘト チリヌルヲ ワカヨタレソ" },
    han: { name: "Han", sample: "漢", line: "天地玄黃 宇宙洪荒 日月盈昃 辰宿列張" },
    braille: { name: "Braille", sample: "⠝", line: "⠁⠃⠉⠙⠑⠋⠛⠓⠊⠚⠅⠇⠍⠝⠕⠏" },
    emoji: { name: "Emoji", sample: "😀", line: "😀😃😄😁😆😅😂🙂😉😊😍😎" },
    math: { name: "Mathematical Symbols", sample: "∑", line: "∑∏∫∂∆∇√∞≈≠≤≥±×÷" },
});
// Scripts that say what a typeface is for, ahead of the Latin most carry.
const own = ["arabic", "hebrew", "devanagari", "bengali", "gurmukhi", "gujarati", "oriya", "tamil", "telugu", "kannada", "malayalam", "sinhala",
             "thai", "lao", "tibetan", "myanmar", "khmer", "ethiopic", "cherokee", "mongolian", "armenian", "georgian"];
// A word in a typeface's name that says which script it was drawn for.
const hints = [
    [/\b(JP|Japanese|Mincho|Gothic)\b/, "hiragana"], [/\b(KR|Korean)\b/, "hangul"], [/\b(SC|TC|HK|CJK|Chinese|Hei|Song|Ming|Kai)\b/, "han"],
    [/Arabic|Naskh|Kufi|Nastaliq/i, "arabic"], [/Hebrew/i, "hebrew"], [/Devanagari/i, "devanagari"], [/Bengali|Bangla/i, "bengali"],
    [/Gurmukhi/i, "gurmukhi"], [/Gujarati/i, "gujarati"], [/Oriya|Odia/i, "oriya"], [/Tamil/i, "tamil"], [/Telugu/i, "telugu"],
    [/Kannada/i, "kannada"], [/Malayalam/i, "malayalam"], [/Sinhala/i, "sinhala"], [/Thai\b/i, "thai"], [/\bLao\b/i, "lao"],
    [/Tibetan/i, "tibetan"], [/Myanmar/i, "myanmar"], [/Khmer/i, "khmer"], [/Ethiopic/i, "ethiopic"], [/Cherokee/i, "cherokee"],
    [/Mongolian/i, "mongolian"], [/Armenian/i, "armenian"], [/Georgian/i, "georgian"], [/Emoji/i, "emoji"], [/Braille/i, "braille"],
    [/\bMath\b/i, "math"],
];

// The script a typeface is shown by: the one its name says, else East
// Asian writing where it has it, else Latin, else what else it writes.
export function scriptOf(family) {
    const has = family.scripts || [];
    for (const hint of hints) {
        if (hint[0].test(family.family) && has.includes(hint[1]))
            return hint[1];
    }
    if (family.color && has.includes("emoji"))
        return "emoji";
    if (has.includes("hiragana") && has.includes("han"))
        return "hiragana";
    if (has.includes("hangul") && !has.includes("latin"))
        return "hangul";
    if (has.includes("han"))
        return "han";
    if (has.includes("latin"))
        return "latin";
    for (const key of own) {
        if (has.includes(key))
            return key;
    }
    for (const key of ["cyrillic", "greek", "hangul", "hiragana", "katakana", "braille", "emoji", "math"]) {
        if (has.includes(key))
            return key;
    }
    return "";
}
// The letters on a typeface's card.
export function sample(family) {
    const script = scriptOf(family);
    if (script !== "")
        return scripts[script].sample;
    return family.first || "Aa";
}
// A line of it, for the samples view.
export function line(family) {
    const script = scriptOf(family);
    if (script !== "")
        return scripts[script].line;
    return family.first || "";
}
// The three lines a typeface's page and the info pane open with.
export function specimen(family) {
    const script = scriptOf(family);
    if (script === "latin" || script === "")
        return script === "" && family.first ? family.first : "ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz\n1234567890";
    return scripts[script].line;
}

export function stylesText(count) {
    return count === 1 ? "1 style" : count + " styles";
}
export function typefacesText(count) {
    return count === 1 ? "1 typeface" : count + " typefaces";
}

export const smartFields = [
    { text: "Family name", value: "family" },
    { text: "Style name", value: "style" },
    { text: "Format", value: "format" },
    { text: "Language", value: "language" },
    { text: "Script", value: "script" },
    { text: "Design style", value: "design" },
];
export const smartOps = [
    { text: "contains", value: "contains" },
    { text: "does not contain", value: "notContains" },
    { text: "is", value: "is" },
    { text: "is not", value: "isNot" },
    { text: "begins with", value: "begins" },
    { text: "ends with", value: "ends" },
];

export function parseSmartCollections(text) {
    try {
        const read = JSON.parse(text || "[]");
        if (!Array.isArray(read))
            return [];
        return read.filter(sc => sc && typeof sc.id === "string" && sc.id !== "" && typeof sc.name === "string").map(sc => ({
            id: sc.id,
            name: sc.name,
            match: sc.match === "any" ? "any" : "all",
            rules: Array.isArray(sc.rules) ? sc.rules.filter(r => r && typeof r.field === "string").map(r => ({
                field: r.field,
                op: r.op || "contains",
                value: String(r.value ?? ""),
            })) : [],
        }));
    } catch (_) {
        return [];
    }
}

function smartFieldValues(family, field) {
    switch (field) {
    case "family": return [family.family || ""];
    case "style": return (family.styles || []).map(s => s.name || "");
    case "format": return [family.format || ""];
    case "language": return (family.langs || []).slice();
    case "script": return (family.scripts || []).map(k => (scripts[k] ? scripts[k].name : k));
    case "design": {
        const tags = [];
        if (family.mono) tags.push("Fixed Width");
        if (family.color) tags.push("Color");
        if (family.user) tags.push("User Font");
        else tags.push("System Font");
        if (/variable/i.test(family.format || "")) tags.push("Variable");
        return tags;
    }
    default: return [family.family || ""];
    }
}

export function matchesSmartRule(family, rule) {
    const needle = String(rule?.value ?? "").trim().toLowerCase();
    if (needle === "")
        return true;
    const vals = smartFieldValues(family, rule.field || "family").map(v => String(v).toLowerCase());
    const op = rule.op || "contains";
    if (op === "notContains")
        return vals.every(v => !v.includes(needle));
    if (op === "isNot")
        return vals.every(v => v !== needle);
    if (op === "is")
        return vals.some(v => v === needle);
    if (op === "begins")
        return vals.some(v => v.startsWith(needle));
    if (op === "ends")
        return vals.some(v => v.endsWith(needle));
    return vals.some(v => v.includes(needle));
}

export function matchesSmartCollection(family, sc) {
    const rules = (sc && Array.isArray(sc.rules)) ? sc.rules : [];
    if (rules.length === 0)
        return true;
    return sc.match === "any"
        ? rules.some(r => matchesSmartRule(family, r))
        : rules.every(r => matchesSmartRule(family, r));
}

export function saveSmartCollection(list, id, name, match, rules) {
    const clean = String(name ?? "").trim() || "Unnamed Collection";
    const next = (list || []).slice();
    const entry = {
        id: id || ("sc-" + Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 6)),
        name: clean,
        match: match === "any" ? "any" : "all",
        rules: (rules || []).map(r => ({ field: r.field || "family", op: r.op || "contains", value: String(r.value ?? "").trim() })),
    };
    const idx = next.findIndex(sc => sc.id === entry.id);
    if (idx >= 0)
        next[idx] = entry;
    else
        next.push(entry);
    return { list: next, saved: entry };
}

export function withoutSmartCollection(list, id) {
    return (list || []).filter(sc => sc.id !== id);
}

// The sidebar: [{ title, items: [{ key, title, glyph, badge }] }]. A
// heading with nothing under it isn't there.
export function sections(languages, collections, smartCollections) {
    const smartItems = [{ key: "mono", title: "Fixed Width", glyph: "gear" }].concat(
        (smartCollections || []).map(sc => ({ key: "smart:" + sc.id, title: sc.name, glyph: "gear", smartId: sc.id }))
    );
    const all = [
        { title: "Fonts", items: [{ key: "all", title: "All Fonts", glyph: "grid" }, { key: "mine", title: "My Fonts", glyph: "person" }] },
        { title: "Languages", items: (languages || []).map(language => ({ key: "lang:" + language.code, title: language.name, badge: language.code.toUpperCase().slice(0, 2) })) },
        { title: "Collections", items: collectionNames(collections).map(name => ({ key: "collection:" + name, title: name, glyph: "collection", collection: name })) },
        { title: "Smart Collections", items: smartItems },
    ];
    return all.filter(section => section.items.length > 0);
}
export function sectionTitle(key, languages, smartCollections) {
    if (key.startsWith("collection:"))
        return key.slice(11);
    if (key.startsWith("smart:")) {
        const found = (smartCollections || []).find(sc => sc.id === key.slice(6));
        if (found)
            return found.name;
    }
    for (const section of sections(languages, {}, smartCollections)) {
        const item = section.items.find(item => item.key === key);
        if (item)
            return item.title;
    }
    return "All Fonts";
}

function tokenizeFontSearch(raw) {
    const s = (typeof raw === "string" ? raw : "").trim().toLowerCase();
    if (s === "")
        return [];
    const out = [];
    let i = 0;
    while (i < s.length) {
        while (i < s.length && /\s/.test(s[i]))
            ++i;
        if (i >= s.length)
            break;
        let tok = "";
        if (s[i] === "-" && i + 1 < s.length && s[i + 1] === '"') {
            tok += "-";
            i += 2;
            while (i < s.length && s[i] !== '"')
                tok += s[i++];
            if (i < s.length && s[i] === '"')
                ++i;
        } else if (s[i] === '"') {
            ++i;
            while (i < s.length && s[i] !== '"')
                tok += s[i++];
            if (i < s.length && s[i] === '"')
                ++i;
        } else {
            while (i < s.length && !/\s/.test(s[i])) {
                if (s[i] === '"') {
                    ++i;
                    while (i < s.length && s[i] !== '"')
                        tok += s[i++];
                    if (i < s.length && s[i] === '"')
                        ++i;
                } else {
                    tok += s[i++];
                }
            }
        }
        if (tok !== "" && tok !== "-")
            out.push(tok);
    }
    return out;
}

function toList(v) {
    if (Array.isArray(v))
        return v;
    if (v && typeof v === "object" && typeof v.length === "number") {
        const out = [];
        for (let i = 0; i < v.length; i++)
            out.push(v[i]);
        return out;
    }
    return [];
}

// The typefaces a place holds, those whose names (or a style's) hold every
// word, quoted phrase, -negated term, or structured token (is:mono/user/system/variable/disabled/active, script:, format:),
// and any active Filter Bar facet chips.
export function listed(families, options) {
    const familyList = toList(families);
    if (familyList.length === 0)
        return [];
    const opts = options || {};
    const section = typeof opts.section === "string" ? opts.section : "all";
    const words = tokenizeFontSearch(opts.search);
    const colName = section.startsWith("collection:") ? section.slice(11) : "";
    const members = section.startsWith("collection:")
        ? (hasKey(opts.collections, colName) ? toList(opts.collections[colName]) : [])
        : null;
    const smartTarget = section.startsWith("smart:")
        ? (toList(opts.smartCollections).find(sc => sc.id === section.slice(6)) || null)
        : null;
    const lang = section.startsWith("lang:") ? section.slice(5) : "";
    const filter = opts.filter || null;
    return familyList.filter(family => {
        if (section === "mine" && !family.user)
            return false;
        if (section === "mono" && !family.mono)
            return false;
        if (lang !== "" && !(family.langs || []).some(code => code === lang || code.startsWith(lang + "-")))
            return false;
        if (members !== null && !members.includes(family.family))
            return false;
        if (smartTarget !== null && !matchesSmartCollection(family, smartTarget))
            return false;
        if (filter) {
            if (filter.source === "user" && !family.user)
                return false;
            if (filter.source === "system" && family.user)
                return false;
            if (filter.status === "active" && family.disabled)
                return false;
            if (filter.status === "disabled" && !family.disabled)
                return false;
            if (filter.mono && !family.mono)
                return false;
            if (filter.format && filter.format !== "all") {
                const fmt = String(family.formatRaw || family.format || "").toLowerCase();
                if (filter.format === "otf" && !fmt.includes("opentype") && !fmt.includes("postscript"))
                    return false;
                if (filter.format === "ttf" && !fmt.includes("truetype"))
                    return false;
                if (filter.format === "variable" && !family.variable && !fmt.includes("variable"))
                    return false;
            }
        }
        if (words.length === 0)
            return true;
        const scriptNames = (family.scripts || []).map(k => (scripts[k] ? scripts[k].name : k)).join(" ");
        const fmtLower = String((family.formatRaw || "") + " " + (family.format || "")).toLowerCase();
        const text = (family.family + " " + (family.formatRaw || "") + " " + (family.format || "") + " " + scriptNames + " " + (family.styles || []).map(style => style.name + " " + (style.postscript || "")).join(" ")).toLowerCase();
        return words.every(rawWord => {
            let neg = false;
            let word = rawWord;
            if (word.startsWith("-") && word.length > 1) {
                neg = true;
                word = word.slice(1);
            }
            let hit = false;
            if (word === "is:mono")
                hit = !!family.mono;
            else if (word === "is:user")
                hit = !!family.user;
            else if (word === "is:system")
                hit = !family.user;
            else if (word === "is:variable")
                hit = !!family.variable || fmtLower.includes("variable");
            else if (word === "is:disabled")
                hit = !!family.disabled;
            else if (word === "is:active")
                hit = !family.disabled;
            else if (word.startsWith("script:"))
                hit = scriptNames.toLowerCase().includes(word.slice(7));
            else if (word.startsWith("format:"))
                hit = fmtLower.includes(word.slice(7));
            else
                hit = text.includes(word);
            return neg ? !hit : hit;
        });
    });
}

// Format a glyph character's Unicode scalar value, e.g. "U+0041" or "U+1F600".
export function glyphCodepoint(glyph) {
    if (!glyph || typeof glyph !== "string")
        return "";
    const cp = glyph.codePointAt(0);
    if (cp === undefined)
        return "";
    return "U+" + cp.toString(16).toUpperCase().padStart(4, "0");
}

// How many cards fit a row and how far apart they stand: at least
// `minGap`, the row filling the width.
export function columns(width, card, minGap) {
    const count = Math.max(1, Math.floor((width + minGap) / (card + minGap)));
    return { count: count, gap: count > 1 ? (width - count * card) / (count - 1) : 0 };
}

// What the size slider (0 to 1) means in each view.
export function cardSize(t) { return Math.round(115 * (0.7 + 0.6 * t)); }
export function sampleSize(t) { return Math.round(12 + 100 * t * t); }
export function listSize(t) { return Math.round(13 + 13 * t); }
export function specimenSize(t) { return Math.round(16 + 70 * t); }
export function glyphBox(t) { return Math.round(26 + 53 * t); }

// The list view's rows: a typeface, and its styles under it when it is
// opened.
export function rows(families, expanded) {
    const out = [];
    for (const family of families) {
        const open = expanded.includes(family.family);
        out.push({ kind: "family", family: family.family, open: open, styles: family.styles.length, format: family.format, user: family.user, disabled: !!family.disabled, item: family });
        if (open) {
            for (const style of family.styles)
                out.push({ kind: "style", family: family.family, style: style.name, disabled: !!family.disabled, item: family });
        }
    }
    return out;
}

// The different things said, each with how many styles say it: [{ text,
// count }], blank ones left out.
export function grouped(values) {
    const out = [];
    for (const value of values) {
        if (!value)
            continue;
        const have = out.find(entry => entry.text === value);
        if (have)
            have.count += 1;
        else
            out.push({ text: value, count: 1 });
    }
    return out;
}

// The info pane's four parts for a typeface: each [{ label, values:
// [{ text, note }] }], a row with nothing to say left out. `details` is
// the Library's (what the files say); `scripts` the family's keys.
export function info(family, details) {
    const styles = (details && details.styles) || [];
    const plain = styles[0] || {};
    const said = (label, values, counted) => {
        const groups = grouped(values);
        if (groups.length === 0)
            return null;
        return { label: label, values: groups.map(group => ({ text: String(group.text), note: counted && groups.length > 1 ? stylesText(group.count) : "" })) };
    };
    const rows = (list) => list.filter(row => row !== null);
    const writes = (family.scripts || []).filter(key => scripts[key] && key !== "emoji" && key !== "math" && key !== "braille").map(key => scripts[key].name);
    const language = [];
    if (details && details.languages && details.languages.length > 0)
        language.push({ label: "Supported", text: details.languages.join(" • ") });
    if (writes.length > 0)
        language.push({ label: "Scripts", text: writes.sort().join(" • ") });
    return {
        language: language,
        identifiers: rows([
            said("Family Name", [family.family], false),
            said("Style Name", styles.map(style => style.name), false),
            said("PostScript Name", styles.map(style => style.postscript), false),
            said("Unique Name", styles.map(style => style.unique), false),
        ]),
        usage: rows([
            said("Copyright", styles.map(style => style.copyright), true),
            said("Trademark", styles.map(style => style.trademark), true),
            said("License", styles.map(style => style.license), true),
            said("Embedding", styles.map(style => style.embedding), true),
        ]),
        details: rows([
            said("Format", styles.map(style => style.format), true),
            said("Variation Axes", styles.map(style => style.axes), true),
            said("System Font", [family.user ? "No" : "Yes"], false),
            said("Designer", styles.map(style => style.designer), true),
            said("Manufacturer", styles.map(style => style.manufacturer), true),
            said("Glyph Count", plain.glyphs ? [String(plain.glyphs)] : [], false),
            said("Location", styles.map(style => style.file), true),
            said("Version", styles.map(style => style.version), true),
        ]),
    };
}

// Collections: { name: [family] }, kept as text between launches.
export function parseCollections(text) {
    try {
        const read = JSON.parse(text || "{}");
        if (!read || typeof read !== "object" || Array.isArray(read))
            return {};
        const out = {};
        for (const name of Object.keys(read)) {
            if (name === "__proto__" || name === "prototype")
                continue;
            if (Array.isArray(read[name]))
                out[name] = read[name].filter(member => typeof member === "string");
        }
        return out;
    } catch (error) {
        return {};
    }
}
export function collectionNames(collections) {
    return Object.keys(collections || {}).sort((a, b) => a.localeCompare(b, undefined, { sensitivity: "base", numeric: true }));
}
function copied(collections) {
    const out = {};
    for (const name of Object.keys(collections || {})) {
        if (name === "__proto__" || name === "prototype")
            continue;
        if (Array.isArray(collections[name]))
            out[name] = collections[name].slice();
    }
    return out;
}
function hasKey(obj, key) {
    return !!obj && key !== "__proto__" && key !== "prototype" && Object.prototype.hasOwnProperty.call(obj, key);
}
// A name no collection has yet: "Untitled", "Untitled 2", …
export function freshName(collections, base) {
    const start = base || "Untitled";
    let name = start;
    for (let n = 2; hasKey(collections, name); ++n)
        name = start + " " + n;
    return name;
}
export function withCollection(collections, name) {
    const out = copied(collections);
    if (name && name !== "__proto__" && name !== "prototype" && !hasKey(out, name))
        out[name] = [];
    return out;
}
export function withoutCollection(collections, name) {
    const out = copied(collections);
    if (hasKey(out, name))
        delete out[name];
    return out;
}
// Renamed; a blank name, or one another collection has, changes nothing.
export function renamed(collections, from, to) {
    const name = (to || "").trim();
    if (name === "" || name === from || name === "__proto__" || name === "prototype" || !hasKey(collections, from) || hasKey(collections, name))
        return collections;
    const out = {};
    for (const key of Object.keys(collections)) {
        if (key === "__proto__" || key === "prototype")
            continue;
        if (Array.isArray(collections[key]))
            out[key === from ? name : key] = collections[key].slice();
    }
    return out;
}
export function withMember(collections, name, family) {
    const out = copied(collections);
    if (hasKey(out, name) && !out[name].includes(family))
        out[name].push(family);
    return out;
}
export function withoutMember(collections, name, family) {
    const out = copied(collections);
    if (hasKey(out, name))
        out[name] = out[name].filter(member => member !== family);
    return out;
}

// Custom sample text override: returns user text when non-empty, else the typeface's native sample.
export function customLine(family, custom) {
    const t = String(custom ?? "").trim();
    return t !== "" ? t : line(family);
}

export function customSpecimen(family, custom) {
    const t = String(custom ?? "").trim();
    return t !== "" ? t : specimen(family);
}

// Build a serializable print payload for App.makePrintPdf(model, target, paper):
// single-typeface Waterfall+Alphabet when `focus` is given, else a multi-family Catalog.
export function buildPrintModel(focus, focusStyle, listed, custom, title, opts) {
    if (focus) {
        const styleName = focusStyle || (focus.styles?.[0]?.name ?? "");
        return {
            mode: "waterfall",
            title: focus.family,
            family: focus.family,
            style: styleName,
            specimen: customSpecimen(focus, custom),
            sample: customLine(focus, custom),
        };
    }
    const locStyles = (opts && typeof opts.localizeStyles === "function") ? opts.localizeStyles : stylesText;
    return {
        mode: "catalog",
        title: title || "Font Book",
        items: (listed ?? []).map(f => ({
            family: f.family,
            style: f.styles?.[0]?.name ?? "",
            meta: locStyles(f.styles?.length ?? 0),
            sample: customLine(f, custom),
        })),
    };
}

// Detect duplicate font styles (same PostScript name or same Family + Style
// installed across multiple distinct files). Prefers keeping system copies over
// user copies so "Resolve Automatically" safely moves redundant user copies to Trash.
export function findDuplicates(families) {
    const buckets = Object.create(null);
    for (const fam of (families || [])) {
        for (const st of (fam.styles || [])) {
            const file = st.file || "";
            if (file === "")
                continue;
            const key = (st.postscript || (fam.family + "::" + (st.name || ""))).toLowerCase();
            if (!buckets[key])
                buckets[key] = { key: key, family: fam.family, style: st.name || "Regular", copies: [] };
            if (!buckets[key].copies.some(c => c.file === file))
                buckets[key].copies.push({ file: file, user: !!st.user, format: st.format || fam.format || "" });
        }
    }
    const groups = [];
    const removable = [];
    for (const key of Object.keys(buckets)) {
        const g = buckets[key];
        if (g.copies.length < 2)
            continue;
        // System copy first, then deterministic path order.
        g.copies.sort((a, b) => (a.user === b.user ? a.file.localeCompare(b.file) : a.user ? 1 : -1));
        for (let i = 0; i < g.copies.length; ++i) {
            g.copies[i].keep = (i === 0);
            if (i > 0 && g.copies[i].user && !removable.includes(g.copies[i].file))
                removable.push(g.copies[i].file);
        }
        groups.push(g);
    }
    groups.sort((a, b) => a.family.localeCompare(b.family) || a.style.localeCompare(b.style));
    return { count: groups.length, groups: groups, removable: removable };
}
