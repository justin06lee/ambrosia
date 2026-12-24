// Rich Text Format, read and written: Qt has neither. TextEdit's documents
// are RTF, so this is what lets one made on a Mac open here and one made
// here open there. (Kept to the JavaScript QML's engine runs: no object
// spread, no ??=.) Written to match what Cocoa writes: the samples it is
// tested on (textedit/samples) are Cocoa's own, from textutil.
//
// Both ways go through a plain model, which the app's C++ side turns into
// a QTextDocument and back (src/editor.cpp):
//
//   { view: { width, height } | null,          the text area, in points
//     paragraphs: [ {
//       align: "left" | "center" | "right" | "justify",
//       left, first, right, before, after,     points; `first` from `left`
//       spacing,                               line height, 1 being single
//       lineMin, lineMax,                      a line's height at least and at
//                                              most, points (alike: exactly)
//       leading,                               room between lines, points
//       tabs: [points…],
//       list: null | { marker, level, id },    level from 0; marker as markers
//                                              (and `start`, a numbered one's
//                                              first number where it isn't 1;
//                                              `prefix` and `suffix`, what is
//                                              written round the marker where
//                                              it isn't the usual: nothing, and
//                                              a period after a number;
//                                              `prepend`: true where the item
//                                              it is under is written first)
//       runs: [ { text, family, size, bold, italic, underline, strike,
//                 color, background,            "#rrggbb" or "" for none
//                 script,                       "", "super" or "sub"
//                 level,                        how far, where it is more than 1
//                 rise,                         its baseline moved, points up
//                 kern,                         points between letters; 0: none,
//                                               not the font's own pairs either
//                 ligature,                     0: none, 2: every one
//                 outline,                      true: drawn as its outline
//                 highlight,                    a highlighter's: one of schemes
//                 attachment, width, height,    a file beside the text
//                 link } ],                     an address its text leads to
//       cell: { table, row, column,            in a table: which (from 1), where
//               rows, columns,                 how many it takes up (merged)
//               width,                         of its text, points; 0: its share
//               border, borderColor, fill,     points, "#rrggbb", "" for none
//               edges: [{ w, color } × 4],     its top, left, bottom and right
//                                              where they aren't alike (border
//                                              is then the widest of them)
//               valign },                      "top" "middle" "bottom" "baseline"
//       page,                                  true: it begins a new page
//       direction                              "rtl" or "ltr" where it is said
//     } ],
//     paged, zoom, readOnly,                   as the window showed it: wrapped
//                                              to pages, its size in percent
//                                              (where not 100), not to be edited
//     paper: { width, height } }               the document's paper in points,
//                                              where it names one (wider than
//                                              tall: on its side); none is US
//                                              Letter, as Cocoa reads and writes
//
// A model may have `info`, the document's properties (File ▸ Show
// Properties): { title, author, company, copyright, subject, comment }
// as words and `keywords` as a list, only those that say something
// (RTF's \info group, as Cocoa writes it).
//
// A paragraph always has a run, an empty one when it has no text: it says
// what will be typed there. A file kept beside the text (a picture, or any
// other: Cocoa's \NeXTGraphic, in a document that is a folder, .rtfd) is a
// run of its own: `attachment` its name in the folder, its text the one
// character `attachmentChar`, `width` and `height` its size in points as
// the file says (a reader goes by the file, not by these). A link (RTF's
// HYPERLINK field) is its runs' `link`, the address; its color and
// underline are the reader's to draw, the runs keep their own. A run's
// keys from `level` on, a paragraph's `lineMin`, `lineMax`, `leading`,
// `page` and `direction` and the document's last three are only there
// where they say something. A page
// break (Cocoa keeps one as a character inside a paragraph, RTF as \page)
// is the paragraph after it beginning a new page. A table's cell is
// its paragraphs, one after another, each with the same `cell` (only
// paragraphs in a table have one); cells come row by row, and a table is
// the paragraphs next to each other with one `table`. A cell's padding is
// Cocoa's, 5 points left and right. What RTF holds that the model doesn't
// (pictures inside the file, styles, headers, a table inside a table's
// cell, which comes through as text with tabs between its cells) is left
// out on reading.

// What stands in the text where an attachment is.
export const attachmentChar = "\ufffc";

export const markers = ["disc", "circle", "square", "decimal", "lower-alpha", "upper-alpha", "lower-roman", "upper-roman",
                        "hyphen", "check", "diamond", "box"];
export const numbered = (marker) => ["decimal", "lower-alpha", "upper-alpha", "lower-roman", "upper-roman"].includes(marker);

// A highlighter's color schemes, as AppKit has them (the first is the
// accent color's; \AppleHilightClrSch counts the others down from -1).
export const schemes = ["default", "purple", "pink", "orange", "mint", "blue"];

/** What a highlight draws with, as "#rrggbb": the words' `ink`, and the
 *  `fill` under them on a white page or (dark) a dark one. `accent`: the
 *  default scheme's ink. Measured from AppKit's drawing, in sRGB. */
export function highlightColors(scheme, dark, accent) {
    const table = Object.assign(Object.create(null), {
        purple: ["#cb35e0", "#f8e2fa", "#db3af2", "#431e48"], pink: ["#ff2d55", "#ffe3e8", "#ff365e", "#4b222b"],
        orange: ["#ff8d29", "#ffefe4", "#ff912e", "#4b3422"], mint: ["#02c8b3", "#e3f7f5", "#00dac3", "#1e433e"],
        blue: ["#0088ff", "#e2efff", "#0091ff", "#1c334b"],
    })[scheme];
    if (table)
        return { ink: table[dark ? 2 : 0], fill: table[dark ? 3 : 1] };
    const ink = /^#[0-9a-f]{6}$/i.test(accent ?? "") ? accent.toLowerCase() : "#007aff";
    if (ink === "#007aff")
        return { ink, fill: dark ? "#1d2e4b" : "#e2ecff" };
    // (Another accent: its ink laid thin over the page, as the others are.)
    const page = dark ? 0x1e : 0xff, share = dark ? 0.19 : 0.115;
    const part = (at) => Math.round(page + (parseInt(ink.slice(1 + 2 * at, 3 + 2 * at), 16) - page) * share);
    return { ink, fill: hex(part(0), part(1), part(2)) };
}

// Bytes 0x80 to 0x9f of Windows-1252; the rest are Latin-1.
const cp1252 = [0x20ac, 0x81, 0x201a, 0x192, 0x201e, 0x2026, 0x2020, 0x2021, 0x2c6, 0x2030, 0x160, 0x2039, 0x152, 0x8d, 0x17d, 0x8f,
                0x90, 0x2018, 0x2019, 0x201c, 0x201d, 0x2022, 0x2013, 0x2014, 0x2dc, 0x2122, 0x161, 0x203a, 0x153, 0x9d, 0x17e, 0x178];
// Bytes 0x80 to 0xff of Mac OS Roman.
const macRoman = "ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü†°¢£§•¶ß®©™´¨≠ÆØ∞±≤≥¥µ∂∑∏π∫ªºΩæø¿¡¬√ƒ≈∆«»…\u00a0ÀÃÕŒœ–—“”‘’÷◊ÿŸ⁄€‹›ﬁﬂ‡·‚„‰ÂÊÁËÈÍÎÏÌÓÔ\uf8ffÒÚÛÙıˆ˜¯˘˙˚¸˝˛ˇ";
// A font's \fcharset as the code page its \'hh bytes are in; the others
// (0, ANSI, among them) are in the document's own.
const charsets = Object.assign(Object.create(null), { 77: 10000, 128: 932, 129: 949, 130: 1361, 134: 936, 136: 950, 161: 1253, 162: 1254, 163: 1258,
                   177: 1255, 178: 1256, 186: 1257, 204: 1251, 222: 874, 238: 1250 });

// Groups whose contents are not the document's text.
const skipped = new Set(["stylesheet", "pict", "object", "header", "headerl", "headerr", "headerf", "footer", "footerl", "footerr",
    "footerf", "footnote", "annotation", "datafield", "themedata", "colorschememapping", "latentstyles", "datastore",
    "generator", "xmlnstbl", "listtext", "pntext", "nonshppict", "filetbl", "revtbl", "rsidtbl", "mmathPr",
    "bkmkstart", "bkmkend", "template", "operator", "author", "title", "subject", "keywords", "comment", "doccomm", "company",
    "listpicture", "pgdsctbl", "pntxta", "pntxtb", "atnid", "atnauthor", "ftnsep", "ftnsepc", "aftnsep", "aftnsepc", "wgrffmtfilter"]);

// The document's properties in \info, by the word that begins each.
const infoKeys = Object.assign(Object.create(null), { title: "title", author: "author", subject: "subject", keywords: "keywords", doccomm: "comment", company: "company",
    copyright: "copyright" });

const symbols = Object.assign(Object.create(null), { tab: "\t", line: "\u2028", emdash: "—", endash: "–", emspace: "\u2003", enspace: "\u2002", qmspace: "\u2005",
                  bullet: "•", lquote: "‘", rquote: "’", ldblquote: "“", rdblquote: "”", nestcell: "\t",
                  zwj: "\u200d", zwnj: "\u200c", lrm: "\u200e", rlm: "\u200f" });

const alignments = Object.assign(Object.create(null), { ql: "left", qc: "center", qr: "right", qj: "justify", qd: "justify" });

// A list level's number format (\levelnfc) as a marker.
const numberFormats = Object.assign(Object.create(null), { 0: "decimal", 1: "upper-roman", 2: "lower-roman", 3: "upper-alpha", 4: "lower-alpha", 23: "disc" });

function hex(r, g, b) {
    return "#" + [r, g, b].map(v => Math.max(0, Math.min(255, v | 0)).toString(16).padStart(2, "0")).join("");
}

/** A font's name in an RTF file as a family and what the name says of its
 *  style: Cocoa writes PostScript names ("Helvetica-BoldOblique",
 *  "TimesNewRomanPSMT"), Word the family's own. */
export function fontFromName(name) {
    let family = name.trim(), bold = false, italic = false;
    const dash = family.lastIndexOf("-");
    if (dash > 0 && !family.includes(" ")) {
        const style = family.slice(dash + 1);
        if (/^((Ultra|Extra|Semi|Demi)?(Regular|Roman|Book|Medium|Light|Thin|Bold|Heavy|Black)?(Italic|Oblique|It|Obl)?(MT)?|W\d)$/i.test(style)) {
            family = family.slice(0, dash);
            bold = /bold|heavy|black/i.test(style);
            italic = /italic|oblique|it$|obl$|itmt$/i.test(style);
        }
    }
    if (!family.includes(" ")) {
        family = family.replace(/(PSMT|PS|MT)$/, "") || family;
        // HelveticaNeue is Helvetica Neue, TrebuchetMS is Trebuchet MS.
        family = family.replace(/([a-z])([A-Z])/g, "$1 $2");
    }
    return { family, bold, italic };
}

/** Reads RTF. `source` holds the file a byte to a character; `decode(page,
 *  bytes)` turns bytes of a code page this doesn't know itself (the East
 *  Asian ones Cocoa writes) into text, and may be left out. */
export function parse(source, decode) {
    source = typeof source === "string" ? source : String(source ?? "");
    const fonts = Object.create(null);
    const colors = [];
    const lists = [];
    const overrides = Object.create(null);
    const paragraphs = [];
    let view = null, viewWidth = 0, viewHeight = 0;
    let paged = false, zoom = 100, readOnly = false;
    let paperWidth = 0, paperHeight = 0;
    // A page break was read: the paragraph that ends next begins a page.
    let broke = false;
    const info = Object.create(null);
    let codepage = 1252;
    let defaultFont = null;

    const freshChar = () => ({ f: null, fs: 24, milli: 0, b: false, i: false, ul: false, strike: false, cf: 0, cb: 0, script: "",
                               level: 1, rise: 0, expand: 0, unkerned: false, lig: 1, stroke: 0, hl: false, scheme: 0 });
    const freshPara = () => ({ align: "left", li: 0, fi: 0, ri: 0, sb: 0, sa: 0, sl: 0, slmult: 0, slmin: 0, slmax: 0, lead: 0, tabs: [], ls: 0, ilvl: 0,
                               intbl: false, dir: "" });
    // A table as it is read: a row's cells as they are set out before or
    // after its text (\trowd … \cellx), the cell being set out and which
    // of its edges; the paragraphs of the cell being read, the cells of
    // the row, the rows so far.
    const freshCell = () => ({ valign: "top", fill: "", w: 0, fts: 0, x: 0, edges: {}, mgf: false, mrg: false, vmgf: false, vmrg: false });
    let rowDef = null, cellDef = freshCell(), edge = null;
    let cellParas = [], rowCells = [], tableRows = [];
    let tables = 0, cocoa = false;
    // (`field`: the field a group is part of, its instruction as it is read;
    // `link`: the address its result's text leads to.)
    let state = { dest: "", char: freshChar(), para: freshPara(), uc: 1, field: null, link: "" };
    const stack = [];
    let runs = [];
    let bytes = [], bytesPage = 0;
    let skip = 0;
    // The tables as they are read.
    let font = { index: 0, name: "", charset: 0 };
    let color = { r: 0, g: 0, b: 0, any: false };
    let expanded = { index: 0, any: false };
    let list = null, level = null, overrideList = 0;
    let starred = false, first = true;
    // An attachment as it is read, and whether one has just ended: Cocoa
    // writes a mark (byte 0xac) after it, which is no text.
    let graphic = null, graphicEnded = false;

    function page() {
        if (state.dest !== "")
            return codepage;
        const f = fonts[state.char.f ?? defaultFont];
        return f && charsets[f.charset] !== undefined ? charsets[f.charset] : codepage;
    }
    function decodeUtf8(list) {
        let out = "";
        for (let i = 0; i < list.length;) {
            const b0 = list[i];
            if (b0 < 0x80) {
                out += String.fromCharCode(b0);
                ++i;
            } else if ((b0 & 0xe0) === 0xc0 && i + 1 < list.length && (list[i + 1] & 0xc0) === 0x80) {
                const cp = ((b0 & 0x1f) << 6) | (list[i + 1] & 0x3f);
                out += cp >= 0x80 ? String.fromCharCode(cp) : "\ufffd";
                i += 2;
            } else if ((b0 & 0xf0) === 0xe0 && i + 2 < list.length && (list[i + 1] & 0xc0) === 0x80 && (list[i + 2] & 0xc0) === 0x80) {
                const cp = ((b0 & 0x0f) << 12) | ((list[i + 1] & 0x3f) << 6) | (list[i + 2] & 0x3f);
                out += cp >= 0x800 && (cp < 0xd800 || cp > 0xdfff) ? String.fromCharCode(cp) : "\ufffd";
                i += 3;
            } else if ((b0 & 0xf8) === 0xf0 && i + 3 < list.length && (list[i + 1] & 0xc0) === 0x80 && (list[i + 2] & 0xc0) === 0x80 && (list[i + 3] & 0xc0) === 0x80) {
                const cp = ((b0 & 0x07) << 18) | ((list[i + 1] & 0x3f) << 12) | ((list[i + 2] & 0x3f) << 6) | (list[i + 3] & 0x3f);
                out += cp >= 0x10000 && cp <= 0x10ffff ? String.fromCodePoint(cp) : "\ufffd";
                i += 4;
            } else {
                out += "\ufffd";
                ++i;
            }
        }
        return out;
    }
    function decoded(list, from) {
        if (from === 65001)
            return decodeUtf8(list);
        if (from === 1252)
            return list.map(b => String.fromCharCode(b >= 0x80 && b <= 0x9f ? cp1252[b - 0x80] : b)).join("");
        if (from === 10000)
            return list.map(b => b >= 0x80 ? macRoman[b - 0x80] : String.fromCharCode(b)).join("");
        const text = decode ? decode(from, list) : null;
        return text ?? list.map(b => String.fromCharCode(b)).join("");
    }
    function flush() {
        if (bytes.length === 0)
            return;
        const text = decoded(bytes, bytesPage);
        bytes = [];
        emit(text);
    }
    function byte(value) {
        if (graphicEnded && value === 0xac && state.dest === "") {
            graphicEnded = false;
            return;
        }
        const from = page();
        if (bytes.length > 0 && from !== bytesPage)
            flush();
        bytesPage = from;
        bytes.push(value);
    }
    function format() {
        const c = state.char;
        const named = fontFromName(fonts[c.f ?? defaultFont]?.name ?? "");
        const made = {
            family: named.family, size: c.milli > 0 ? c.milli / 1000 : c.fs / 2,
            bold: c.b || named.bold, italic: c.i || named.italic, underline: c.ul, strike: c.strike,
            color: colors[c.cf] ?? "", background: colors[c.cb] ?? "", script: c.script,
        };
        if (state.link)
            made.link = state.link;
        // (As Cocoa reads them: a raised baseline in half points, the
        // room between letters in twentieths of a point, \kerning0 for
        // no kerning at all, an outline by its stroke's width alone.)
        if (c.script !== "" && c.level > 1)
            made.level = c.level;
        if (c.rise !== 0)
            made.rise = c.rise / 2;
        if (c.expand !== 0)
            made.kern = c.expand;
        else if (c.unkerned)
            made.kern = 0;
        if (c.lig !== 1)
            made.ligature = c.lig;
        if (c.stroke > 0)
            made.outline = true;
        if (c.hl)
            made.highlight = schemes[c.scheme] ?? "default";
        return made;
    }
    function same(a, b) {
        return a.family === b.family && a.size === b.size && a.bold === b.bold && a.italic === b.italic && a.underline === b.underline
            && a.strike === b.strike && a.color === b.color && a.background === b.background && a.script === b.script
            && (a.link ?? "") === (b.link ?? "") && (a.level ?? 1) === (b.level ?? 1) && (a.rise ?? 0) === (b.rise ?? 0)
            && a.kern === b.kern && (a.ligature ?? 1) === (b.ligature ?? 1) && !!a.outline === !!b.outline
            && (a.highlight ?? "") === (b.highlight ?? "");
    }
    function emit(text) {
        switch (state.dest) {
        case "": {
            graphicEnded = false;
            const now = format();
            const last = runs[runs.length - 1];
            if (last && !last.attachment && same(last, now))
                last.text += text;
            else
                runs.push(Object.assign({ text: text }, now));
            break;
        }
        case "fonttbl":
            for (const ch of text) {
                if (ch === ";") {
                    fonts[font.index] = { name: font.name.trim(), charset: font.charset };
                    if (defaultFont === null)
                        defaultFont = font.index;
                    font = { index: font.index, name: "", charset: 0 };
                } else {
                    font.name += ch;
                }
            }
            break;
        case "colortbl":
            for (const ch of text) {
                if (ch === ";") {
                    colors.push(color.any ? hex(color.r, color.g, color.b) : "");
                    color = { r: 0, g: 0, b: 0, any: false };
                }
            }
            break;
        case "expandedcolortbl":
            // Cocoa's own table beside the plain one: an entry left empty
            // there is no color at all (its \cb1 after a highlight).
            for (const ch of text) {
                if (ch === ";") {
                    if (!expanded.any && expanded.index < colors.length)
                        colors[expanded.index] = "";
                    expanded = { index: expanded.index + 1, any: false };
                }
            }
            break;
        case "levelmarker":
            if (level)
                level.marker += text;
            break;
        case "graphic":
            // The file's name, up to the first word after it.
            if (graphic && !graphic.named)
                graphic.name += text;
            break;
        case "fldinst":
            if (state.field)
                state.field.instruction += text;
            break;
        default:
            if (state.dest.startsWith("info:"))
                info[state.dest.slice(5)] = (info[state.dest.slice(5)] ?? "") + text;
        }
    }
    function endGraphic() {
        const name = graphic.name.trim();
        graphic = null;
        if (name === "" || name.includes("/") || name.includes("\\") || name === "." || name === ".." || name.includes(".."))
            return;
        const made = Object.assign({ text: attachmentChar }, format());
        made.attachment = name;
        runs.push(made);
        graphicEnded = true;
    }
    // What is written round a level's marker, where it isn't the usual.
    function affixesOf(level, marker) {
        const found = /^([^{]*)\{[a-z-]+\}(.*)$/.exec(level?.marker ?? "");
        const out = {};
        if (!found)
            return out;
        if (found[1] !== "")
            out.prefix = found[1];
        if (found[2] !== (numbered(marker) ? "." : ""))
            out.suffix = found[2];
        return out;
    }
    function markerOf(level) {
        const named = /\{([a-z-]+)\}/.exec(level?.marker ?? "")?.[1];
        if (markers.includes(named))
            return named;
        if (named)
            return /decimal|octal|hex/.test(named) ? "decimal" : /alpha/.test(named) ? "lower-alpha" : /roman/.test(named) ? "lower-roman" : "disc";
        return numberFormats[level?.nfc] ?? "disc";
    }
    let read = [];
    // The rows read so far are a table: each cell's paragraphs get its
    // place and look. A cell merged into the one before it (\clmrg) or
    // above it (\clvmrg) is that one grown, and holds nothing of its own.
    function endTable() {
        if (rowCells.length > 0)
            endRow();
        const rows = tableRows, stray = cellParas;
        tableRows = [];
        cellParas = [];
        if (rows.length > 0) {
            const table = ++tables;
            const above = [];
            rows.forEach((row, r) => {
                let last = null, from = row.def ? row.def.left : 0;
                row.cells.forEach((paras, c) => {
                    const def = (row.def && row.def.cells[c]) || freshCell();
                    const left = from;
                    from = def.x || from;
                    const said = paras.filter(p => p.runs.some(run => run.text !== ""));
                    // (A merged cell's right and bottom sides are its
                    // last pieces'.)
                    if (def.mrg && last) {
                        if (last.cell.row === r) {
                            last.cell.columns = c - last.cell.column + 1;
                            last.sides[3] = sideOf(def, "r");
                        }
                        above[c] = last.cell.rows > 1 || last.vmgf ? last : null;
                        last.paras = last.paras.concat(said);
                        return;
                    }
                    if (def.vmrg && above[c]) {
                        last = above[c];
                        last.cell.rows = r - last.cell.row + 1;
                        if (last.cell.columns === 1)
                            last.sides[2] = sideOf(def, "b");
                        last.paras = last.paras.concat(said);
                        return;
                    }
                    const sides = ["t", "l", "b", "r"].map(k => sideOf(def, k));
                    const border = Math.max.apply(null, sides.map(side => side.w));
                    // Its text's width: Cocoa says it (in twentieths of a
                    // point) or leaves it to be shared out; anyone else's
                    // cells end where \cellx says.
                    const width = def.fts === 3 && def.w > 0 ? def.w / 20
                        : cocoa || !def.x ? 0 : Math.max(1, (def.x - left) / 20 - 10 - border);
                    last = { cell: { table, row: r, column: c, rows: 1, columns: 1, width, border, borderColor: "#000000",
                                     fill: def.fill, valign: def.valign }, paras, vmgf: def.vmgf, sides };
                    above[c] = def.vmgf ? last : null;
                    read.push(last);
                    if (!def.mgf && !def.vmgf)
                        last = null;
                });
            });
        }
        for (const one of read) {
            // Its sides: one border all round, or each its own.
            const sides = one.sides, drawn = sides.find(side => side.w > 0);
            one.cell.border = Math.max.apply(null, sides.map(side => side.w));
            one.cell.borderColor = drawn ? drawn.color : "#000000";
            if (sides.some(side => side.w !== sides[0].w || side.color !== sides[0].color))
                one.cell.edges = sides;
            for (const paragraph of one.paras) {
                paragraph.cell = Object.assign({}, one.cell);
                paragraphs.push(paragraph);
            }
        }
        read = [];
        // (Text said to be in a table that no cell ended.)
        for (const paragraph of stray)
            if (paragraph.runs.some(run => run.text !== ""))
                paragraphs.push(paragraph);
    }
    // A cell's side as its row says it: points wide, and its color (black
    // where none is said, and for a side with no line).
    function sideOf(def, k) {
        const edge = def.edges[k];
        return edge && edge.w > 0 ? { w: edge.w / 20, color: edge.color || "#000000" } : { w: 0, color: "#000000" };
    }
    function endRow() {
        if (rowCells.length === 0)
            return;
        tableRows.push({ def: rowDef ? { left: rowDef.left, cells: rowDef.cells.slice() } : null, cells: rowCells });
        rowCells = [];
    }
    const inTable = () => tableRows.length > 0 || rowCells.length > 0 || cellParas.length > 0;
    function endParagraph() {
        flush();
        const p = state.para;
        if (runs.length === 0)
            runs.push(Object.assign({ text: "" }, format()));
        const made = {
            align: p.align, left: p.li / 20, first: p.fi / 20, right: p.ri / 20, before: p.sb / 20, after: p.sa / 20,
            spacing: p.slmult === 1 && p.sl !== 0 ? Math.round(Math.abs(p.sl) / 240 * 100) / 100 : 1,
            tabs: p.tabs.map(t => t / 20), list: null, runs,
        };
        // A line's height in points: \sl by itself is the least (below
        // nothing: that height exactly), as Cocoa and Word both write.
        let least = p.slmin / 20, most = p.slmax / 20;
        if (p.slmult !== 1 && p.sl > 0)
            least = p.sl / 20;
        else if (p.slmult !== 1 && p.sl < 0)
            least = most = -p.sl / 20;
        if (least > 0)
            made.lineMin = least;
        if (most > 0)
            made.lineMax = most;
        if (p.lead !== 0)
            made.leading = p.lead / 20;
        if (broke && !p.intbl)
            made.page = true;
        broke = false;
        if (p.dir !== "")
            made.direction = p.dir;
        if (p.ls > 0) {
            const id = overrides[p.ls] ?? p.ls;
            const of = lists.find(l => l.id === id);
            const level = of?.levels[p.ilvl] ?? of?.levels[0];
            made.list = { marker: markerOf(level), level: p.ilvl, id: p.ls };
            Object.assign(made.list, affixesOf(level, made.list.marker));
            if (level?.prepend && p.ilvl > 0)
                made.list.prepend = true;
            const start = of?.levels[p.ilvl]?.start ?? 1;
            if (start !== 1 && numbered(made.list.marker))
                made.list.start = start;
            // The list sets these; ours does too.
            made.left = 0;
            made.first = 0;
            made.tabs = [];
        }
        runs = [];
        if (p.intbl) {
            cellParas.push(made);
            return;
        }
        endTable();
        paragraphs.push(made);
    }
    // A word that sets out a row's cells; false for any other.
    function tableWord(name, value) {
        const def = cellDef;
        switch (name) {
        case "trowd": rowDef = { left: 0, cells: [] }; cellDef = freshCell(); edge = null; return true;
        case "trleft": if (rowDef) rowDef.left = value; return true;
        case "clvertalt": def.valign = "top"; return true;
        case "clvertalc": def.valign = "middle"; return true;
        case "clvertalb": def.valign = "bottom"; return true;
        case "clvertalbase": def.valign = "baseline"; return true;
        case "clcbpat": def.fill = colors[value] ?? ""; return true;
        case "clshdrawnil": def.fill = ""; return true;
        case "clwWidth": def.w = value; return true;
        case "clftsWidth": def.fts = value; return true;
        case "clmgf": def.mgf = true; return true;
        case "clmrg": def.mrg = true; return true;
        case "clvmgf": def.vmgf = true; return true;
        case "clvmrg": def.vmrg = true; return true;
        case "clbrdrt": case "clbrdrl": case "clbrdrb": case "clbrdrr":
            edge = def.edges[name[6]] = { w: 0, color: "" };
            return true;
        // (A row's own edges, a paragraph's: not a cell's.)
        case "trbrdrt": case "trbrdrl": case "trbrdrb": case "trbrdrr": case "trbrdrh": case "trbrdrv":
        case "brdrt": case "brdrl": case "brdrb": case "brdrr": case "brdrbtw": case "box":
            edge = null;
            return true;
        case "brdrw": if (edge) edge.w = value; return true;
        case "brdrcf": if (edge) edge.color = colors[value] ?? ""; return true;
        case "brdrnil": case "brdrnone": if (edge) edge.w = 0; return true;
        case "cellx":
            if (rowDef) {
                def.x = value;
                rowDef.cells.push(def);
            }
            cellDef = freshCell();
            edge = null;
            return true;
        }
        return false;
    }
    function word(name, value, given) {
        const dest = state.dest;
        if (first) {
            // The first word after a brace says what the group is.
            first = false;
            const star = starred;
            starred = false;
            if (name === "fonttbl" || name === "colortbl" || name === "expandedcolortbl" || name === "listtable"
                || name === "listoverridetable" || name === "levelmarker") {
                state.dest = name;
                return;
            }
            // A field: what it is (HYPERLINK "address", for a link), then
            // its result, the text. Any other field's result is plain text.
            if (name === "field" && dest === "") {
                state.field = { instruction: "" };
                return;
            }
            if (name === "fldinst" && dest === "" && state.field) {
                state.dest = "fldinst";
                return;
            }
            if (name === "fldrslt" && dest === "" && state.field) {
                state.link = linkOf(state.field.instruction);
                return;
            }
            // The document's properties: each a group of its own in \info.
            if (name === "info" && dest === "") {
                state.dest = "info";
                return;
            }
            if (dest === "info") {
                state.dest = infoKeys[name] ? "info:" + infoKeys[name] : "skip";
                return;
            }
            if (name === "NeXTGraphic" && dest === "") {
                state.dest = "graphic";
                state.graphic = true;
                graphic = { name: "", named: false };
                return;
            }
            if (skipped.has(name) || (star && !(dest === "listtable" || dest === "listoverridetable"))) {
                state.dest = "skip";
                return;
            }
        }
        if (dest === "skip")
            return;
        if (dest.startsWith("info")) {
            if (name === "uc") {
                state.uc = value;
            } else if (dest.length > 5) {
                if (name === "u") {
                    emit(String.fromCharCode(value < 0 ? value + 65536 : value));
                    skip = state.uc;
                } else if (name === "par" || name === "line") {
                    emit("\n");
                } else if (typeof symbols[name] === "string") {
                    emit(symbols[name]);
                }
            }
            return;
        }
        if (dest === "fldinst") {
            if (name === "u" && state.field) {
                state.field.instruction += String.fromCharCode(value < 0 ? value + 65536 : value);
                skip = state.uc;
            }
            return;
        }
        if (dest === "graphic") {
            // (A name's letters past ASCII come as \u words.)
            if (name === "u" && graphic && !graphic.named) {
                graphic.name += String.fromCharCode(value < 0 ? value + 65536 : value);
                skip = state.uc;
            } else if (graphic) {
                graphic.named = true;
            }
            return;
        }
        if (dest === "fonttbl") {
            if (name === "f")
                font.index = value;
            else if (name === "fcharset")
                font.charset = value;
            return;
        }
        if (dest === "colortbl") {
            if (name === "red" || name === "green" || name === "blue") {
                color[name[0]] = value;
                color.any = true;
            }
            return;
        }
        if (dest === "expandedcolortbl") {
            expanded.any = true;
            return;
        }
        if (dest === "listtable" || dest === "levelmarker") {
            if (name === "list") {
                list = { id: 0, levels: [] };
                lists.push(list);
            } else if (name === "listlevel" && list) {
                level = { nfc: 0, marker: "", start: 1 };
                list.levels.push(level);
            } else if (name === "levelnfc" && level) {
                level.nfc = value;
            } else if (name === "levelstartat" && level) {
                level.start = value;
            } else if (name === "levelprepend" && level) {
                level.prepend = true;
            } else if (name === "listid" && list) {
                list.id = value;
            }
            return;
        }
        if (dest === "listoverridetable") {
            if (name === "listid")
                overrideList = value;
            else if (name === "ls")
                overrides[value] = overrideList;
            return;
        }

        const c = state.char, p = state.para;
        const on = !given || value !== 0;
        if (tableWord(name, value))
            return;
        switch (name) {
        case "par": case "sect": case "nestrow": endParagraph(); break;
        // A page break: what follows it is a paragraph that begins a page.
        case "page": endParagraph(); broke = true; break;
        // A cell ends, with its last paragraph; a row ends.
        case "cell":
            if (!p.intbl && !inTable()) {
                emit("\t");
                break;
            }
            p.intbl = true;
            endParagraph();
            rowCells.push(cellParas);
            cellParas = [];
            break;
        case "row":
            flush();
            if (runs.length > 0)
                endParagraph();
            endRow();
            break;
        case "intbl": p.intbl = true; break;
        case "cocoartf": cocoa = true; break;
        case "pard": state.para = freshPara(); break;
        case "plain": state.char = Object.assign(freshChar(), { f: c.f }); break;
        case "ansicpg": codepage = value; break;
        case "mac": codepage = 10000; break;
        case "pc": codepage = 437; break;
        case "pca": codepage = 850; break;
        case "deff": defaultFont = value; break;
        case "uc": state.uc = value; break;
        case "u":
            emit(value > 0xffff && value <= 0x10ffff ? String.fromCodePoint(value) : String.fromCharCode(value < 0 ? value + 65536 : value));
            skip = Math.max(0, Math.min(64, state.uc));
            break;
        case "f": c.f = value; break;
        case "fs": c.fs = Math.max(2, Math.min(4000, value)); c.milli = 0; break;
        case "fsmilli": c.milli = Math.max(1000, Math.min(2000000, value)); break;
        case "b": c.b = on; break;
        case "i": c.i = on; break;
        case "ul": case "uld": case "uldb": case "ulw": case "ulth": case "uldash": case "ulwave": c.ul = on; break;
        case "ulnone": c.ul = false; break;
        case "strike": case "striked": c.strike = on; break;
        case "cf": c.cf = value; break;
        case "cb": case "highlight": case "chcbpat": c.cb = value; break;
        case "super": c.script = given && value === 0 ? "" : "super"; c.level = Math.max(1, value); break;
        case "sub": c.script = given && value === 0 ? "" : "sub"; c.level = Math.max(1, value); break;
        case "nosupersub": c.script = ""; c.level = 1; break;
        case "up": c.rise = given ? value : 6; break;
        case "dn": c.rise = -(given ? value : 6); break;
        case "expnd": c.expand = value / 4; break;
        case "expndtw": c.expand = value / 20; break;
        case "kerning": c.unkerned = given && value === 0; break;
        case "CocoaLigature": c.lig = value === 0 ? 0 : value === 2 ? 2 : 1; break;
        case "strokewidth": c.stroke = value; break;
        case "AppleHighlight": c.hl = given && value !== 0; break;
        case "AppleHilightClrSch": c.scheme = value < 0 && -value < schemes.length ? -value : 0; break;
        case "rtlpar": p.dir = "rtl"; break;
        case "ltrpar": p.dir = "ltr"; break;
        case "pardirnatural": p.dir = ""; break;
        case "viewkind": paged = value === 1; break;
        case "viewscale": zoom = value > 0 ? value : 100; break;
        case "readonlydoc": readOnly = !given || value !== 0; break;
        case "ql": case "qc": case "qr": case "qj": case "qd": p.align = alignments[name]; break;
        case "li": p.li = value; break;
        case "fi": p.fi = value; break;
        case "ri": p.ri = value; break;
        case "sb": p.sb = value; break;
        case "sa": p.sa = value; break;
        case "sl": p.sl = value; break;
        case "slmult": p.slmult = value; break;
        case "slminimum": p.slmin = value; break;
        case "slmaximum": p.slmax = value; break;
        case "slleading": p.lead = value; break;
        case "tx": p.tabs = p.tabs.concat([value]); break;
        case "ls": p.ls = value; break;
        case "ilvl": p.ilvl = value; break;
        case "paperw": paperWidth = value; break;
        case "paperh": paperHeight = value; break;
        case "vieww": viewWidth = value; break;
        case "viewh": viewHeight = value; break;
        default:
            if (symbols[name] !== undefined) {
                flush();
                emit(symbols[name]);
            }
        }
    }

    // What is left when the text ends is the last paragraph; an empty one
    // after a list is the end of the text, not one more item.
    let finished = false;
    function finish() {
        if (finished)
            return;
        finished = true;
        flush();
        const ended = runs.length === 0;
        // (A text that ends with a table has no paragraph after it.)
        if (ended && inTable() && cellParas.length === 0) {
            endTable();
            return;
        }
        endParagraph();
        endTable();
        if (ended && paragraphs.length > 1 && !paragraphs[paragraphs.length - 1].cell)
            paragraphs[paragraphs.length - 1].list = null;
    }

    const n = source.length;
    let i = 0;
    while (i < n && !finished) {
        const ch = source[i];
        if (ch === "{") {
            flush();
            skip = 0;
            stack.push(state);
            state = { dest: state.dest, char: Object.assign({}, state.char), para: Object.assign({}, state.para), uc: state.uc,
                      field: state.field, link: state.link };
            first = true;
            starred = false;
            ++i;
        } else if (ch === "}") {
            flush();
            skip = 0;
            first = false;
            if (state.graphic && graphic)
                endGraphic();
            // The outermost brace ends the document, while its last
            // paragraph's font and settings still hold.
            if (stack.length <= 1)
                finish();
            state = stack.pop() ?? { dest: "", char: freshChar(), para: freshPara(), uc: 1, field: null, link: "" };
            ++i;
        } else if (ch === "\\") {
            const next = source[i + 1] ?? "";
            if (/[a-zA-Z]/.test(next)) {
                let j = i + 1;
                while (j < n && /[a-zA-Z]/.test(source[j]))
                    ++j;
                const name = source.slice(i + 1, j);
                let k = j;
                if (source[k] === "-")
                    ++k;
                while (k < n && source[k] >= "0" && source[k] <= "9")
                    ++k;
                const given = k > j && !(k === j + 1 && source[j] === "-");
                const value = given ? parseInt(source.slice(j, k), 10) : 0;
                i = given ? k : j;
                if (source[i] === " ")
                    ++i;
                flush();
                skip = 0;
                word(name, value, given);
            } else if (next === "'") {
                const value = parseInt(source.slice(i + 2, i + 4), 16);
                i += 4;
                first = false;
                if (skip > 0)
                    --skip;
                else if (!Number.isNaN(value) && state.dest !== "skip")
                    byte(value);
            } else {
                i += 2;
                if (next === "*") {
                    starred = true;
                    continue;
                }
                first = false;
                flush();
                if (next === "\n" || next === "\r") {
                    if (state.dest === "")
                        endParagraph();
                    else if (state.dest.startsWith("info:"))
                        emit("\n");
                } else if (state.dest !== "skip") {
                    emit(next === "~" ? "\u00a0" : next === "_" ? "\u2011" : next === "-" ? "\u00ad" : "\\{}".includes(next) ? next : "");
                }
            }
        } else if (ch === "\n" || ch === "\r") {
            ++i;
        } else {
            ++i;
            first = false;
            if (skip > 0) {
                --skip;
                continue;
            }
            if (state.dest === "skip")
                continue;
            const code = ch.charCodeAt(0);
            if (code >= 0x80 && code <= 0xff) {
                byte(code);
            } else {
                flush();
                emit(ch);
            }
        }
    }
    finish();
    if (viewWidth > 0 && viewHeight > 0)
        view = { width: viewWidth / 20, height: viewHeight / 20 };
    const out = { view, paragraphs };
    if (paged)
        out.paged = true;
    if (zoom !== 100)
        out.zoom = zoom;
    if (readOnly)
        out.readOnly = true;
    // (Cocoa takes either alone too, the other US Letter's.)
    if (paperWidth > 0 || paperHeight > 0)
        out.paper = { width: paperWidth > 0 ? paperWidth / 20 : 612, height: paperHeight > 0 ? paperHeight / 20 : 792 };
    const said = properties(info);
    if (said)
        out.info = said;
    return out;
}

/** A document's properties as the model keeps them: each one's words
 *  without the space around them, the keywords a list (they come as one
 *  line with ", " between, a list, or not at all); null when none says
 *  anything. */
export function properties(info) {
    const out = {};
    for (const key of ["title", "author", "company", "copyright", "subject", "comment"]) {
        const words = String(info?.[key] ?? "").trim();
        if (words !== "")
            out[key] = words;
    }
    const keywords = (Array.isArray(info?.keywords) ? info.keywords : String(info?.keywords ?? "").split(", "))
        .map(word => String(word).trim()).filter(word => word !== "");
    if (keywords.length > 0)
        out.keywords = keywords;
    return Object.keys(out).length > 0 ? out : null;
}

/** The address a field's instruction says its text leads to: HYPERLINK
 *  "address", with Word's switches after it or none. A place in the same
 *  document (\l "name" alone) is none. */
export function linkOf(instruction) {
    const found = /^\s*HYPERLINK\s+(?:"([^"]*)"|([^\s"\\]\S*))/i.exec(instruction);
    const target = (found?.[1] ?? found?.[2] ?? "").trim();
    return /^(?:javascript|vbscript|data):/i.test(target.replace(/[\x00-\x20]+/g, "")) ? "" : target;
}

/** An address as a field's instruction can hold it: what isn't plain
 *  ASCII, and what RTF or the instruction's quotes would trip on, by its
 *  percent code (Cocoa reads no \\u word there). */
function address(link) {
    return link.replace(/[^\x21-\x7e]|["\\{}]/gu, (ch) => {
        try {
            return encodeURIComponent(ch);
        } catch (error) {
            return "";
        }
    });
}

/** An attachment's name as RTF's words: Cocoa writes it bare, its letters
 *  past ASCII as \u words. */
function named(name) {
    return escaped(name).replace(/\\(tab|line) /g, " ");
}

function twips(points) {
    return Math.round(points * 20);
}

function escaped(text) {
    let out = "";
    for (let i = 0; i < text.length; ++i) {
        const ch = text[i], code = text.charCodeAt(i);
        if (ch === "\\" || ch === "{" || ch === "}")
            out += "\\" + ch;
        else if (ch === "\t")
            out += "\\tab ";
        else if (ch === "\u2028" || ch === "\n")
            out += "\\line ";
        else if (code < 0x20)
            out += "";
        else if (code < 0x80)
            out += ch;
        else
            // The code unit as RTF's signed sixteen bits, and a `?` for
            // readers that know no Unicode.
            out += "\\u" + (code > 32767 ? code - 65536 : code) + "?";
    }
    return out;
}

// Words in \info as Cocoa writes them there: a letter Windows Latin has as
// its byte, any other by its number with no stand-in after it (\uc0), a
// line's end as a backslash before one.
function infoWords(text) {
    let out = "", wide = false;
    for (let i = 0; i < text.length; ++i) {
        const ch = text[i], code = text.charCodeAt(i);
        const byte = code >= 0xa0 && code <= 0xff ? code : code >= 0x80 ? 0x80 + cp1252.indexOf(code) : -1;
        if (ch === "\\" || ch === "{" || ch === "}")
            out += "\\" + ch;
        else if (ch === "\n" || ch === "\u2028")
            out += "\\\n";
        else if (ch === "\t")
            out += "\\tab ";
        else if (code < 0x20)
            out += "";
        else if (code < 0x80)
            out += ch;
        else if (byte >= 0x80)
            out += "\\'" + byte.toString(16);
        else {
            out += (wide ? "" : "\\uc0") + "\\u" + code + " ";
            wide = true;
        }
    }
    return out;
}

function fontClass(family) {
    if (/mono|courier|menlo|consol|code|typewriter|terminal/i.test(family))
        return "fmodern";
    if (/times|serif|georgia|garamond|palatino|baskerville|roman|book|charter/i.test(family) && !/sans/i.test(family))
        return "froman";
    return /helvetica|arial|sans|inter|verdana|tahoma|grotesk|gothic|system/i.test(family) ? "fswiss" : "fnil";
}

/** A model with each highlight as plain colors (its ink, and its fill on
 *  a white page), for a format that has no highlighter: the paragraphs
 *  that have one are copies, the model given is left as it was. */
export function unmarked(model) {
    const paragraphs = model.paragraphs.map(paragraph => {
        if (!paragraph.runs.some(run => run.highlight))
            return paragraph;
        return Object.assign({}, paragraph, { runs: paragraph.runs.map(run => {
            if (!run.highlight)
                return run;
            const colors = highlightColors(run.highlight, false);
            const plain = Object.assign({}, run, { color: colors.ink, background: run.background || colors.fill });
            delete plain.highlight;
            return plain;
        }) });
    });
    return Object.assign({}, model, { paragraphs });
}

/** What a model's list items say of the marker's surroundings, by level,
 *  for a writer: each level's first item's. */
export function roundOf(paragraph) {
    const list = paragraph.list;
    return { marker: list.marker, prefix: list.prefix, suffix: list.suffix, prepend: !!list.prepend && list.level > 0 };
}

/** A list item's marker as it is written, with what its list has round
 *  it: 3 is "3.", "(c)", "•". */
export function itemText(list, n) {
    const bare = ordinal(list.marker, n), counted = numbered(list.marker);
    return (list.prefix ?? "") + (counted ? bare.slice(0, -1) : bare) + (list.suffix ?? (counted ? "." : ""));
}

/** A list item's number as its marker writes it: 3 is "3.", "c.", "iii.". */
export function ordinal(marker, n) {
    const letters = (n) => {
        let out = "";
        for (; n > 0; n = Math.floor((n - 1) / 26))
            out = String.fromCharCode(97 + (n - 1) % 26) + out;
        return out;
    };
    const roman = (n) => {
        let out = "";
        for (const [value, mark] of [[1000, "m"], [900, "cm"], [500, "d"], [400, "cd"], [100, "c"], [90, "xc"], [50, "l"], [40, "xl"], [10, "x"], [9, "ix"], [5, "v"], [4, "iv"], [1, "i"]])
            for (; n >= value; n -= value)
                out += mark;
        return out;
    };
    switch (marker) {
    case "decimal": return n + ".";
    case "lower-alpha": return letters(n) + ".";
    case "upper-alpha": return letters(n).toUpperCase() + ".";
    case "lower-roman": return roman(n) + ".";
    case "upper-roman": return roman(n).toUpperCase() + ".";
    case "circle": return "◦";
    case "square": return "▪";
    case "hyphen": return "⁃";
    case "check": return "✓";
    case "diamond": return "◆";
    case "box": return "▫";
    default: return "•";
    }
}

/** The names of the files a model's text holds, in its order, each once. */
export function attachments(model) {
    const names = [];
    for (const paragraph of model.paragraphs)
        for (const run of paragraph.runs)
            if (run.attachment && !names.includes(run.attachment))
                names.push(run.attachment);
    return names;
}

/** Writes the model as RTF, in Cocoa's dialect. */
export function write(model) {
    const fonts = [];
    const fontIndex = (family) => {
        let at = fonts.indexOf(family);
        if (at < 0)
            at = fonts.push(family) - 1;
        return at;
    };
    // The first color is Cocoa's placeholder for none.
    const colors = [];
    const colorIndex = (color) => {
        if (!color)
            return null;
        let at = colors.indexOf(color.toLowerCase());
        if (at < 0)
            at = colors.push(color.toLowerCase()) - 1;
        return at + 2;
    };
    // The lists, numbered as they first come, and each level's marker
    // (and the number it starts at, where that isn't 1).
    const lists = [];
    const listIndex = (id) => {
        let at = lists.findIndex(l => l.id === id);
        if (at < 0)
            at = lists.push({ id, levels: [], starts: [], round: [] }) - 1;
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
        // (What is written round a level's marker: its first item's.)
        if (list.round[paragraph.list.level] === undefined)
            list.round[paragraph.list.level] = roundOf(paragraph);
    }
    // An item's marker as its text has it: with the marker of the item
    // it is under before it, where its level says so.
    const itemWords = (list, counts, depth) => {
        const round = list.round[depth] ?? { marker: list.levels[depth] };
        return (round.prepend && depth > 0 ? itemWords(list, counts, depth - 1) : "") + itemText(round, counts[depth] ?? 1);
    };

    let body = "";
    let para = "";
    let char = null;
    const counters = Object.create(null);
    // A paragraph's words; `cell`: in a table, "first" for the paragraph a
    // cell begins with (Cocoa sets its paragraph out anew for each).
    const writeParagraph = (paragraph, cell) => {
        let settings = cell ? "\\pard\\intbl\\itap1" : "\\pard";
        let item = "";
        if (paragraph.list) {
            const at = listIndex(paragraph.list.id), depth = paragraph.list.level;
            const inset = 720 * (depth + 1);
            settings += `\\tx${inset - 500}\\tx${inset}\\pardeftab720\\li${inset}\\fi-${inset}`;
            const counts = counters[at] ?? (counters[at] = []);
            counts[depth] = (counts[depth] ?? (lists[at].starts[depth] ?? 1) - 1) + 1;
            counts.length = depth + 1;
            item = `\\ls${at + 1}\\ilvl${depth}`;
            item += ` {\\listtext\\tab ${escaped(itemWords(lists[at], counts, depth))}\\tab }`;
        } else {
            for (const tab of paragraph.tabs ?? [])
                settings += "\\tx" + twips(tab);
            if (paragraph.left)
                settings += "\\li" + twips(paragraph.left);
            if (paragraph.first)
                settings += "\\fi" + twips(paragraph.first);
        }
        if (paragraph.right)
            settings += "\\ri" + twips(paragraph.right);
        // A line's height as Cocoa writes it: so many times its own, with
        // the least and the most it may be; or those alone (\sl: the
        // least; below nothing: that exactly); then the room between lines.
        const least = paragraph.lineMin ?? 0, most = paragraph.lineMax ?? 0;
        if (paragraph.spacing && paragraph.spacing !== 1)
            settings += `\\sl${Math.round(paragraph.spacing * 240)}\\slmult1` + (least > 0 ? "\\slminimum" + twips(least) : "")
                + (most > 0 ? "\\slmaximum" + twips(most) : "");
        else if (least > 0 && most === least)
            settings += "\\sl-" + twips(least);
        else if (least > 0)
            settings += "\\sl" + twips(least) + (most > 0 ? "\\slmaximum" + twips(most) : "");
        else if (most > 0)
            settings += "\\sl0\\slmaximum" + twips(most);
        if (paragraph.leading)
            settings += "\\slleading" + twips(paragraph.leading);
        if (paragraph.before)
            settings += "\\sb" + twips(paragraph.before);
        if (paragraph.after)
            settings += "\\sa" + twips(paragraph.after);
        // (Its direction as Cocoa says it: nothing for left to right,
        // \pardirnatural where it is the text's own.)
        const aligned = { center: "\\qc", right: "\\qr", justify: "\\qj" }[paragraph.align];
        settings += paragraph.direction === "rtl" ? "\\rtlpar" + (aligned ?? "") : paragraph.direction === "ltr" ? aligned ?? ""
            : aligned ?? "\\pardirnatural";
        settings += "\\partightenfactor0";
        if (settings !== para || cell === "first") {
            body += settings + "\n";
            para = settings;
        }
        body += item;
        // A link's runs go in a field's result, a group: what its words
        // change is over where it ends, as far as a reader can tell.
        let link = "", outside = null;
        const endLink = () => {
            if (link === "")
                return;
            body += "}}";
            char = outside;
            link = "";
        };
        for (const run of paragraph.runs) {
            const to = run.link ?? "";
            if (to !== link) {
                endLink();
                if (to !== "") {
                    body += `{\\field{\\*\\fldinst{HYPERLINK "${address(to)}"}}{\\fldrslt `;
                    outside = char;
                    link = to;
                }
            }
            let words = "";
            const f = fontIndex(run.family || "Helvetica");
            const half = Math.round(run.size * 2), exact = Math.abs(run.size * 2 - half) > 0.001;
            const cf = colorIndex(run.color) ?? 0, cb = colorIndex(run.background) ?? (char && char.cb > 0 ? 1 : 0);
            if (!char || char.f !== f)
                words += "\\f" + f;
            if (!char || char.size !== run.size)
                words += "\\fs" + half + (exact ? "\\fsmilli" + Math.round(run.size * 1000) : "");
            if ((char?.bold ?? false) !== !!run.bold)
                words += run.bold ? "\\b" : "\\b0";
            if ((char?.italic ?? false) !== !!run.italic)
                words += run.italic ? "\\i" : "\\i0";
            if ((char?.underline ?? false) !== !!run.underline)
                words += run.underline ? "\\ul" : "\\ulnone";
            if ((char?.strike ?? false) !== !!run.strike)
                words += run.strike ? "\\strike" : "\\strike0\\striked0";
            const script = run.script ?? "", level = script !== "" ? Math.max(1, run.level ?? 1) : 1;
            if ((char?.script ?? "") !== script || (char?.level ?? 1) !== level)
                words += script === "" ? "\\nosupersub" : (script === "super" ? "\\super" : "\\sub") + (level > 1 ? level : "");
            if (!char || char.cf !== cf)
                words += "\\cf" + cf;
            if ((char?.cb ?? 0) !== cb)
                words += "\\cb" + cb;
            // The room between letters as Cocoa writes it (quarter points
            // and twentieths, both rounded down), its baseline moved (half
            // points), ligatures, an outline (3% of its size, as the
            // Font menu's Outline makes one).
            const kern = typeof run.kern === "number" ? run.kern : undefined;
            if (char?.kern !== kern)
                words += kern === undefined ? "\\kerning1\\expnd0\\expndtw0" : kern === 0 ? "\\expnd0\\expndtw0\\kerning0"
                    : `\\kerning1\\expnd${Math.floor(kern * 4 + 1e-6)}\\expndtw${Math.floor(kern * 20 + 1e-6)}`;
            const rise = Math.round((run.rise ?? 0) * 2);
            if ((char?.rise ?? 0) !== rise)
                words += rise > 0 ? "\\up" + rise : rise < 0 ? "\\dn" + -rise : "\\up0";
            const ligature = run.ligature === 0 ? 0 : run.ligature === 2 ? 2 : 1;
            if ((char?.ligature ?? 1) !== ligature)
                words += "\\CocoaLigature" + ligature;
            if ((char?.outline ?? false) !== !!run.outline)
                words += run.outline ? "\\outl\\strokewidth60" : "\\outl0\\strokewidth0";
            // A highlighter's, as Cocoa writes one: on and its color scheme
            // (none: the accent color's), each a word by itself.
            const highlight = schemes.includes(run.highlight) ? run.highlight : "";
            let marked = "";
            if ((char?.highlight ?? "") !== highlight) {
                const scheme = schemes.indexOf(highlight), was = schemes.indexOf(char?.highlight ?? "");
                if ((highlight !== "") !== ((char?.highlight ?? "") !== ""))
                    marked += highlight !== "" ? "\\AppleHighlight-1 " : "\\AppleHighlight0 ";
                if (Math.max(0, scheme) !== Math.max(0, was))
                    marked += `\\AppleHilightClrSch${scheme > 0 ? -scheme : 0} `;
            }
            char = { f, size: run.size, bold: !!run.bold, italic: !!run.italic, underline: !!run.underline, strike: !!run.strike,
                     script, level, kern, rise, ligature, outline: !!run.outline, cf, cb, highlight };
            if (words !== "")
                body += words + " ";
            body += marked;
            if (run.attachment) {
                // As Cocoa writes one: the file's name, its size, and the
                // mark (byte 0xac) that stands for it in the text.
                body += `{{\\NeXTGraphic ${named(run.attachment)} \\width${twips(run.width || 32)} \\height${twips(run.height || 32)}`
                    + " \\appleattachmentpadding0 \\appleembedtype0 \\appleaqc\n}\u00ac}";
                continue;
            }
            body += escaped(run.text.split(attachmentChar).join(""));
        }
        endLink();
    };
    // A table, as Cocoa writes one: each row set out cell by cell (how it
    // is aligned upright, its fill, its text's width where it has one, its
    // four edges, Cocoa's padding), then the cells' text. A cell merged
    // into another is set out too, and empty.
    const writeTable = (list) => {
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
        for (let r = 0; r < rows; ++r) {
            body += "\n\\itap1\\trowd \\taflags1 \\trgaph108\\trleft-108 "
                + (r === 0 ? "\\trbrdrt\\brdrnil \\trbrdrl\\brdrnil" : "\\trbrdrl\\brdrnil \\trbrdrt\\brdrnil") + " \\trbrdrr\\brdrnil \n";
            for (let c = 0; c < columns; ++c) {
                const cell = (at(r, c) || { cell: { row: r, column: c, valign: "middle" } }).cell;
                let out = "";
                if (wide(cell) > 1)
                    out += cell.column === c ? "\\clmgf " : "\\clmrg ";
                if (tall(cell) > 1)
                    out += cell.row === r ? "\\clvmgf " : "\\clvmrg ";
                out += { top: "\\clvertalt", bottom: "\\clvertalb", baseline: "\\clvertalt\\clvertalbase" }[cell.valign] ?? "\\clvertalc";
                const fill = colorIndex(cell.fill);
                out += fill ? ` \\clcbpat${fill}` : " \\clshdrawnil";
                if (cell.width > 0)
                    out += ` \\clwWidth${twips(cell.width)}\\clftsWidth3`;
                // (Sides that aren't alike: a merged cell's are its outer
                // pieces'.)
                ["t", "l", "b", "r"].forEach((side, i) => {
                    const outer = i === 0 ? r === cell.row : i === 1 ? c === cell.column
                                : i === 2 ? r === cell.row + tall(cell) - 1 : c === cell.column + wide(cell) - 1;
                    const edge = !cell.edges ? { w: cell.border, color: cell.borderColor } : outer ? cell.edges[i] : null;
                    out += ` \\clbrdr${side}` + (edge && edge.w > 0 ? `\\brdrs\\brdrw${twips(edge.w)}\\brdrcf${colorIndex(edge.color || "#000000")}` : "\\brdrnil");
                });
                body += out + ` \\clpadl100 \\clpadr100 \\gaph\\cellx${Math.round(8640 / columns * (c + 1))}\n`;
            }
            for (let c = 0; c < columns; ++c) {
                const one = at(r, c);
                if (one && one.cell.row === r && one.cell.column === c) {
                    one.paras.forEach((paragraph, i) => {
                        writeParagraph(paragraph, i === 0 ? "first" : "more");
                        if (i < one.paras.length - 1)
                            body += "\\\n";
                    });
                    body += "\\cell ";
                } else {
                    para = "\\pard\\intbl\\itap1";
                    body += para + "\\cell ";
                }
                body += c < columns - 1 ? "\n" : r < rows - 1 ? "\\row\n" : "\\lastrow\\row\n";
            }
        }
    };
    const all = model.paragraphs;
    for (let index = 0; index < all.length;) {
        const paragraph = all[index];
        if (!paragraph.cell) {
            // (A page break ends the paragraph before it, as Cocoa has
            // it: no paragraph mark as well.)
            if (paragraph.page && index === 0)
                body += "\\page ";
            writeParagraph(paragraph, "");
            if (++index < all.length)
                body += all[index].page && !all[index].cell ? "\\page " : "\\\n";
            continue;
        }
        let end = index;
        while (end < all.length && all[end].cell && all[end].cell.table === paragraph.cell.table)
            ++end;
        writeTable(all.slice(index, end));
        index = end;
    }

    const part = (color, at) => parseInt(color.slice(1 + 2 * at, 3 + 2 * at), 16);
    let out = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2822\n" + (model.readOnly ? "\\readonlydoc1" : "") + "\\cocoatextscaling0\\cocoaplatform0";
    out += "{\\fonttbl" + (fonts.length ? fonts : ["Helvetica"]).map((family, i) => `\\f${i}\\${fontClass(family)}\\fcharset0 ${escaped(family)};`).join("") + "}\n";
    out += "{\\colortbl;\\red255\\green255\\blue255;" + colors.map(c => `\\red${part(c, 0)}\\green${part(c, 1)}\\blue${part(c, 2)};`).join("") + "}\n";
    out += "{\\*\\expandedcolortbl;;" + colors.map(c => "\\cssrgb" + [0, 1, 2].map(at => "\\c" + Math.round(part(c, at) / 255 * 100000)).join("") + ";").join("") + "}\n";
    if (lists.length > 0) {
        const byte = (n) => "\\'" + Math.max(0, Math.min(255, n)).toString(16).padStart(2, "0");
        out += "{\\*\\listtable" + lists.map((list, at) => "{\\list\\listtemplateid" + (at + 1) + "\\listhybrid" + list.levels.map((marker, depth) => {
            const count = numbered(marker);
            const nfc = Object.keys(numberFormats).find(k => numberFormats[k] === marker) ?? 23;
            const inset = 720 * (depth + 1);
            const round = list.round[depth] ?? {};
            const before = round.prefix ?? "", after = round.suffix ?? (count ? "." : "");
            return `{\\listlevel\\levelnfc${nfc}\\levelnfcn${nfc}\\leveljc0\\leveljcn0\\levelfollow0\\levelstartat${list.starts[depth] ?? 1}\\levelspace360\\levelindent0`
                + `{\\*\\levelmarker ${escaped(before)}\\{${marker}\\}${escaped(after)}}` + (round.prepend ? "\\levelprepend" : "")
                + (count ? `{\\leveltext\\leveltemplateid${at * 100 + depth + 1}${byte(before.length + 1 + after.length)}${escaped(before)}\\'0${depth}${escaped(after)};}{\\levelnumbers${byte(before.length + 1)};}`
                         : `{\\leveltext\\leveltemplateid${at * 100 + depth + 1}${byte(before.length + 1 + after.length)}${escaped(before)}${escaped(ordinal(marker, 1))}${escaped(after)};}{\\levelnumbers;}`)
                + `\\fi-360\\li${inset}\\lin${inset} }`;
        }).join("") + `{\\listname ;}\\listid${at + 1}}`).join("\n") + "}\n";
        out += "{\\*\\listoverridetable" + lists.map((_, at) => `{\\listoverride\\listid${at + 1}\\listoverridecount0\\ls${at + 1}}`).join("") + "}\n";
    }
    const info = properties(model.info);
    if (info) {
        const groups = [["title", "\\title"], ["subject", "\\subject"], ["comment", "\\doccomm"], ["author", "\\author"], ["company", "\\*\\company"],
                        ["copyright", "\\*\\copyright"]].filter(one => info[one[0]]).map(one => `{${one[1]} ${infoWords(info[one[0]])}}`);
        if (info.keywords)
            groups.push(`{\\keywords ${infoWords(info.keywords.join(", "))}}`);
        out += "{\\info\n" + groups.join("\n") + "}";
    }
    out += "{\\*\\generator Ambrosia TextEdit;}";
    // The paper, unless it is US Letter (Cocoa writes none then), and
    // TextEdit's inch at the sides.
    const paper = model.paper;
    if (paper && (Math.abs(paper.width - 612) >= 0.5 || Math.abs(paper.height - 792) >= 0.5))
        out += `\\paperw${twips(paper.width)}\\paperh${twips(paper.height)}`;
    out += "\\margl1440\\margr1440";
    if (model.view)
        out += `\\vieww${twips(model.view.width)}\\viewh${twips(model.view.height)}`;
    out += (model.paged ? "\\viewkind1" : "\\viewkind0") + (model.zoom && model.zoom !== 100 ? "\\viewscale" + Math.round(model.zoom) : "") + "\n";
    return out + body + "}";
}

/** The text alone, a paragraph to a line. */
export function plain(model) {
    return model.paragraphs.map(p => p.runs.map(r => r.attachment ? "" : r.text).join("")).join("\n");
}
