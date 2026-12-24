// OpenDocument Text (.odt), read and written, through the model rtf.mjs
// describes: an .odt is a zip of XML parts, which the app's C++ side opens
// and closes (src/docx.cpp); here they are a plain object, each part's
// text under its path in the zip ("content.xml"). (Kept to the JavaScript
// QML's engine runs, as rtf.mjs is.)
//
// Read as a word processor shows it: the styles are worked out (the
// document's default, a paragraph's style with those it comes from, what
// the paragraph's own automatic style says, then each span's), lists get
// their markers and first numbers from their list styles, links their
// addresses, tables their columns' widths, their cells' borders (each
// side its own where they aren't alike), fills and merging, and pictures
// come as attachments, named as in the zip's Pictures folder.
//
// What a document holds that the model doesn't is left out: headers and
// footers, comments, columns and page breaks, a style's
// name (only its look is kept), headings' numbers, tab stops that
// aren't left ones, exact line heights, a picture's size where it isn't
// the file's own, formulas and charts. What a text box says comes after
// the paragraph it is anchored to; a footnote's or an endnote's mark stays
// where it is, raised, and the notes come at the document's end, each
// after its mark. A table inside a cell comes as a line
// for each of its rows, tabs between the cells. Text marked as deleted is
// left out, hidden text too.
//
// Written for LibreOffice and a Mac's TextEdit to read: every paragraph
// and span says all of its own look in an automatic style, lists are real
// ones, links real links, tables real tables, pictures drawn in line. Any
// other attachment is left out, as in a Word document.

import { xml as tree, child, children, find, escaped, closeUp, sided, sideOf } from "./xml.mjs";
import { properties, unmarked, numbered as counted, roundOf as listRound } from "./rtf.mjs";

const attachmentChar = String.fromCharCode(0xfffc);
const lineEnd = String.fromCharCode(0x2028);

// The prefixes this file knows the parts' namespaces by, whatever a
// document calls them itself.
const namespaces = {
    "urn:oasis:names:tc:opendocument:xmlns:office:1.0": "office",
    "urn:oasis:names:tc:opendocument:xmlns:style:1.0": "style",
    "urn:oasis:names:tc:opendocument:xmlns:text:1.0": "text",
    "urn:oasis:names:tc:opendocument:xmlns:table:1.0": "table",
    "urn:oasis:names:tc:opendocument:xmlns:drawing:1.0": "draw",
    "urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0": "fo",
    "urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0": "svg",
    "urn:oasis:names:tc:opendocument:xmlns:meta:1.0": "meta",
    "urn:oasis:names:tc:opendocument:xmlns:config:1.0": "config",
    "urn:oasis:names:tc:opendocument:xmlns:manifest:1.0": "manifest",
    "http://www.w3.org/1999/xlink": "xlink",
    "http://purl.org/dc/elements/1.1/": "dc",
};

/** A part's XML as a tree (xml.mjs), names under the prefixes above;
 *  `mixed` for the part that holds the text, whose paragraphs are words
 *  and elements in turn. */
export function xml(source, mixed) {
    return tree(source, namespaces, mixed === true);
}

// ------------------------------------------------------------ reading

const hundredth = (value) => Math.round(value * 100) / 100;

const units = { in: 72, inch: 72, cm: 72 / 2.54, mm: 72 / 25.4, pt: 1, pc: 12, px: 0.75 };

/** A measure ("0.5in", "1.27cm", "12pt") in points; nothing for what is
 *  no measure (a share: "50%"). */
export function length(value) {
    if (value === undefined)
        return undefined;
    const found = /^\s*(-?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:e-?[0-9]+)?)\s*(in|inch|cm|mm|pt|pc|px)?\s*$/i.exec(value);
    if (!found)
        return undefined;
    const number = parseFloat(found[1]) * units[(found[2] ?? "pt").toLowerCase()];
    return isFinite(number) ? hundredth(number) : undefined;
}

// "#FF0000", "#f00", or "rgb(255, 0, 0)" as "#ff0000"; anything else ("transparent") as none.
function colorOf(value) {
    if (value === undefined)
        return "";
    const v = String(value).trim().toLowerCase();
    if (/^#[0-9a-f]{6}$/.test(v))
        return v;
    if (/^#[0-9a-f]{3}$/.test(v))
        return "#" + v[1] + v[1] + v[2] + v[2] + v[3] + v[3];
    const m = /^rgb\(\s*([0-9.]+%?)\s*,\s*([0-9.]+%?)\s*,\s*([0-9.]+%?)\s*\)$/.exec(v);
    if (m) {
        const hex2 = (s) => {
            const n = s.endsWith("%") ? parseFloat(s) * 2.55 : parseFloat(s);
            return Math.max(0, Math.min(255, Math.round(n))).toString(16).padStart(2, "0");
        };
        return "#" + hex2(m[1]) + hex2(m[2]) + hex2(m[3]);
    }
    return "";
}

const alignments = Object.assign(Object.create(null), { start: "left", left: "left", center: "center", end: "right", right: "right", justify: "justify" });

// What a document that says nothing looks like.
const runDefaults = { family: "Times New Roman", size: 12, bold: false, italic: false, underline: false, strike: false,
                      color: "", background: "", script: "" };
const paraDefaults = { align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], fromStart: true };

// How far in a list's text stands for each of its levels, as the Editor
// lays lists out: where a paragraph that goes on under an item stands.
const listStep = 40;

// A list level's bullet as one of our three marks.
function bullet(text) {
    if (["o", "◦", "○", "⚬"].includes(text))
        return "circle";
    const other = { "⁃": "hyphen", "✓": "check", "◆": "diamond", "▫": "box" }[text];
    if (other)
        return other;
    // (And the square of the symbol fonts, kept in the private use area.)
    if (["▪", "■", "□", "◾", "◼", "§"].includes(text) || text.charCodeAt(0) === 0xf0a7 || text.charCodeAt(0) === 0xf06e)
        return "square";
    return "disc";
}

const numberFormats = Object.assign(Object.create(null), { "1": "decimal", a: "lower-alpha", A: "upper-alpha", i: "lower-roman", I: "upper-roman" });

// A font's family as a style names it: 'Liberation Serif', or the first
// of several.
function familyOf(value) {
    if (value === undefined)
        return "";
    const first = value.split(",")[0].trim();
    return first.replace(/^['"]|['"]$/g, "");
}

// What a style's text properties say, and only that. `scale`: a size
// said as a share of the size it comes from.
function textProps(node, fonts) {
    const out = {};
    if (!node)
        return out;
    const a = node.a;
    // The font by the name the document declares it under (one declared
    // without a family is no font: LibreOffice writes such for a font it
    // couldn't name), or by its own.
    const named = a["style:font-name"];
    const family = (named !== undefined && Object.prototype.hasOwnProperty.call(fonts, named) ? fonts[named] : named ?? "") || familyOf(a["fo:font-family"]);
    if (family)
        out.family = family;
    const size = a["fo:font-size"];
    if (size !== undefined) {
        if (/%\s*$/.test(size)) {
            const scale = parseFloat(size) / 100;
            if (Number.isFinite(scale) && scale > 0)
                out.scale = Math.min(100, scale);
        } else {
            const points = length(size);
            if (Number.isFinite(points) && points > 0)
                out.size = Math.max(1, Math.min(2000, points));
        }
    }
    const weight = a["fo:font-weight"];
    if (weight !== undefined)
        out.bold = weight === "bold" || parseInt(weight, 10) >= 600;
    if (a["fo:font-style"] !== undefined)
        out.italic = a["fo:font-style"] !== "normal";
    const under = a["style:text-underline-style"] ?? a["style:text-underline-type"];
    if (under !== undefined)
        out.underline = under !== "none";
    const through = a["style:text-line-through-style"] ?? a["style:text-line-through-type"];
    if (through !== undefined)
        out.strike = through !== "none";
    if (a["style:use-window-font-color"] === "true")
        out.color = "";
    else if (a["fo:color"] !== undefined)
        out.color = colorOf(a["fo:color"]);
    if (a["fo:background-color"] !== undefined)
        out.background = colorOf(a["fo:background-color"]);
    const position = a["style:text-position"];
    if (position !== undefined) {
        // Raised or lowered and made smaller is super- or subscript;
        // at its own size, only its baseline is moved (by a share of
        // its size, or by a measure as Cocoa writes one).
        const words = position.trim().split(/\s+/), first = words[0];
        const share = parseFloat(first), measure = /%$/.test(first) ? undefined : length(first);
        out.script = "";
        out.rise = 0;
        out.lift = 0;
        if (first === "super" || first === "sub")
            out.script = first;
        else if (measure !== undefined)
            out.rise = measure;
        else if (parseFloat(words[1] ?? "") === 100)
            out.lift = (share || 0) / 100;
        else
            out.script = share > 0 ? "super" : share < 0 ? "sub" : "";
    }
    // The room between letters: none said outright is no kerning at all,
    // as Cocoa reads it.
    const apart = a["fo:letter-spacing"];
    if (apart !== undefined)
        out.kern = apart === "normal" ? undefined : length(apart);
    if (a["style:text-outline"] !== undefined)
        out.outline = a["style:text-outline"] === "true";
    if (a["text:display"] !== undefined)
        out.hidden = a["text:display"] === "none";
    return out;
}

// What a style's paragraph properties say, and only that. Tab stops as
// the document measures them (`tabs`; from where, the reader knows).
function paraProps(node) {
    const out = {};
    if (!node)
        return out;
    const a = node.a;
    const alignKey = a["fo:text-align"];
    if (alignKey !== undefined && Object.prototype.hasOwnProperty.call(alignments, alignKey))
        out.align = alignments[alignKey];
    if (a["style:contextual-spacing"] !== undefined)
        out.tight = a["style:contextual-spacing"] === "true";
    if (a["fo:break-before"] !== undefined)
        out.pageBefore = a["fo:break-before"] === "page";
    if (a["style:writing-mode"] !== undefined)
        out.rtl = a["style:writing-mode"] === "rl-tb" || a["style:writing-mode"] === "rl";
    // (Where it is said from the line's start or end, the direction
    // settles which side: the reader does.)
    if (a["fo:text-align"] === "start" || a["fo:text-align"] === "end")
        out.fromStart = a["fo:text-align"] === "start";
    else if (a["fo:text-align"] !== undefined)
        out.fromStart = null;
    const all = length(a["fo:margin"]);
    const left = length(a["fo:margin-left"]) ?? all, right = length(a["fo:margin-right"]) ?? all;
    const before = length(a["fo:margin-top"]) ?? all, after = length(a["fo:margin-bottom"]) ?? all;
    const first = length(a["fo:text-indent"]);
    if (left !== undefined)
        out.left = left;
    if (right !== undefined)
        out.right = right;
    if (before !== undefined)
        out.before = Math.max(0, before);
    if (after !== undefined)
        out.after = Math.max(0, after);
    if (first !== undefined)
        out.first = first;
    // Line heights by lines; one said as a measure is that exactly, or
    // (under its own name) the least; then the room between lines.
    const height = a["fo:line-height"];
    if (height !== undefined) {
        const share = /%\s*$/.test(height) ? parseFloat(height) / 100 : 0;
        out.spacing = share > 0 ? hundredth(share) : 1;
        out.lineMin = out.lineMax = share > 0 ? 0 : Math.max(0, hundredth(length(height) ?? 0));
    }
    const least = length(a["style:line-height-at-least"]);
    if (least !== undefined) {
        out.lineMin = Math.max(0, hundredth(least));
        out.lineMax = 0;
    }
    const apartLines = length(a["style:line-spacing"]);
    if (apartLines !== undefined)
        out.leading = hundredth(apartLines);
    const stops = child(node, "style:tab-stops");
    if (stops)
        out.tabs = children(stops, "style:tab-stop").map(stop => length(stop.a["style:position"])).filter(at => at !== undefined);
    return out;
}

// A cell's edge as its style says it ("0.5pt solid #000000", "none"):
// { w: points, color }.
function edgeOf(value) {
    if (value === undefined)
        return undefined;
    const words = value.trim().split(/\s+/);
    if (words.includes("none") || words.includes("hidden"))
        return { w: 0, color: "" };
    let w = 0.75, color = "#000000";
    for (const word of words) {
        const measure = length(word);
        if (measure !== undefined)
            w = measure;
        else if (word === "thin")
            w = 0.75;
        else if (word === "medium")
            w = 1.5;
        else if (word === "thick")
            w = 2.25;
        else if (colorOf(word))
            color = colorOf(word);
    }
    return { w, color };
}

// What a style's cell properties say, and only that.
function cellProps(node) {
    const out = {};
    if (!node)
        return out;
    const a = node.a;
    const all = edgeOf(a["fo:border"]);
    for (const side of ["top", "left", "bottom", "right"]) {
        const one = edgeOf(a["fo:border-" + side]) ?? all;
        if (one)
            out[side] = one;
    }
    if (a["fo:background-color"] !== undefined)
        out.fill = colorOf(a["fo:background-color"]);
    const upright = a["style:vertical-align"];
    if (upright !== undefined)
        out.valign = upright === "middle" ? "middle" : upright === "bottom" ? "bottom" : "top";
    return out;
}

const pictures = Object.assign(Object.create(null), { png: "image/png", jpg: "image/jpeg", jpeg: "image/jpeg", gif: "image/gif", tif: "image/tiff", tiff: "image/tiff", bmp: "image/bmp" });

function suffix(name) {
    const dot = name.lastIndexOf(".");
    return dot > 0 ? name.slice(dot + 1).toLowerCase() : "";
}

/** Whether an attachment of this name is a picture an .odt can hold. */
export function isPicture(name) {
    return pictures[suffix(name)] !== undefined;
}

// Whether an address leads out of the document (one with a kind:
// "https:", "mailto:"), not to a place in it or a file beside it.
const leadsOut = (address) => /^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(address);

/** An OpenDocument text's parts as a model (rtf.mjs says what one is;
 *  `view` is null, an .odt doesn't say how large its window was). Null
 *  when the parts are no such document's. A picture's `attachment` is its
 *  file's name in the zip, without the folders. */
export function parse(parts) {
    if (parts["content.xml"] === undefined)
        return null;
    const content = child(xml(parts["content.xml"], true), "office:document-content");
    const body = child(child(content, "office:body"), "office:text");
    if (!body)
        return null;
    const common = parts["styles.xml"] !== undefined ? child(xml(parts["styles.xml"]), "office:document-styles") : undefined;

    // Whether tab stops are measured from the paragraph's left indent (a
    // word processor's way unless its settings say otherwise) or from the
    // text's edge (Cocoa's way, and ours).
    let tabsFromIndent = true;
    if (/CocoaODFWriter/.test(parts["meta.xml"] ?? ""))
        tabsFromIndent = false;
    else if (/config:name="TabsRelativeToIndent"[^>]*>\s*false/.test(parts["settings.xml"] ?? ""))
        tabsFromIndent = false;

    // One TextEdit wrote: each cell says its own sides (a word processor
    // gives a line between two cells to one of them).
    const ours = /<meta:generator>Ambrosia TextEdit</.test(parts["meta.xml"] ?? "");

    // The fonts by the names styles call them.
    const fonts = Object.create(null);
    for (const part of [common, content]) {
        for (const face of children(child(part, "office:font-face-decls"), "style:font-face")) {
            fonts[face.a["style:name"] ?? ""] = familyOf(face.a["svg:font-family"]);
        }
    }

    // The styles, by family and name: each one's own properties and what
    // it comes from; the lists' styles, by name.
    const styles = Object.create(null), usual = Object.create(null), listStyles = Object.create(null);
    const take = (holder, automatic) => {
        if (!holder)
            return;
        for (const style of holder.c) {
            if (style.n === "style:style" || style.n === "style:default-style") {
                const family = style.a["style:family"] ?? "paragraph";
                const one = { name: style.a["style:name"] ?? "", parent: style.a["style:parent-style-name"], automatic,
                              para: paraProps(child(style, "style:paragraph-properties")),
                              run: textProps(child(style, "style:text-properties"), fonts),
                              cell: cellProps(child(style, "style:table-cell-properties")),
                              width: length(child(style, "style:table-column-properties")?.a["style:column-width"]),
                              align: child(style, "style:table-properties")?.a["table:align"] };
                if (style.n === "style:default-style")
                    usual[family] = one;
                else
                    (styles[family] ?? (styles[family] = Object.create(null)))[one.name] = one;
            } else if (style.n === "text:list-style") {
                const levels = Object.create(null);
                for (const level of style.c) {
                    const depth = level.a["text:level"] ?? "1";
                    if (level.n === "text:list-level-style-bullet") {
                        levels[depth] = { marker: bullet(level.a["text:bullet-char"] ?? "") };
                    } else if (level.n === "text:list-level-style-image") {
                        levels[depth] = { marker: "disc" };
                    } else if (level.n === "text:list-level-style-number") {
                        const format = level.a["style:num-format"] ?? "";
                        const start = Number(level.a["text:start-value"] ?? "1");
                        // (And what is written round the number, and how
                        // many levels' numbers it shows.)
                        levels[depth] = { marker: format === "" ? null : numberFormats[format] ?? "decimal",
                                          start: isFinite(start) && start >= 0 ? Math.round(start) : 1,
                                          prefix: level.a["style:num-prefix"] ?? "", suffix: level.a["style:num-suffix"] ?? "",
                                          shown: Number(level.a["text:display-levels"] ?? "1") || 1 };
                    }
                }
                listStyles[style.a["style:name"] ?? ""] = levels;
            }
        }
    };
    take(child(common, "office:styles"), false);
    take(child(content, "office:automatic-styles"), true);

    const chains = Object.create(null);
    // A style and those it comes from, the first of them first.
    const chain = (family, name) => {
        const of = styles[family];
        if (name === undefined || !of || !of[name])
            return [];
        const key = family + "\n" + name;
        if (chains[key])
            return chains[key];
        const out = [], seen = new Set();
        for (let style = of[name]; style && !seen.has(style.name); style = of[style.parent]) {
            seen.add(style.name);
            out.unshift(style);
        }
        return chains[key] = out;
    };
    // A style's word laid over what is there (a size as a share of it).
    const over = (into, props) => {
        for (const key of Object.keys(props)) {
            if (key === "scale")
                into.size = hundredth(into.size * props.scale);
            else
                into[key] = props[key];
        }
        return into;
    };
    const bases = Object.create(null);
    // What a paragraph of a style starts from.
    const inherited = (name) => {
        const key = name ?? "";
        if (bases[key])
            return bases[key];
        const para = Object.assign({}, paraDefaults), run = Object.assign({}, runDefaults);
        // (The style a person named: not one made for a paragraph's own look.)
        let style = "";
        for (const one of (usual.paragraph ? [usual.paragraph] : []).concat(chain("paragraph", name))) {
            Object.assign(para, one.para);
            over(run, one.run);
            if (one !== usual.paragraph && !one.automatic)
                style = one.name;
        }
        return bases[key] = { para, run, style };
    };
    // A span's style laid over what its paragraph (or the span around
    // it) gives.
    const spanned = (base, name) => {
        const links = chain("text", name);
        if (links.length === 0)
            return base;
        const out = Object.assign({}, base);
        for (const one of links)
            over(out, one.run);
        return out;
    };
    const shaped = (props) => {
        const out = { family: props.family, size: props.size, bold: props.bold, italic: props.italic,
                      underline: props.underline, strike: props.strike, color: props.color,
                      background: props.background, script: props.script };
        const rise = props.rise || (props.lift ? Math.round(props.lift * props.size * 2) / 2 : 0);
        if (rise)
            out.rise = rise;
        if (props.kern !== undefined)
            out.kern = hundredth(props.kern);
        if (props.outline)
            out.outline = true;
        return out;
    };
    const alike = (run, format, link) => !run.attachment && (run.link ?? "") === link && run.family === format.family
        && run.size === format.size && run.bold === format.bold && run.italic === format.italic && run.underline === format.underline
        && run.strike === format.strike && run.color === format.color && run.background === format.background
        && run.script === format.script && (run.rise ?? 0) === (format.rise ?? 0) && run.kern === format.kern
        && !!run.outline === !!format.outline;

    const paragraphs = [];
    // The footnotes and endnotes: after everything else.
    const notes = [];
    const said = (node) => node ? node.c.map(c => c.n === "#" ? c.t : said(c)).join("") : "";
    let tables = 0, lists = 0;
    // The lists met, by the names later ones go on from them under.
    const listIds = Object.create(null);
    let lastList = null;

    // What a paragraph holds that says nothing where it stands.
    const silent = new Set(["office:annotation", "office:annotation-end", "text:ruby-text", "text:tracked-changes",
                            "text:change", "text:change-start", "text:change-end", "text:bookmark", "text:bookmark-start", "text:bookmark-end",
                            "text:reference-mark", "text:reference-mark-start", "text:reference-mark-end", "text:toc-mark", "text:toc-mark-start",
                            "text:toc-mark-end", "text:alphabetical-index-mark", "text:alphabetical-index-mark-start",
                            "text:alphabetical-index-mark-end", "text:user-index-mark", "text:user-index-mark-start", "text:user-index-mark-end",
                            "text:hidden-paragraph", "text:script", "text:soft-page-break", "svg:title", "svg:desc", "draw:glue-point",
                            "draw:enhanced-geometry", "draw:object", "draw:object-ole", "draw:plugin", "draw:applet", "draw:floating-frame",
                            "draw:contour-polygon", "draw:contour-path", "draw:image-map", "office:event-listeners"]);
    // The shapes a paragraph holds, for what is written in them.
    const shapes = new Set(["draw:text-box", "draw:custom-shape", "draw:rect", "draw:ellipse", "draw:circle", "draw:polygon",
                            "draw:polyline", "draw:path", "draw:line", "draw:connector", "draw:caption", "draw:g", "draw:regular-polygon"]);

    // A paragraph (or a heading): `list` when it is a list's item,
    // `under` how far in it stands when it only goes on under one.
    function readParagraph(p, into, list, under) {
        const base = inherited(p.a["text:style-name"]);
        const para = base.para;
        const tabs = list ? [] : para.tabs.map(tab => hundredth(tabsFromIndent ? tab + para.left : tab)).filter(tab => tab > 0).sort((x, y) => x - y);
        // (A list sets its items' indents itself, as rtf.mjs has it.)
        // (`style` and `tight` for closeUp, which takes them off again.)
        const rtl = para.rtl === true;
        const align = !rtl || para.fromStart == null ? para.align : para.fromStart ? "right" : "left";
        const fresh = () => {
            const out = { align, left: list ? 0 : hundredth(para.left + under), first: list ? 0 : para.first, right: para.right,
                          before: para.before, after: para.after, spacing: para.spacing, tabs: tabs.slice(),
                          list: list ? Object.assign({}, list) : null, runs: [], style: base.style, tight: para.tight === true };
            if (para.lineMin > 0)
                out.lineMin = para.lineMin;
            if (para.lineMax > 0)
                out.lineMax = para.lineMax;
            if (para.leading)
                out.leading = para.leading;
            if (rtl)
                out.direction = "rtl";
            return out;
        };
        const now = fresh();
        if (para.pageBefore === true && !list)
            now.page = true;
        // What a text box or a shape anchored here says: after it.
        const later = [];
        // Spaces one after another count as one, and none begins a
        // paragraph: more are said by an element of their own.
        let spaced = true;
        // Whether the last thing said is such a space (a paragraph's
        // last one is not its text's either).
        let trailing = false;
        // A picture that floats over its paragraph was said: what the
        // paragraph says after it begins under it, on a line of its own.
        let floated = false;
        const say = (text, format, link, more) => {
            if (text === "" || format.hidden === true)
                return;
            trailing = false;
            if (floated && !more)
                text = lineEnd + text;
            floated = false;
            const look = shaped(format);
            const last = now.runs[now.runs.length - 1];
            if (!more && last && alike(last, look, link)) {
                last.text += text;
                return;
            }
            const run = Object.assign({ text }, look);
            if (more)
                Object.assign(run, more);
            if (link !== "")
                run.link = link;
            now.runs.push(run);
        };
        const words = (text, format, link) => {
            let out = "";
            for (let i = 0; i < text.length; ++i) {
                const code = text.charCodeAt(i);
                if (code === 32 || code === 9 || code === 10 || code === 13) {
                    if (!spaced)
                        out += " ";
                    spaced = true;
                } else {
                    out += text[i];
                    spaced = false;
                }
            }
            say(out, format, link);
            if (out !== "" && format.hidden !== true)
                trailing = spaced;
        };
        const frame = (node, format, link) => {
            let shown = false;
            for (const c of node.c) {
                if (c.n === "draw:image" && !shown) {
                    const href = c.a["xlink:href"] ?? "";
                    const name = href.slice(href.lastIndexOf("/") + 1);
                    if (href !== "" && !leadsOut(href) && isPicture(name)) {
                        say(attachmentChar, format, link, { attachment: name, width: length(node.a["svg:width"]) ?? 0, height: length(node.a["svg:height"]) ?? 0 });
                        // (And no space begins that line.)
                        floated = (node.a["text:anchor-type"] ?? "as-char") !== "as-char";
                        spaced = floated;
                        shown = true;
                    }
                } else if (c.n === "draw:text-box") {
                    blocks(c, later, true);
                }
            }
        };
        const walk = (node, format, link) => {
            for (const c of node.c) {
                switch (c.n) {
                case "#": words(c.t, format, link); break;
                case "text:span": walk(c, spanned(format, c.a["text:style-name"]), link); break;
                case "text:a": {
                    const href = c.a["xlink:href"] ?? "";
                    const safeHref = leadsOut(href) && !/^(?:javascript|vbscript|data):/i.test(href.replace(/[\x00-\x20]+/g, ""));
                    walk(c, format, safeHref ? href : link);
                    break;
                }
                case "text:s": {
                    const count = Math.max(1, Math.min(1000, Number(c.a["text:c"] ?? "1") || 1));
                    say(" ".repeat(count), format, link);
                    spaced = false;
                    break;
                }
                case "text:tab": say("\t", format, link); spaced = false; break;
                case "text:line-break": say(lineEnd, format, link); spaced = false; break;
                case "text:ruby": {
                    const said = child(c, "text:ruby-base");
                    if (said)
                        walk(said, format, link);
                    break;
                }
                case "draw:frame": frame(c, format, link); break;
                case "draw:a": walk(c, format, link); break;
                case "text:note": {
                    const mark = said(child(c, "text:note-citation")).trim();
                    const raised = Object.assign({}, format, { script: "super" });
                    say(mark, raised, link);
                    if (mark !== "")
                        spaced = false;
                    const held = [];
                    const inner = child(c, "text:note-body");
                    if (inner)
                        blocks(inner, held, true);
                    if (held.length > 0 && mark !== "") {
                        const first = held[0].runs[0];
                        if (first.attachment || first.link || first.script !== "")
                            held[0].runs.unshift(Object.assign({ text: " " }, shaped(first), { script: "" }));
                        else
                            first.text = " " + first.text;
                        held[0].runs.unshift(Object.assign({ text: mark }, shaped(first), { script: "super" }));
                    }
                    for (const paragraph of held)
                        notes.push(paragraph);
                    break;
                }
                default:
                    if (silent.has(c.n) || c.a["text:display"] === "none")
                        break;
                    if (shapes.has(c.n)) {
                        blocks(c, later, true);
                        break;
                    }
                    // (A field, or what only wraps words: what it shows.)
                    walk(c, format, link);
                }
            }
        };
        walk(p, base.run, "");
        if (trailing) {
            const last = now.runs[now.runs.length - 1];
            last.text = last.text.slice(0, -1);
            if (last.text === "")
                now.runs.pop();
        }
        // An empty paragraph's run is its mark's: what will be typed. (One
        // that only holds a text box is not there: the box's words are.)
        if (now.runs.length === 0)
            now.runs.push(Object.assign({ text: "" }, shaped(base.run)));
        if (now.runs[0].text !== "" || later.length === 0)
            into.push(now);
        for (const paragraph of later)
            into.push(paragraph);
    }

    // A list: its items' first paragraphs get the marker its style gives
    // their level, what else an item holds stands under it.
    function readList(node, into, inCell, outer) {
        let now;
        if (outer) {
            now = { style: node.a["text:style-name"] ?? outer.style, level: Math.min(8, outer.level + 1), id: outer.id, restart: undefined };
        } else {
            const style = node.a["text:style-name"];
            const from = node.a["text:continue-list"];
            let id;
            if (from !== undefined && listIds[from] !== undefined)
                id = listIds[from];
            else if (node.a["text:continue-numbering"] === "true" && lastList && lastList.style === style)
                id = lastList.id;
            else
                id = ++lists;
            now = { style, level: 0, id, restart: undefined };
            if (node.a["xml:id"] !== undefined)
                listIds[node.a["xml:id"]] = id;
            lastList = { style, id };
        }
        const level = () => (listStyles[now.style] ?? {})[String(now.level + 1)] ?? { marker: "disc", start: 1 };
        for (const item of node.c) {
            if (item.n !== "text:list-item" && item.n !== "text:list-header")
                continue;
            // An item that says its number begins a list of its own.
            const said = Number(item.a["text:start-value"]);
            if (item.a["text:start-value"] !== undefined && isFinite(said) && !outer) {
                now.id = ++lists;
                now.restart = Math.max(0, Math.round(said));
                lastList = { style: now.style, id: now.id };
            }
            let marked = item.n === "text:list-header";
            for (const c of item.c) {
                if (c.n === "text:p" || c.n === "text:h") {
                    const of = level();
                    if (!marked && of.marker) {
                        const list = { marker: of.marker, level: now.level, id: now.id };
                        const start = now.restart ?? of.start ?? 1;
                        if (counted(of.marker)) {
                            if (of.prefix)
                                list.prefix = of.prefix;
                            if (of.suffix !== undefined && of.suffix !== ".")
                                list.suffix = of.suffix;
                            if (of.shown > 1 && now.level > 0)
                                list.prepend = true;
                            if (start !== 1)
                                list.start = start;
                        }
                        readParagraph(c, into, list, 0);
                    } else {
                        readParagraph(c, into, null, listStep * (now.level + 1));
                    }
                    marked = true;
                } else if (c.n === "text:list") {
                    readList(c, into, inCell, now);
                } else {
                    blocks({ c: [c] }, into, inCell);
                }
            }
        }
    }

    // A table's rows, wherever it keeps them.
    function rowsOf(node, out) {
        for (const c of node.c) {
            if (c.n === "table:table-row")
                out.push(c);
            else if (["table:table-header-rows", "table:table-rows", "table:table-row-group"].includes(c.n))
                rowsOf(c, out);
        }
        return out;
    }
    function columnsOf(node, out) {
        for (const c of node.c) {
            if (c.n === "table:table-column") {
                const width = chain("table-column", c.a["table:style-name"]).reduce((w, one) => one.width ?? w, 0);
                const times = Math.max(1, Math.min(1000, Number(c.a["table:number-columns-repeated"] ?? "1") || 1));
                for (let n = 0; n < times && out.length < 1000; ++n)
                    out.push(width);
            } else if (["table:table-columns", "table:table-header-columns", "table:table-column-group"].includes(c.n)) {
                columnsOf(c, out);
            }
        }
        return out;
    }
    const cellLook = (name) => {
        const out = {};
        for (const one of (usual["table-cell"] ? [usual["table-cell"]] : []).concat(chain("table-cell", name)))
            Object.assign(out, one.cell);
        return out;
    };

    // A table inside a cell: a line for each of its rows.
    function flatTable(tbl, into) {
        for (const row of rowsOf(tbl, [])) {
            let line = null;
            for (const tc of children(row, "table:table-cell")) {
                const said = [];
                blocks(tc, said, true);
                if (said.length === 0)
                    continue;
                // (Words of one look, one after another, are one run.)
                const add = (run) => {
                    const last = line.runs[line.runs.length - 1];
                    if (last && !run.attachment && alike(last, run, run.link ?? ""))
                        last.text += run.text;
                    else
                        line.runs.push(run);
                };
                if (line)
                    add(Object.assign({}, shaped(line.runs[line.runs.length - 1]), { text: "\t" }));
                else
                    line = Object.assign({}, said[0], { runs: [] });
                said.forEach((paragraph, i) => {
                    if (i > 0)
                        add(Object.assign({}, shaped(paragraph.runs[0]), { text: " " }));
                    for (const run of paragraph.runs)
                        add(run);
                });
            }
            if (line)
                into.push(line);
        }
    }

    function readTable(tbl) {
        let widths = columnsOf(tbl, []);
        // A table that fills the page's width with columns all alike is
        // one whose cells share the width there is, whatever it is.
        const align = chain("table", tbl.a["table:style-name"]).reduce((said, one) => one.align ?? said, "margins");
        if (align === "margins" && widths.every(width => Math.abs(width - widths[0]) < 0.5))
            widths = [];
        const rows = rowsOf(tbl, []);
        // Each place in the table: the cell that is there (or the one
        // that covers it) and the edges its own style says.
        const places = [], read = [];
        rows.forEach((row, r) => {
            places[r] = [];
            let c = 0;
            for (const tc of row.c) {
                if (tc.n !== "table:table-cell" && tc.n !== "table:covered-table-cell")
                    continue;
                const look = cellLook(tc.a["table:style-name"]);
                if (tc.n === "table:covered-table-cell") {
                    const times = Math.max(1, Math.min(256, Number(tc.a["table:number-columns-repeated"] ?? "1") || 1));
                    for (let n = 0; n < times && c < 256; ++n)
                        places[r][c++] = { look, over: null };
                    continue;
                }
                const one = { row: r, column: c, look, node: tc,
                              columns: Math.max(1, Math.min(64, Number(tc.a["table:number-columns-spanned"] ?? "1") || 1)),
                              rows: Math.max(1, Math.min(1000, Number(tc.a["table:number-rows-spanned"] ?? "1") || 1)) };
                places[r][c++] = { look, over: null };
                read.push(one);
            }
        });
        if (read.length === 0)
            return;
        const table = ++tables;
        const columns = Math.max(widths.length, Math.max.apply(null, places.map(row => row.length)));
        // A place's line on a side: its own style's, or (a place a merged
        // cell covers) that cell's.
        const lineAt = (r, c, side, beside) => {
            const place = places[r] ? places[r][c] : undefined;
            // (One of ours says each cell's own sides: a line is the
            // cell's that drew it, and comes back so.)
            if (!place || (beside && ours))
                return undefined;
            const edge = place.look[side];
            if (edge && edge.w > 0)
                return edge;
            const covering = place.over ? place.over.look[side] : undefined;
            return covering && covering.w > 0 ? covering : undefined;
        };
        for (const one of read) {
            // (A merged cell is as large as the table has room for.)
            one.rows = Math.min(one.rows, rows.length - one.row);
            one.columns = Math.min(one.columns, columns - one.column);
            for (let r = one.row; r < one.row + one.rows; ++r) {
                for (let c = one.column; c < one.column + one.columns; ++c) {
                    if (places[r][c] && (r !== one.row || c !== one.column))
                        places[r][c].over = one;
                }
            }
        }
        for (const one of read) {
            const bottom = one.row + one.rows - 1, right = one.column + one.columns - 1;
            // A line between two cells is either's to say.
            const four = [lineAt(one.row, one.column, "top") ?? lineAt(one.row - 1, one.column, "bottom", true),
                          lineAt(one.row, one.column, "left") ?? lineAt(one.row, one.column - 1, "right", true),
                          lineAt(bottom, one.column, "bottom") ?? lineAt(bottom + 1, one.column, "top", true),
                          lineAt(one.row, right, "right") ?? lineAt(one.row, right + 1, "left", true)];
            const border = Math.max.apply(null, four.map(edge => edge ? edge.w : 0));
            let width = 0;
            for (let k = one.column; k <= right; ++k)
                width += widths[k] ?? 0;
            const cell = sided({ table, row: one.row, column: one.column, rows: one.rows, columns: one.columns,
                                 width: width > 0 ? Math.max(1, hundredth(width - 10 - border)) : 0 }, four);
            cell.fill = one.look.fill ?? "";
            cell.valign = one.look.valign ?? "top";
            const paras = [];
            blocks(one.node, paras, true);
            if (paras.length === 0)
                paras.push(Object.assign({}, paraDefaults, { tabs: [], list: null, runs: [Object.assign({ text: "" }, shaped(inherited(undefined).run))] }));
            for (const paragraph of paras) {
                paragraph.cell = Object.assign({}, cell);
                paragraphs.push(paragraph);
            }
        }
    }

    // What is set one under another: paragraphs, lists and tables, and
    // what only wraps them.
    function blocks(node, into, inCell) {
        for (const c of node.c) {
            switch (c.n) {
            case "text:p": case "text:h": readParagraph(c, into, null, 0); break;
            case "text:list": readList(c, into, inCell, null); break;
            case "text:numbered-paragraph": blocks(c, into, inCell); break;
            case "table:table":
                if (inCell)
                    flatTable(c, into);
                else
                    readTable(c);
                break;
            case "text:section": case "text:index-body": case "text:index-title": blocks(c, into, inCell); break;
            case "text:table-of-content": case "text:illustration-index": case "text:table-index": case "text:object-index":
            case "text:user-index": case "text:alphabetical-index": case "text:bibliography": {
                const inner = child(c, "text:index-body");
                if (inner)
                    blocks(inner, into, inCell);
                break;
            }
            case "draw:frame": readParagraph({ a: {}, c: [c] }, into, null, 0); break;
            }
        }
    }
    blocks(body, paragraphs, false);
    for (const paragraph of notes)
        paragraphs.push(paragraph);
    if (paragraphs.length === 0)
        paragraphs.push(Object.assign({}, paraDefaults, { tabs: [], list: null, runs: [Object.assign({ text: "" }, shaped(inherited(undefined).run))] }));
    const out = { view: null, paragraphs: closeUp(paragraphs) };
    // The document's properties (meta.xml), as Cocoa reads them: who
    // first wrote it is its author. A company and a copyright are ours
    // to keep there, as properties of the user's own.
    const meta = parts["meta.xml"] !== undefined ? find(xml(parts["meta.xml"]), "office:meta") : undefined;
    if (meta) {
        const words = (name) => child(meta, name)?.t ?? "";
        const own = (name) => children(meta, "meta:user-defined").find(one => (one.a["meta:name"] ?? "").toLowerCase() === name)?.t ?? "";
        const info = properties({ title: words("dc:title"), author: words("meta:initial-creator") || words("dc:creator"), subject: words("dc:subject"),
                                  comment: words("dc:description"), company: own("company"), copyright: own("copyright"),
                                  keywords: children(meta, "meta:keyword").map(one => one.t) });
        if (info)
            out.info = info;
    }
    // The paper: the page layout the styles give (a word processor's
    // first is its Standard page's).
    const sheet = common ? find(common, "style:page-layout-properties") : undefined;
    const wide = length(sheet?.a["fo:page-width"]), tall = length(sheet?.a["fo:page-height"]);
    if (wide > 0 && tall > 0)
        out.paper = { width: wide, height: tall };
    return out;
}

// ------------------------------------------------------------ writing

const head = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";
const spaces = "xmlns:office=\"urn:oasis:names:tc:opendocument:xmlns:office:1.0\" xmlns:style=\"urn:oasis:names:tc:opendocument:xmlns:style:1.0\""
    + " xmlns:text=\"urn:oasis:names:tc:opendocument:xmlns:text:1.0\" xmlns:table=\"urn:oasis:names:tc:opendocument:xmlns:table:1.0\""
    + " xmlns:draw=\"urn:oasis:names:tc:opendocument:xmlns:drawing:1.0\" xmlns:fo=\"urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0\""
    + " xmlns:xlink=\"http://www.w3.org/1999/xlink\" xmlns:svg=\"urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0\""
    + " xmlns:meta=\"urn:oasis:names:tc:opendocument:xmlns:meta:1.0\" xmlns:config=\"urn:oasis:names:tc:opendocument:xmlns:config:1.0\"";
const kind = "application/vnd.oasis.opendocument.text";
// The text's width on the page written (US Letter, an inch all round).
const pageText = 468;

// Points as a measure in inches, as Cocoa and LibreOffice write them.
const inches = (value) => (Math.round((value || 0) / 72 * 10000) / 10000) + "in";
const pointsOf = (value) => (Math.round((value || 0) * 100) / 100) + "pt";

const formatNames = Object.assign(Object.create(null), { decimal: "1", "lower-alpha": "a", "upper-alpha": "A", "lower-roman": "i", "upper-roman": "I" });
const bullets = Object.assign(Object.create(null), { disc: "•", circle: "◦", square: "▪", hyphen: "⁃", check: "✓", diamond: "◆", box: "▫" });
const quoted = (text) => escaped(text).replace(/"/g, "&quot;");

/** A model as an OpenDocument text: { parts: each part's text under its
 *  path in the zip, media: [{ name, path }], the attachments (pictures)
 *  to put in it and where }. */
export function write(model) {
    // (A model that names no paper is on US Letter.)
    const paper = model.paper ?? { width: 612, height: 792 };
    const inches = (points) => (Math.round(points / 72 * 10000) / 10000) + "in";
    // (OpenDocument has no highlighter of a Mac's kind: its colors instead.)
    model = unmarked(model);
    const media = [];
    const fonts = [];
    const fontName = (family) => {
        const name = family || "Helvetica";
        if (!fonts.includes(name))
            fonts.push(name);
        return name;
    };
    // The automatic styles, each written once: what says a look (its
    // properties, as XML) under the name given it.
    const made = { P: [], T: [], Cell: [], Column: [] };
    const named = (letter, properties) => {
        let at = made[letter].indexOf(properties);
        if (at < 0)
            at = made[letter].push(properties) - 1;
        return (letter.length > 1 ? "Table" + letter : letter) + (at + 1);
    };
    // A run's look: all of it, but what a link's own style gives (its
    // color and underline, where the run has none of its own).
    const runLook = (run) => {
        const size = pointsOf(run.size || 12);
        let out = `style:font-name="${escaped(fontName(run.family))}" fo:font-size="${size}" style:font-size-asian="${size}" style:font-size-complex="${size}"`;
        if (run.bold)
            out += " fo:font-weight=\"bold\" style:font-weight-asian=\"bold\" style:font-weight-complex=\"bold\"";
        if (run.italic)
            out += " fo:font-style=\"italic\" style:font-style-asian=\"italic\" style:font-style-complex=\"italic\"";
        if (run.underline)
            out += " style:text-underline-style=\"solid\" style:text-underline-width=\"auto\" style:text-underline-color=\"font-color\"";
        if (run.strike)
            out += " style:text-line-through-style=\"solid\" style:text-line-through-type=\"single\"";
        if (run.color)
            out += ` fo:color="${run.color}"`;
        if (run.background)
            out += ` fo:background-color="${run.background}"`;
        // (Its baseline moved: by a share of its size, which is what the
        // standard has; super- and subscript as LibreOffice writes them.)
        if (run.script)
            out += ` style:text-position="${run.script === "super" ? "super" : "sub"} 58%"`;
        else if (run.rise)
            out += ` style:text-position="${Math.round(run.rise / (run.size || 12) * 100)}% 100%"`;
        if (typeof run.kern === "number")
            out += ` fo:letter-spacing="${pointsOf(run.kern)}"` + (run.kern === 0 ? " style:letter-kerning=\"false\"" : "");
        if (run.outline)
            out += " style:text-outline=\"true\"";
        return `<style:text-properties ${out}/>`;
    };

    // The lists: each one's levels' markers and first numbers.
    const lists = [];
    const listIndex = (id) => {
        let at = lists.findIndex(list => list.id === id);
        if (at < 0)
            at = lists.push({ id, levels: [], starts: [], round: [], written: 0 }) - 1;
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
        if (list.round[paragraph.list.level] === undefined)
            list.round[paragraph.list.level] = listRound(paragraph);
    }

    let drawn = 0;
    const drawing = (run) => {
        let at = media.findIndex(one => one.name === run.attachment);
        if (at < 0)
            at = media.push({ name: run.attachment, path: `Pictures/image${media.length + 1}.${suffix(run.attachment)}` }) - 1;
        // As large as the file says, or as the page is wide.
        let width = run.width > 0 ? run.width : 96, height = run.height > 0 ? run.height : 96;
        if (width > pageText) {
            height *= pageText / width;
            width = pageText;
        }
        drawn += 1;
        return `<draw:frame draw:name="Picture ${drawn}" text:anchor-type="as-char" svg:width="${inches(width)}" svg:height="${inches(height)}" draw:z-index="${drawn - 1}">`
            + `<draw:image xlink:href="${escaped(media[at].path)}" xlink:type="simple" xlink:show="embed" xlink:actuate="onLoad"/></draw:frame>`;
    };
    // A paragraph's words. Spaces one after another count as one to a
    // reader, and none begins a paragraph: those are elements of their
    // own, as tabs and line ends are. `state.spaced`: whether a space
    // here would be lost.
    const words = (text, state) => {
        let out = "", pending = 0;
        const flush = () => {
            if (pending > 0)
                out += pending > 1 ? `<text:s text:c="${pending}"/>` : "<text:s/>";
            pending = 0;
        };
        for (const ch of text) {
            if (ch === " ") {
                if (state.spaced) {
                    pending += 1;
                } else {
                    out += " ";
                    state.spaced = true;
                }
                continue;
            }
            flush();
            if (ch === "\t") {
                out += "<text:tab/>";
                state.spaced = true;
            } else if (ch === lineEnd || ch === "\n") {
                out += "<text:line-break/>";
                state.spaced = true;
            } else if (ch !== attachmentChar) {
                out += escaped(ch);
                state.spaced = false;
            }
        }
        flush();
        return out;
    };
    const paragraphXml = (paragraph) => {
        let pr = "";
        if (!paragraph.list) {
            if (paragraph.left)
                pr += ` fo:margin-left="${inches(paragraph.left)}"`;
            if (paragraph.first)
                pr += ` fo:text-indent="${inches(paragraph.first)}"`;
        }
        if (paragraph.right)
            pr += ` fo:margin-right="${inches(paragraph.right)}"`;
        if (paragraph.before)
            pr += ` fo:margin-top="${inches(paragraph.before)}"`;
        if (paragraph.after)
            pr += ` fo:margin-bottom="${inches(paragraph.after)}"`;
        // (Right to left: the line's start is then its right.)
        const rtl = paragraph.direction === "rtl";
        const align = rtl ? { left: "end", center: "center", justify: "justify" }[paragraph.align]
                          : { center: "center", right: "end", justify: "justify" }[paragraph.align];
        if (align)
            pr += ` fo:text-align="${align}"`;
        if (rtl)
            pr += " style:writing-mode=\"rl-tb\"";
        if (paragraph.page && !paragraph.cell && !paragraph.list)
            pr += " fo:break-before=\"page\"";
        if (paragraph.spacing && paragraph.spacing !== 1)
            pr += ` fo:line-height="${Math.round(paragraph.spacing * 100)}%"`;
        else if (paragraph.lineMin > 0 && paragraph.lineMax === paragraph.lineMin)
            pr += ` fo:line-height="${pointsOf(paragraph.lineMin)}"`;
        else if (paragraph.lineMin > 0)
            pr += ` style:line-height-at-least="${pointsOf(paragraph.lineMin)}"`;
        if (paragraph.leading > 0 && !(paragraph.lineMin > 0) && (!paragraph.spacing || paragraph.spacing === 1))
            pr += ` style:line-spacing="${pointsOf(paragraph.leading)}"`;
        // (Tab stops from the text's edge: the settings part says so.)
        const stops = paragraph.list ? [] : paragraph.tabs ?? [];
        const tabs = stops.length > 0 ? "<style:tab-stops>" + stops.map(tab => `<style:tab-stop style:position="${inches(tab)}"/>`).join("") + "</style:tab-stops>" : "";
        const said = paragraph.runs.filter(run => run.text !== "" && (!run.attachment || isPicture(run.attachment)));
        // Each span says its whole look; an empty paragraph's is its
        // style's (its mark's: what will be typed there).
        const style = named("P", `<style:paragraph-properties${pr}>${tabs}</style:paragraph-properties>` + (said.length === 0 ? runLook(paragraph.runs[0] ?? {}) : ""));
        let body = "", link = "";
        const state = { spaced: true };
        for (let i = 0; i < said.length; ++i) {
            const run = said[i];
            const to = run.link ?? "";
            if (to !== link) {
                if (link !== "")
                    body += "</text:a>";
                if (to !== "")
                    body += `<text:a xlink:type="simple" xlink:href="${escaped(to)}" text:style-name="Internet_20_link" text:visited-style-name="Visited_20_Internet_20_Link">`;
                link = to;
            }
            if (run.attachment) {
                body += `<text:span text:style-name="${named("T", runLook(run))}">${drawing(run)}</text:span>`;
                state.spaced = false;
                continue;
            }
            // (A paragraph's last space would be lost as its first is.)
            let text = run.text, trailing = 0;
            if (i === said.length - 1) {
                while (text.endsWith(" ")) {
                    text = text.slice(0, -1);
                    trailing += 1;
                }
            }
            let inner = words(text, state);
            if (trailing > 0)
                inner += trailing > 1 ? `<text:s text:c="${trailing}"/>` : "<text:s/>";
            body += `<text:span text:style-name="${named("T", runLook(run))}">${inner}</text:span>`;
        }
        if (link !== "")
            body += "</text:a>";
        return `<text:p text:style-name="${style}">${body}</text:p>`;
    };
    // List items one after another, of one list: nested as their levels
    // say (an item deeper than the one before it is inside that one).
    const listXml = (items) => {
        const list = lists[listIndex(items[0].list.id)];
        const name = "L" + (listIndex(items[0].list.id) + 1);
        list.written += 1;
        let out = `<text:list xml:id="list${listIndex(items[0].list.id) + 1}x${list.written}" text:style-name="${name}"`
            + (list.written > 1 ? ` text:continue-list="list${listIndex(items[0].list.id) + 1}x${list.written - 1}" text:continue-numbering="true"` : "") + ">";
        // How deep the writing is: 0 inside the list's own first level.
        let depth = 0, open = false;
        for (const item of items) {
            const level = Math.max(0, Math.min(8, item.list.level));
            if (open && level <= depth)
                out += "</text:list-item>";
            while (depth > level) {
                out += "</text:list></text:list-item>";
                depth -= 1;
            }
            while (depth < level) {
                out += (open ? "" : "<text:list-item>") + "<text:list>";
                open = false;
                depth += 1;
            }
            out += "<text:list-item>" + paragraphXml(item);
            open = true;
        }
        if (open)
            out += "</text:list-item>";
        while (depth > 0) {
            out += "</text:list></text:list-item>";
            depth -= 1;
        }
        return out + "</text:list>";
    };
    // What stands one under another outside tables and in a cell.
    const blocksXml = (list) => {
        let out = "";
        for (let index = 0; index < list.length;) {
            if (!list[index].list) {
                out += paragraphXml(list[index]);
                index += 1;
                continue;
            }
            let end = index;
            while (end < list.length && list[end].list && list[end].list.id === list[index].list.id)
                ++end;
            out += listXml(list.slice(index, end));
            index = end;
        }
        return out;
    };
    let tableCount = 0;
    // A table: its columns' widths (a cell's own where it says one, the
    // rest of the page shared out among the others), then row by row,
    // each cell with what it is merged over and its style: its border,
    // fill and how it is aligned upright. A place a merged cell covers
    // is said too, as the format wants.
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
        const grid = [];
        let taken = 0, shared = 0;
        for (let c = 0; c < columns; ++c) {
            const sized = cells.find(one => one.cell.column === c && wide(one.cell) === 1 && one.cell.width > 0);
            grid[c] = sized ? sized.cell.width + 10 + (sized.cell.border || 0) : 0;
            taken += grid[c];
            shared += sized ? 0 : 1;
        }
        for (let c = 0; c < columns; ++c) {
            if (grid[c] === 0)
                grid[c] = Math.max(18, (pageText - taken) / shared);
        }
        const whole = grid.reduce((sum, w) => sum + w, 0);
        tableCount += 1;
        const name = "Table" + tableCount;
        made.Table = made.Table ?? [];
        // (Columns that all share the width: a table that fills the
        // page's, as a reader takes it back.)
        made.Table.push(`<style:style style:name="${name}" style:family="table"><style:table-properties style:width="${inches(whole)}" table:align="${shared === columns ? "margins" : "left"}" table:border-model="collapsing"/></style:style>`);
        let out = `<table:table table:name="${name}" table:style-name="${name}">`
            + grid.map(w => `<table:table-column table:style-name="${named("Column", `<style:table-column-properties style:column-width="${inches(w)}"/>`)}"/>`).join("");
        for (let r = 0; r < rows; ++r) {
            out += "<table:table-row>";
            for (let c = 0; c < columns; ++c) {
                const one = at(r, c);
                if (!one) {
                    out += "<table:table-cell office:value-type=\"string\"><text:p/></table:table-cell>";
                    continue;
                }
                const cell = one.cell;
                if (cell.row !== r || cell.column !== c) {
                    out += "<table:covered-table-cell/>";
                    continue;
                }
                const line = (i) => sideOf(cell, i).w > 0 ? `${pointsOf(sideOf(cell, i).w)} solid ${sideOf(cell, i).color || "#000000"}` : "none";
                const lines = cell.edges
                    ? `fo:border-top="${line(0)}" fo:border-left="${line(1)}" fo:border-bottom="${line(2)}" fo:border-right="${line(3)}"`
                    : `fo:border="${line(0)}"`;
                const style = named("Cell", `<style:table-cell-properties fo:padding-left="0.0694in" fo:padding-right="0.0694in" fo:padding-top="0in" fo:padding-bottom="0in" ${lines}`
                    + (cell.fill ? ` fo:background-color="${cell.fill}"` : "")
                    + ` style:vertical-align="${{ middle: "middle", bottom: "bottom" }[cell.valign] ?? "top"}"/>`);
                out += `<table:table-cell table:style-name="${style}"`
                    + (wide(cell) > 1 ? ` table:number-columns-spanned="${wide(cell)}"` : "")
                    + (tall(cell) > 1 ? ` table:number-rows-spanned="${tall(cell)}"` : "")
                    + " office:value-type=\"string\">" + blocksXml(one.paras) + "</table:table-cell>";
            }
            out += "</table:table-row>";
        }
        return out + "</table:table>";
    };

    let body = "";
    const all = model.paragraphs;
    for (let index = 0; index < all.length;) {
        let end = index;
        if (all[index].cell) {
            while (end < all.length && all[end].cell && all[end].cell.table === all[index].cell.table)
                ++end;
            body += tableXml(all.slice(index, end));
        } else {
            while (end < all.length && !all[end].cell)
                ++end;
            body += blocksXml(all.slice(index, end));
        }
        index = end;
    }

    const faces = () => "<office:font-face-decls>" + fonts.map(family => `<style:font-face style:name="${escaped(family)}" svg:font-family="${escaped(/[^A-Za-z0-9]/.test(family) ? "'" + family + "'" : family)}"/>`).join("") + "</office:font-face-decls>";
    const numbered = (marker) => formatNames[marker] !== undefined;
    const listStyles = lists.map((list, i) => `<text:list-style style:name="L${i + 1}">`
        + [0, 1, 2, 3, 4, 5, 6, 7, 8].map(depth => {
            const marker = list.levels[depth] ?? (numbered(list.levels[0]) ? list.levels[0] : ["disc", "circle", "square"][depth % 3]);
            // (What is round its number; and with the level over it
            // written first, how many levels' numbers show.)
            const round = list.round[depth] ?? {};
            let shown = 1;
            for (let l = depth; l > 0 && list.round[l]?.prepend; --l)
                shown += 1;
            const place = "<style:list-level-properties text:list-level-position-and-space-mode=\"label-alignment\">"
                + `<style:list-level-label-alignment text:label-followed-by="listtab" text:list-tab-stop-position="${inches(36 * (depth + 1))}" fo:text-indent="-0.25in" fo:margin-left="${inches(36 * (depth + 1))}"/>`
                + "</style:list-level-properties>";
            return numbered(marker)
                ? `<text:list-level-style-number text:level="${depth + 1}"` + (round.prefix ? ` style:num-prefix="${quoted(round.prefix)}"` : "")
                    + ((round.suffix ?? ".") !== "" ? ` style:num-suffix="${quoted(round.suffix ?? ".")}"` : "") + ` style:num-format="${formatNames[marker]}"`
                    + (shown > 1 ? ` text:display-levels="${shown}"` : "")
                    + ((list.starts[depth] ?? 1) !== 1 ? ` text:start-value="${list.starts[depth]}"` : "") + `>${place}</text:list-level-style-number>`
                : `<text:list-level-style-bullet text:level="${depth + 1}" text:bullet-char="${bullets[marker] ?? "•"}">${place}</text:list-level-style-bullet>`;
        }).join("") + "</text:list-style>").join("");
    const automatic = (made.Table ?? []).join("")
        + made.Column.map((properties, i) => `<style:style style:name="TableColumn${i + 1}" style:family="table-column">${properties}</style:style>`).join("")
        + made.Cell.map((properties, i) => `<style:style style:name="TableCell${i + 1}" style:family="table-cell">${properties}</style:style>`).join("")
        + made.P.map((properties, i) => `<style:style style:name="P${i + 1}" style:family="paragraph" style:parent-style-name="Standard">${properties}</style:style>`).join("")
        + made.T.map((properties, i) => `<style:style style:name="T${i + 1}" style:family="text">${properties}</style:style>`).join("")
        + listStyles;

    const parts = {};
    parts["mimetype"] = kind;
    parts["content.xml"] = head + `<office:document-content ${spaces} office:version="1.2">` + faces()
        + "<office:automatic-styles>" + automatic + "</office:automatic-styles>"
        + "<office:body><office:text>" + body + "</office:text></office:body></office:document-content>";
    // The styles: the look a paragraph has before it says its own, a
    // link's, and the page.
    fontName("Helvetica");
    parts["styles.xml"] = head + `<office:document-styles ${spaces} office:version="1.2">` + faces()
        + "<office:styles><style:default-style style:family=\"paragraph\"><style:paragraph-properties style:tab-stop-distance=\"0.5in\"/>"
        + "<style:text-properties style:font-name=\"Helvetica\" fo:font-size=\"12pt\"/></style:default-style>"
        + "<style:default-style style:family=\"table\"><style:table-properties table:border-model=\"collapsing\"/></style:default-style>"
        + "<style:style style:name=\"Standard\" style:family=\"paragraph\" style:class=\"text\"/>"
        + "<style:style style:name=\"Internet_20_link\" style:display-name=\"Internet link\" style:family=\"text\">"
        + "<style:text-properties fo:color=\"#0563c1\" style:text-underline-style=\"solid\" style:text-underline-width=\"auto\" style:text-underline-color=\"font-color\"/></style:style>"
        + "<style:style style:name=\"Visited_20_Internet_20_Link\" style:display-name=\"Visited Internet Link\" style:family=\"text\">"
        + "<style:text-properties fo:color=\"#954f72\" style:text-underline-style=\"solid\" style:text-underline-width=\"auto\" style:text-underline-color=\"font-color\"/></style:style>"
        + "</office:styles><office:automatic-styles><style:page-layout style:name=\"Standard\">"
        + "<style:page-layout-properties fo:page-width=\"" + inches(paper.width) + "\" fo:page-height=\"" + inches(paper.height) + "\" style:print-orientation=\"" + (paper.width > paper.height ? "landscape" : "portrait") + "\" fo:margin-top=\"1in\" fo:margin-bottom=\"1in\" fo:margin-left=\"1in\" fo:margin-right=\"1in\"/>"
        + "</style:page-layout></office:automatic-styles>"
        + "<office:master-styles><style:master-page style:name=\"Standard\" style:page-layout-name=\"Standard\"/></office:master-styles></office:document-styles>";
    // The document's properties, as Cocoa writes them; a company and a
    // copyright, for which the format has no place, as the user's own.
    const info = properties(model.info) ?? {};
    const said = (name, words) => words ? `<${name}>${escaped(words)}</${name}>` : "";
    parts["meta.xml"] = head + `<office:document-meta ${spaces} xmlns:dc="http://purl.org/dc/elements/1.1/" office:version="1.2"><office:meta><meta:generator>Ambrosia TextEdit</meta:generator>`
        + said("dc:title", info.title) + said("dc:description", info.comment) + said("dc:subject", info.subject) + said("meta:initial-creator", info.author)
        + (info.keywords ?? []).map(word => said("meta:keyword", word)).join("")
        + (info.company ? `<meta:user-defined meta:name="Company">${escaped(info.company)}</meta:user-defined>` : "")
        + (info.copyright ? `<meta:user-defined meta:name="Copyright">${escaped(info.copyright)}</meta:user-defined>` : "")
        + "</office:meta></office:document-meta>";
    parts["settings.xml"] = head + `<office:document-settings ${spaces} office:version="1.2"><office:settings>`
        + "<config:config-item-set config:name=\"ooo:configuration-settings\"><config:config-item config:name=\"TabsRelativeToIndent\" config:type=\"boolean\">false</config:config-item></config:config-item-set>"
        + "</office:settings></office:document-settings>";
    parts["META-INF/manifest.xml"] = head + "<manifest:manifest xmlns:manifest=\"urn:oasis:names:tc:opendocument:xmlns:manifest:1.0\" manifest:version=\"1.2\">"
        + `<manifest:file-entry manifest:full-path="/" manifest:version="1.2" manifest:media-type="${kind}"/>`
        + ["content.xml", "styles.xml", "meta.xml", "settings.xml"].map(path => `<manifest:file-entry manifest:full-path="${path}" manifest:media-type="text/xml"/>`).join("")
        + media.map(one => `<manifest:file-entry manifest:full-path="${escaped(one.path)}" manifest:media-type="${pictures[suffix(one.name)]}"/>`).join("")
        + "</manifest:manifest>";
    return { parts, media };
}
