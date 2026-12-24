import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";
// @ts-ignore: a plain module, shared with the QML
import * as Rtf from "./qml/rtf.mjs";

// Cocoa's own RTF (textutil, macOS 27), a byte to a character as the app reads it.
const sample = (name: string) => readFileSync(new URL(`./samples/${name}.rtf`, import.meta.url), "latin1");
const text = (paragraph: any) => paragraph.runs.map((run: any) => run.text).join("");

test("a document from TextEdit: its text, font, tab stop and window", () => {
    const model = Rtf.parse(sample("cocoa-plain"));
    expect(model.paragraphs.map(text)).toEqual([
        "The quick brown fox jumps over the lazy dog.", "",
        "A second paragraph, a little longer than the first one so that it wraps at the edge of the window.",
    ]);
    const first = model.paragraphs[0];
    expect(first.runs[0]).toMatchObject({ family: "Helvetica", size: 12, bold: false, italic: false, color: "", background: "" });
    expect(first.tabs).toEqual([36]);
    expect(first.align).toBe("left");
    expect(model.view).toEqual({ width: 576, height: 420 });
    // The empty paragraph still says what would be typed there.
    expect(model.paragraphs[1].runs).toHaveLength(1);
    expect(model.paragraphs[1].runs[0].family).toBe("Helvetica");
});

test("Cocoa's styles: bold and italic by font name, colors, scripts", () => {
    const model = Rtf.parse(sample("cocoa-styles"));
    const runs = model.paragraphs[0].runs;
    const run = (word: string) => runs.find((r: any) => r.text.trim() === word);
    expect(text(model.paragraphs[0])).toBe("Plain bold italic under strike red yellow x2 H2O");
    expect(run("bold")).toMatchObject({ family: "Helvetica", bold: true, italic: false, size: 16 });
    expect(run("italic")).toMatchObject({ family: "Helvetica", bold: false, italic: true });
    expect(run("under")).toMatchObject({ underline: true, strike: false });
    expect(run("strike")).toMatchObject({ underline: false, strike: true });
    expect(run("red")).toMatchObject({ color: "#fb0007", background: "" });
    expect(run("yellow")).toMatchObject({ background: "#ffff0b" });
    // After the highlight Cocoa writes \cb1, its placeholder: no color.
    expect(run("x")).toMatchObject({ background: "", script: "" });
    expect(runs.filter((r: any) => r.script === "super")[0]).toMatchObject({ text: "2", size: 13.333 });
    expect(runs.filter((r: any) => r.script === "sub")[0]).toMatchObject({ text: "2" });
    expect(runs[runs.length - 1]).toMatchObject({ text: "O", script: "", size: 16 });
});

test("Cocoa's paragraphs: alignment, indents, a line break, escapes", () => {
    const model = Rtf.parse(sample("cocoa-styles"));
    const [, centered, right, justified] = model.paragraphs;
    expect(centered).toMatchObject({ align: "center", after: 24 });
    expect(centered.runs[0]).toMatchObject({ family: "Times", size: 24 });
    expect(text(centered)).toContain("{braces} back\\slash");
    expect(right.align).toBe("right");
    expect(right.runs[0].family).toBe("Courier");
    expect(justified).toMatchObject({ align: "justify", left: 48, first: 24, spacing: 1 });
    expect(text(justified)).toBe("Justified and spaced, with a line break inside.");
});

test("Cocoa's lists: markers, levels, and no item after the last", () => {
    const model = Rtf.parse(sample("cocoa-styles"));
    const items = model.paragraphs.filter((p: any) => p.list);
    expect(items.map((p: any) => [text(p), p.list.marker, p.list.level, p.list.id])).toEqual([
        ["One", "disc", 0, 1], ["Two", "disc", 0, 1], ["Nested", "circle", 1, 1], ["First", "decimal", 0, 2], ["Second", "decimal", 0, 2],
    ]);
    // The marker Cocoa writes as text ({\listtext …}) is not the item's.
    expect(items.every((p: any) => p.left === 0 && p.first === 0)).toBe(true);
    const last = model.paragraphs[model.paragraphs.length - 1];
    expect(text(last)).toBe("");
    expect(last.list).toBeNull();
    // What is typed there next is in the font the text ended in.
    expect(last.runs[0]).toMatchObject({ family: "Times", size: 12 });
});

test("other scripts: Windows-1252 bytes, \\u with no stand-in, surrogate pairs", () => {
    const model = Rtf.parse(sample("cocoa-scripts"));
    expect(text(model.paragraphs[0])).toBe("Café — “quotes” 日本語のテキスト 한국어 中文 😀 naïve");
});

test("bytes of a font's own code page go through the decoder", () => {
    const shiftJis = (page: number, bytes: number[]) => page === 932 ? new TextDecoder("shift_jis").decode(new Uint8Array(bytes)) : null;
    const rtf = "{\\rtf1\\ansi\\ansicpg1252{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;\\f1\\fnil\\fcharset128 HiraginoSans-W3;}"
        + "\\f0\\fs24 A \\f1 \\'93\\'fa\\'96\\'7b\\f0  B \\'e9}";
    const model = Rtf.parse(rtf, shiftJis);
    expect(text(model.paragraphs[0])).toBe("A 日本 B é");
    expect(model.paragraphs[0].runs[1].family).toBe("Hiragino Sans");
    // Mac OS Roman, as old Mac files have it.
    expect(text(Rtf.parse("{\\rtf1\\mac{\\fonttbl\\f0 Geneva;}\\f0 caf\\'8e \\'d2x\\'d3}").paragraphs[0])).toBe("café “x”");
});

test("Word's RTF: its tables and fields are passed over, its text kept", () => {
    const rtf = "{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0\\froman\\fcharset0 Times New Roman;}{\\f1\\fswiss\\fcharset0 Arial{\\*\\falt Helvetica};}}"
        + "{\\colortbl;\\red255\\green0\\blue0;}{\\stylesheet{\\s0 Normal;}{\\s1 heading 1;}}{\\info{\\title A title}{\\author Someone}}"
        + "{\\*\\generator Msftedit;}\\pard\\qc\\b\\f1\\fs28 Heading\\b0\\par\n"
        + "\\pard\\f0\\fs24 An em dash \\u8212\\'97 and a {\\field{\\*\\fldinst HYPERLINK \"http://example.com\"}{\\fldrslt{\\ul\\cf1 link}}} here.\\par\n"
        + "{\\pict\\wmetafile8 0102030405}Caf\\'e9\\~au\\_lait \\emdash  \\ldblquote q\\rdblquote\\par}";
    const model = Rtf.parse(rtf);
    expect(model.paragraphs.map(text)).toEqual(["Heading", "An em dash — and a link here.", "Café au‑lait — “q”", ""]);
    expect(model.paragraphs[0]).toMatchObject({ align: "center" });
    expect(model.paragraphs[0].runs[0]).toMatchObject({ family: "Arial", size: 14, bold: true });
    expect(model.paragraphs[1].runs.find((r: any) => r.text === "link")).toMatchObject({ underline: true, color: "#ff0000", family: "Times New Roman" });
    expect(model.paragraphs[1].runs[0]).toMatchObject({ underline: false, color: "" });
    // The field is a link: its text leads to the address.
    expect(model.paragraphs[1].runs.map((r: any) => r.link)).toEqual([undefined, "http://example.com", undefined]);
});

test("font names: PostScript ones come apart into family and style", () => {
    expect(Rtf.fontFromName("Helvetica-BoldOblique")).toEqual({ family: "Helvetica", bold: true, italic: true });
    expect(Rtf.fontFromName("HelveticaNeue-Light")).toEqual({ family: "Helvetica Neue", bold: false, italic: false });
    expect(Rtf.fontFromName("TimesNewRomanPS-ItalicMT")).toEqual({ family: "Times New Roman", bold: false, italic: true });
    expect(Rtf.fontFromName("TimesNewRomanPSMT")).toEqual({ family: "Times New Roman", bold: false, italic: false });
    expect(Rtf.fontFromName("ArialMT")).toEqual({ family: "Arial", bold: false, italic: false });
    expect(Rtf.fontFromName("Menlo-Regular")).toEqual({ family: "Menlo", bold: false, italic: false });
    expect(Rtf.fontFromName("Times New Roman")).toEqual({ family: "Times New Roman", bold: false, italic: false });
    expect(Rtf.fontFromName("Inter Variable")).toEqual({ family: "Inter Variable", bold: false, italic: false });
    expect(Rtf.fontFromName("Source-Code")).toEqual({ family: "Source-Code", bold: false, italic: false });
});

test("what is written reads back the same", () => {
    for (const name of ["cocoa-plain", "cocoa-styles", "cocoa-scripts"]) {
        const model = Rtf.parse(sample(name));
        const again = Rtf.parse(Rtf.write(model));
        expect(again).toEqual(model);
    }
});

test("writing: seven-bit, Cocoa's words, a list's numbers as text for readers without lists", () => {
    const run = (text: string, more = {}) => ({ text, family: "Helvetica", size: 12, bold: false, italic: false, underline: false, strike: false,
                                                 color: "", background: "", script: "", ...more });
    const paragraph = (runs: any[], more = {}) => ({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs, ...more });
    const model = {
        view: { width: 576, height: 420 },
        paragraphs: [
            paragraph([run("Naïve "), run("bold", { bold: true }), run(" “x” 😀 {a}\\b")], { spacing: 1.5, align: "center" }),
            paragraph([run("one")], { list: { marker: "lower-roman", level: 0, id: 1 } }),
            paragraph([run("two", { background: "#ffff00" })], { list: { marker: "lower-roman", level: 0, id: 1 } }),
            paragraph([run("after", { size: 10.25 })]),
        ],
    };
    const rtf = Rtf.write(model);
    expect(/^[\x09\x0a\x20-\x7e]*$/.test(rtf)).toBe(true);
    expect(rtf.startsWith("{\\rtf1\\ansi\\ansicpg1252\\cocoartf")).toBe(true);
    expect(rtf).toContain("\\vieww11520\\viewh8400");
    expect(rtf).toContain("\\sl360\\slmult1\\qc");
    expect(rtf).toContain("\\b bold\\b0  \\u8220?x\\u8221? \\u-10179?\\u-8704? \\{a\\}\\\\b");
    expect(rtf).toContain("{\\*\\levelmarker \\{lower-roman\\}.}");
    expect(rtf).toContain("\\ls1\\ilvl0 {\\listtext\\tab ii.\\tab }");
    expect(rtf).toContain("\\fs21\\fsmilli10250");
    // The highlight ends with Cocoa's placeholder color.
    expect(rtf).toContain("\\cb2 two\\\n");
    expect(rtf).toContain("\\cb1 after");
    expect(Rtf.parse(rtf)).toEqual(model);
    expect(Rtf.plain(model)).toBe("Naïve bold “x” 😀 {a}\\b\none\ntwo\nafter");
});

test("a list's numbers", () => {
    expect([1, 4, 9, 14, 40].map(n => Rtf.ordinal("lower-roman", n))).toEqual(["i.", "iv.", "ix.", "xiv.", "xl."]);
    expect([1, 26, 27, 52, 53].map(n => Rtf.ordinal("upper-alpha", n))).toEqual(["A.", "Z.", "AA.", "AZ.", "BA."]);
    expect(Rtf.ordinal("decimal", 12)).toBe("12.");
    expect(Rtf.ordinal("disc", 3)).toBe("•");
});

test("Cocoa's attachments (TXT.rtf of an .rtfd): each a run of its own, the mark after it no text", () => {
    const model = Rtf.parse(sample("cocoa-attachments"));
    expect(model.paragraphs.map(text)).toEqual(["Before \ufffc after.", "\ufffc", "End", ""]);
    const runs = model.paragraphs[0].runs;
    expect(runs.map((run: any) => run.text)).toEqual(["Before ", "\ufffc", " after."]);
    expect(runs[1]).toMatchObject({ attachment: "Attachment.png", family: "Times", size: 12 });
    expect(runs[0].attachment).toBeUndefined();
    expect(Rtf.attachments(model)).toEqual(["Attachment.png"]);
    expect(Rtf.plain(model)).toBe("Before  after.\n\nEnd\n");
});

test("Cocoa's links: a field's address on each run of its text", () => {
    const model = Rtf.parse(sample("cocoa-links"));
    expect(model.paragraphs.map(text)).toEqual(["See the site and mail me.", "Plain end", ""]);
    const runs = model.paragraphs[0].runs;
    expect(runs.map((r: any) => [r.text, r.link])).toEqual([["See ", undefined], ["the site", "https://example.com/a?b=1&c=2"], [" and ", undefined],
        ["mail", "mailto:x@example.com"], [" me", "mailto:x@example.com"], [".", undefined]]);
    // What the field's group changed is over where it ends.
    expect(runs[2]).toMatchObject({ color: "", underline: false, bold: false });
    expect(runs[3]).toMatchObject({ bold: true, color: "#0000e9", underline: true });
    expect("link" in runs[0]).toBe(false);
    expect(Rtf.parse(Rtf.write(model))).toEqual(model);
});

test("links written as Cocoa writes them, and read back", () => {
    const run = (text: string, more = {}) => Object.assign({ text, family: "Helvetica", size: 12, bold: false, italic: false, underline: false,
        strike: false, color: "", background: "", script: "" }, more);
    const paragraph = (runs: any[]) => ({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs });
    const site = "https://example.com/a?b=1&c=2";
    const model = { view: null, paragraphs: [
        paragraph([run("Go to "), run("the ", { link: site }), run("site", { link: site, bold: true }), run(" now, or "),
                   run("write", { link: "mailto:x@example.com", color: "#ff0000" }), run("here", { link: "https://example.org/" }), run(".")]),
        paragraph([run("first", { link: site }), run(" end")]),
    ] };
    const rtf = Rtf.write(model);
    // One field for a link's runs, however they differ; two links side by side are two.
    expect(rtf).toContain(`Go to {\\field{\\*\\fldinst{HYPERLINK "${site}"}}{\\fldrslt the \\b site}} now, or `);
    expect(rtf).toContain(`{\\field{\\*\\fldinst{HYPERLINK "mailto:x@example.com"}}{\\fldrslt \\cf2 write}}{\\field{\\*\\fldinst{HYPERLINK "https://example.org/"}}{\\fldrslt here}}.`);
    expect(Rtf.parse(rtf).paragraphs).toEqual(model.paragraphs);
    // An address goes in plain ASCII, without what would end its quotes or the group.
    const odd = Rtf.write({ view: null, paragraphs: [paragraph([run("x", { link: "https://example.com/caf\u00e9 \"a\" {b}\\c?d=%20" })])] });
    expect(odd).toContain('HYPERLINK "https://example.com/caf%C3%A9%20%22a%22%20%7Bb%7D%5Cc?d=%20"');
    expect(Rtf.parse(odd).paragraphs[0].runs[0].link).toBe("https://example.com/caf%C3%A9%20%22a%22%20%7Bb%7D%5Cc?d=%20");
});

test("a field's address", () => {
    expect(Rtf.linkOf('HYPERLINK "https://example.com/"')).toBe("https://example.com/");
    expect(Rtf.linkOf('  hyperlink   "https://example.com/" \\o "A tip" \\t "_blank"')).toBe("https://example.com/");
    expect(Rtf.linkOf("HYPERLINK https://example.com/x")).toBe("https://example.com/x");
    // A place in the same document, and other fields, lead nowhere.
    expect(Rtf.linkOf('HYPERLINK \\l "Chapter"')).toBe("");
    expect(Rtf.linkOf("PAGE")).toBe("");
    expect(Rtf.linkOf('DATE \\@ "d MMMM"')).toBe("");
    expect(text(Rtf.parse("{\\rtf1 Page {\\field{\\*\\fldinst PAGE}{\\fldrslt 3}} of 9}").paragraphs[0])).toBe("Page 3 of 9");
    expect(Rtf.parse("{\\rtf1 Page {\\field{\\*\\fldinst PAGE}{\\fldrslt 3}} of 9}").paragraphs[0].runs).toHaveLength(1);
});

test("attachments written as Cocoa writes them, and read back", () => {
    const run = (text: string, more = {}) => Object.assign({ text, family: "Helvetica", size: 12, bold: false, italic: false, underline: false,
        strike: false, color: "", background: "", script: "" }, more);
    const paragraph = (runs: any[]) => ({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs });
    const model = { view: null, paragraphs: [
        paragraph([run("See "), run("\ufffc", { attachment: "Pasted Graphic 1.png", width: 120, height: 80 }),
                   run("\ufffc", { attachment: "Pasted Graphic 1.png", width: 120, height: 80 }), run(" and ")]),
        paragraph([run("\ufffc", { attachment: "Résumé {final}.pdf", width: 32, height: 32 })]),
    ] };
    const rtf = Rtf.write(model);
    expect(rtf).toContain("See {{\\NeXTGraphic Pasted Graphic 1.png \\width2400 \\height1600 \\appleattachmentpadding0 \\appleembedtype0 \\appleaqc\n}\u00ac}{{\\NeXTGraphic");
    expect(rtf).toContain("{{\\NeXTGraphic R\\u233?sum\\u233? \\{final\\}.pdf \\width640 \\height640 ");
    // A byte to a character: nothing past Latin-1 in what goes to the file.
    expect([...rtf].every(ch => ch.charCodeAt(0) < 256)).toBe(true);
    const back = Rtf.parse(rtf);
    expect(back.paragraphs.map(text)).toEqual(["See \ufffc\ufffc and ", "\ufffc"]);
    expect(back.paragraphs[0].runs.map((r: any) => r.attachment)).toEqual([undefined, "Pasted Graphic 1.png", "Pasted Graphic 1.png", undefined]);
    expect(back.paragraphs[1].runs[0].attachment).toBe("Résumé {final}.pdf");
    expect(Rtf.attachments(back)).toEqual(["Pasted Graphic 1.png", "Résumé {final}.pdf"]);
    // A name that would leave the folder is no attachment.
    expect(Rtf.attachments(Rtf.parse("{\\rtf1 a{{\\NeXTGraphic ../x.png \\width20 \\height20\n}\\'ac}b}"))).toEqual([]);
    expect(text(Rtf.parse("{\\rtf1 a{{\\NeXTGraphic ../x.png \\width20 \\height20\n}\\'ac}b}").paragraphs[0])).toBe("a\u00acb");
});

// Tables. The samples are AppKit's own: the table its Table panel puts in
// (two rows of three), one with a cell given a border, a fill, an
// alignment and a width, one with two cells merged, and one made with
// NSTextTable for what the panel can't be driven to.
const cells = (model: any) => model.paragraphs.filter((p: any) => p.cell).map((p: any) => [text(p), p.cell.row, p.cell.column]);

test("Cocoa's table: each cell's paragraphs know their place", () => {
    const model = Rtf.parse(sample("cocoa-table"));
    expect(text(model.paragraphs[0])).toBe("Before");
    expect(model.paragraphs[0].cell).toBeUndefined();
    expect(cells(model)).toEqual([
        ["One", 0, 0], ["Two words", 0, 1], ["A third cell that is long enough to wrap onto more lines than one", 0, 2],
        ["Four", 1, 0], ["", 1, 1], ["Six", 1, 2],
    ]);
    // The panel's table: a hairline of 75% gray, upright in the middle, widths shared out.
    expect(model.paragraphs[1].cell).toEqual({ table: 1, row: 0, column: 0, rows: 1, columns: 1, width: 0, border: 1,
                                               borderColor: "#bfbfbf", fill: "", valign: "middle" });
    const last = model.paragraphs[model.paragraphs.length - 1];
    expect(text(last)).toBe("After");
    expect(last.cell).toBeUndefined();
});

test("Cocoa's table: a cell's border, fill, alignment and width", () => {
    const model = Rtf.parse(sample("cocoa-table-styled"));
    const [one, two, empty] = model.paragraphs.filter((p: any) => p.cell);
    // A cell of two paragraphs: both say the same cell.
    expect([text(one), text(two)]).toEqual(["One", "Two words"]);
    expect(one.cell).toMatchObject({ row: 0, column: 0, border: 3, borderColor: "#fb0007", fill: "#ffff88", valign: "bottom", width: 0 });
    expect(two.cell).toEqual(one.cell);
    expect(one.align).toBe("right");
    expect(empty.cell).toMatchObject({ row: 0, column: 1, width: 100, border: 1, fill: "", valign: "middle" });
});

test("Cocoa's table: cells merged across and down, no border, the baseline", () => {
    const merged = Rtf.parse(sample("cocoa-table-merged")).paragraphs.filter((p: any) => p.cell);
    // The merged cell holds both cells' text; the one it took in is gone.
    expect(merged.slice(0, 3).map((p: any) => [text(p), p.cell.column, p.cell.columns])).toEqual([["One", 0, 2], ["Two words", 0, 2],
        ["A third cell that is long enough to wrap onto more lines than one", 2, 1]]);
    const spans = Rtf.parse(sample("cocoa-table-spans")).paragraphs.filter((p: any) => p.cell);
    expect(spans.map((p: any) => [text(p), p.cell.row, p.cell.column, p.cell.rows, p.cell.border, p.cell.valign])).toEqual([
        ["tall", 0, 0, 2, 1, "middle"], ["noborder", 0, 1, 1, 0, "baseline"], ["pct", 1, 1, 1, 1, "top"],
    ]);
});

test("a table is written as Cocoa writes one, and reads back the same", () => {
    for (const name of ["cocoa-table", "cocoa-table-styled", "cocoa-table-merged", "cocoa-table-spans"]) {
        const model = Rtf.parse(sample(name));
        const again = Rtf.parse(Rtf.write(model));
        expect(again.paragraphs.map((p: any) => [text(p), p.align, p.cell])).toEqual(model.paragraphs.map((p: any) => [text(p), p.align, p.cell]));
    }
    const out = Rtf.write(Rtf.parse(sample("cocoa-table-merged")));
    expect(out).toContain("\\itap1\\trowd \\taflags1 \\trgaph108\\trleft-108 \\trbrdrt\\brdrnil \\trbrdrl\\brdrnil \\trbrdrr\\brdrnil \n"
        + "\\clmgf \\clvertalc \\clshdrawnil \\clbrdrt\\brdrs\\brdrw20\\brdrcf3 \\clbrdrl\\brdrs\\brdrw20\\brdrcf3 \\clbrdrb\\brdrs\\brdrw20\\brdrcf3"
        + " \\clbrdrr\\brdrs\\brdrw20\\brdrcf3 \\clpadl100 \\clpadr100 \\gaph\\cellx2880\n\\clmrg ");
    expect(out).toContain("One\\\nTwo words\\cell \n\\pard\\intbl\\itap1\\cell \n");
    expect(out).toContain("Six\\cell \\lastrow\\row\n\\pard");
    const spans = Rtf.write(Rtf.parse(sample("cocoa-table-spans")));
    expect(spans).toContain("\\clvmgf \\clvertalc");
    expect(spans).toContain("\\clvmrg \\clvertalc");
    expect(spans).toContain("\\clvertalt\\clvertalbase \\clshdrawnil \\clbrdrt\\brdrnil \\clbrdrl\\brdrnil \\clbrdrb\\brdrnil \\clbrdrr\\brdrnil ");
    const styled = Rtf.write(Rtf.parse(sample("cocoa-table-styled")));
    expect(styled).toContain("\\clvertalb \\clcbpat");
    expect(styled).toContain("\\clwWidth2000\\clftsWidth3 ");
    expect(styled).toContain("\\brdrw60\\brdrcf");
});

test("a text that ends with its table has no paragraph after it", () => {
    const model = Rtf.parse(sample("cocoa-table"));
    model.paragraphs.pop();
    const out = Rtf.write(model);
    expect(out.endsWith("\\lastrow\\row\n}")).toBe(true);
    const again = Rtf.parse(out);
    expect(again.paragraphs).toHaveLength(model.paragraphs.length);
    expect(again.paragraphs[again.paragraphs.length - 1].cell).toMatchObject({ row: 1, column: 2 });
});

test("Word's table: the cells end where \\cellx says, the row set out after its text too", () => {
    const edges = "\\clbrdrt\\brdrs\\brdrw10 \\clbrdrl\\brdrs\\brdrw10 \\clbrdrb\\brdrs\\brdrw10 \\clbrdrr\\brdrs\\brdrw10 ";
    const row = `\\trowd\\trgaph108\\trleft-108 ${edges}\\cellx1892${edges}\\clcbpat2\\cellx4892`;
    const model = Rtf.parse(`{\\rtf1\\ansi\\deff0{\\fonttbl{\\f0 Arial;}}{\\colortbl;\\red255\\green0\\blue0;\\red0\\green255\\blue0;}`
        + `\\pard\\plain Intro\\par ${row}\\pard\\intbl A\\cell B\\par b\\cell ${row}\\row ${row}\\pard\\intbl C\\cell D\\cell ${row}\\row \\pard after\\par}`);
    expect(model.paragraphs.map((p: any) => [text(p), p.cell ? [p.cell.row, p.cell.column] : null])).toEqual([
        ["Intro", null], ["A", [0, 0]], ["B", [0, 1]], ["b", [0, 1]], ["C", [1, 0]], ["D", [1, 1]], ["after", null], ["", null],
    ]);
    // 2000 twips from the row's left edge: 100 points, less the padding and the hairline.
    expect(model.paragraphs[1].cell).toMatchObject({ width: 89.5, border: 0.5, borderColor: "#000000", fill: "", valign: "top" });
    expect(model.paragraphs[2].cell).toMatchObject({ width: 139.5, fill: "#00ff00" });
});

test("a table inside a table's cell comes through as text", () => {
    const model = Rtf.parse("{\\rtf1\\ansi{\\fonttbl\\f0 Arial;}\\trowd\\cellx3000\\cellx6000\\pard\\intbl\\itap2 x\\nestcell y\\nestcell"
        + "{\\*\\nesttableprops\\trowd\\cellx1000\\cellx2000\\nestrow}{\\nonesttables\\par}\\pard\\intbl outer\\cell second\\cell\\row}");
    expect(model.paragraphs.map((p: any) => [text(p), p.cell.row, p.cell.column])).toEqual([["x\ty\t", 0, 0], ["outer", 0, 0], ["second", 0, 1]]);
});

test("a document's properties: read from Cocoa's \\info, written as Cocoa writes it", () => {
    const model = Rtf.parse(sample("cocoa-properties"));
    // (Cocoa writes a comment's line end bare, which RTF doesn't keep; and
    // a keyword with a comma in it is two when read again, as for Cocoa.)
    expect(model.info).toEqual({ title: "A Title & <more>", author: "Ada Author", company: "Org {Ltd}", copyright: "© 2026 Somebody",
                                 subject: "The subject; with \\ marks", comment: "A commentof two lines.", keywords: ["first", "second word", "third", "comma"] });
    const group = (rtf: string) => rtf.slice(rtf.indexOf("{\\info"), rtf.indexOf("}}", rtf.indexOf("{\\info")) + 2);
    expect(group(Rtf.write(model))).toBe(group(sample("cocoa-properties")).replace("A comment\nof", "A commentof"));
    // Letters past Windows Latin by their numbers, with no stand-in after.
    const wide = Rtf.parse(sample("cocoa-properties-wide"));
    expect(wide.info.title).toBe("café 日本 — 😀 end");
    expect(group(Rtf.write(wide))).toBe(group(sample("cocoa-properties-wide")).replace("A comment\nof", "A commentof"));
    // A comment's lines are kept in a way Cocoa reads too.
    const lines = Rtf.parse(Rtf.write(Object.assign({}, model, { info: { comment: "one\ntwo", keywords: [] } })));
    expect(lines.info).toEqual({ comment: "one\ntwo" });
    expect(Rtf.parse(sample("cocoa-plain")).info).toBeUndefined();
    expect(Rtf.write(Rtf.parse(sample("cocoa-plain")))).not.toContain("\\info");
});

test("Prevent Editing and the view's zoom are kept as Cocoa keeps them", () => {
    const model = Rtf.parse("{\\rtf1\\ansi\\readonlydoc1{\\fonttbl\\f0\\fswiss Helvetica;}\\vieww9000\\viewh8400\\viewkind0\\viewscale200\n\\f0\\fs24 Held}", () => null);
    expect(model.readOnly).toBe(true);
    expect(model.zoom).toBe(200);
    const again = Rtf.parse(Rtf.write(model), () => null);
    expect(again.readOnly).toBe(true);
    expect(again.zoom).toBe(200);
    // (An editable document at actual size says neither.)
    const plain = Rtf.write(Rtf.parse("{\\rtf1\\ansi{\\fonttbl\\f0\\fswiss Helvetica;}\\f0\\fs24 Free}", () => null));
    expect(plain).not.toContain("readonlydoc");
    expect(plain).not.toContain("viewscale");
});

// Round 140: what the Format menu's Highlight, Spacing… and List… set, as
// Cocoa writes each (asked of AppKit with no window: the strings are its).
const doc = (body: string) => "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2822\n{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;}\n{\\colortbl;\\red255\\green255\\blue255;}\n" + body + "}";

test("a highlighter's: on, off, and its color scheme, as Cocoa writes them", () => {
    const plain = Rtf.parse(doc("\\pard\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Hello \\AppleHighlight-1 world\\AppleHighlight0  again"));
    expect(plain.paragraphs[0].runs.map((r: any) => [r.text, r.highlight])).toEqual([["Hello ", undefined], ["world", "default"], [" again", undefined]]);
    const pink = Rtf.parse(doc("\\pard\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Hello \\AppleHighlight-1 \\AppleHilightClrSch-2 world\\AppleHighlight0 \\AppleHilightClrSch0  again"));
    expect(pink.paragraphs[0].runs.map((r: any) => r.highlight)).toEqual([undefined, "pink", undefined]);
    expect(Rtf.write(plain)).toContain("Hello \\AppleHighlight-1 world\\AppleHighlight0  again");
    expect(Rtf.write(pink)).toContain("Hello \\AppleHighlight-1 \\AppleHilightClrSch-2 world\\AppleHighlight0 \\AppleHilightClrSch0  again");
    expect(Rtf.parse(Rtf.write(pink))).toEqual(pink);
    // One scheme right after another: the highlight stays on.
    const two = JSON.parse(JSON.stringify(pink));
    two.paragraphs[0].runs[2].highlight = "mint";
    expect(Rtf.write(two)).toContain("world\\AppleHilightClrSch-4  again");
    expect(Rtf.parse(Rtf.write(two))).toEqual(two);
    expect(Rtf.schemes).toEqual(["default", "purple", "pink", "orange", "mint", "blue"]);
});

test("a highlight's colors, and a model without them for the formats that have no highlighter", () => {
    expect(Rtf.highlightColors("pink", false)).toEqual({ ink: "#ff2d55", fill: "#ffe3e8" });
    expect(Rtf.highlightColors("pink", true)).toEqual({ ink: "#ff365e", fill: "#4b222b" });
    expect(Rtf.highlightColors("default", false)).toEqual({ ink: "#007aff", fill: "#e2ecff" });
    // Another accent: its own ink, thin over the page.
    const green = Rtf.highlightColors("default", false, "#28cd41");
    expect(green.ink).toBe("#28cd41");
    expect(green.fill).toMatch(/^#e[0-9a-f]f[0-9a-f]e[0-9a-f]$/);
    const model = Rtf.parse(doc("\\pard\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Hello \\AppleHighlight-1 \\AppleHilightClrSch-2 world\\AppleHighlight0 \\AppleHilightClrSch0  again"));
    const flat = Rtf.unmarked(model);
    expect(flat.paragraphs[0].runs[1]).toMatchObject({ text: "world", color: "#ff2d55", background: "#ffe3e8" });
    expect(flat.paragraphs[0].runs[1].highlight).toBeUndefined();
    expect(model.paragraphs[0].runs[1].highlight).toBe("pink");
});

test("a line's height: so many times, at least, exactly, at most, and the room between lines", () => {
    const lines = (words: string) => {
        const p = Rtf.parse(doc("\\pard" + words + "\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Words here")).paragraphs[0];
        return [p.spacing, p.lineMin ?? 0, p.lineMax ?? 0, p.leading ?? 0, p.before, p.after];
    };
    expect(lines("\\sl360\\slmult1")).toEqual([1.5, 0, 0, 0, 0, 0]);
    expect(lines("\\sl-400")).toEqual([1, 20, 20, 0, 0, 0]);
    expect(lines("\\sl400")).toEqual([1, 20, 0, 0, 0, 0]);
    expect(lines("\\sl0\\slmaximum600")).toEqual([1, 0, 30, 0, 0, 0]);
    expect(lines("\\sl400\\slmaximum600")).toEqual([1, 20, 30, 0, 0, 0]);
    expect(lines("\\slleading80")).toEqual([1, 0, 0, 4, 0, 0]);
    expect(lines("\\sl288\\slmult1\\slminimum280\\slmaximum800\\slleading60\\sb120\\sa160")).toEqual([1.2, 14, 40, 3, 6, 8]);
    // Written as Cocoa does, each of them.
    for (const words of ["\\sl360\\slmult1", "\\sl-400", "\\sl400", "\\sl0\\slmaximum600", "\\sl400\\slmaximum600", "\\slleading80",
                         "\\sl288\\slmult1\\slminimum280\\slmaximum800\\slleading60\\sb120\\sa160"]) {
        const model = Rtf.parse(doc("\\pard" + words + "\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Words here"));
        expect(Rtf.write(model)).toContain("\\pard" + words + "\\pardirnatural\\partightenfactor0\n");
        expect(Rtf.parse(Rtf.write(model))).toEqual(model);
    }
    // A paragraph with none of them says none.
    const none = Rtf.parse(doc("\\pard\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Words")).paragraphs[0];
    expect(Object.keys(none)).not.toContain("lineMin");
    expect(Object.keys(none)).not.toContain("leading");
});

test("a list's marker with what is written round it, its first number, and the item it is under first", () => {
    const table = "{\\*\\listtable{\\list\\listtemplateid1\\listhybrid{\\listlevel\\levelnfc0\\levelnfcn0\\leveljc0\\leveljcn0\\levelfollow0\\levelstartat5\\levelspace360\\levelindent0{\\*\\levelmarker (\\{decimal\\})}{\\leveltext\\leveltemplateid1\\'03(\\'00);}{\\levelnumbers\\'02;}\\fi-360\\li720\\lin720 }{\\listname ;}\\listid1}}\n"
        + "{\\*\\listoverridetable{\\listoverride\\listid1\\listoverridecount0\\ls1}}\n";
    const model = Rtf.parse(doc(table + "\\pard\\pardirnatural\\partightenfactor0\n\\ls1\\ilvl0\n\\f0\\fs24 \\cf0 {\\listtext\t(5)\t}one\\\n{\\listtext\t(6)\t}two"));
    expect(model.paragraphs[0].list).toEqual({ marker: "decimal", level: 0, id: 1, prefix: "(", suffix: ")", start: 5 });
    const written = Rtf.write(model);
    expect(written).toContain("\\levelstartat5\\levelspace360\\levelindent0{\\*\\levelmarker (\\{decimal\\})}{\\leveltext\\leveltemplateid1\\'03(\\'00);}{\\levelnumbers\\'02;}");
    expect(written).toContain("{\\listtext\\tab (5)\\tab }");
    expect(written).toContain("{\\listtext\\tab (6)\\tab }two");
    expect(Rtf.parse(written)).toEqual(model);
    // The usual period after a number, and nothing round a bullet, are not said.
    const usual = JSON.parse(JSON.stringify(model));
    for (const p of usual.paragraphs)
        p.list = { marker: "decimal", level: 0, id: 1 };
    expect(Rtf.write(usual)).toContain("{\\*\\levelmarker \\{decimal\\}.}{\\leveltext\\leveltemplateid1\\'02\\'00.;}{\\levelnumbers\\'01;}");
    expect(Rtf.parse(Rtf.write(usual)).paragraphs[0].list).toEqual({ marker: "decimal", level: 0, id: 1 });
    // A bullet between brackets (Cocoa writes the same with \\uc0 before the character).
    for (const p of usual.paragraphs)
        p.list = { marker: "hyphen", level: 0, id: 1, prefix: "<", suffix: ">" };
    expect(Rtf.write(usual)).toContain("\\levelnfc23\\levelnfcn23");
    expect(Rtf.write(usual)).toContain("{\\*\\levelmarker <\\{hyphen\\}>}{\\leveltext\\leveltemplateid1\\'03<\\u8259?>;}{\\levelnumbers;}");
    expect(Rtf.parse(Rtf.write(usual)).paragraphs[0].list).toEqual({ marker: "hyphen", level: 0, id: 1, prefix: "<", suffix: ">" });
    // Under an item, with that item's marker first.
    const nested = JSON.parse(JSON.stringify(model));
    nested.paragraphs[0].list = { marker: "upper-alpha", level: 0, id: 1 };
    nested.paragraphs[1].list = { marker: "decimal", level: 1, id: 1, prepend: true };
    const out = Rtf.write(nested);
    expect(out).toContain("{\\*\\levelmarker \\{decimal\\}.}\\levelprepend{\\leveltext");
    expect(out).toContain("{\\listtext\\tab A.\\tab }");
    expect(out).toContain("{\\listtext\\tab A.1.\\tab }two");
    expect(Rtf.parse(out).paragraphs.map((p: any) => p.list)).toEqual(nested.paragraphs.map((p: any) => p.list));
    expect(Rtf.itemText({ marker: "lower-roman", prefix: "[", suffix: "]" }, 4)).toBe("[iv]");
    expect(Rtf.itemText({ marker: "check" }, 2)).toBe("✓");
    expect(Rtf.numbered("check")).toBe(false);
});

test("a document's paper, as Cocoa keeps it: none for US Letter, on its side when wider than tall", () => {
    const head = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2822\n{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;}\n";
    const a4 = Rtf.parse(head + "\\paperw11900\\paperh16840\\margl1440\\margr1440\\vieww9000\\viewh8400\\viewkind1\n\\f0\\fs24 Hello}");
    expect(a4.paper).toEqual({ width: 595, height: 842 });
    expect(Rtf.write(a4)).toContain("\\paperw11900\\paperh16840\\margl1440\\margr1440\\vieww9000\\viewh8400\\viewkind1");
    // (Cocoa reads \landscape as nothing: the paper is as wide as it says.)
    const wide = Rtf.parse(head + "\\paperw16840\\paperh11900\\landscape\\margl1440\\margr1440\n\\f0\\fs24 Hello}");
    expect(wide.paper).toEqual({ width: 842, height: 595 });
    expect(Rtf.write(wide)).toContain("\\paperw16840\\paperh11900\\margl1440");
    // No paper named: US Letter, and none written for it.
    const letter = Rtf.parse(head + "\\margl1440\\margr1440\n\\f0\\fs24 Hello}");
    expect(letter.paper).toBeUndefined();
    expect(Rtf.write(letter)).not.toContain("\\paperw");
    expect(Rtf.write(Object.assign({}, letter, { paper: { width: 612, height: 792 } }))).not.toContain("\\paperw");
    expect(Rtf.write(Object.assign({}, letter, { paper: { width: 420, height: 595 } }))).toContain("\\paperw8400\\paperh11900\\margl1440");
    expect(Rtf.parse(Rtf.write(Object.assign({}, letter, { paper: { width: 420, height: 595 } }))).paper).toEqual({ width: 420, height: 595 });
});

test("UTF-8 ansicpg65001 byte sequences, direct scalar \\uN, and bidi/zero-width symbols decode cleanly", () => {
    // Café + 서울 + 😀 in UTF-8 hex escapes, plus direct scalar \u128640? and \zwj/\zwnj/\lrm/\rlm
    const src = "{\\rtf1\\ansi\\ansicpg65001{\\fonttbl\\f0 Helvetica;}\\f0\\fs24 Caf\\'c3\\'a9 \\'ec\\'84\\'9c\\'ec\\'9a\\'b8 \\'f0\\'9f\\'98\\'80 \\u128640? a\\zwj b\\zwnj c\\lrm d\\rlm}";
    const parsed = Rtf.parse(src);
    expect(parsed.paragraphs[0].runs.map((r: any) => r.text).join("")).toBe("Café 서울 😀 🚀 a\u200db\u200cc\u200ed\u200f");

    // Traversal attachment names (.. or backslash) are rejected in NeXTGraphic
    const badGraphic = "{\\rtf1\\ansi{\\fonttbl\\f0 Helvetica;}\\f0\\fs24 {{\\NeXTGraphic ..\\\\secret.png \\width100\\height100} }ok}";
    const parsedBad = Rtf.parse(badGraphic);
    expect(parsedBad.paragraphs[0].runs.some((r: any) => r.attachment)).toBe(false);
});

test("prototype-key RTF control words and highlight schemes never leak Object.prototype", () => {
    const parsed = Rtf.parse("{\\rtf1\\ansi{\\info{\\constructor bad}{\\toString evil}}\\f0\\fs24 \\constructor \\toString ok}");
    expect(parsed.paragraphs[0].runs.map((r: any) => r.text).join("")).toBe("ok");
    expect(parsed.info).toBeUndefined();
    const hl = Rtf.highlightColors("constructor", false, "#007aff");
    expect(hl).toEqual({ ink: "#007aff", fill: "#e2ecff" });
    expect(Rtf.linkOf('HYPERLINK "javascript:alert(1)"')).toBe("");
    expect(Rtf.linkOf('HYPERLINK "vbscript:x"')).toBe("");
    expect(Rtf.linkOf('HYPERLINK "data:text/html,hi"')).toBe("");
    expect(Rtf.linkOf('HYPERLINK "https://example.com"')).toBe("https://example.com");
});
