// Word documents (.docx), read and written, through the model rtf.mjs
// describes: a .docx is a zip of XML parts, which the app's C++ side opens
// and closes (src/docx.cpp); here they are a plain object, each part's
// text under its path in the zip ("word/document.xml"). (Kept to the
// JavaScript QML's engine runs, as rtf.mjs is.)
//
// Read as Word shows it, not as Cocoa reads it: a Mac's TextEdit leaves
// out a document's styles (every heading comes out as body text), its
// links' addresses, its numbered lists' numbers, its tab stops and its
// pictures. Here the styles are worked out (the document's defaults, a
// table's style, the paragraph's with those it is based on, the run's,
// then what the paragraph and the run say themselves), lists get their
// markers from the numbering part, links their addresses (the hyperlink
// element, and HYPERLINK fields of both kinds), tables their cells'
// widths, borders, fills and merging, and pictures come as attachments,
// named as in the zip's media folder.
//
// What a Word document holds that the model doesn't is left out: headers
// and footers, footnotes, comments, text boxes and shapes, columns, a
// style's name (only its look is kept), lines on some of a cell's edges
// only (a cell has one border, all round it), a table style's banding,
// exact line heights, tab stops that aren't left ones, small capitals, a
// picture's size where it isn't the file's own. What a text box or a
// shape says comes after the paragraph it is anchored to. A table inside a cell comes as a line for each of
// its rows, tabs between the cells. Text marked as deleted is left out,
// text marked as inserted kept; hidden text is left out.
//
// Written for Word to read: every paragraph and run says all of its own
// look (as Cocoa's writer does), lists are real ones (a numbering part),
// links real links, tables real tables, pictures drawn in line. Any other
// attachment is left out: a .docx has no place for a file beside the text.

const attachmentChar = "\ufffc";

// ---------------------------------------------------------------- XML

const entities = { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'" };

function unescaped(text) {
    if (text.indexOf("&") < 0)
        return text;
    return text.replace(/&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);/g, (whole, name) => {
        if (name[0] === "#") {
            const code = name[1] === "x" ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
            return code > 0 && code <= 0x10ffff ? String.fromCodePoint(code) : "";
        }
        return entities[name] ?? whole;
    });
}

// The prefixes this file knows the parts' namespaces by, whatever a
// document calls them itself (most say "w:", a few "ns0:" or nothing; a
// document in the standard's strict form names other addresses).
const namespaces = {
    "http://schemas.openxmlformats.org/wordprocessingml/2006/main": "w",
    "http://purl.oclc.org/ooxml/wordprocessingml/main": "w",
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships": "r",
    "http://purl.oclc.org/ooxml/officeDocument/relationships": "r",
    "http://schemas.openxmlformats.org/drawingml/2006/main": "a",
    "http://purl.oclc.org/ooxml/drawingml/main": "a",
    "http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing": "wp",
    "http://purl.oclc.org/ooxml/drawingml/wordprocessingDrawing": "wp",
    "http://schemas.openxmlformats.org/drawingml/2006/picture": "pic",
    "http://purl.oclc.org/ooxml/drawingml/picture": "pic",
    "http://schemas.openxmlformats.org/markup-compatibility/2006": "mc",
    "urn:schemas-microsoft-com:vml": "v",
    "http://schemas.openxmlformats.org/package/2006/relationships": "",
};

/** An XML text as a tree: each element { n: its name ("w:p"), a: its
 *  attributes, c: the elements in it, t: the text in it }. Names are as
 *  written, but for those of the namespaces above, which come under the
 *  prefixes there. The tree's root is an element without a name around
 *  the document's own. Comments, instructions and the document type are
 *  passed over. */
export function xml(source) {
    const root = { n: "", a: {}, c: [], t: "" };
    const open = [root];
    // What each prefix in use stands for where the reading is ("" for
    // names without one), for those that aren't ours already.
    const scopes = [{}];
    const named = (name, scope, attribute) => {
        const colon = name.indexOf(":");
        if (colon < 0 && attribute)
            return name;
        const to = scope[colon < 0 ? "" : name.slice(0, colon)];
        if (to === undefined)
            return name;
        const local = name.slice(colon + 1);
        return to === "" ? local : to + ":" + local;
    };
    const attribute = /([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g;
    const length = source.length;
    let at = 0;
    while (at < length) {
        const lt = source.indexOf("<", at);
        const top = open[open.length - 1];
        if (lt < 0)
            break;
        if (lt > at)
            top.t += unescaped(source.slice(at, lt));
        const next = source.charCodeAt(lt + 1);
        if (next === 33) { // !
            if (source.startsWith("<!--", lt)) {
                const end = source.indexOf("-->", lt + 4);
                at = end < 0 ? length : end + 3;
            } else if (source.startsWith("<![CDATA[", lt)) {
                const end = source.indexOf("]]>", lt + 9);
                top.t += source.slice(lt + 9, end < 0 ? length : end);
                at = end < 0 ? length : end + 3;
            } else {
                const end = source.indexOf(">", lt);
                at = end < 0 ? length : end + 1;
            }
            continue;
        }
        if (next === 63) { // ?
            const end = source.indexOf("?>", lt);
            at = end < 0 ? length : end + 2;
            continue;
        }
        // (A ">" inside an attribute's quotes is not the tag's end.)
        let gt = source.indexOf(">", lt);
        while (gt >= 0 && source.slice(lt, gt).split("\"").length % 2 === 0)
            gt = source.indexOf(">", gt + 1);
        if (gt < 0)
            break;
        at = gt + 1;
        if (next === 47) { // /
            if (open.length > 1) {
                open.pop();
                scopes.pop();
            }
            continue;
        }
        const closed = source.charCodeAt(gt - 1) === 47;
        const inner = source.slice(lt + 1, closed ? gt - 1 : gt);
        const space = inner.search(/\s/);
        const node = { n: space < 0 ? inner : inner.slice(0, space), a: {}, c: [], t: "" };
        let scope = scopes[scopes.length - 1];
        if (space >= 0) {
            attribute.lastIndex = 0;
            for (let found = attribute.exec(inner); found; found = attribute.exec(inner))
                node.a[found[1]] = unescaped(found[2] ?? found[3]);
            // A namespace named here, for this element and those in it.
            if (inner.indexOf("xmlns") >= 0) {
                let fresh = null;
                for (const key in node.a) {
                    if (key !== "xmlns" && !key.startsWith("xmlns:"))
                        continue;
                    const prefix = key.slice(6), to = namespaces[node.a[key]];
                    if ((to === undefined || to === prefix) && scope[prefix] === undefined)
                        continue;
                    fresh = fresh ?? Object.assign({}, scope);
                    if (to === undefined || to === prefix)
                        delete fresh[prefix];
                    else
                        fresh[prefix] = to;
                }
                scope = fresh ?? scope;
            }
        }
        // (Nothing to rename in nearly every document: its names are ours.)
        let any = false;
        for (const key in scope) {
            any = true;
            break;
        }
        if (any) {
            node.n = named(node.n, scope, false);
            const renamed = {};
            for (const key in node.a)
                renamed[key.startsWith("xmlns") ? key : named(key, scope, true)] = node.a[key];
            node.a = renamed;
        }
        top.c.push(node);
        if (!closed) {
            open.push(node);
            scopes.push(scope);
        }
    }
    return root;
}

const child = (node, name) => node ? node.c.find(c => c.n === name) : undefined;
const children = (node, name) => node ? node.c.filter(c => c.n === name) : [];
const val = (node, name) => child(node, name)?.a["w:val"];
// A property that is there says yes unless it says no (<w:b w:val="0"/>).
const isOn = (node) => !["0", "false", "off"].includes(node.a["w:val"] ?? "1");

// A table's rows, or a row's cells: those in it, and those inside what
// only wraps them (a content control, a tracked change).
function wrapped(node, name) {
    const out = [];
    for (const c of node.c) {
        if (c.n === name) {
            out.push(c);
        } else if (["w:sdt", "w:sdtContent", "w:customXml", "w:ins", "w:moveTo", "w:smartTag"].includes(c.n)) {
            for (const deeper of wrapped(c, name))
                out.push(deeper);
        }
    }
    return out;
}

function find(node, name) {
    for (const c of node.c) {
        if (c.n === name)
            return c;
        const deeper = find(c, name);
        if (deeper)
            return deeper;
    }
    return undefined;
}

// ------------------------------------------------------------ reading

// A measure in twentieths of a point (or said in points: "36pt").
function points(value) {
    if (value === undefined)
        return undefined;
    const number = /pt$/.test(value) ? parseFloat(value) : Number(value) / 20;
    return isFinite(number) ? number : undefined;
}

// "FF0000" as "#ff0000"; "auto", the text's own color, as none.
function colorOf(value) {
    return value !== undefined && /^[0-9a-fA-F]{6}$/.test(value) ? "#" + value.toLowerCase() : "";
}

const highlights = { yellow: "#ffff00", green: "#00ff00", cyan: "#00ffff", magenta: "#ff00ff", blue: "#0000ff", red: "#ff0000",
                     darkBlue: "#000080", darkCyan: "#008080", darkGreen: "#008000", darkMagenta: "#800080", darkRed: "#800000",
                     darkYellow: "#808000", darkGray: "#808080", lightGray: "#c0c0c0", black: "#000000", white: "#ffffff" };

const alignments = { left: "left", start: "left", center: "center", right: "right", end: "right", both: "justify", distribute: "justify" };

// What a document that says nothing looks like (Word's own defaults).
const runDefaults = { family: "Times New Roman", size: 10, bold: false, italic: false, underline: false, strike: false,
                      color: "", highlight: "", shade: "", script: "" };
const paraDefaults = { align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [] };

// The characters Word writes by a symbol font's code (w:sym, text in such
// a font, the bullets of its lists): Symbol's as Unicode has them, and a
// few of Wingdings'.
const greek = "ΑΒΧΔΕΦΓΗΙϑΚΛΜΝΟΠΘΡΣΤΥςΩΞΨΖ";
const symbols = { Symbol: { 0xa0: "€", 0xa2: "′", 0xa3: "≤", 0xa5: "∞", 0xab: "↔", 0xac: "←", 0xad: "↑", 0xae: "→", 0xaf: "↓", 0xb0: "°",
                            0xb1: "±", 0xb2: "″", 0xb3: "≥", 0xb4: "×", 0xb5: "∝", 0xb6: "∂", 0xb7: "•", 0xb8: "÷", 0xb9: "≠", 0xba: "≡",
                            0xbb: "≈", 0xbc: "…", 0xc4: "⊗", 0xc5: "⊕", 0xc6: "∅", 0xc7: "∩", 0xc8: "∪", 0xce: "∈", 0xd0: "∠", 0xd1: "∇",
                            0xd2: "®", 0xd3: "©", 0xd4: "™", 0xd5: "∏", 0xd6: "√", 0xd9: "∧", 0xda: "∨", 0xdb: "⇔", 0xdc: "⇐", 0xde: "⇒",
                            0xe5: "∑", 0xf2: "∫" },
                  Wingdings: { 0xa7: "▪", 0x6e: "■", 0x6f: "□", 0x71: "❑", 0x76: "❖", 0xd8: "➢", 0xfc: "✓", 0xfb: "✗", 0xe0: "→",
                               0xdf: "←", 0x4a: "☺", 0x4c: "☹", 0x6c: "●", 0xa8: "◻", 0x9f: "•" } };
const symbolFonts = ["Symbol", "Wingdings", "Wingdings 2", "Wingdings 3", "Webdings", "MT Extra"];

// A character of a symbol font by its code (as it is, or in the private
// use area, F000 up); nothing for one this file has no like for. A
// character of any other font is itself.
function symbolChar(font, code) {
    if (!symbolFonts.includes(font))
        return code >= 0xf000 && code <= 0xf0ff ? "" : String.fromCodePoint(code);
    const low = code & 0xff;
    const of = symbols[font];
    if (of && of[low])
        return of[low];
    if (font === "Symbol") {
        // Its letters are Greek ones, in the Latin ones' places.
        if (low >= 0x41 && low <= 0x5a)
            return greek[low - 0x41];
        if (low >= 0x61 && low <= 0x7a)
            return low === 0x6a ? "ϕ" : low === 0x76 ? "ϖ" : greek[low - 0x61].toLowerCase();
        if (low >= 0x20 && low < 0x40 && ![0x22, 0x24, 0x27, 0x2a, 0x2d].includes(low))
            return String.fromCharCode(low);
    }
    return "";
}

function symbol(font, code) {
    const number = parseInt(code ?? "", 16);
    return isNaN(number) ? "" : symbolChar(font ?? "", number);
}

// Text in a symbol font, its private-use characters as Unicode's.
function unsymboled(text, family) {
    let out = "";
    for (const ch of text) {
        const code = ch.codePointAt(0);
        out += code >= 0xf000 && code <= 0xf0ff ? symbolChar(symbolFonts.includes(family) ? family : "Symbol", code) : ch;
    }
    return out;
}
const hasSymbols = (text) => {
    for (let i = 0; i < text.length; ++i) {
        const code = text.charCodeAt(i);
        if (code >= 0xf000 && code <= 0xf0ff)
            return true;
    }
    return false;
};

// A list level's bullet as one of our three marks.
function bullet(text) {
    if (text === "o" || text === "◦" || text === "○")
        return "circle";
    if (["\uf0a7", "§", "▪", "■", "\uf06e", "□", "\uf0a8", "◾", "◼"].includes(text))
        return "square";
    return "disc";
}

const numberFormats = { decimal: "decimal", decimalZero: "decimal", lowerLetter: "lower-alpha", upperLetter: "upper-alpha",
                        lowerRoman: "lower-roman", upperRoman: "upper-roman" };

/** A field's instruction as the address it links to (HYPERLINK "…"), or
 *  nothing: any other field, or a link to a place in the document itself. */
export function linkOf(instruction) {
    const found = /^\s*HYPERLINK\s+(?:"([^"]*)"|([^\s\\"][^\s]*))/i.exec(instruction);
    return found ? (found[1] ?? found[2]) : "";
}

// What a run's properties say, and only that.
function runProps(rPr, theme) {
    const out = {};
    if (!rPr)
        return out;
    for (const c of rPr.c) {
        const value = c.a["w:val"];
        switch (c.n) {
        case "w:rStyle": out.style = value; break;
        case "w:rFonts": {
            const themed = c.a["w:asciiTheme"] ?? c.a["w:hAnsiTheme"];
            const family = (themed && theme[themed.startsWith("major") ? "major" : "minor"])
                || c.a["w:ascii"] || c.a["w:hAnsi"] || c.a["w:cs"] || c.a["w:eastAsia"];
            if (family)
                out.family = family;
            break;
        }
        case "w:sz": {
            const size = Number(value) / 2;
            if (size > 0)
                out.size = size;
            break;
        }
        case "w:b": out.bold = isOn(c); break;
        case "w:i": out.italic = isOn(c); break;
        case "w:u": out.underline = value !== "none"; break;
        case "w:strike": case "w:dstrike": out.strike = isOn(c); break;
        case "w:color": out.color = colorOf(value); break;
        case "w:highlight": out.highlight = highlights[value] ?? ""; break;
        case "w:shd": out.shade = colorOf(c.a["w:fill"]); break;
        case "w:vertAlign": out.script = value === "superscript" ? "super" : value === "subscript" ? "sub" : ""; break;
        case "w:vanish": out.hidden = isOn(c); break;
        }
    }
    return out;
}

// What a paragraph's properties say, and only that.
function paraProps(pPr) {
    const out = {};
    if (!pPr)
        return out;
    for (const c of pPr.c) {
        const a = c.a;
        switch (c.n) {
        case "w:pStyle": out.style = a["w:val"]; break;
        case "w:jc":
            if (alignments[a["w:val"]])
                out.align = alignments[a["w:val"]];
            break;
        case "w:ind": {
            const left = points(a["w:left"] ?? a["w:start"]), right = points(a["w:right"] ?? a["w:end"]);
            const hanging = points(a["w:hanging"]), first = points(a["w:firstLine"]);
            if (left !== undefined)
                out.left = left;
            if (right !== undefined)
                out.right = right;
            if (hanging !== undefined)
                out.first = -hanging;
            else if (first !== undefined)
                out.first = first;
            break;
        }
        case "w:spacing": {
            const before = points(a["w:before"]), after = points(a["w:after"]);
            // (Spacing "as a web page's": a line's worth, near enough.)
            if (["1", "true", "on"].includes(a["w:beforeAutospacing"]))
                out.before = 14;
            else if (before !== undefined)
                out.before = before;
            if (["1", "true", "on"].includes(a["w:afterAutospacing"]))
                out.after = 14;
            else if (after !== undefined)
                out.after = after;
            // Line heights by lines; one said in points is left single.
            if (a["w:line"] !== undefined) {
                const lines = Number(a["w:line"]) / 240;
                out.spacing = (a["w:lineRule"] ?? "auto") === "auto" && lines > 0 ? Math.round(lines * 100) / 100 : 1;
            }
            break;
        }
        case "w:tabs":
            out.tabs = children(c, "w:tab").filter(t => !["clear", "bar"].includes(t.a["w:val"]))
                .map(t => points(t.a["w:pos"])).filter(t => t !== undefined && t > 0).sort((x, y) => x - y);
            break;
        case "w:numPr": {
            const level = val(c, "w:ilvl"), id = val(c, "w:numId");
            if (level !== undefined)
                out.level = Number(level) || 0;
            if (id !== undefined)
                out.list = Number(id) || 0;
            break;
        }
        }
    }
    return out;
}

// A part's relationships: { id: { type, target, external } }, a target
// inside the zip as its whole path there.
function relations(parts, of) {
    const slash = of.lastIndexOf("/");
    const folder = of.slice(0, slash + 1);
    const source = parts[folder + "_rels/" + of.slice(slash + 1) + ".rels"];
    const out = {};
    if (source === undefined)
        return out;
    for (const rel of children(child(xml(source), "Relationships"), "Relationship")) {
        const external = rel.a.TargetMode === "External";
        let target = rel.a.Target ?? "";
        if (!external) {
            const steps = [];
            for (const step of (target[0] === "/" ? target.slice(1) : folder + target).split("/")) {
                if (step === "..")
                    steps.pop();
                else if (step !== "." && step !== "")
                    steps.push(step);
            }
            target = steps.join("/");
        }
        out[rel.a.Id ?? ""] = { type: rel.a.Type ?? "", target, external };
    }
    return out;
}

/** A Word document's parts as a model (rtf.mjs says what one is; `view`
 *  is null, a .docx doesn't say how large its window was). Null when the
 *  parts are no Word document's. A picture's `attachment` is its file's
 *  name in the zip, without the folders. */
export function parse(parts) {
    const top = relations(parts, "");
    let main = "word/document.xml";
    for (const id in top) {
        if (/\/officeDocument$/.test(top[id].type) && parts[top[id].target] !== undefined)
            main = top[id].target;
    }
    if (parts[main] === undefined)
        return null;
    const body = child(child(xml(parts[main]), "w:document"), "w:body");
    if (!body)
        return null;
    const rels = relations(parts, main);
    const folder = main.slice(0, main.lastIndexOf("/") + 1);
    const linked = (kind, usual) => {
        for (const id in rels) {
            if (rels[id].type.endsWith("/" + kind) && !rels[id].external && parts[rels[id].target] !== undefined)
                return xml(parts[rels[id].target]);
        }
        return parts[folder + usual] !== undefined ? xml(parts[folder + usual]) : null;
    };

    // The theme's two fonts, which styles name as "major" and "minor".
    const theme = { major: "", minor: "" };
    const themed = linked("theme", "theme/theme1.xml");
    if (themed) {
        const scheme = find(themed, "a:fontScheme");
        theme.major = (scheme && child(child(scheme, "a:majorFont"), "a:latin")?.a.typeface) || "";
        theme.minor = (scheme && child(child(scheme, "a:minorFont"), "a:latin")?.a.typeface) || "";
    }

    // The styles: each one's own properties, and what it is based on.
    const styles = { byId: {}, usual: {}, run: {}, para: {} };
    const styled = child(linked("styles", "styles.xml"), "w:styles");
    if (styled) {
        const defaults = child(styled, "w:docDefaults");
        styles.run = runProps(child(child(defaults, "w:rPrDefault"), "w:rPr"), theme);
        styles.para = paraProps(child(child(defaults, "w:pPrDefault"), "w:pPr"));
        for (const style of children(styled, "w:style")) {
            const id = style.a["w:styleId"] ?? "", type = style.a["w:type"] ?? "paragraph";
            styles.byId[id] = { id, type, based: val(style, "w:basedOn"), name: (val(style, "w:name") ?? "").toLowerCase(),
                                para: paraProps(child(style, "w:pPr")), run: runProps(child(style, "w:rPr"), theme), node: style };
            if (["1", "true", "on"].includes(style.a["w:default"]))
                styles.usual[type] = id;
        }
    }
    const chains = {};
    // A style and those it is based on, the first of them first.
    const chain = (id) => {
        if (id === undefined || !styles.byId[id])
            return [];
        if (chains[id])
            return chains[id];
        const out = [], seen = new Set();
        for (let style = styles.byId[id]; style && !seen.has(style.id); style = styles.byId[style.based]) {
            seen.add(style.id);
            out.unshift(style);
        }
        return chains[id] = out;
    };
    const bases = {};
    // What a paragraph of a style starts from (in a table of a style).
    const inherited = (style, tableStyle) => {
        const key = (style ?? "") + "\n" + (tableStyle ?? "");
        if (bases[key])
            return bases[key];
        const para = Object.assign({}, paraDefaults, styles.para), run = Object.assign({}, runDefaults, styles.run);
        for (const one of chain(tableStyle).concat(chain(style))) {
            Object.assign(para, one.para);
            Object.assign(run, one.run);
        }
        return bases[key] = { para, run };
    };
    // A link's look is the reader's to draw: Word's own style for it is
    // passed over on a link's words.
    const linkStyle = (id) => id === "Hyperlink" || ["hyperlink", "followedhyperlink", "internet link", "visited internet link"]
        .includes(styles.byId[id]?.name ?? "");
    const runFormat = (base, rPr, onLink) => {
        const direct = runProps(rPr, theme);
        const out = Object.assign({}, base);
        if (direct.style !== undefined && !(onLink && linkStyle(direct.style))) {
            for (const one of chain(direct.style))
                Object.assign(out, one.run);
        }
        return Object.assign(out, direct);
    };
    const shaped = (props) => ({ family: props.family, size: props.size, bold: props.bold, italic: props.italic,
                                 underline: props.underline, strike: props.strike, color: props.color,
                                 background: props.highlight || props.shade || "", script: props.script });
    const alike = (run, format, link) => !run.attachment && (run.link ?? "") === link && run.family === format.family
        && run.size === format.size && run.bold === format.bold && run.italic === format.italic && run.underline === format.underline
        && run.strike === format.strike && run.color === format.color && run.background === format.background
        && run.script === format.script;

    // The lists: each one's levels, as the numbering part sets them out.
    const lists = {};
    const numbered = child(linked("numbering", "numbering.xml"), "w:numbering");
    if (numbered) {
        const abstracts = {};
        for (const one of children(numbered, "w:abstractNum")) {
            const levels = {};
            for (const level of children(one, "w:lvl"))
                levels[level.a["w:ilvl"] ?? "0"] = level;
            abstracts[one.a["w:abstractNumId"] ?? ""] = levels;
        }
        for (const one of children(numbered, "w:num")) {
            const over = {}, starts = {};
            for (const set of children(one, "w:lvlOverride")) {
                const level = child(set, "w:lvl"), start = val(set, "w:startOverride");
                if (level)
                    over[set.a["w:ilvl"] ?? "0"] = level;
                if (start !== undefined)
                    starts[set.a["w:ilvl"] ?? "0"] = start;
            }
            lists[one.a["w:numId"] ?? ""] = { levels: abstracts[val(one, "w:abstractNumId") ?? ""] ?? {}, over, starts };
        }
    }
    // A list item's marker; null where its level says it has none.
    const markerOf = (id, depth) => {
        const list = lists[id];
        const level = list && (list.over[depth] ?? list.levels[depth] ?? list.levels["0"]);
        if (!level)
            return "disc";
        const format = val(level, "w:numFmt") ?? "decimal";
        if (format === "none")
            return null;
        return format === "bullet" ? bullet(val(level, "w:lvlText") ?? "") : numberFormats[format] ?? "decimal";
    };
    // The number a list's level begins at: the list's own word, or its
    // level's.
    const startOf = (id, depth) => {
        const list = lists[id];
        const said = list && (list.starts[depth] ?? val(list.over[depth] ?? list.levels[depth], "w:start"));
        const start = said === undefined ? 1 : Number(said);
        return isFinite(start) && start >= 0 ? Math.round(start) : 1;
    };

    const paragraphs = [];
    // The fields open where the reading is: a field's instruction comes
    // in runs of its own, then what it shows, between marks.
    const fields = [];
    let tables = 0;

    function readParagraph(p, tableStyle, into) {
        const pPr = child(p, "w:pPr");
        const direct = paraProps(pPr);
        const base = inherited(direct.style ?? styles.usual.paragraph, tableStyle);
        const para = Object.assign({}, base.para, direct);
        let list = null;
        if (para.list > 0) {
            const depth = Math.max(0, Math.min(8, para.level ?? 0));
            const marker = markerOf(String(para.list), String(depth));
            if (marker) {
                list = { marker, level: depth, id: para.list };
                const start = startOf(String(para.list), String(depth));
                if (start !== 1 && !["disc", "circle", "square"].includes(marker))
                    list.start = start;
            }
        }
        // (A list sets its items' indents itself, as rtf.mjs has it.)
        const fresh = () => ({ align: para.align, left: list ? 0 : para.left, first: list ? 0 : para.first, right: para.right,
                               before: para.before, after: para.after, spacing: para.spacing, tabs: list ? [] : para.tabs.slice(),
                               list: list ? Object.assign({}, list) : null, runs: [] });
        let now = fresh(), made = 0;
        // What a text box or a shape anchored here says: after it.
        const later = [];
        const boxes = (node) => {
            for (const c of node.c) {
                if (c.n === "w:txbxContent") {
                    blocks(c, tableStyle, later, true);
                } else if (c.n === "mc:AlternateContent") {
                    const one = child(c, "mc:Choice") ?? child(c, "mc:Fallback");
                    if (one)
                        boxes(one);
                } else {
                    boxes(c);
                }
            }
        };
        const end = () => {
            // An empty paragraph's run is its mark's: what will be typed.
            if (now.runs.length === 0)
                now.runs.push(Object.assign({ text: "" }, shaped(runFormat(base.run, child(pPr, "w:rPr"), false))));
            into.push(now);
            made += 1;
            now = fresh();
        };
        const readRun = (r, link) => {
            let format = null, hidden = false;
            const say = (text, more) => {
                if (text === "" || fields.some(f => !f.result))
                    return;
                let to = link;
                for (const field of fields) {
                    if (field.link) {
                        to = field.link;
                        break;
                    }
                }
                if (!format) {
                    const props = runFormat(base.run, child(r, "w:rPr"), to !== "");
                    hidden = props.hidden === true;
                    format = shaped(props);
                }
                if (hidden)
                    return;
                if (!more && hasSymbols(text)) {
                    text = unsymboled(text, format.family);
                    if (text === "")
                        return;
                }
                const last = now.runs[now.runs.length - 1];
                if (!more && last && alike(last, format, to)) {
                    last.text += text;
                    return;
                }
                const run = Object.assign({ text }, format);
                if (more)
                    Object.assign(run, more);
                if (to !== "")
                    run.link = to;
                now.runs.push(run);
            };
            const picture = (node) => {
                const blip = find(node, "a:blip"), data = blip ? undefined : find(node, "v:imagedata");
                const id = blip ? (blip.a["r:embed"] ?? blip.a["r:link"]) : data ? data.a["r:id"] : undefined;
                const rel = id !== undefined ? rels[id] : undefined;
                if (!rel || rel.external)
                    return;
                let width = 0, height = 0;
                const extent = find(node, "wp:extent");
                if (extent) {
                    width = Number(extent.a.cx) / 12700 || 0;
                    height = Number(extent.a.cy) / 12700 || 0;
                } else {
                    const style = find(node, "v:shape")?.a.style ?? "";
                    width = parseFloat(/(?:^|;)\s*width:\s*([0-9.]+)pt/.exec(style)?.[1] ?? "0");
                    height = parseFloat(/(?:^|;)\s*height:\s*([0-9.]+)pt/.exec(style)?.[1] ?? "0");
                }
                say(attachmentChar, { attachment: rel.target.slice(rel.target.lastIndexOf("/") + 1), width, height });
            };
            const content = (nodes) => {
                for (const c of nodes) {
                    switch (c.n) {
                    case "w:t": say(c.t); break;
                    case "w:tab": case "w:ptab": say("\t"); break;
                    case "w:br":
                        // A new page or column is a new paragraph, as an
                        // RTF's \page is; a line's end stays in it.
                        if (c.a["w:type"] === "page" || c.a["w:type"] === "column") {
                            if (!fields.some(f => !f.result))
                                end();
                        } else {
                            say("\u2028");
                        }
                        break;
                    case "w:cr": say("\u2028"); break;
                    case "w:noBreakHyphen": say("\u2011"); break;
                    case "w:softHyphen": say("\u00ad"); break;
                    case "w:sym": say(symbol(c.a["w:font"], c.a["w:char"])); break;
                    case "w:fldChar": {
                        const type = c.a["w:fldCharType"], field = fields[fields.length - 1];
                        if (type === "begin") {
                            fields.push({ words: "", link: "", result: false });
                        } else if (type === "separate" && field) {
                            field.result = true;
                            field.link = linkOf(field.words);
                        } else if (type === "end") {
                            fields.pop();
                        }
                        break;
                    }
                    case "w:instrText": {
                        const field = fields[fields.length - 1];
                        if (field && !field.result)
                            field.words += c.t;
                        break;
                    }
                    case "w:drawing": case "w:pict": case "w:object":
                        picture(c);
                        boxes(c);
                        break;
                    case "mc:AlternateContent": content((child(c, "mc:Choice") ?? child(c, "mc:Fallback") ?? { c: [] }).c); break;
                    }
                }
            };
            content(r.c);
        };
        const walk = (node, link) => {
            for (const c of node.c) {
                switch (c.n) {
                case "w:r": readRun(c, link); break;
                case "w:hyperlink": {
                    const rel = rels[c.a["r:id"] ?? ""];
                    walk(c, rel && rel.external ? rel.target + (c.a["w:anchor"] ? "#" + c.a["w:anchor"] : "") : link);
                    break;
                }
                case "w:fldSimple": walk(c, linkOf(c.a["w:instr"] ?? "") || link); break;
                case "w:ins": case "w:moveTo": case "w:smartTag": case "w:customXml": case "w:dir": case "w:bdo": walk(c, link); break;
                case "w:sdt": {
                    const inner = child(c, "w:sdtContent");
                    if (inner)
                        walk(inner, link);
                    break;
                }
                }
            }
        };
        walk(p, "");
        if (now.runs.length > 0 || made === 0)
            end();
        for (const paragraph of later)
            into.push(paragraph);
    }

    // An edge as a table or a cell says it: { w: points, color }.
    const edge = (node) => {
        const kind = node.a["w:val"] ?? "single";
        if (kind === "nil" || kind === "none")
            return { w: 0, color: "" };
        return { w: (Number(node.a["w:sz"]) || 4) / 8, color: colorOf(node.a["w:color"]) || "#000000" };
    };
    const sides = { "w:top": "top", "w:left": "left", "w:start": "left", "w:bottom": "bottom", "w:right": "right", "w:end": "right",
                    "w:insideH": "insideH", "w:insideV": "insideV" };
    const edges = (node, into) => {
        if (node) {
            for (const c of node.c) {
                if (sides[c.n])
                    into[sides[c.n]] = edge(c);
            }
        }
        return into;
    };

    // A table inside a cell: a line for each of its rows.
    function flatTable(tbl, into) {
        const style = val(child(tbl, "w:tblPr"), "w:tblStyle") ?? styles.usual.table;
        for (const row of wrapped(tbl, "w:tr")) {
            let line = null;
            for (const tc of wrapped(row, "w:tc")) {
                const said = [];
                blocks(tc, style, said, true);
                if (said.length === 0)
                    continue;
                if (line)
                    line.runs.push(Object.assign({}, line.runs[line.runs.length - 1], { text: "\t" }));
                else
                    line = Object.assign({}, said[0], { runs: [] });
                said.forEach((paragraph, i) => {
                    if (i > 0)
                        line.runs.push(Object.assign({}, paragraph.runs[0], { text: " " }));
                    for (const run of paragraph.runs)
                        line.runs.push(run);
                });
            }
            if (line)
                into.push(line);
        }
    }

    function readTable(tbl) {
        const tblPr = child(tbl, "w:tblPr");
        const style = val(tblPr, "w:tblStyle") ?? styles.usual.table;
        const lines = {};
        for (const one of chain(style))
            edges(child(child(one.node, "w:tblPr"), "w:tblBorders"), lines);
        edges(child(tblPr, "w:tblBorders"), lines);
        const grid = children(child(tbl, "w:tblGrid"), "w:gridCol").map(col => points(col.a["w:w"]) ?? 0);
        const rows = wrapped(tbl, "w:tr").filter(row => wrapped(row, "w:tc").length > 0);
        if (rows.length === 0)
            return;
        const table = ++tables;
        const read = [], above = [];
        const wide = (tc) => Math.max(1, Number(val(child(tc, "w:tcPr"), "w:gridSpan")) || 1);
        const across = (row) => (Number(val(child(row, "w:trPr"), "w:gridBefore")) || 0)
            + wrapped(row, "w:tc").reduce((sum, tc) => sum + wide(tc), 0);
        const columns = Math.max(grid.length, Math.max.apply(null, rows.map(across)));
        rows.forEach((row, r) => {
            let c = Number(val(child(row, "w:trPr"), "w:gridBefore")) || 0;
            for (const tc of wrapped(row, "w:tc")) {
                const pr = child(tc, "w:tcPr");
                const span = wide(tc);
                const merge = child(pr, "w:vMerge");
                const at = c;
                c += span;
                // A cell that goes on from the one above it is that one,
                // a row taller.
                if (merge && (merge.a["w:val"] ?? "continue") === "continue" && above[at]) {
                    above[at].cell.rows = r - above[at].cell.row + 1;
                    continue;
                }
                const own = edges(child(pr, "w:tcBorders"), {});
                // A cell has one border here, all round it: lines on some
                // of its edges only (a rule under a heading row) are left
                // out rather than drawn as a box.
                const drawn = [own.top ?? (r === 0 ? lines.top : lines.insideH), own.left ?? (at === 0 ? lines.left : lines.insideV),
                               own.bottom ?? (r === rows.length - 1 ? lines.bottom : lines.insideH),
                               own.right ?? (at + span >= columns ? lines.right : lines.insideV)].filter(e => e && e.w > 0);
                const four = drawn.length === 4 ? drawn : [];
                const border = four.length > 0 ? Math.max.apply(null, four.map(e => e.w)) : 0;
                const said = child(pr, "w:tcW"), kind = said ? (said.a["w:type"] ?? "dxa") : "";
                let width = 0;
                if (kind === "dxa" && Number(said.a["w:w"]) > 0) {
                    width = Number(said.a["w:w"]) / 20;
                } else if (kind !== "auto") {
                    for (let k = at; k < at + span; ++k)
                        width += grid[k] ?? 0;
                }
                const upright = val(pr, "w:vAlign");
                const one = { cell: { table, row: r, column: at, rows: 1, columns: span,
                                      width: width > 0 ? Math.max(1, width - 10 - border) : 0,
                                      border, borderColor: four.length > 0 ? four[0].color || "#000000" : "#000000",
                                      fill: colorOf(child(pr, "w:shd")?.a["w:fill"]),
                                      valign: upright === "center" ? "middle" : upright === "bottom" ? "bottom" : "top" },
                              paras: [] };
                blocks(tc, style, one.paras, true);
                if (one.paras.length === 0)
                    one.paras.push(Object.assign({}, paraDefaults, { tabs: [], list: null, runs: [Object.assign({ text: "" }, shaped(inherited(styles.usual.paragraph, style).run))] }));
                for (let k = at; k < at + span; ++k)
                    above[k] = k === at && merge ? one : null;
                read.push(one);
            }
        });
        for (const one of read) {
            for (const paragraph of one.paras) {
                paragraph.cell = Object.assign({}, one.cell);
                paragraphs.push(paragraph);
            }
        }
    }

    // What is set one under another: paragraphs and tables, and what
    // only wraps them.
    function blocks(node, tableStyle, into, inCell) {
        for (const c of node.c) {
            switch (c.n) {
            case "w:p": readParagraph(c, tableStyle, into); break;
            case "w:tbl":
                if (inCell)
                    flatTable(c, into);
                else
                    readTable(c);
                break;
            case "w:sdt": {
                const inner = child(c, "w:sdtContent");
                if (inner)
                    blocks(inner, tableStyle, into, inCell);
                break;
            }
            case "w:customXml": case "w:ins": case "w:moveTo": case "w:smartTag": blocks(c, tableStyle, into, inCell); break;
            }
        }
    }
    blocks(body, undefined, paragraphs, false);
    if (paragraphs.length === 0)
        paragraphs.push(Object.assign({}, paraDefaults, { tabs: [], list: null, runs: [Object.assign({ text: "" }, shaped(inherited(styles.usual.paragraph, undefined).run))] }));
    return { view: null, paragraphs };
}

// ------------------------------------------------------------ writing

const pictures = { png: "image/png", jpg: "image/jpeg", jpeg: "image/jpeg", gif: "image/gif", tif: "image/tiff", tiff: "image/tiff", bmp: "image/bmp" };

function suffix(name) {
    const dot = name.lastIndexOf(".");
    return dot > 0 ? name.slice(dot + 1).toLowerCase() : "";
}

/** Whether an attachment of this name is a picture a .docx can hold. */
export function isPicture(name) {
    return pictures[suffix(name)] !== undefined;
}

/** Whether a model holds something a .docx can't: a file that is no
 *  picture. */
export function holdsFiles(model) {
    return model.paragraphs.some(paragraph => paragraph.runs.some(run => run.attachment && !isPicture(run.attachment)));
}

function escaped(text) {
    let out = "";
    for (const ch of text) {
        const code = ch.codePointAt(0);
        // (What XML has no way to say is left out.)
        if ((code < 0x20 && code !== 9 && code !== 10 && code !== 13) || code === 0xfffe || code === 0xffff)
            continue;
        out += ch === "&" ? "&amp;" : ch === "<" ? "&lt;" : ch === ">" ? "&gt;" : ch === "\"" ? "&quot;" : ch;
    }
    return out;
}

const twips = (value) => Math.round((value || 0) * 20);
const hexOf = (color) => color.slice(1).toUpperCase();

const wordNames = { decimal: "decimal", "lower-alpha": "lowerLetter", "upper-alpha": "upperLetter", "lower-roman": "lowerRoman", "upper-roman": "upperRoman" };
const bullets = { disc: "•", circle: "◦", square: "▪" };

const head = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n";
const spaces = "xmlns:w=\"http://schemas.openxmlformats.org/wordprocessingml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\"";
const relKinds = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/";
// The text's width on the page written (US Letter, an inch all round).
const pageText = 9360;

/** A model as a Word document: { parts: each part's text under its path
 *  in the zip, media: [{ name, path }], the attachments (pictures) to put
 *  in it and where }. */
export function write(model) {
    const rels = [{ type: "styles", target: "styles.xml" }];
    const relate = (type, target, external) => {
        let at = rels.findIndex(rel => rel.type === type && rel.target === target);
        if (at < 0)
            at = rels.push({ type, target, external }) - 1;
        return "rId" + (at + 1);
    };
    const media = [];
    const lists = [];
    const listIndex = (id) => {
        let at = lists.findIndex(list => list.id === id);
        if (at < 0)
            at = lists.push({ id, levels: [], starts: [] }) - 1;
        return at;
    };
    for (const paragraph of model.paragraphs) {
        if (!paragraph.list)
            continue;
        const list = lists[listIndex(paragraph.list.id)], levels = list.levels;
        for (let l = 0; l <= paragraph.list.level; ++l)
            levels[l] = l === paragraph.list.level ? paragraph.list.marker : levels[l] ?? paragraph.list.marker;
        if (paragraph.list.start !== undefined && list.starts[paragraph.list.level] === undefined)
            list.starts[paragraph.list.level] = paragraph.list.start;
    }
    if (lists.length > 0)
        relate("numbering", "numbering.xml");

    // A run's look: all of it, but a link's color and underline, which
    // are its style's (Word's own "Hyperlink").
    const runLook = (run, onLink) => {
        const family = escaped(run.family || "Helvetica"), size = Math.max(1, Math.round((run.size || 12) * 2));
        let out = onLink ? "<w:rStyle w:val=\"Hyperlink\"/>" : "";
        out += `<w:rFonts w:ascii="${family}" w:hAnsi="${family}" w:eastAsia="${family}" w:cs="${family}"/>`;
        if (run.bold)
            out += "<w:b/><w:bCs/>";
        if (run.italic)
            out += "<w:i/><w:iCs/>";
        if (run.strike)
            out += "<w:strike/>";
        if (run.color)
            out += `<w:color w:val="${hexOf(run.color)}"/>`;
        out += `<w:sz w:val="${size}"/><w:szCs w:val="${size}"/>`;
        if (run.underline)
            out += "<w:u w:val=\"single\"/>";
        if (run.background)
            out += `<w:shd w:val="clear" w:color="auto" w:fill="${hexOf(run.background)}"/>`;
        if (run.script)
            out += `<w:vertAlign w:val="${run.script === "super" ? "superscript" : "subscript"}"/>`;
        return out;
    };
    let drawn = 0;
    const drawing = (run) => {
        let at = media.findIndex(one => one.name === run.attachment);
        if (at < 0)
            at = media.push({ name: run.attachment, path: `word/media/image${media.length + 1}.${suffix(run.attachment)}` }) - 1;
        const id = relate("image", media[at].path.slice(5));
        // As large as the file says, or as the page is wide.
        let width = run.width > 0 ? run.width : 96, height = run.height > 0 ? run.height : 96;
        if (width > pageText / 20) {
            height *= pageText / 20 / width;
            width = pageText / 20;
        }
        const cx = Math.round(width * 12700), cy = Math.round(height * 12700);
        drawn += 1;
        return `<w:drawing><wp:inline xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" distT="0" distB="0" distL="0" distR="0">`
            + `<wp:extent cx="${cx}" cy="${cy}"/><wp:effectExtent l="0" t="0" r="0" b="0"/><wp:docPr id="${drawn}" name="Picture ${drawn}"/>`
            + `<wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>`
            + `<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">`
            + `<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="${drawn}" name="${escaped(run.attachment)}"/><pic:cNvPicPr/></pic:nvPicPr>`
            + `<pic:blipFill><a:blip r:embed="${id}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>`
            + `<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="${cx}" cy="${cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>`
            + `</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing>`;
    };
    // A run's words: tabs and line ends are elements of their own.
    const words = (text) => {
        let out = "", piece = "";
        const flush = () => {
            if (piece !== "")
                out += `<w:t xml:space="preserve">${escaped(piece)}</w:t>`;
            piece = "";
        };
        for (const ch of text) {
            if (ch === "\t" || ch === "\u2028" || ch === "\n") {
                flush();
                out += ch === "\t" ? "<w:tab/>" : "<w:br/>";
            } else if (ch !== attachmentChar) {
                piece += ch;
            }
        }
        flush();
        return out;
    };
    const paragraphXml = (paragraph) => {
        let pr = "";
        if (paragraph.list)
            pr += `<w:numPr><w:ilvl w:val="${paragraph.list.level}"/><w:numId w:val="${listIndex(paragraph.list.id) + 1}"/></w:numPr>`;
        else if ((paragraph.tabs ?? []).length > 0)
            pr += "<w:tabs>" + paragraph.tabs.map(tab => `<w:tab w:val="left" w:pos="${twips(tab)}"/>`).join("") + "</w:tabs>";
        pr += `<w:spacing w:before="${twips(paragraph.before)}" w:after="${twips(paragraph.after)}" w:line="${Math.round((paragraph.spacing || 1) * 240)}" w:lineRule="auto"/>`;
        if (!paragraph.list && (paragraph.left || paragraph.right || paragraph.first)) {
            pr += `<w:ind w:left="${twips(paragraph.left)}" w:right="${twips(paragraph.right)}"`
                + (paragraph.first < 0 ? ` w:hanging="${twips(-paragraph.first)}"` : paragraph.first > 0 ? ` w:firstLine="${twips(paragraph.first)}"` : "") + "/>";
        } else if (paragraph.list && paragraph.right) {
            pr += `<w:ind w:right="${twips(paragraph.right)}"/>`;
        }
        const align = { center: "center", right: "right", justify: "both" }[paragraph.align];
        if (align)
            pr += `<w:jc w:val="${align}"/>`;
        let body = "";
        const said = paragraph.runs.filter(run => run.text !== "" && (!run.attachment || isPicture(run.attachment)));
        // An empty paragraph's look is its mark's.
        if (said.length === 0)
            pr += "<w:rPr>" + runLook(paragraph.runs[0] ?? {}, false) + "</w:rPr>";
        let link = "";
        for (const run of said) {
            const to = run.link ?? "";
            if (to !== link) {
                if (link !== "")
                    body += "</w:hyperlink>";
                if (to !== "")
                    body += `<w:hyperlink r:id="${relate("hyperlink", to, true)}" w:history="1">`;
                link = to;
            }
            body += "<w:r><w:rPr>" + runLook(run, to !== "") + "</w:rPr>" + (run.attachment ? drawing(run) : words(run.text)) + "</w:r>";
        }
        if (link !== "")
            body += "</w:hyperlink>";
        return "<w:p><w:pPr>" + pr + "</w:pPr>" + body + "</w:p>";
    };
    // A table: its columns' widths (a cell's own where it says one, the
    // rest of the page shared out among the others), then row by row,
    // each cell with its width, what it is merged over, its four edges,
    // its fill and how it is aligned upright. A cell merged into the one
    // above is there too, empty, as Word has them.
    const tableXml = (list) => {
        const cells = [];
        for (const paragraph of list) {
            const last = cells[cells.length - 1];
            if (last && last.cell.row === paragraph.cell.row && last.cell.column === paragraph.cell.column)
                last.paras.push(paragraph);
            else
                cells.push({ cell: paragraph.cell, paras: [paragraph] });
        }
        const tall = (cell) => Math.max(1, cell.rows || 1), wide = (cell) => Math.max(1, cell.columns || 1);
        const rows = Math.max.apply(null, cells.map(one => one.cell.row + tall(one.cell)));
        const columns = Math.max.apply(null, cells.map(one => one.cell.column + wide(one.cell)));
        const at = (r, c) => cells.find(one => r >= one.cell.row && r < one.cell.row + tall(one.cell)
                                               && c >= one.cell.column && c < one.cell.column + wide(one.cell));
        const outer = (cell) => twips(cell.width + 10 + (cell.border || 0));
        const grid = [];
        let taken = 0, shared = 0;
        for (let c = 0; c < columns; ++c) {
            const sized = cells.find(one => one.cell.column === c && wide(one.cell) === 1 && one.cell.width > 0);
            grid[c] = sized ? outer(sized.cell) : 0;
            taken += grid[c];
            shared += sized ? 0 : 1;
        }
        for (let c = 0; c < columns; ++c) {
            if (grid[c] === 0)
                grid[c] = Math.max(360, Math.round((pageText - taken) / shared));
        }
        let out = "<w:tbl><w:tblPr><w:tblW w:w=\"0\" w:type=\"auto\"/><w:tblCellMar><w:left w:w=\"100\" w:type=\"dxa\"/><w:right w:w=\"100\" w:type=\"dxa\"/></w:tblCellMar></w:tblPr>"
            + "<w:tblGrid>" + grid.map(w => `<w:gridCol w:w="${w}"/>`).join("") + "</w:tblGrid>";
        for (let r = 0; r < rows; ++r) {
            out += "<w:tr>";
            for (let c = 0; c < columns; ++c) {
                const one = at(r, c);
                if (!one) {
                    out += "<w:tc><w:tcPr><w:tcW w:w=\"0\" w:type=\"auto\"/></w:tcPr><w:p/></w:tc>";
                    continue;
                }
                const cell = one.cell;
                if (cell.column !== c)
                    continue;
                let pr = cell.width > 0 ? `<w:tcW w:w="${outer(cell)}" w:type="dxa"/>` : "<w:tcW w:w=\"0\" w:type=\"auto\"/>";
                if (wide(cell) > 1)
                    pr += `<w:gridSpan w:val="${wide(cell)}"/>`;
                if (tall(cell) > 1)
                    pr += cell.row === r ? "<w:vMerge w:val=\"restart\"/>" : "<w:vMerge/>";
                const line = cell.border > 0
                    ? `w:val="single" w:sz="${Math.max(2, Math.round(cell.border * 8))}" w:space="0" w:color="${hexOf(cell.borderColor || "#000000")}"`
                    : "w:val=\"nil\"";
                pr += `<w:tcBorders><w:top ${line}/><w:left ${line}/><w:bottom ${line}/><w:right ${line}/></w:tcBorders>`;
                if (cell.fill)
                    pr += `<w:shd w:val="clear" w:color="auto" w:fill="${hexOf(cell.fill)}"/>`;
                pr += `<w:vAlign w:val="${{ middle: "center", bottom: "bottom" }[cell.valign] ?? "top"}"/>`;
                out += "<w:tc><w:tcPr>" + pr + "</w:tcPr>" + (cell.row === r ? one.paras.map(paragraphXml).join("") : "<w:p/>") + "</w:tc>";
            }
            out += "</w:tr>";
        }
        return out + "</w:tbl>";
    };

    let body = "";
    const all = model.paragraphs;
    for (let index = 0; index < all.length;) {
        const paragraph = all[index];
        if (!paragraph.cell) {
            body += paragraphXml(paragraph);
            index += 1;
            continue;
        }
        let end = index;
        while (end < all.length && all[end].cell && all[end].cell.table === paragraph.cell.table)
            ++end;
        body += tableXml(all.slice(index, end));
        index = end;
    }
    // (Word wants a paragraph after a document's last table.)
    if (all.length > 0 && all[all.length - 1].cell)
        body += "<w:p/>";

    const parts = {};
    const kinds = [];
    for (const one of media) {
        if (!kinds.includes(suffix(one.name)))
            kinds.push(suffix(one.name));
    }
    parts["[Content_Types].xml"] = head + "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
        + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"xml\" ContentType=\"application/xml\"/>"
        + kinds.map(kind => `<Default Extension="${kind}" ContentType="${pictures[kind]}"/>`).join("")
        + "<Override PartName=\"/word/document.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml\"/>"
        + "<Override PartName=\"/word/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml\"/>"
        + (lists.length > 0 ? "<Override PartName=\"/word/numbering.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml\"/>" : "")
        + "<Override PartName=\"/docProps/core.xml\" ContentType=\"application/vnd.openxmlformats-package.core-properties+xml\"/>"
        + "<Override PartName=\"/docProps/app.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.extended-properties+xml\"/></Types>";
    parts["_rels/.rels"] = head + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        + `<Relationship Id="rId1" Type="${relKinds}officeDocument" Target="word/document.xml"/>`
        + "<Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties\" Target=\"docProps/core.xml\"/>"
        + `<Relationship Id="rId3" Type="${relKinds}extended-properties" Target="docProps/app.xml"/></Relationships>`;
    parts["docProps/core.xml"] = head + "<cp:coreProperties xmlns:cp=\"http://schemas.openxmlformats.org/package/2006/metadata/core-properties\" xmlns:dc=\"http://purl.org/dc/elements/1.1/\"/>";
    parts["docProps/app.xml"] = head + "<Properties xmlns=\"http://schemas.openxmlformats.org/officeDocument/2006/extended-properties\"><Application>TextEdit</Application></Properties>";
    parts["word/document.xml"] = head + `<w:document ${spaces}><w:body>` + body
        + `<w:sectPr><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720" w:gutter="0"/></w:sectPr></w:body></w:document>`;
    parts["word/_rels/document.xml.rels"] = head + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        + rels.map((rel, i) => `<Relationship Id="rId${i + 1}" Type="${relKinds}${rel.type}" Target="${escaped(rel.target)}"${rel.external ? " TargetMode=\"External\"" : ""}/>`).join("")
        + "</Relationships>";
    // The styles: nothing but what Word wants to find, and its link look.
    parts["word/styles.xml"] = head + `<w:styles ${spaces}><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Helvetica" w:hAnsi="Helvetica" w:eastAsia="Helvetica" w:cs="Helvetica"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr></w:rPrDefault>`
        + "<w:pPrDefault><w:pPr><w:spacing w:after=\"0\" w:line=\"240\" w:lineRule=\"auto\"/></w:pPr></w:pPrDefault></w:docDefaults>"
        + "<w:style w:type=\"paragraph\" w:default=\"1\" w:styleId=\"Normal\"><w:name w:val=\"Normal\"/><w:qFormat/></w:style>"
        + "<w:style w:type=\"character\" w:default=\"1\" w:styleId=\"DefaultParagraphFont\"><w:name w:val=\"Default Paragraph Font\"/><w:uiPriority w:val=\"1\"/><w:semiHidden/><w:unhideWhenUsed/></w:style>"
        + "<w:style w:type=\"table\" w:default=\"1\" w:styleId=\"TableNormal\"><w:name w:val=\"Normal Table\"/><w:uiPriority w:val=\"99\"/><w:semiHidden/><w:unhideWhenUsed/><w:tblPr><w:tblInd w:w=\"0\" w:type=\"dxa\"/><w:tblCellMar><w:top w:w=\"0\" w:type=\"dxa\"/><w:left w:w=\"108\" w:type=\"dxa\"/><w:bottom w:w=\"0\" w:type=\"dxa\"/><w:right w:w=\"108\" w:type=\"dxa\"/></w:tblCellMar></w:tblPr></w:style>"
        + "<w:style w:type=\"character\" w:styleId=\"Hyperlink\"><w:name w:val=\"Hyperlink\"/><w:basedOn w:val=\"DefaultParagraphFont\"/><w:uiPriority w:val=\"99\"/><w:unhideWhenUsed/><w:rPr><w:color w:val=\"0563C1\"/><w:u w:val=\"single\"/></w:rPr></w:style>"
        + "</w:styles>";
    if (lists.length > 0) {
        const numberedBy = (marker) => wordNames[marker] !== undefined;
        parts["word/numbering.xml"] = head + `<w:numbering ${spaces}>`
            + lists.map((list, i) => `<w:abstractNum w:abstractNumId="${i}"><w:multiLevelType w:val="hybridMultilevel"/>`
                + [0, 1, 2, 3, 4, 5, 6, 7, 8].map(depth => {
                    const marker = list.levels[depth] ?? (numberedBy(list.levels[0]) ? list.levels[0] : ["disc", "circle", "square"][depth % 3]);
                    return `<w:lvl w:ilvl="${depth}"><w:start w:val="${list.starts[depth] ?? 1}"/><w:numFmt w:val="${wordNames[marker] ?? "bullet"}"/>`
                        + `<w:lvlText w:val="${numberedBy(marker) ? "%" + (depth + 1) + "." : bullets[marker] ?? "•"}"/><w:lvlJc w:val="left"/>`
                        + `<w:pPr><w:ind w:left="${720 * (depth + 1)}" w:hanging="360"/></w:pPr></w:lvl>`;
                }).join("") + "</w:abstractNum>").join("")
            + lists.map((list, i) => `<w:num w:numId="${i + 1}"><w:abstractNumId w:val="${i}"/></w:num>`).join("")
            + "</w:numbering>";
    }
    return { parts, media };
}
