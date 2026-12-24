// Web pages (HTML), read and written through rtf.mjs's model, as a Mac's
// TextEdit opens one as formatted text and saves "Web Page (.html)". (Kept
// to the JavaScript QML's engine runs: no object spread, no ??=.)
//
// Read as Cocoa reads one (measured with textutil, macOS 27): the text is
// Times 12 where the page says nothing, a pixel is a point (and a point
// 4/3 of one), headings in their sizes and bold with their space after, a
// paragraph's space after is its bottom margin (the top margin counts only
// where the page itself says one), lists and tables become the model's,
// a link its runs' `link` (a relative one from the file's own place, one
// into the page none). Unlike Cocoa: a quote is indented whole (Cocoa
// leaves its first line out), a definition is indented, and what a list
// item holds after its first paragraph is paragraphs of their own. A
// picture (where the caller asks for them) is a run with `picture`, its
// address, at its file's own size whatever the page says, as Cocoa has
// it; the page's title and the author, company, copyright, subject,
// description and keywords its head names are the model's `info` (Cocoa
// passes the title over; we keep it). Scripts, forms and whatever CSS
// says beyond a tag, a class and an id are left out.
//
// Written as Cocoa's HTML writer does (measured the same way, and with
// NSAttributedString's writer under TextEdit's HTML Saving Options): a
// class a paragraph look (margins, alignment, indent, font) and a span
// look (font, underline, colors) in a style block, <b>, <i>, <sup>, <sub>
// and <a> as tags, lists as <ul>/<ol> by marker with a list inside a list
// beside its items, tables with a class a cell look; the document's
// properties as the title and meta elements. The Transitional kinds have
// what Strict forbids: a <font> with face, size and color around each
// stretch of one font (the class is its, not the paragraph's), <u> and
// <s>, and align on a paragraph. Beyond Cocoa: a right indent, a line
// height and a list's first number are written too. (Where a link runs
// through several fonts Cocoa puts the fonts inside the link; we put the
// link inside each font.)

import { markers, properties, attachmentChar, unmarked } from "./rtf.mjs";

const voids = new Set(["area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"]);
const rawText = new Set(["script", "style", "textarea", "title", "xmp"]);
// What ends a paragraph left open before it.
const closesP = new Set(["address", "article", "aside", "blockquote", "center", "dd", "details", "dir", "div", "dl", "dt", "fieldset", "figcaption",
    "figure", "footer", "form", "h1", "h2", "h3", "h4", "h5", "h6", "header", "hr", "li", "main", "menu", "nav", "ol", "p", "pre", "section",
    "table", "ul"]);
// Tags that are blocks of their own (a paragraph ends before and after).
const blockTags = new Set(["address", "article", "aside", "blockquote", "body", "caption", "center", "dd", "details", "dir", "div", "dl", "dt",
    "fieldset", "figcaption", "figure", "footer", "form", "h1", "h2", "h3", "h4", "h5", "h6", "header", "hr", "html", "li", "main", "menu", "nav",
    "ol", "p", "pre", "section", "summary", "table", "tbody", "td", "tfoot", "th", "thead", "tr", "ul"]);
// What a page holds that is no text of it.
const unseen = new Set(["head", "script", "style", "title", "meta", "link", "noscript", "template", "svg", "math", "iframe", "object", "embed",
    "select", "textarea", "audio", "video", "canvas", "map", "input", "button", "colgroup", "col", "base", "param", "source", "track"]);

const entities = Object.assign(Object.create(null), { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'", nbsp: "\u00a0", copy: "©", reg: "®", trade: "™", mdash: "—", ndash: "–",
    hellip: "…", lsquo: "‘", rsquo: "’", ldquo: "“", rdquo: "”", sbquo: "‚", bdquo: "„", bull: "•", middot: "·", laquo: "«", raquo: "»",
    lsaquo: "‹", rsaquo: "›", euro: "€", pound: "£", yen: "¥", cent: "¢", curren: "¤", sect: "§", para: "¶", deg: "°", plusmn: "±", times: "×",
    divide: "÷", frac12: "½", frac14: "¼", frac34: "¾", sup1: "¹", sup2: "²", sup3: "³", micro: "µ", iexcl: "¡", iquest: "¿", dagger: "†",
    Dagger: "‡", permil: "‰", prime: "′", Prime: "″", larr: "←", rarr: "→", uarr: "↑", darr: "↓", harr: "↔", lArr: "⇐", rArr: "⇒", hArr: "⇔",
    ne: "≠", le: "≤", ge: "≥", asymp: "≈", equiv: "≡", infin: "∞", minus: "−", radic: "√", sum: "∑", prod: "∏", part: "∂", int: "∫",
    alpha: "α", beta: "β", gamma: "γ", delta: "δ", epsilon: "ε", zeta: "ζ", eta: "η", theta: "θ", iota: "ι", kappa: "κ", lambda: "λ",
    mu: "μ", nu: "ν", xi: "ξ", omicron: "ο", pi: "π", rho: "ρ", sigmaf: "ς", sigma: "σ", tau: "τ", upsilon: "υ", phi: "φ", chi: "χ",
    psi: "ψ", omega: "ω", Alpha: "Α", Beta: "Β", Gamma: "Γ", Delta: "Δ", Epsilon: "Ε", Zeta: "Ζ", Eta: "Η", Theta: "Θ", Iota: "Ι",
    Kappa: "Κ", Lambda: "Λ", Mu: "Μ", Nu: "Ν", Xi: "Ξ", Omicron: "Ο", Pi: "Π", Rho: "Ρ", Sigma: "Σ", Tau: "Τ", Upsilon: "Υ", Phi: "Φ",
    Chi: "Χ", Psi: "Ψ", Omega: "Ω", ensp: "\u2002", emsp: "\u2003", thinsp: "\u2009", zwnj: "\u200c", zwj: "\u200d", lrm: "\u200e",
    rlm: "\u200f", shy: "\u00ad", spades: "♠", clubs: "♣", hearts: "♥", diams: "♦", loz: "◊", check: "✓", cross: "✗", crarr: "↵",
    frasl: "⁄", oline: "‾", forall: "∀", exist: "∃", empty: "∅", nabla: "∇", isin: "∈", notin: "∉", cap: "∩", cup: "∪", sub: "⊂",
    sup: "⊃", sube: "⊆", supe: "⊇", and: "∧", or: "∨", prop: "∝", ang: "∠", sdot: "⋅", perp: "⊥", therefore: "∴", sim: "∼", cong: "≅",
    Agrave: "À", Aacute: "Á", Acirc: "Â", Atilde: "Ã", Auml: "Ä", Aring: "Å", AElig: "Æ", Ccedil: "Ç", Egrave: "È", Eacute: "É", Ecirc: "Ê",
    Euml: "Ë", Igrave: "Ì", Iacute: "Í", Icirc: "Î", Iuml: "Ï", ETH: "Ð", Ntilde: "Ñ", Ograve: "Ò", Oacute: "Ó", Ocirc: "Ô", Otilde: "Õ",
    Ouml: "Ö", Oslash: "Ø", Ugrave: "Ù", Uacute: "Ú", Ucirc: "Û", Uuml: "Ü", Yacute: "Ý", THORN: "Þ", szlig: "ß", agrave: "à", aacute: "á",
    acirc: "â", atilde: "ã", auml: "ä", aring: "å", aelig: "æ", ccedil: "ç", egrave: "è", eacute: "é", ecirc: "ê", euml: "ë", igrave: "ì",
    iacute: "í", icirc: "î", iuml: "ï", eth: "ð", ntilde: "ñ", ograve: "ò", oacute: "ó", ocirc: "ô", otilde: "õ", ouml: "ö", oslash: "ø",
    ugrave: "ù", uacute: "ú", ucirc: "û", uuml: "ü", yacute: "ý", thorn: "þ", yuml: "ÿ", OElig: "Œ", oelig: "œ", Scaron: "Š", scaron: "š",
    Yuml: "Ÿ", fnof: "ƒ", circ: "ˆ", tilde: "˜", ordf: "ª", ordm: "º", not: "¬", macr: "¯", acute: "´", cedil: "¸", uml: "¨", brvbar: "¦" });

// WHATWG HTML5 Windows-1252 numeric character reference remapping for 0x80–0x9F.
const win1252 = Object.assign(Object.create(null), { 128: "€", 130: "‚", 131: "ƒ", 132: "„", 133: "…", 134: "†", 135: "‡", 136: "ˆ", 137: "‰", 138: "Š", 139: "‹", 140: "Œ",
    142: "Ž", 145: "‘", 146: "’", 147: "“", 148: "”", 149: "•", 150: "–", 151: "—", 152: "˜", 153: "™", 154: "š", 155: "›", 156: "œ",
    158: "ž", 159: "Ÿ" });

function decoded(text) {
    if (text.indexOf("&") < 0)
        return text;
    return text.replace(/&(#[xX][0-9a-fA-F]+|#[0-9]+|[a-zA-Z][a-zA-Z0-9]*);?/g, (all, name) => {
        if (name[0] === "#") {
            const code = name[1] === "x" || name[1] === "X" ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
            if (win1252[code] !== undefined)
                return win1252[code];
            return code > 0 && code < 0x110000 && (code < 0xd800 || code > 0xdfff) ? String.fromCodePoint(code) : "\ufffd";
        }
        return entities[name] ?? all;
    });
}

// The page as a tree, however loosely it is written: { n, a, c } an
// element (its name in small letters, its attributes, what it holds),
// { t } text.
export function tree(source) {
    const root = { n: "#root", a: {}, c: [] };
    const stack = [root];
    const top = () => stack[stack.length - 1];
    // Ends the open elements down to the nearest of `names`, unless one of
    // `walls` stands before it.
    const closeTo = (names, walls) => {
        for (let i = stack.length - 1; i > 0; --i) {
            if (names.has(stack[i].n)) {
                stack.length = i;
                return true;
            }
            if (walls.has(stack[i].n))
                return false;
        }
        return false;
    };
    const cellWalls = new Set(["td", "th", "table", "caption", "button"]);
    const attrs = /([^\s"'<>\/=]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+)))?/g;
    const n = source.length;
    let i = 0;
    while (i < n) {
        const lt = source.indexOf("<", i);
        if (lt < 0) {
            top().c.push({ t: decoded(source.slice(i)) });
            break;
        }
        if (lt > i)
            top().c.push({ t: decoded(source.slice(i, lt)) });
        if (source.startsWith("<!--", lt)) {
            const end = source.indexOf("-->", lt + 4);
            i = end < 0 ? n : end + 3;
            continue;
        }
        const next = source[lt + 1] ?? "";
        if (next === "!" || next === "?") {
            const end = source.indexOf(">", lt);
            i = end < 0 ? n : end + 1;
            continue;
        }
        if (next === "/") {
            const end = source.indexOf(">", lt);
            const name = source.slice(lt + 2, end < 0 ? n : end).trim().toLowerCase();
            i = end < 0 ? n : end + 1;
            for (let s = stack.length - 1; s > 0; --s) {
                if (stack[s].n === name) {
                    stack.length = s;
                    break;
                }
            }
            continue;
        }
        if (!/[a-zA-Z]/.test(next)) {
            top().c.push({ t: "<" });
            i = lt + 1;
            continue;
        }
        // A tag: its name, then its attributes to the > outside quotes.
        let end = lt + 1, quote = "";
        for (; end < n; ++end) {
            const ch = source[end];
            if (quote !== "")
                quote = ch === quote ? "" : quote;
            else if (ch === "\"" || ch === "'")
                quote = ch;
            else if (ch === ">")
                break;
        }
        const inside = source.slice(lt + 1, end);
        i = Math.min(n, end + 1);
        const nameMatch = /^[a-zA-Z][^\s\/>]*/.exec(inside);
        if (!nameMatch)
            continue;
        const name = nameMatch[0].toLowerCase();
        const a = Object.create(null);
        attrs.lastIndex = 0;
        const rest = inside.slice(name.length);
        for (let m = attrs.exec(rest); m; m = attrs.exec(rest)) {
            const key = m[1].toLowerCase();
            if (a[key] === undefined)
                a[key] = decoded(m[2] ?? m[3] ?? m[4] ?? "");
        }
        if (closesP.has(name))
            closeTo(new Set(["p"]), cellWalls);
        if (name === "li")
            closeTo(new Set(["li"]), new Set(["ul", "ol", "menu", "dir", "table"]));
        else if (name === "dt" || name === "dd")
            closeTo(new Set(["dt", "dd"]), new Set(["dl", "table"]));
        else if (name === "tr")
            closeTo(new Set(["tr"]), new Set(["table"]));
        else if (name === "td" || name === "th")
            closeTo(new Set(["td", "th"]), new Set(["tr", "table"]));
        else if (name === "thead" || name === "tbody" || name === "tfoot")
            closeTo(new Set(["thead", "tbody", "tfoot"]), new Set(["table"]));
        else if (name === "option")
            closeTo(new Set(["option"]), new Set(["select"]));
        const node = { n: name, a, c: [] };
        top().c.push(node);
        if (rawText.has(name)) {
            const close = new RegExp("</" + name + "\\s*>", "i");
            const found = close.exec(source.slice(i));
            const text = found ? source.slice(i, i + found.index) : source.slice(i);
            node.c.push({ t: name === "title" || name === "textarea" ? decoded(text) : text });
            i = found ? i + found.index + found[0].length : n;
        } else if (!voids.has(name) && stack.length < 256) {
            stack.push(node);
        }
    }
    return root;
}

// -- CSS, as much of it as a page's look in text needs.

const namedColors = { aliceblue: "#f0f8ff", antiquewhite: "#faebd7", aqua: "#00ffff", aquamarine: "#7fffd4", azure: "#f0ffff",
    beige: "#f5f5dc", bisque: "#ffe4c4", black: "#000000", blanchedalmond: "#ffebcd", blue: "#0000ff", blueviolet: "#8a2be2",
    brown: "#a52a2a", burlywood: "#deb887", cadetblue: "#5f9ea0", chartreuse: "#7fff00", chocolate: "#d2691e", coral: "#ff7f50",
    cornflowerblue: "#6495ed", cornsilk: "#fff8dc", crimson: "#dc143c", cyan: "#00ffff", darkblue: "#00008b", darkcyan: "#008b8b",
    darkgoldenrod: "#b8860b", darkgray: "#a9a9a9", darkgreen: "#006400", darkgrey: "#a9a9a9", darkkhaki: "#bdb76b", darkmagenta: "#8b008b",
    darkolivegreen: "#556b2f", darkorange: "#ff8c00", darkorchid: "#9932cc", darkred: "#8b0000", darksalmon: "#e9967a",
    darkseagreen: "#8fbc8f", darkslateblue: "#483d8b", darkslategray: "#2f4f4f", darkslategrey: "#2f4f4f", darkturquoise: "#00ced1",
    darkviolet: "#9400d3", deeppink: "#ff1493", deepskyblue: "#00bfff", dimgray: "#696969", dimgrey: "#696969", dodgerblue: "#1e90ff",
    firebrick: "#b22222", floralwhite: "#fffaf0", forestgreen: "#228b22", fuchsia: "#ff00ff", gainsboro: "#dcdcdc", ghostwhite: "#f8f8ff",
    gold: "#ffd700", goldenrod: "#daa520", gray: "#808080", green: "#008000", greenyellow: "#adff2f", grey: "#808080", honeydew: "#f0fff0",
    hotpink: "#ff69b4", indianred: "#cd5c5c", indigo: "#4b0082", ivory: "#fffff0", khaki: "#f0e68c", lavender: "#e6e6fa",
    lavenderblush: "#fff0f5", lawngreen: "#7cfc00", lemonchiffon: "#fffacd", lightblue: "#add8e6", lightcoral: "#f08080",
    lightcyan: "#e0ffff", lightgoldenrodyellow: "#fafad2", lightgray: "#d3d3d3", lightgreen: "#90ee90", lightgrey: "#d3d3d3",
    lightpink: "#ffb6c1", lightsalmon: "#ffa07a", lightseagreen: "#20b2aa", lightskyblue: "#87cefa", lightslategray: "#778899",
    lightslategrey: "#778899", lightsteelblue: "#b0c4de", lightyellow: "#ffffe0", lime: "#00ff00", limegreen: "#32cd32", linen: "#faf0e6",
    magenta: "#ff00ff", maroon: "#800000", mediumaquamarine: "#66cdaa", mediumblue: "#0000cd", mediumorchid: "#ba55d3",
    mediumpurple: "#9370db", mediumseagreen: "#3cb371", mediumslateblue: "#7b68ee", mediumspringgreen: "#00fa9a",
    mediumturquoise: "#48d1cc", mediumvioletred: "#c71585", midnightblue: "#191970", mintcream: "#f5fffa", mistyrose: "#ffe4e1",
    moccasin: "#ffe4b5", navajowhite: "#ffdead", navy: "#000080", oldlace: "#fdf5e6", olive: "#808000", olivedrab: "#6b8e23",
    orange: "#ffa500", orangered: "#ff4500", orchid: "#da70d6", palegoldenrod: "#eee8aa", palegreen: "#98fb98", paleturquoise: "#afeeee",
    palevioletred: "#db7093", papayawhip: "#ffefd5", peachpuff: "#ffdab9", peru: "#cd853f", pink: "#ffc0cb", plum: "#dda0dd",
    powderblue: "#b0e0e6", purple: "#800080", rebeccapurple: "#663399", red: "#ff0000", rosybrown: "#bc8f8f", royalblue: "#4169e1",
    saddlebrown: "#8b4513", salmon: "#fa8072", sandybrown: "#f4a460", seagreen: "#2e8b57", seashell: "#fff5ee", sienna: "#a0522d",
    silver: "#c0c0c0", skyblue: "#87ceeb", slateblue: "#6a5acd", slategray: "#708090", slategrey: "#708090", snow: "#fffafa",
    springgreen: "#00ff7f", steelblue: "#4682b4", tan: "#d2b48c", teal: "#008080", thistle: "#d8bfd8", tomato: "#ff6347",
    turquoise: "#40e0d0", violet: "#ee82ee", wheat: "#f5deb3", white: "#ffffff", whitesmoke: "#f5f5f5", yellow: "#ffff00",
    yellowgreen: "#9acd32" };

const hex2 = (v) => {
    const n = Number(v);
    return (Number.isFinite(n) ? Math.max(0, Math.min(255, Math.round(n))) : 0).toString(16).padStart(2, "0");
};

// A color as "#rrggbb"; "" for none (transparent, or nothing we know).
export function colorOf(value) {
    const v = (value ?? "").trim().toLowerCase();
    let m;
    if ((m = /^#([0-9a-f]{3,8})$/.exec(v))) {
        const h = m[1];
        if (h.length === 4 && h[3] === "0")
            return "";
        if (h.length === 3 || h.length === 4)
            return "#" + h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
        if (h.length === 8 && h.slice(6) === "00")
            return "";
        return h.length === 6 || h.length === 8 ? "#" + h.slice(0, 6) : "";
    }
    if ((m = /^rgba?\(\s*([0-9.]+%?)[\s,]+([0-9.]+%?)[\s,]+([0-9.]+%?)(?:[\s,\/]+([0-9.]+%?))?\s*\)$/.exec(v))) {
        if (m[4] !== undefined && parseFloat(m[4]) === 0)
            return "";
        const part = (s) => s.endsWith("%") ? parseFloat(s) * 2.55 : parseFloat(s);
        const r = part(m[1]), g = part(m[2]), b = part(m[3]);
        if (!Number.isFinite(r) || !Number.isFinite(g) || !Number.isFinite(b))
            return "";
        return "#" + hex2(r) + hex2(g) + hex2(b);
    }
    if ((m = /^hsla?\(\s*([+-]?[0-9.]+)(deg|rad|grad|turn)?[\s,]+([0-9.]+)%[\s,]+([0-9.]+)%(?:[\s,\/]+([0-9.]+%?))?\s*\)$/.exec(v))) {
        if (m[5] !== undefined && parseFloat(m[5]) === 0)
            return "";
        let h = parseFloat(m[1]);
        const sv = parseFloat(m[3]), lv = parseFloat(m[4]);
        if (!Number.isFinite(h) || !Number.isFinite(sv) || !Number.isFinite(lv))
            return "";
        if (m[2] === "rad") h = h * 180 / Math.PI;
        else if (m[2] === "grad") h = h * 0.9;
        else if (m[2] === "turn") h = h * 360;
        const s = Math.max(0, Math.min(1, sv / 100));
        const l = Math.max(0, Math.min(1, lv / 100));
        const c = (1 - Math.abs(2 * l - 1)) * s;
        const hp = (((h % 360) + 360) % 360) / 60;
        const x = c * (1 - Math.abs((hp % 2) - 1));
        let r = 0, g = 0, b = 0;
        if (hp < 1) { r = c; g = x; }
        else if (hp < 2) { r = x; g = c; }
        else if (hp < 3) { g = c; b = x; }
        else if (hp < 4) { g = x; b = c; }
        else if (hp < 5) { r = x; b = c; }
        else { r = c; b = x; }
        const m0 = l - c / 2;
        return "#" + hex2((r + m0) * 255) + hex2((g + m0) * 255) + hex2((b + m0) * 255);
    }
    // (An attribute's color may be six letters with no #.)
    if (/^[0-9a-f]{6}$/.test(v))
        return "#" + v;
    return Object.prototype.hasOwnProperty.call(namedColors, v) ? namedColors[v] : "";
}

// A length in points (a pixel is one, as Cocoa reads them); em and % of
// `em`; undefined for what isn't one.
function lengthOf(value, em) {
    const m = /^([+-]?[0-9]*\.?[0-9]+)(px|pt|pc|in|cm|mm|em|rem|ex|%)?$/.exec((value ?? "").trim().toLowerCase());
    if (!m)
        return undefined;
    const v = parseFloat(m[1]);
    switch (m[2]) {
    case "pt": return v * 4 / 3;
    case "pc": return v * 16;
    case "in": return v * 96;
    case "cm": return v * 96 / 2.54;
    case "mm": return v * 96 / 25.4;
    case "em": return v * em;
    case "rem": return v * 12;
    case "ex": return v * em / 2;
    case "%": return v * em / 100;
    default: return v;
    }
}

// The parts of a value between spaces, brackets and quotes kept whole.
function parts(value) {
    const out = [];
    let depth = 0, quote = "", now = "";
    for (const ch of value) {
        if (quote !== "") {
            quote = ch === quote ? "" : quote;
            now += ch;
        } else if (ch === "\"" || ch === "'") {
            quote = ch;
            now += ch;
        } else if (ch === "(") {
            ++depth;
            now += ch;
        } else if (ch === ")") {
            --depth;
            now += ch;
        } else if (/\s/.test(ch) && depth <= 0) {
            if (now !== "")
                out.push(now);
            now = "";
        } else {
            now += ch;
        }
    }
    if (now !== "")
        out.push(now);
    return out;
}

const sides = ["top", "right", "bottom", "left"];
const borderStyles = new Set(["none", "hidden", "solid", "dashed", "dotted", "double", "groove", "ridge", "inset", "outset"]);
const borderWidths = Object.assign(Object.create(null), { thin: "1px", medium: "3px", thick: "5px" });
const listTypes = Object.assign(Object.create(null), { disc: "disc", circle: "circle", square: "square", decimal: "decimal", "decimal-leading-zero": "decimal",
    "lower-alpha": "lower-alpha", "lower-latin": "lower-alpha", "upper-alpha": "upper-alpha", "upper-latin": "upper-alpha",
    "lower-roman": "lower-roman", "upper-roman": "upper-roman", none: "none" });

// Declarations as { property: value }, shorthands spelled out.
export function declarations(text) {
    const out = Object.create(null);
    if (typeof text !== "string")
        return out;
    const four = (prefix, suffix, values) => {
        if (values.length < 1 || values.length > 4)
            return;
        const v = [values[0], values[1] ?? values[0], values[2] ?? values[0], values[3] ?? values[1] ?? values[0]];
        sides.forEach((side, i) => out[prefix + side + suffix] = v[i]);
    };
    const border = (side, value) => {
        for (const part of parts(value)) {
            const low = part.toLowerCase();
            const target = side === "" ? sides : [side];
            if (borderStyles.has(low))
                target.forEach(s => out["border-" + s + "-style"] = low);
            else if (borderWidths[low] || lengthOf(low, 12) !== undefined)
                target.forEach(s => out["border-" + s + "-width"] = borderWidths[low] ?? low);
            else
                target.forEach(s => out["border-" + s + "-color"] = part);
        }
    };
    for (const one of text.split(";")) {
        const colon = one.indexOf(":");
        if (colon < 0)
            continue;
        const name = one.slice(0, colon).trim().toLowerCase();
        const value = one.slice(colon + 1).replace(/!\s*important\s*$/i, "").trim();
        if (name === "" || value === "")
            continue;
        if (name === "margin" || name === "padding") {
            four(name + "-", "", parts(value));
        } else if (name === "border-width" || name === "border-color" || name === "border-style") {
            four("border-", name.slice(6), parts(value));
        } else if (name === "border") {
            border("", value);
        } else if (/^border-(top|right|bottom|left)$/.test(name)) {
            border(name.slice(7), value);
        } else if (name === "background") {
            for (const part of parts(value))
                if (colorOf(part) !== "" || part.toLowerCase() === "transparent")
                    out["background-color"] = part;
        } else if (name === "font") {
            // [style] [variant] [weight] size[/line-height] family…
            const list = parts(value);
            let at = 0;
            for (; at < list.length; ++at) {
                const low = list[at].toLowerCase();
                if (low === "italic" || low === "oblique")
                    out["font-style"] = "italic";
                else if (low === "bold" || low === "bolder" || /^[1-9]00$/.test(low))
                    out["font-weight"] = low;
                else if (low !== "normal" && low !== "small-caps" && low !== "lighter")
                    break;
            }
            if (at < list.length) {
                const size = list[at].split("/");
                out["font-size"] = size[0];
                if (size[1])
                    out["line-height"] = size[1];
                if (at + 1 < list.length)
                    out["font-family"] = list.slice(at + 1).join(" ");
            }
        } else if (name === "list-style") {
            for (const part of parts(value))
                if (listTypes[part.toLowerCase()] !== undefined)
                    out["list-style-type"] = part.toLowerCase();
        } else {
            out[name] = value;
        }
    }
    return out;
}

// A style sheet's rules whose selectors are a tag, classes and an id
// (p, .note, p.p1, #top, *): { tag, classes, id, weight, set }.
export function sheet(text) {
    const rules = [];
    const source = text.replace(/\/\*[^]*?\*\//g, "").replace(/<!--|-->/g, "");
    let i = 0;
    while (i < source.length) {
        const open = source.indexOf("{", i);
        if (open < 0)
            break;
        const head = source.slice(i, open).trim();
        // (A block of blocks, @media: left out whole.)
        let depth = 1, end = open + 1;
        for (; end < source.length && depth > 0; ++end)
            depth += source[end] === "{" ? 1 : source[end] === "}" ? -1 : 0;
        i = end;
        if (head.startsWith("@"))
            continue;
        const set = declarations(source.slice(open + 1, end - 1));
        for (const one of head.split(",")) {
            const m = /^(\*|[a-zA-Z][a-zA-Z0-9]*)?((?:[.#][-_a-zA-Z0-9]+)*)$/.exec(one.trim());
            if (!m || (m[1] === undefined && m[2] === ""))
                continue;
            const classes = [];
            let id = "";
            for (const piece of m[2].match(/[.#][-_a-zA-Z0-9]+/g) ?? []) {
                if (piece[0] === ".")
                    classes.push(piece.slice(1));
                else
                    id = piece.slice(1);
            }
            const tag = m[1] === undefined || m[1] === "*" ? "" : m[1].toLowerCase();
            rules.push({ tag, classes, id, weight: (id !== "" ? 100 : 0) + classes.length * 10 + (tag !== "" ? 1 : 0), set });
        }
    }
    return rules;
}

const typeAttrs = Object.assign(Object.create(null), { "1": "decimal", a: "lower-alpha", A: "upper-alpha", i: "lower-roman", I: "upper-roman" });
const generic = Object.assign(Object.create(null), { serif: "Times", "sans-serif": "Helvetica", monospace: "Courier", cursive: "Apple Chancery", fantasy: "Papyrus",
    "system-ui": "Helvetica", "-apple-system": "Helvetica", "ui-sans-serif": "Helvetica", "ui-serif": "Times", "ui-monospace": "Courier" });
const keywordSizes = Object.assign(Object.create(null), { "xx-small": 7.2, "x-small": 9, small: 10.67, medium: 12, large: 14.4, "x-large": 18, "xx-large": 24, "xxx-large": 36 });
// <font size>, 1 to 7.
const fontSizes = [7.5, 9.75, 12, 13.5, 18, 24, 36];
// A heading's size in em, and its space after in em of that.
const headings = Object.assign(Object.create(null), { h1: [2, 0.67], h2: [1.5, 0.83], h3: [1.17, 1], h4: [1, 1.33], h5: [0.83, 1.67], h6: [0.67, 2.33] });
const alignments = Object.assign(Object.create(null), { left: "left", start: "left", center: "center", "-webkit-center": "center", right: "right", end: "right", justify: "justify" });

/** The model of a page. `base` is the page's own address (file:///…), for
 *  the links and pictures that are written from it. With
 *  `options.pictures` a picture is a run of its own (`picture` its
 *  address, a file's or a data: one; its text the attachment's mark),
 *  for the caller to fetch and make an attachment of. */
export function parse(source, base, options) {
    const pictures = options?.pictures === true;
    const root = tree(source);
    // The page's own rules, in the order they stand.
    let rules = [];
    const gather = (node) => {
        for (const c of node.c ?? []) {
            if (c.n === "style")
                rules = rules.concat(sheet(c.c.map(t => t.t ?? "").join("")));
            else if (c.n)
                gather(c);
        }
    };
    gather(root);
    rules = rules.map((rule, i) => ({ rule, i })).sort((a, b) => a.rule.weight - b.rule.weight || a.i - b.i).map(x => x.rule);
    const said = (node) => {
        const out = {};
        const classes = (node.a.class ?? "").split(/\s+/);
        for (const rule of rules) {
            if ((rule.tag === "" || rule.tag === node.n) && (rule.id === "" || rule.id === node.a.id) && rule.classes.every(c => classes.includes(c)))
                Object.assign(out, rule.set);
        }
        if (node.a.style)
            Object.assign(out, declarations(node.a.style));
        return out;
    };

    const paragraphs = [];
    let now = null;        // the paragraph being filled
    let broke = false;     // it ends in a line break
    let lists = 0, tables = 0;
    // (A page's text has no kerning, as Cocoa reads one: the room
    // between its letters is what the page says, or none.)
    const shape = (look) => {
        const out = { family: look.family, size: Math.round(look.size * 100) / 100, bold: look.bold, italic: look.italic,
                      underline: look.underline, strike: look.strike, color: look.color, background: look.background,
                      script: look.script, kern: look.kern ?? 0 };
        if (look.rise)
            out.rise = look.rise;
        if (look.ligature !== undefined)
            out.ligature = look.ligature;
        if (look.outline)
            out.outline = true;
        return out;
    };
    const begin = (look, box) => {
        now = { align: look.align, left: box.left, first: box.first, right: box.right, before: box.before, after: 0, spacing: look.spacing,
                tabs: [], list: box.list ? Object.assign({}, box.list) : null, runs: [] };
        if (look.rtl)
            now.direction = "rtl";
        if (look.line > 0)
            now.lineMin = now.lineMax = look.line;
        if (box.list || box.item) {
            // (A list sets its items' indents itself, as rtf.mjs has it; what
            // an item holds after its first paragraph stands under it.)
            now.left = box.list ? 0 : now.left;
            now.first = 0;
        }
        if (box.cell)
            now.cell = Object.assign({}, box.cell);
        box.before = 0;
        box.list = null;
        broke = false;
    };
    const end = (look) => {
        if (!now)
            return;
        // (Spaces at a line's end aren't shown, nor a break at a block's.)
        const runs = now.runs;
        if (runs.length > 0 && runs[runs.length - 1].text.endsWith("\u2028") && !runs[runs.length - 1].kept)
            runs[runs.length - 1].text = runs[runs.length - 1].text.slice(0, -1);
        while (runs.length > 0 && !runs[runs.length - 1].kept && /^ *$/.test(runs[runs.length - 1].text) && runs.length > 1)
            runs.pop();
        if (runs.length > 0 && !runs[runs.length - 1].kept)
            runs[runs.length - 1].text = runs[runs.length - 1].text.replace(/ +$/, "");
        // (Kept spaces were runs of their own: one again with what they are like.)
        for (let i = runs.length - 1; i >= 0; --i) {
            delete runs[i].kept;
            if (i + 1 < runs.length && !runs[i].picture && !runs[i + 1].picture && Object.keys(runs[i]).length === Object.keys(runs[i + 1]).length
                && Object.keys(runs[i]).every(k => k === "text" || runs[i][k] === runs[i + 1][k])) {
                runs[i].text += runs[i + 1].text;
                runs.splice(i + 1, 1);
            }
        }
        if (runs.length === 0)
            runs.push(Object.assign({ text: "" }, shape(look)));
        paragraphs.push(now);
        now = null;
        broke = false;
    };
    const put = (text, look, box, kept) => {
        if (text === "")
            return;
        if (!now)
            begin(look, box);
        const format = shape(look);
        const last = now.runs[now.runs.length - 1];
        if (last && !last.picture && !!last.kept === kept && (last.link ?? "") === look.link && Object.keys(format).every(k => last[k] === format[k])
                && ["rise", "ligature", "outline"].every(k => last[k] === format[k])) {
            last.text += text;
            return;
        }
        const run = Object.assign({ text }, format);
        if (look.link !== "")
            run.link = look.link;
        if (kept)
            run.kept = true;
        now.runs.push(run);
    };
    // Text as a page shows it: runs of spaces and line ends are one space,
    // and none at a line's start.
    const words = (text, look, box) => {
        if (look.pre) {
            const lines = text.replace(/\r\n?/g, "\n").split("\n");
            lines.forEach((line, i) => {
                if (i > 0) {
                    if (!now)
                        begin(look, box);
                    end(look);
                    if (i === lines.length - 1 && line === "")
                        return;
                    begin(look, box);
                }
                put(line, look, box, true);
            });
            return;
        }
        // (Spaces with no-break ones among them are spaces that were to be
        // kept, each of them: so Cocoa writes two spaces, and so do we.)
        text.split(/([ \u00a0]*(?:\u00a0 | \u00a0)[ \u00a0]*)/).forEach((piece, i) => {
            if (i % 2 === 1) {
                put(" ".repeat(piece.length), look, box, true);
                return;
            }
            let flat = piece.replace(/[ \t\n\r\f]+/g, " ");
            const last = now && now.runs.length > 0 ? now.runs[now.runs.length - 1].text : "";
            if (flat.startsWith(" ") && (!now || last === "" || last.endsWith(" ") || last.endsWith("\u2028")))
                flat = flat.slice(1);
            put(flat, look, box, false);
        });
    };

    const address = (href, allowDataImage) => {
        const to = String(href ?? "").trim();
        const flat = to.replace(/[\x00-\x20]+/g, "");
        if (to === "" || to.startsWith("#") || /^(?:javascript|vbscript):/i.test(flat))
            return "";
        if (/^data:/i.test(flat) && !(allowDataImage && /^data:image\/(?!svg)/i.test(flat)))
            return "";
        if (/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(to))
            return to;
        if (!base)
            return to;
        if (to.startsWith("//"))
            return (/^[a-zA-Z][a-zA-Z0-9+.-]*:/.exec(base) ?? ["https:"])[0] + to;
        const origin = /^[a-zA-Z][a-zA-Z0-9+.-]*:\/\/[^\/]*/.exec(base)?.[0] ?? "";
        const folder = base.slice(origin.length).replace(/[?#][^]*$/, "").replace(/[^\/]*$/, "");
        const stack = [];
        for (const piece of (to.startsWith("/") ? to : folder + to).split("/")) {
            if (piece === "..")
                stack.pop();
            else if (piece !== ".")
                stack.push(piece);
        }
        return origin + "/" + stack.filter((piece, i) => piece !== "" || i === stack.length - 1).join("/");
    };

    // An element's look: its parent's, what the tag itself means, then
    // what the page's rules and its own style say.
    const lookOf = (node, parent, css) => {
        const look = Object.assign({}, parent);
        const tag = node.n;
        switch (tag) {
        case "b": case "strong": case "th": look.bold = true; break;
        case "i": case "em": case "cite": case "var": case "dfn": case "address": look.italic = true; break;
        case "u": case "ins": look.underline = true; break;
        case "s": case "strike": case "del": look.strike = true; break;
        case "code": case "kbd": case "samp": case "tt": case "pre": case "xmp": case "listing":
            look.family = "Courier";
            if (parent.size === 12)
                look.size = 13;
            break;
        case "sup": look.script = "super"; break;
        case "sub": look.script = "sub"; break;
        case "small": look.size = parent.size * 5 / 6; break;
        case "big": look.size = parent.size * 1.2; break;
        case "mark": look.background = "#ffff00"; break;
        case "center": look.align = "center"; break;
        case "a":
            if (node.a.href !== undefined)
                look.link = address(node.a.href);
            break;
        case "font": {
            if (node.a.color && colorOf(node.a.color) !== "")
                look.color = colorOf(node.a.color);
            if (node.a.face)
                look.family = familyOf(node.a.face, look.family);
            const size = /^([+-]?)([0-9]+)$/.exec((node.a.size ?? "").trim());
            if (size) {
                const at = size[1] === "" ? Number(size[2]) : 3 + Number(size[1] + size[2]);
                look.size = fontSizes[Math.max(1, Math.min(7, at)) - 1];
            }
            break;
        }
        default:
            if (headings[tag]) {
                // (Shown to the half point; its space after goes by the size itself.)
                look.bold = true;
                look.exact = Math.max(9, parent.size * headings[tag][0]);
                look.size = Math.round(look.exact * 2) / 2;
            } else if (tag === "body" && colorOf(node.a.text) !== "") {
                look.color = colorOf(node.a.text);
            }
        }
        if (tag === "pre" || tag === "xmp" || tag === "listing" || tag === "textarea")
            look.pre = true;
        if (tag === "th")
            look.align = "center";
        if (node.a.align && alignments[node.a.align.toLowerCase()] && tag !== "table" && tag !== "img")
            look.align = alignments[node.a.align.toLowerCase()];

        let v;
        if (!headings[tag])
            look.exact = undefined;
        if ((v = css["font-size"]) !== undefined) {
            const low = v.toLowerCase();
            const size = keywordSizes[low] ?? (low === "smaller" ? parent.size * 5 / 6 : low === "larger" ? parent.size * 1.2 : lengthOf(low, parent.size));
            if (size !== undefined && Number.isFinite(size) && size > 0) {
                look.size = Math.max(1, Math.min(2000, size));
                look.exact = undefined;
            }
        }
        if ((v = css["font-family"]) !== undefined)
            look.family = familyOf(v, look.family);
        if ((v = css["font-weight"]) !== undefined)
            look.bold = /^(bold|bolder|[6-9]00)$/i.test(v) ? true : /^(normal|lighter|[1-5]00)$/i.test(v) ? false : look.bold;
        if ((v = css["font-style"]) !== undefined)
            look.italic = /^(italic|oblique)/i.test(v);
        for (const name of ["text-decoration", "text-decoration-line"]) {
            if ((v = css[name]) === undefined)
                continue;
            const low = v.toLowerCase();
            if (/\bnone\b/.test(low))
                look.underline = look.strike = false;
            look.underline = look.underline || low.includes("underline");
            look.strike = look.strike || low.includes("line-through");
        }
        if ((v = css["color"]) !== undefined && colorOf(v) !== "")
            look.color = colorOf(v);
        if ((v = css["background-color"]) !== undefined && !blockTags.has(tag))
            look.background = colorOf(v);
        if ((v = css["vertical-align"]) !== undefined && !blockTags.has(tag)) {
            // (A measure moves the baseline, as Cocoa writes one moved.)
            const by = /^(super|sub|baseline)$/i.test(v) ? undefined : lengthOf(v.toLowerCase(), look.size);
            look.script = v === "super" ? "super" : v === "sub" ? "sub" : look.script;
            if (by !== undefined || /^baseline$/i.test(v))
                look.rise = Math.round((by ?? 0) * 2) / 2;
        }
        if ((v = css["letter-spacing"]) !== undefined) {
            const apart = /^normal$/i.test(v) ? 0 : lengthOf(v.toLowerCase(), look.size);
            if (apart !== undefined)
                look.kern = Math.round(apart * 100) / 100;
        }
        if ((v = css["font-variant-ligatures"]) !== undefined)
            look.ligature = /\b(none|no-common-ligatures)\b/i.test(v) ? 0 : /\bdiscretionary-ligatures\b/i.test(v) ? 2 : undefined;
        if ((v = css["-webkit-text-stroke"] ?? css["-webkit-text-stroke-width"]) !== undefined) {
            const wide = /(-?[0-9.]+)(px|pt|em)?/.exec(v);
            look.outline = wide !== null && parseFloat(wide[1]) > 0;
        }
        if ((v = (css["direction"] ?? node.a.dir)) !== undefined && /^(rtl|ltr)$/i.test(v))
            look.rtl = /^rtl$/i.test(v);
        if ((v = css["text-align"]) !== undefined && alignments[v.toLowerCase()])
            look.align = alignments[v.toLowerCase()];
        if ((v = css["white-space"]) !== undefined)
            look.pre = /^pre/i.test(v) && !/^pre-line$/i.test(v);
        if ((v = css["line-height"]) !== undefined) {
            // (A browser's single line is about 1.2 of the font's size.)
            const low = v.toLowerCase(), plain = /^[0-9.]+$/.test(low) ? parseFloat(low) : low.endsWith("%") ? parseFloat(low) / 100 : undefined;
            const length = plain === undefined ? lengthOf(low, look.size) : undefined;
            const ratio = low === "normal" ? 1.2 : plain ?? (length !== undefined ? length / look.size : undefined);
            // (A measure of its own is the line's height, that exactly:
            // what Cocoa writes for a paragraph's least.)
            if (length !== undefined && length > 0 && /(px|pt)$/.test(low)) {
                look.line = Math.round(length * 100) / 100;
                look.spacing = 1;
            } else if (ratio !== undefined && ratio > 0) {
                look.spacing = Math.max(0.5, Math.min(5, Math.round(ratio / 1.2 * 100) / 100));
                look.line = 0;
            }
        }
        if ((v = css["list-style-type"]) !== undefined && listTypes[v.toLowerCase()] !== undefined)
            look.marker = listTypes[v.toLowerCase()];
        look.hidden = /^none$/i.test(css["display"] ?? "") || /^hidden$/i.test(css["visibility"] ?? "") || node.a.hidden !== undefined;
        return look;
    };

    // A cell's look in the model: its lines, fill, width and where its
    // text stands.
    const cellOf = (node, css, look, table, row, rowCss, at, r, rows, columns) => {
        const edges = [];
        const framed = Number(table.a.border ?? 0) > 0;
        for (const side of ["top", "left", "bottom", "right"]) {
            const style = (css["border-" + side + "-style"] ?? (css["border-" + side + "-width"] !== undefined ? "solid" : "")).toLowerCase();
            let w = style === "" ? (framed ? 1 : 0) : style === "none" || style === "hidden" ? 0 : lengthOf(css["border-" + side + "-width"] ?? "3px", look.size) ?? 1;
            const color = colorOf(css["border-" + side + "-color"]) || (w > 0 ? colorOf(table.a.bordercolor) || "#000000" : "");
            if ((css["border-" + side + "-color"] ?? "").toLowerCase() === "transparent")
                w = 0;
            edges.push({ w: Math.max(0, Math.round(w * 100) / 100), color: w > 0 ? color : "" });
        }
        const alike = edges.every(e => e.w === edges[0].w && e.color === edges[0].color);
        const widest = edges.reduce((a, b) => b.w > a.w ? b : a, edges[0]);
        const fill = colorOf(css["background-color"]) || colorOf(node.a.bgcolor) || colorOf(rowCss["background-color"]) || colorOf(row.a.bgcolor)
            || colorOf(table.a.bgcolor);
        const wide = lengthOf(css["width"] ?? "", 0) ?? (/^[0-9.]+$/.test(node.a.width ?? "") ? parseFloat(node.a.width) : 0);
        const stands = (css["vertical-align"] ?? node.a.valign ?? row.a.valign ?? "middle").toLowerCase();
        const cell = { table: at, row: r, column: 0, rows, columns, width: (css["width"] ?? "").trim().endsWith("%") ? 0 : Math.max(0, Math.round(wide * 100) / 100),
                       border: widest.w, borderColor: widest.color || "#000000", fill,
                       valign: stands === "top" || stands === "bottom" || stands === "baseline" ? stands : "middle" };
        if (!alike)
            cell.edges = edges;
        return cell;
    };

    // A row of a table that stands in another's cell: its cells' words with
    // tabs between (the model has no table in a table).
    const flat = (node, look, box) => {
        for (const c of node.c) {
            if (c.t !== undefined) {
                if (!/^\s*$/.test(c.t))
                    words(c.t, look, box);
                continue;
            }
            const css = said(c), inner = lookOf(c, look, css);
            if (inner.hidden || unseen.has(c.n))
                continue;
            if (c.n === "tr") {
                end(look);
                let first = true;
                for (const cell of c.c) {
                    if (cell.n !== "td" && cell.n !== "th")
                        continue;
                    if (!first)
                        put("\t", look, box, true);
                    first = false;
                    if (!now)
                        begin(look, box);
                    flat(cell, lookOf(cell, inner, said(cell)), box);
                }
                end(look);
            } else if (c.n === "br") {
                put(" ", inner, box, false);
            } else {
                flat(c, inner, box);
            }
        }
    };

    const table = (node, look, box) => {
        end(look);
        if (box.cell) {
            flat(node, look, box);
            end(look);
            return;
        }
        const at = ++tables;
        // The rows, through the groups they may be in; a caption is a
        // paragraph over the table.
        const rows = [];
        const collect = (parent) => {
            for (const c of parent.c) {
                if (c.n === "tr")
                    rows.push(c);
                else if (c.n === "thead" || c.n === "tbody" || c.n === "tfoot")
                    collect(c);
                else if (c.n === "caption") {
                    const inner = lookOf(c, look, said(c));
                    inner.align = "center";
                    walk(c, inner, { left: box.left, first: 0, right: box.right, before: 0, list: null, item: false, cell: null, level: box.level });
                    end(inner);
                }
            }
        };
        collect(node);
        const taken = []; // by row: the columns in use
        const made = [];
        let columns = 0;
        rows.forEach((row, r) => {
            // (A table's text starts at the left, whatever is around it.)
            const rowCss = said(row), rowLook = lookOf(row, Object.assign({}, look, { align: "left" }), rowCss);
            taken[r] = taken[r] ?? [];
            let c = 0;
            for (const cellNode of row.c) {
                if (cellNode.n !== "td" && cellNode.n !== "th")
                    continue;
                while (taken[r][c])
                    ++c;
                const css = said(cellNode), cellLook = lookOf(cellNode, rowLook, css);
                const across = Math.max(1, Math.min(64, parseInt(cellNode.a.colspan ?? "1", 10) || 1));
                const down = Math.max(1, Math.min(rows.length - r, parseInt(cellNode.a.rowspan ?? "1", 10) || 1));
                for (let y = r; y < r + down; ++y) {
                    taken[y] = taken[y] ?? [];
                    for (let x = c; x < c + across; ++x)
                        taken[y][x] = true;
                }
                const cell = cellOf(cellNode, css, cellLook, node, row, rowCss, at, r, down, across);
                cell.column = c;
                const from = paragraphs.length;
                walk(cellNode, cellLook, { left: 0, first: 0, right: 0, before: 0, list: null, item: false, cell, level: -1 });
                end(cellLook);
                if (paragraphs.length === from) {
                    begin(cellLook, { left: 0, first: 0, right: 0, before: 0, list: null, item: false, cell });
                    end(cellLook);
                }
                made.push({ r, c, from, to: paragraphs.length });
                c += across;
                columns = Math.max(columns, c);
            }
        });
        // A place no cell takes is an empty one, so each row is whole; and
        // the cells in their order, whatever spans moved them.
        const cells = paragraphs.splice(made.length > 0 ? made[0].from : paragraphs.length);
        const start = made.length > 0 ? made[0].from : 0;
        const pieces = made.map(m => ({ r: m.r, c: m.c, paras: cells.slice(m.from - start, m.to - start) }));
        for (let r = 0; r < rows.length; ++r) {
            for (let c = 0; c < columns; ++c) {
                if (taken[r]?.[c])
                    continue;
                const empty = { align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null,
                                runs: [Object.assign({ text: "" }, shape(look))],
                                cell: { table: at, row: r, column: c, rows: 1, columns: 1, width: 0, border: 0, borderColor: "#000000", fill: "",
                                        valign: "middle" } };
                pieces.push({ r, c, paras: [empty] });
            }
        }
        pieces.sort((a, b) => a.r - b.r || a.c - b.c);
        for (const piece of pieces)
            for (const p of piece.paras)
                paragraphs.push(p);
    };

    // What an element holds, down the page.
    function walk(node, look, box) {
        for (const c of node.c) {
            if (c.t !== undefined) {
                words(c.t, look, box);
                continue;
            }
            const tag = c.n;
            if (unseen.has(tag))
                continue;
            const css = said(c);
            const inner = lookOf(c, look, css);
            if (inner.hidden)
                continue;
            if (tag === "br") {
                if (!now)
                    begin(look, box);
                put("\u2028", look, box, false);
                continue;
            }
            if (tag === "img") {
                const from = pictures ? address(c.a.src ?? "", true) : "";
                if (from !== "") {
                    if (!now)
                        begin(look, box);
                    const run = Object.assign({ text: attachmentChar }, shape(inner), { picture: from, kept: true });
                    if (inner.link !== "")
                        run.link = inner.link;
                    now.runs.push(run);
                }
                continue;
            }
            if (tag === "html" || tag === "body") {
                walk(c, inner, box);
                continue;
            }
            // (Cocoa's spaces kept: no-break ones, to be spaces again.)
            if (tag === "span" && /(^|\s)Apple-converted-space(\s|$)/.test(c.a.class ?? "")) {
                put(c.c.map(t => t.t ?? "").join("").replace(/\u00a0/g, " "), inner, box, true);
                continue;
            }
            if (inner.pre && !look.pre && c.c.length > 0 && c.c[0].t !== undefined)
                c.c[0].t = c.c[0].t.replace(/^\r?\n/, "");
            if (tag === "q") {
                put("“", inner, box, false);
                walk(c, inner, box);
                put("”", inner, box, false);
                continue;
            }
            const display = (css["display"] ?? "").toLowerCase();
            const isBlock = display === "" ? blockTags.has(tag) : !/^inline/.test(display) && display !== "contents";
            if (!isBlock) {
                walk(c, inner, box);
                continue;
            }
            end(look);
            if (tag === "table") {
                table(c, inner, box);
                continue;
            }
            if (tag === "hr") {
                begin(inner, box);
                end(inner);
                continue;
            }
            // Its margins: the left and right ones move its text in, the
            // bottom one is the space after its last paragraph, the top
            // one the space before its first where the page says one.
            const em = inner.size;
            const own = { left: box.left, first: 0, right: box.right, before: box.before, list: box.list, item: box.item, cell: box.cell, level: box.level,
                          listId: box.listId };
            let after = 0;
            if (tag === "p")
                after = em;
            else if (headings[tag])
                after = Math.floor((inner.exact ?? em) * headings[tag][1] * 20 + 1e-6) / 20;
            else if (tag === "blockquote" || tag === "figure") {
                own.left += 40;
                own.right += 40;
                after = em;
            } else if (tag === "dd") {
                own.left += 40;
            }
            let v;
            if ((v = lengthOf(css["margin-left"], em)) !== undefined)
                own.left = box.left + Math.max(0, v);
            if ((v = lengthOf(css["padding-left"], em)) !== undefined && tag !== "ul" && tag !== "ol" && tag !== "td" && tag !== "th")
                own.left += Math.max(0, v);
            if ((v = lengthOf(css["margin-right"], em)) !== undefined)
                own.right = box.right + Math.max(0, v);
            if ((v = lengthOf(css["margin-bottom"], em)) !== undefined)
                after = Math.max(0, v);
            if ((v = lengthOf(css["margin-top"], em)) !== undefined)
                own.before = Math.max(own.before, v);
            if ((v = lengthOf(css["text-indent"], em)) !== undefined)
                own.first = v;
            own.left = Math.round(own.left * 100) / 100;
            own.right = Math.round(own.right * 100) / 100;

            const from = paragraphs.length;
            if (tag === "ul" || tag === "ol" || tag === "menu" || tag === "dir") {
                const level = Math.min(8, box.level + 1);
                const typed = typeAttrs[c.a.type ?? ""] ?? listTypes[(c.a.type ?? "").toLowerCase()];
                const usual = tag === "ol" ? "decimal" : ["disc", "circle", "square"][Math.min(level, 2)];
                // (A marker the list itself names; one it inherits only if
                // it is of the list's kind.)
                const named = listTypes[(css["list-style-type"] ?? "").toLowerCase()];
                inner.marker = named ?? typed ?? usual;
                // (A list in a list is a deeper level of the same one.)
                const id = box.level >= 0 && box.listId ? box.listId : ++lists;
                const start = parseInt(c.a.start ?? "", 10);
                for (const item of c.c) {
                    if (item.t !== undefined) {
                        if (!/^\s*$/.test(item.t))
                            words(item.t, inner, own);
                        continue;
                    }
                    if (item.n !== "li") {
                        walk({ n: "#", a: {}, c: [item] }, inner, Object.assign({}, own, { level, listId: id }));
                        continue;
                    }
                    end(inner);
                    const itemCss = said(item), itemLook = lookOf(item, inner, itemCss);
                    if (itemLook.hidden)
                        continue;
                    const marker = typeAttrs[item.a.type ?? ""] ?? itemLook.marker;
                    const list = marker === "none" || !markers.includes(marker) ? null : { marker, level, id };
                    if (list && isFinite(start) && start !== 1 && !["disc", "circle", "square"].includes(marker))
                        list.start = Math.max(0, start);
                    const itemBox = { left: own.left + 36, first: 0, right: own.right, before: 0, list, item: true, cell: own.cell, level, listId: id };
                    const had = paragraphs.length;
                    walk(item, itemLook, itemBox);
                    end(itemLook);
                    if (paragraphs.length === had && list) {
                        begin(itemLook, itemBox);
                        end(itemLook);
                    }
                }
                end(inner);
            } else {
                walk(c, inner, own);
                end(inner);
            }
            if (paragraphs.length > from) {
                const last = paragraphs[paragraphs.length - 1];
                last.after = Math.max(last.after, Math.round(after * 100) / 100);
            }
            box.before = 0;
            // (An item's marker went to the first paragraph in it.)
            if (own.list === null)
                box.list = null;
        }
    }

    const body = { family: "Times", size: 12, bold: false, italic: false, underline: false, strike: false, color: "", background: "",
                   script: "", align: "left", spacing: 1, pre: false, link: "", marker: "disc", hidden: false };
    walk(root, body, { left: 0, first: 0, right: 0, before: 0, list: null, item: false, cell: null, level: -1 });
    end(body);
    // The text ends with an empty paragraph like its last one, as Cocoa
    // reads a page (and the writer leaves the last empty one out).
    const last = paragraphs[paragraphs.length - 1];
    const tail = last ? last.runs[last.runs.length - 1] : shape(body);
    paragraphs.push({ align: last ? last.align : "left", left: last && !last.cell && !last.list ? last.left : 0, first: 0, right: 0, before: 0,
                      after: last && !last.cell ? last.after : 0, spacing: last ? last.spacing : 1, tabs: [], list: null,
                      runs: [{ text: "", family: tail.family, size: tail.size, bold: tail.bold, italic: tail.italic, underline: false, strike: false,
                               color: tail.color, background: "", script: "" }] });
    const out = { view: null, paragraphs };
    // The document's properties: the title and what the head's meta
    // elements name.
    const head = {};
    const metas = { author: "author", company: "company", copyright: "copyright", subject: "subject", description: "comment", keywords: "keywords" };
    const heed = (node) => {
        for (const c of node.c ?? []) {
            if (c.n === "title" && head.title === undefined)
                head.title = c.c.map(t => t.t ?? "").join("").replace(/\s+/g, " ");
            else if (c.n === "meta" && metas[(c.a.name ?? "").toLowerCase()] && head[metas[c.a.name.toLowerCase()]] === undefined)
                head[metas[c.a.name.toLowerCase()]] = c.a.content ?? "";
            else if (c.n === "html" || c.n === "head")
                heed(c);
        }
    };
    heed(root);
    const info = properties(head);
    if (info)
        out.info = info;
    return out;
}

// The first family a list names, a generic one as the font that stands
// for it on a Mac.
function familyOf(value, usual) {
    for (const one of value.split(",")) {
        const name = one.trim().replace(/^["']|["']$/g, "").trim();
        if (name === "" || name === "inherit" || name === "initial")
            continue;
        return generic[name.toLowerCase()] ?? name;
    }
    return usual;
}

// -- Writing.

const px = (value) => (Math.round((value || 0) * 10) / 10).toFixed(1) + "px";
const escaped = (text) => text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const quoted = (text) => escaped(text).replace(/"/g, "&quot;");
const fontOf = (run) => "font: " + px(run.size) + " " + (/^[a-zA-Z0-9-]+$/.test(run.family) ? run.family : "'" + run.family.replace(/'/g, "") + "'");

const doctypes = Object.assign(Object.create(null), {
    strict: "<!DOCTYPE html PUBLIC \"-//W3C//DTD HTML 4.01//EN\" \"http://www.w3.org/TR/html4/strict.dtd\">",
    transitional: "<!DOCTYPE html PUBLIC \"-//W3C//DTD HTML 4.01 Transitional//EN\" \"http://www.w3.org/TR/html4/loose.dtd\">",
    xstrict: "<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Strict//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd\">",
    xtransitional: "<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Transitional//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd\">",
});

/** The page of a model. options: `type` "strict" (HTML 4.01 Strict, the
 *  usual), "transitional", "xstrict" or "xtransitional" (XHTML 1.0);
 *  `styling` "embedded" (a style block and classes, the usual), "inline"
 *  (each element its own style) or "none"; `charset` as the page is to
 *  name it ("utf-8"); `preserve` to keep runs of spaces and tabs as they
 *  are; `title`. */
export function write(model, options) {
    // (A highlight as its colors.)
    model = unmarked(model);
    const type = doctypes[options?.type] ? options.type : "strict";
    const styling = options?.styling === "inline" || options?.styling === "none" ? options.styling : "embedded";
    const charset = options?.charset ?? "utf-8";
    const preserve = options?.preserve === true;
    const x = type[0] === "x";
    const slash = x ? " />" : ">";
    // The Transitional kinds: fonts as elements, <u> and <s>, align.
    const fonted = type === "transitional" || type === "xtransitional";
    const info = properties(model.info) ?? {};

    // The looks met, each once, and the class each has: Cocoa's names (a
    // paragraph's and a list item's look share their numbers).
    const looks = {};
    let tabbed = false;
    const prefixes = { p: "p", li: "li", span: "s", font: "f", table: "t", td: "td", ol: "ol", ul: "ul" };
    const classed = (kind, css) => {
        if (styling === "none" || css === "")
            return "";
        if (styling === "inline")
            return ` style="${css}"`;
        const shared = kind === "p" || kind === "li" ? "blocks" : kind;
        const list = looks[shared] ?? (looks[shared] = []);
        let at = list.indexOf(css);
        if (at < 0)
            at = list.push(css) - 1;
        if (shared === "blocks")
            (looks[kind + "s"] ?? (looks[kind + "s"] = new Set())).add(at);
        return ` class="${prefixes[kind]}${at + 1}"`;
    };
    const blockClass = classed;

    const first = (paragraph) => paragraph.runs.find(run => !run.attachment) ?? paragraph.runs[0];
    const empty = (paragraph) => paragraph.runs.every(run => run.attachment || run.text === "");
    const paraCss = (paragraph, item) => {
        const base = first(paragraph);
        let css = `margin: ${px(paragraph.before)} ${px(paragraph.right)} ${px(paragraph.after)} ${px(item ? 0 : paragraph.left)}`;
        if (paragraph.align !== "left")
            css += `; text-align: ${paragraph.align}`;
        if (paragraph.first && !item)
            css += `; text-indent: ${px(paragraph.first)}`;
        if (paragraph.spacing && paragraph.spacing !== 1)
            css += `; line-height: ${Math.round(paragraph.spacing * 1.2 * 100) / 100}`;
        else if (paragraph.lineMin > 0)
            css += `; line-height: ${px(paragraph.lineMin)}`;
        // (With fonts as elements the paragraph says none, unless it is empty.)
        if (!fonted || empty(paragraph)) {
            css += `; ${fontOf(base)}`;
            if (base.color)
                css += `; color: ${base.color}`;
        }
        if (empty(paragraph))
            css += `; min-height: ${px(Math.round(base.size * 7 / 6))}`;
        return css;
    };
    const spanCss = (run, base) => {
        const css = [];
        if (run.family !== base.family || run.size !== base.size)
            css.push(fontOf(run));
        if (run.underline || run.strike)
            css.push("text-decoration: " + [run.underline ? "underline" : "", run.strike ? "line-through" : ""].filter(s => s).join(" "));
        // (As Cocoa writes them: a baseline moved, the room between
        // letters, no kerning, ligatures; an outline as a stroke 3% of
        // its size wide round letters of no color.)
        if (run.rise)
            css.push(`vertical-align: ${run.rise.toFixed(1)}px`);
        if (typeof run.kern === "number" && run.kern !== 0)
            css.push(`letter-spacing: ${run.kern.toFixed(1)}px`);
        else if (run.kern === 0 && base.kern !== 0)
            css.push("font-kerning: none");
        if (run.ligature === 0 || run.ligature === 2)
            css.push("font-variant-ligatures: " + (run.ligature === 0 ? "no-common-ligatures" : "common-ligatures"));
        if (run.outline)
            css.push(`color: rgba(0, 0, 0, 0); -webkit-text-stroke: ${Math.round(run.size * 3) / 100}px ${run.color || "#000000"}`);
        else if (run.color && run.color !== base.color)
            css.push(`color: ${run.color}`);
        if (run.background)
            css.push(`background-color: ${run.background}`);
        return css.join("; ");
    };
    // A run of spaces as Cocoa writes one, so that a browser shows them
    // all: from its end a space, a no-break one, a space…; no plain space
    // where a line begins or ends. Kept white space is marked as Cocoa
    // marks it.
    const spaces = (count, atStart, atEnd) => {
        let out = "";
        for (let k = 0; k < count; ++k)
            out = ((k % 2 === 0) !== atEnd ? " " : "\u00a0") + out;
        if (atStart && out[0] === " ")
            out = "\u00a0" + out.slice(1);
        const from = out.indexOf("\u00a0");
        return preserve && styling !== "none" && from >= 0 ? out.slice(0, from) + "<span class=\"Apple-converted-space\">" + out.slice(from) + "</span>" : out;
    };
    const text = (value, atStart, atEnd) => {
        let out = "";
        const pieces = value.split(/(\u2028|\t| {2,}|^ | $)/).filter(piece => piece !== "");
        pieces.forEach((piece, i) => {
            if (piece === "\u2028") {
                out += "<br" + slash + "\n";
            } else if (piece === "\t" && preserve && styling !== "none") {
                tabbed = true;
                out += styling === "inline" ? "<span style=\"white-space:pre\">\t</span>" : "<span class=\"Apple-tab-span\">\t</span>";
            } else if (/^ +$/.test(piece)) {
                const starts = i === 0 ? atStart : pieces[i - 1] === "\u2028", ends = i === pieces.length - 1 ? atEnd : pieces[i + 1] === "\u2028";
                out += piece.length > 1 || starts || ends ? spaces(piece.length, starts, ends) : piece;
            } else {
                out += escaped(piece);
            }
        });
        return out;
    };
    // A paragraph's runs: a link around its spans, a span around what
    // shares its look, then bold, italic, raised or lowered.
    const inline = (paragraph) => {
        const base = first(paragraph);
        const runs = paragraph.runs.filter(run => !run.attachment);
        if (runs.every(run => run.text === ""))
            return "<br" + slash;
        let out = "";
        if (fonted) {
            // A <font> around each stretch of one font, color and
            // highlight; in it a link around its runs, then underline,
            // strike-through, bold, italic, raised or lowered.
            const fontCss = (run) => fontOf(run) + (run.color ? `; color: ${run.color}` : "") + (run.background ? `; background-color: ${run.background}` : "");
            const steps = [9.5, 11, 13, 16, 21, 30];
            for (let i = 0; i < runs.length;) {
                const css = fontCss(runs[i]);
                let j = i, inner = "";
                while (j < runs.length && fontCss(runs[j]) === css) {
                    const link = runs[j].link ?? "";
                    let k = j, held = "";
                    while (k < runs.length && fontCss(runs[k]) === css && (runs[k].link ?? "") === link) {
                        const run = runs[k];
                        let piece = text(run.text, k === 0, k === runs.length - 1);
                        if (run.script === "super" || run.script === "sub")
                            piece = run.script === "super" ? `<sup>${piece}</sup>` : `<sub>${piece}</sub>`;
                        if (run.italic)
                            piece = `<i>${piece}</i>`;
                        if (run.bold)
                            piece = `<b>${piece}</b>`;
                        if (run.strike)
                            piece = `<s>${piece}</s>`;
                        if (run.underline)
                            piece = `<u>${piece}</u>`;
                        held += piece;
                        ++k;
                    }
                    inner += link === "" ? held : `<a href="${quoted(link)}">${held}</a>`;
                    j = k;
                }
                const run = runs[i];
                out += `<font face="${quoted(run.family)}" size="${1 + steps.filter(step => run.size >= step).length}"${run.color ? ` color="${run.color}"` : ""}`
                    + `${classed("font", css)}>${inner}</font>`;
                i = j;
            }
            return out.replace(/<\/b><b>/g, "").replace(/<\/i><i>/g, "").replace(/<\/i><\/b><b><i>/g, "");
        }
        for (let i = 0; i < runs.length;) {
            const link = runs[i].link ?? "";
            let j = i;
            let inner = "";
            while (j < runs.length && (runs[j].link ?? "") === link) {
                const css = styling === "none" ? "" : spanCss(runs[j], base);
                let k = j, held = "";
                while (k < runs.length && (runs[k].link ?? "") === link && (styling === "none" ? "" : spanCss(runs[k], base)) === css) {
                    const run = runs[k];
                    let piece = text(run.text, k === 0, k === runs.length - 1);
                    if (run.script === "super" || run.script === "sub")
                        piece = run.script === "super" ? `<sup>${piece}</sup>` : `<sub>${piece}</sub>`;
                    if (run.italic)
                        piece = `<i>${piece}</i>`;
                    if (run.bold)
                        piece = `<b>${piece}</b>`;
                    held += piece;
                    ++k;
                }
                inner += css === "" ? held : `<span${classed("span", css)}>${held}</span>`;
                j = k;
            }
            out += link === "" ? inner : `<a href="${quoted(link)}">${inner}</a>`;
            i = j;
        }
        // (Runs alike in everything but their text's place are one: <b>a</b><b>b</b>.)
        return out.replace(/<\/b><b>/g, "").replace(/<\/i><i>/g, "").replace(/<\/i><\/b><b><i>/g, "");
    };

    const lines = [];
    // (A last paragraph with nothing in it is the text's end, not a paragraph: Cocoa writes none.)
    const end = model.paragraphs[model.paragraphs.length - 1];
    const paragraphs = model.paragraphs.length > 1 && !end.cell && !end.list && end.runs.every(run => run.text === "")
        ? model.paragraphs.slice(0, -1) : model.paragraphs;
    const aligned = (paragraph) => (paragraph.direction === "rtl" ? " dir=\"rtl\"" : "") + (fonted && paragraph.align !== "left" ? ` align="${paragraph.align}"` : "");
    const block = (paragraph, indent) => lines.push(`${indent}<p${aligned(paragraph)}${blockClass("p", styling === "none" ? "" : paraCss(paragraph, false))}>${inline(paragraph)}</p>`);
    // The paragraphs from i that `within` takes, lists among them as
    // lists: one inside another stands beside its items, as Cocoa has it.
    const some = (i, within, indent) => {
        while (i < paragraphs.length && within(paragraphs[i])) {
            if (!paragraphs[i].list) {
                block(paragraphs[i], indent);
                ++i;
                continue;
            }
            const open = [];
            const id = paragraphs[i].list.id;
            while (i < paragraphs.length && within(paragraphs[i]) && paragraphs[i].list && paragraphs[i].list.id === id) {
                const list = paragraphs[i].list, level = Math.max(0, list.level);
                while (open.length > level + 1 || (open.length === level + 1 && open[level].marker !== list.marker))
                    lines.push(indent + "  ".repeat(open.length - 1) + `</${open.pop().tag}>`);
                while (open.length < level + 1) {
                    const tag = ["disc", "circle", "square"].includes(list.marker) ? "ul" : "ol";
                    const begun = tag === "ol" && list.start !== undefined && list.start !== 1 && open.length === level ? ` start="${list.start}"` : "";
                    lines.push(indent + "  ".repeat(open.length) + `<${tag}${classed(tag, `list-style-type: ${list.marker}`)}${begun}>`);
                    open.push({ tag, marker: list.marker });
                }
                lines.push(indent + "  ".repeat(open.length) + `<li${aligned(paragraphs[i])}${blockClass("li", styling === "none" ? "" : paraCss(paragraphs[i], true))}>${inline(paragraphs[i])}</li>`);
                ++i;
            }
            while (open.length > 0)
                lines.push(indent + "  ".repeat(open.length - 1) + `</${open.pop().tag}>`);
        }
        return i;
    };
    for (let i = 0; i < paragraphs.length;) {
        const paragraph = paragraphs[i];
        if (!paragraph.cell) {
            i = some(i, (p) => !p.cell, "");
            continue;
        }
        // A table: its rows, each cell its paragraphs.
        const at = paragraph.cell.table;
        lines.push(`<table cellspacing="0" cellpadding="0"${classed("table", "border-collapse: collapse")}>`);
        lines.push("  <tbody>");
        let row = -1;
        while (i < paragraphs.length && paragraphs[i].cell && paragraphs[i].cell.table === at) {
            const cell = paragraphs[i].cell;
            if (cell.row !== row) {
                if (row >= 0)
                    lines.push("    </tr>");
                lines.push("    <tr>");
                row = cell.row;
            }
            const edges = cell.edges ?? [0, 1, 2, 3].map(() => ({ w: cell.border, color: cell.borderColor }));
            const trbl = [edges[0], edges[3], edges[2], edges[1]];
            let css = "";
            if (cell.width > 0)
                css += `width: ${px(cell.width)}; `;
            if (cell.fill)
                css += `background-color: ${cell.fill}; `;
            if (trbl.some(e => e.w > 0))
                css += `border-style: solid; border-width: ${trbl.map(e => px(e.w)).join(" ")}; border-color: ${trbl.map(e => e.w > 0 ? e.color || "#000000" : "transparent").join(" ")}; `;
            css += "padding: 0.0px 5.0px 0.0px 5.0px";
            lines.push(`      <td${cell.columns > 1 ? ` colspan="${cell.columns}"` : ""}${cell.rows > 1 ? ` rowspan="${cell.rows}"` : ""} valign="${cell.valign}"${classed("td", css)}>`);
            i = some(i, (p) => p.cell && p.cell.table === at && p.cell.row === cell.row && p.cell.column === cell.column, "        ");
            lines.push("      </td>");
        }
        lines.push("    </tr>");
        lines.push("  </tbody>");
        lines.push("</table>");
    }

    const head = [];
    if (x)
        head.push(`<?xml version="1.0" encoding="${charset}"?>`);
    head.push(doctypes[type]);
    head.push(x ? "<html xmlns=\"http://www.w3.org/1999/xhtml\">" : "<html>");
    head.push("<head>");
    head.push(`  <meta http-equiv="Content-Type" content="text/html; charset=${charset}"${slash}`);
    head.push(`  <meta http-equiv="Content-Style-Type" content="text/css"${slash}`);
    head.push(`  <title>${escaped(options?.title ?? info.title ?? "")}</title>`);
    for (const one of [["Author", info.author], ["Company", info.company], ["Copyright", info.copyright], ["Subject", info.subject],
                       ["Description", info.comment], ["Keywords", (info.keywords ?? []).join(", ")]])
        if (one[1])
            head.push(`  <meta name="${one[0]}" content="${quoted(one[1])}"${slash}`);
    head.push(`  <meta name="Generator" content="Ambrosia TextEdit"${slash}`);
    if (styling === "embedded") {
        const rules = [];
        for (const kind of ["p", "li", "span", "font", "table", "td", "ol", "ul"]) {
            const shared = kind === "p" || kind === "li" ? "blocks" : kind;
            (looks[shared] ?? []).forEach((css, i) => {
                if (shared !== "blocks" || looks[kind + "s"]?.has(i))
                    rules.push(`    ${kind}.${prefixes[kind]}${i + 1} {${css}}`);
            });
            if (kind === (fonted ? "font" : "span") && tabbed)
                rules.push("    span.Apple-tab-span {white-space:pre}");
        }
        if (rules.length > 0) {
            head.push("  <style type=\"text/css\">");
            for (const rule of rules)
                head.push(rule);
            head.push("  </style>");
        }
    }
    head.push("</head>");
    head.push("<body>");
    const page = head.concat(lines, ["</body>", "</html>", ""]).join("\n");
    // (What Latin 1 has no letter for goes by its number.)
    return /^iso-8859-1$/i.test(charset) ? page.replace(/[^\u0000-\u00ff]/gu, ch => "&#" + ch.codePointAt(0) + ";") : page;
}
