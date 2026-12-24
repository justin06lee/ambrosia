import { expect, test } from "bun:test";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { fileURLToPath } from "node:url";
// @ts-ignore: plain modules, shared with the QML
import * as Docx from "./qml/docx.mjs";
// @ts-ignore
import * as Rtf from "./qml/rtf.mjs";

// A .docx unzipped (samples/docx/NAME): its XML parts, each under its path
// in the zip, as the app's C++ side hands them over. `word` is made by
// samples/docx/make-word.py in the shapes Word's own files have (styles
// and a theme, a numbering part, links of all three kinds, a table with
// merged cells, a picture); the cocoa ones are Cocoa's own (textutil,
// macOS 27).
function sample(name: string) {
    const parts: Record<string, string> = {};
    const walk = (folder: string, under: string) => {
        for (const entry of readdirSync(folder)) {
            const path = folder + "/" + entry;
            if (statSync(path).isDirectory())
                walk(path, under + entry + "/");
            else if (/\.(xml|rels)$/.test(entry))
                parts[under + entry] = readFileSync(path, "utf8");
        }
    };
    walk(fileURLToPath(new URL(`./samples/docx/${name}`, import.meta.url)), "");
    return parts;
}
const text = (paragraph: any) => paragraph.runs.map((run: any) => run.text).join("");
const rtf = (name: string) => Rtf.parse(readFileSync(new URL(`./samples/${name}.rtf`, import.meta.url), "latin1"));

test("XML: elements, attributes, text, what stands for a character", () => {
    const root = Docx.xml(`<?xml version="1.0"?><!-- a note --><a:top xmlns:a="urn:x" one="1" two='t&amp;"w"'><b>x &lt; y &#233;&#x1F600;</b><c d="a > b"/><![CDATA[<raw>]]></a:top>`);
    expect(root.c).toHaveLength(1);
    const top = root.c[0];
    expect(top.n).toBe("a:top");
    expect(top.a).toEqual({ "xmlns:a": "urn:x", one: "1", two: "t&\"w\"" });
    expect(top.c.map((c: any) => c.n)).toEqual(["b", "c"]);
    expect(top.c[0].t).toBe("x < y é😀");
    expect(top.c[1].a.d).toBe("a > b");
    expect(top.t).toBe("<raw>");
});

test("no Word document: null", () => {
    expect(Docx.parse({})).toBeNull();
    expect(Docx.parse({ "content.xml": "<office:document-content/>" })).toBeNull();
});

test("a Word document's styles: headings, a title, a style based on another, the document's defaults", () => {
    const model = Docx.parse(sample("word"));
    expect(model.view).toBeNull();
    const by = (words: string) => model.paragraphs.find((p: any) => text(p).startsWith(words));
    // The defaults: the theme's minor font, 11 points, 8 after, lines 1.08.
    expect(by("Centered")).toMatchObject({ align: "center", before: 0, after: 8, spacing: 1.08, left: 0, first: 0 });
    expect(by("Centered").runs[0]).toMatchObject({ family: "Calibri", size: 11, bold: false, color: "" });
    expect(by("The Title")).toMatchObject({ align: "center", after: 0, spacing: 1 });
    expect(by("The Title").runs[0]).toMatchObject({ family: "Calibri Light", size: 28 });
    expect(by("First heading")).toMatchObject({ before: 12, after: 0, spacing: 1.08 });
    expect(by("First heading").runs[0]).toMatchObject({ family: "Calibri Light", size: 16, color: "#2f5496", bold: false });
    // Heading 2 is based on Heading 1.
    expect(by("Second heading")).toMatchObject({ before: 2, after: 0 });
    expect(by("Second heading").runs[0]).toMatchObject({ family: "Calibri Light", size: 13, color: "#2f5496", bold: true });
    expect(by("A quote")).toMatchObject({ align: "justify", left: 43.2, right: 43.2, first: 14.4, before: 10, after: 8, spacing: 1.5 });
    expect(by("A quote").runs[0]).toMatchObject({ family: "Georgia", italic: true, color: "#404040" });
    expect(by("Right").align).toBe("right");
    expect(by("Justified").align).toBe("justify");
    expect(by("Hanging")).toMatchObject({ left: 72, first: -36, before: 6, after: 12, spacing: 2 });
    expect(by("One\t")).toMatchObject({ tabs: [144, 288] });
    expect(text(by("One\t"))).toBe("One\tTwo\tThree");
});

test("a Word document's runs: what each says itself, character styles, what is left out", () => {
    const model = Docx.parse(sample("word"));
    const plain = model.paragraphs.find((p: any) => text(p).startsWith("Plain, "));
    const run = (word: string) => plain.runs.find((r: any) => r.text === word);
    expect(text(plain)).toBe("Plain, bold, italic, underlined, struck, red, marked, shaded, x2 and H2O, big Arial.");
    expect(run("bold")).toMatchObject({ bold: true, italic: false, family: "Calibri", size: 11 });
    expect(run("italic")).toMatchObject({ bold: false, italic: true });
    expect(run("underlined")).toMatchObject({ underline: true, strike: false });
    expect(run("struck")).toMatchObject({ underline: false, strike: true });
    expect(run("red")).toMatchObject({ color: "#ff0000", background: "" });
    expect(run("marked")).toMatchObject({ color: "", background: "#ffff00" });
    expect(run("shaded")).toMatchObject({ background: "#c5e0b3" });
    expect(plain.runs.filter((r: any) => r.script === "super").map((r: any) => r.text)).toEqual(["2"]);
    expect(plain.runs.filter((r: any) => r.script === "sub").map((r: any) => r.text)).toEqual(["2"]);
    expect(run("big Arial")).toMatchObject({ family: "Arial", size: 18 });
    // Runs that look alike are one (", " between them is its own).
    expect(plain.runs).toHaveLength(21);

    const styled = model.paragraphs.find((p: any) => text(p).startsWith("Strong"));
    expect(styled.runs[0]).toMatchObject({ text: "Strong", bold: true, italic: false });
    // Emphasis is based on Strong and takes its bold back.
    expect(styled.runs[2]).toMatchObject({ text: "emphasis", bold: false, italic: true, color: "#c00000" });
    // A line's end, a symbol by its font's code, inserted text kept and
    // deleted text gone, a hyphen that doesn't break.
    expect(styled.runs[3].text).toBe(" by character styles; a break\u2028inside; “quotes” — dash; café 日本語; ☺ inserted\u2011end");

    // A page's end is a paragraph's; an empty paragraph has its mark's look.
    const texts = model.paragraphs.map(text);
    const at = texts.indexOf("Before the page break.");
    expect(texts.slice(at)).toEqual(["Before the page break.", "After it.", "", "Last, in the default look."]);
    expect(model.paragraphs[at + 2].runs).toEqual([{ text: "", family: "Calibri", size: 14, bold: true, italic: false, underline: false,
                                                     strike: false, color: "", background: "", script: "" }]);
});

test("a Word document's links: the hyperlink element and both kinds of field, without Word's link style", () => {
    const model = Docx.parse(sample("word"));
    const see = model.paragraphs.find((p: any) => text(p).startsWith("See "));
    expect(text(see)).toBe("See the site, mail or the other.");
    expect(see.runs.map((r: any) => r.link ?? "")).toEqual(["", "https://example.com/a%20b?q=1&r=2", "", "mailto:a@example.com", "", "https://example.org/x", ""]);
    // The link's blue and underline are the reader's to draw.
    expect(see.runs[1]).toMatchObject({ text: "the site", color: "", underline: false });
    expect(see.runs[0].link).toBeUndefined();
    expect(Docx.linkOf(' HYPERLINK "https://a.example/b c" \\o "tip" ')).toBe("https://a.example/b c");
    expect(Docx.linkOf(" HYPERLINK https://a.example ")).toBe("https://a.example");
    expect(Docx.linkOf(' HYPERLINK \\l "place" ')).toBe("");
    expect(Docx.linkOf(" PAGE ")).toBe("");
});

test("a Word document's lists: markers from the numbering part, a list by its number", () => {
    const model = Docx.parse(sample("word"));
    const items = model.paragraphs.filter((p: any) => p.list);
    expect(items.map((p: any) => [text(p), p.list.marker, p.list.level, p.list.id])).toEqual([
        ["Bullet one", "disc", 0, 1], ["Bullet two", "disc", 0, 1], ["Nested", "circle", 1, 1], ["Deeper", "square", 2, 1], ["Bullet three", "disc", 0, 1],
        ["Number one", "decimal", 0, 2], ["Letter a", "lower-alpha", 1, 2], ["Roman i", "lower-roman", 2, 2], ["Number two", "decimal", 0, 2],
        ["Again one", "decimal", 0, 3], ["Again two", "decimal", 0, 3],
    ]);
    // The list sets its items' indents itself.
    expect(items[0]).toMatchObject({ left: 0, first: 0, tabs: [] });
});

test("a Word document's table: cells' places, merging, widths, borders, fills, and its style's paragraphs", () => {
    const model = Docx.parse(sample("word"));
    const cells = model.paragraphs.filter((p: any) => p.cell);
    expect(cells.map((p: any) => [text(p), p.cell.row, p.cell.column, p.cell.rows, p.cell.columns])).toEqual([
        ["Head A", 0, 0, 1, 1], ["Head B", 0, 1, 1, 1], ["Head C", 0, 2, 1, 1],
        ["Wide across two", 1, 0, 1, 2], ["Tall", 1, 2, 2, 1],
        ["a1", 2, 0, 1, 1], ["second paragraph", 2, 0, 1, 1], ["b1", 2, 1, 1, 1],
    ]);
    expect(new Set(cells.map((p: any) => p.cell.table))).toEqual(new Set([1]));
    // Its text's width: the cell's less Cocoa's padding and the border.
    expect(cells[0].cell).toMatchObject({ width: 3116 / 20 - 10 - 0.5, border: 0.5, borderColor: "#000000", fill: "#d9e2f3", valign: "top" });
    expect(cells[1].align).toBe("center");
    expect(cells[4].cell).toMatchObject({ valign: "middle", fill: "" });
    expect(cells[7].cell).toMatchObject({ border: 1.5, borderColor: "#ff0000", valign: "bottom" });
    // The table's style (Table Grid) sets its paragraphs close.
    expect(cells[0]).toMatchObject({ after: 0, spacing: 1 });
    expect(cells[0].runs[0]).toMatchObject({ bold: true, family: "Calibri" });
    // After it, body text again, and the picture by its file's name.
    const after = model.paragraphs.find((p: any) => text(p).startsWith("After the table"));
    expect(after.cell).toBeUndefined();
    expect(after.runs[1]).toMatchObject({ text: "\ufffc", attachment: "image1.png", width: 72, height: 36 });
});

test("a table in a cell comes as lines; a cell with no width shares; a row set in from the left", () => {
    const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
    const p = (words: string) => `<w:p><w:r><w:t>${words}</w:t></w:r></w:p>`;
    const inner = `<w:tbl><w:tr><w:tc>${p("i1")}</w:tc><w:tc>${p("i2")}${p("more")}</w:tc></w:tr><w:tr><w:tc>${p("i3")}</w:tc></w:tr></w:tbl>`;
    const model = Docx.parse({ "word/document.xml": `<w:document ${w}><w:body><w:tbl><w:tblGrid><w:gridCol w:w="2000"/><w:gridCol w:w="3000"/></w:tblGrid>`
        + `<w:tr><w:tc><w:tcPr><w:tcW w:w="0" w:type="auto"/></w:tcPr>${p("outer")}${inner}</w:tc><w:tc>${p("beside")}</w:tc></w:tr>`
        + `<w:tr><w:trPr><w:gridBefore w:val="1"/></w:trPr><w:tc/></w:tr></w:tbl>${p("end")}</w:body></w:document>` });
    expect(model.paragraphs.map((q: any) => [text(q), q.cell?.row, q.cell?.column, q.cell?.width])).toEqual([
        ["outer", 0, 0, 0], ["i1\ti2 more", 0, 0, 0], ["i3", 0, 0, 0], ["beside", 0, 1, 140], ["", 1, 1, 140], ["end", undefined, undefined, undefined],
    ]);
    // Nothing said anywhere: Word's own defaults, no border.
    expect(model.paragraphs[0].runs[0]).toMatchObject({ family: "Times New Roman", size: 10 });
    expect(model.paragraphs[0].cell.border).toBe(0);
});

const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
const para = (words: string) => `<w:p><w:r><w:t>${words}</w:t></w:r></w:p>`;
const doc = (body: string, more: Record<string, string> = {}) => Docx.parse(Object.assign({ "word/document.xml": `<w:document ${w}><w:body>${body}</w:body></w:document>` }, more));

test("namespaces by any prefix, or none: read as if they were the usual ones", () => {
    const other = Docx.parse({ "word/document.xml": '<ns0:document xmlns:ns0="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><ns0:body><ns0:p><ns0:pPr><ns0:jc ns0:val="center"/></ns0:pPr><ns0:r><ns0:rPr><ns0:b/></ns0:rPr><ns0:t>ref</ns0:t></ns0:r></ns0:p></ns0:body></ns0:document>' });
    expect(other.paragraphs).toHaveLength(1);
    expect(other.paragraphs[0]).toMatchObject({ align: "center" });
    expect(other.paragraphs[0].runs[0]).toMatchObject({ text: "ref", bold: true });
    // The standard's strict form, as the default namespace; a prefix used
    // for another namespace further in goes back to its own after it.
    const strict = Docx.parse({ "word/document.xml": '<document xmlns="http://purl.oclc.org/ooxml/wordprocessingml/main" xmlns:x="http://purl.oclc.org/ooxml/wordprocessingml/main"><body><p><r><t>one</t></r><r><other xmlns="urn:else"><t>not ours</t></other></r><r><x:t>two</x:t></r></p></body></document>' });
    expect(strict.paragraphs.map(text)).toEqual(["onetwo"]);
    const tree = Docx.xml('<a xmlns="urn:schemas-microsoft-com:vml" xmlns:q="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><b q:id="rId1" plain="x"/></a>');
    expect(tree.c[0].n).toBe("v:a");
    expect(tree.c[0].c[0].n).toBe("v:b");
    expect(tree.c[0].c[0].a).toEqual({ "r:id": "rId1", plain: "x" });
});

test("a cell inside a content control; what a text box says, once; characters of symbol fonts", () => {
    const wrapped = doc(`<w:tbl><w:tr><w:tc>${para("a")}</w:tc><w:sdt><w:sdtPr><w:alias w:val="Kind"/></w:sdtPr><w:sdtContent><w:tc>${para("b")}</w:tc></w:sdtContent></w:sdt></w:tr></w:tbl>`);
    expect(wrapped.paragraphs.map((p: any) => [text(p), p.cell.column])).toEqual([["a", 0], ["b", 1]]);

    const box = (words: string) => `<w:txbxContent>${para(words)}</w:txbxContent>`;
    const boxed = doc(`<w:p><w:r><w:t>Before</w:t></w:r><w:r><mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"><mc:Choice Requires="wps"><w:drawing><wps:txbx xmlns:wps="urn:wps">${box("In the box")}</wps:txbx></w:drawing></mc:Choice><mc:Fallback><w:pict><v:textbox xmlns:v="urn:schemas-microsoft-com:vml">${box("In the box")}</v:textbox></w:pict></mc:Fallback></mc:AlternateContent></w:r><w:r><w:t> and after</w:t></w:r></w:p>${para("Next")}`);
    expect(boxed.paragraphs.map(text)).toEqual(["Before and after", "In the box", "Next"]);

    const sym = (font: string, code: string) => `<w:r><w:sym w:font="${font}" w:char="${code}"/></w:r>`;
    const symbols = doc(`<w:p>${sym("Symbol", "F061")}${sym("Symbol", "0044")}${sym("Symbol", "F0DE")}${sym("Wingdings", "F0FC")}${sym("Wingdings", "F021")}${sym("Arial", "00E9")}`
        + `<w:r><w:rPr><w:rFonts w:ascii="Symbol" w:hAnsi="Symbol"/></w:rPr><w:t>${String.fromCharCode(0xf062, 0xf0b3)}x</w:t></w:r></w:p>`);
    // (What this has no like for is left out, not shown as another letter.)
    expect(text(symbols.paragraphs[0])).toBe("αΔ⇒✓éβ≥x");
});

test("a numbered list's first number: a list of its own that goes on from another's count", () => {
    const item = (words: string, id: number) => `<w:p><w:pPr><w:numPr><w:ilvl w:val="0"/><w:numId w:val="${id}"/></w:numPr></w:pPr><w:r><w:t>${words}</w:t></w:r></w:p>`;
    const level = '<w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:lvlText w:val="%1."/></w:lvl>';
    const numbering = `<w:numbering ${w}><w:abstractNum w:abstractNumId="0">${level}</w:abstractNum><w:abstractNum w:abstractNumId="1"><w:lvl w:ilvl="0"><w:start w:val="4"/><w:numFmt w:val="upperRoman"/><w:lvlText w:val="%1."/></w:lvl></w:abstractNum>`
        + '<w:num w:numId="1"><w:abstractNumId w:val="0"/></w:num><w:num w:numId="2"><w:abstractNumId w:val="0"/><w:lvlOverride w:ilvl="0"><w:startOverride w:val="3"/></w:lvlOverride></w:num><w:num w:numId="3"><w:abstractNumId w:val="1"/></w:num></w:numbering>';
    const model = doc(item("one", 1) + para("between") + item("three", 2) + item("four", 2) + item("IV", 3), { "word/numbering.xml": numbering });
    expect(model.paragraphs.filter((p: any) => p.list).map((p: any) => p.list)).toEqual([
        { marker: "decimal", level: 0, id: 1 }, { marker: "decimal", level: 0, id: 2, start: 3 }, { marker: "decimal", level: 0, id: 2, start: 3 },
        { marker: "upper-roman", level: 0, id: 3, start: 4 },
    ]);
    const written = Docx.write(model);
    expect(written.parts["word/numbering.xml"]).toContain('<w:abstractNum w:abstractNumId="1"><w:multiLevelType w:val="hybridMultilevel"/><w:lvl w:ilvl="0"><w:start w:val="3"/>');
    expect(Docx.parse(written.parts).paragraphs.map((p: any) => p.list?.start)).toEqual([undefined, undefined, 3, 3, 4]);
    // RTF says it as the level's \levelstartat, and the items' own numbers.
    const rtfText = Rtf.write(model);
    expect(rtfText).toContain("levelstartat3");
    expect(rtfText).toContain("{\\listtext\\tab 4.\\tab }four");
    expect(Rtf.parse(rtfText).paragraphs.map((p: any) => p.list?.start)).toEqual([undefined, undefined, 3, 3, 4]);
});

test("a table's lines: a cell's four sides, each its own where they aren't alike", () => {
    const edge = (side: string) => `<w:${side} w:val="single" w:sz="8" w:color="00FF00"/>`;
    const cell = (edges: string, words: string) => `<w:tc><w:tcPr><w:tcBorders>${edges}</w:tcBorders></w:tcPr>${para(words)}</w:tc>`;
    const model = doc(`<w:tbl><w:tr>${cell(edge("top") + edge("bottom"), "ruled")}${cell(edge("top") + edge("start") + edge("bottom") + edge("end"), "boxed")}</w:tr></w:tbl>`
        + `<w:tbl><w:tblPr><w:tblBorders>${edge("top")}${edge("left")}${edge("bottom")}${edge("right")}</w:tblBorders></w:tblPr><w:tr><w:tc>${para("alone")}</w:tc></w:tr><w:tr><w:tc>${para("under")}</w:tc></w:tr></w:tbl>`);
    const green = { w: 1, color: "#00ff00" }, none = { w: 0, color: "#000000" };
    expect(model.paragraphs.map((p: any) => [text(p), p.cell.table, p.cell.border, p.cell.borderColor, p.cell.edges])).toEqual([
        ["ruled", 1, 1, "#00ff00", [green, none, green, none]], ["boxed", 1, 1, "#00ff00", undefined],
        // A box round the table and no lines inside: each cell has the
        // table's outer lines where it is at the table's edge.
        ["alone", 2, 1, "#00ff00", [green, green, none, green]], ["under", 2, 1, "#00ff00", [none, green, green, green]],
    ]);
    // Written, each side is said; and read back they are the same, in a
    // Word document and in RTF.
    const written = Docx.write(model);
    expect(written.parts["word/document.xml"]).toContain('<w:tcBorders><w:top w:val="single" w:sz="8" w:space="0" w:color="00FF00"/><w:left w:val="nil"/><w:bottom w:val="single" w:sz="8" w:space="0" w:color="00FF00"/><w:right w:val="nil"/></w:tcBorders>');
    const edges = (m: any) => m.paragraphs.filter((p: any) => p.cell).map((p: any) => p.cell.edges);
    expect(edges(Docx.parse(written.parts))).toEqual(edges(model));
    expect(edges(Rtf.parse(Rtf.write(model)))).toEqual(edges(model));
});

test("paragraphs of one style that leave out the space between them (Word's list paragraphs)", () => {
    const model = Docx.parse(sample("word"));
    const by = (words: string) => model.paragraphs.find((p: any) => text(p).startsWith(words));
    expect([by("Bullet one").after, by("Bullet two").after, by("Nested").after, by("Number one").after]).toEqual([0, 0, 0, 0]);
    // The last of them keeps its space before what follows in another style.
    expect([by("Number two").after, by("Between the lists").after, by("Again one").after, by("Again two").after]).toEqual([8, 8, 0, 8]);
    for (const paragraph of model.paragraphs) {
        expect("style" in paragraph).toBe(false);
        expect("tight" in paragraph).toBe(false);
    }
});

test("footnotes and endnotes: the mark raised where it stands, the notes at the document's end", () => {
    const W = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
    const note = (kind: string, id: number, words: string, type?: string) => `<w:${kind} w:id="${id}"${type ? ` w:type="${type}"` : ""}><w:p><w:r><w:rPr><w:vertAlign w:val="superscript"/></w:rPr><w:${kind}Ref/></w:r><w:r><w:t xml:space="preserve"> ${words}</w:t></w:r></w:p></w:${kind}>`;
    const model = Docx.parse({
        "word/document.xml": `<w:document ${W}><w:body><w:p><w:r><w:t>One</w:t></w:r><w:r><w:rPr><w:vertAlign w:val="superscript"/></w:rPr><w:footnoteReference w:id="2"/></w:r><w:r><w:t xml:space="preserve"> and the end</w:t></w:r><w:r><w:endnoteReference w:id="1"/></w:r><w:r><w:t>.</w:t></w:r></w:p>`
            + `<w:p><w:r><w:t>Two</w:t></w:r><w:r><w:footnoteReference w:id="3"/></w:r></w:p></w:body></w:document>`,
        "word/footnotes.xml": `<w:footnotes ${W}>${note("footnote", 0, "", "separator")}${note("footnote", 2, "The first note.")}`
            + `<w:footnote w:id="3"><w:p><w:r><w:footnoteRef/></w:r><w:hyperlink r:id="rId1"><w:r><w:t>a link</w:t></w:r></w:hyperlink></w:p><w:p><w:r><w:t>More of it.</w:t></w:r></w:p></w:footnote></w:footnotes>`,
        "word/_rels/footnotes.xml.rels": `<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="https://example.com/note" TargetMode="External"/></Relationships>`,
        "word/endnotes.xml": `<w:endnotes ${W}>${note("endnote", 1, "At the end.")}</w:endnotes>`,
    });
    expect(model.paragraphs.map(text)).toEqual(["One1 and the endi.", "Two2", "1 The first note.", "i At the end.", "2 a link", "More of it."]);
    expect(model.paragraphs[0].runs.map((run: any) => [run.text, run.script])).toEqual([["One", ""], ["1", "super"], [" and the end", ""], ["i", "super"], [".", ""]]);
    expect(model.paragraphs[2].runs.map((run: any) => [run.text, run.script])).toEqual([["1", "super"], [" The first note.", ""]]);
    // A note's links are its own part's.
    expect(model.paragraphs[4].runs.map((run: any) => [run.text, run.link ?? ""])).toEqual([["2", ""], [" ", ""], ["a link", "https://example.com/note"]]);
});

test("Cocoa's own .docx: every run says its look", () => {
    const model = Docx.parse(sample("cocoa-links"));
    expect(model.paragraphs.map(text)).toEqual(["See the site and mail me.", "Plain end"]);
    expect(model.paragraphs[0]).toMatchObject({ after: 12, spacing: 1 });
    // (Cocoa writes a link as blue, underlined words: its address is gone.)
    expect(model.paragraphs[0].runs[1]).toMatchObject({ text: "the site", family: "Times", size: 12, underline: true, color: "#0000e9" });
    expect(model.paragraphs[0].runs[3]).toMatchObject({ text: "mail", bold: true });
    expect(Docx.parse(sample("cocoa-table")).paragraphs.length).toBeGreaterThan(3);
});

// What a model is after it was written and read back: itself, but for
// what a .docx doesn't keep.
function again(model: any) {
    const written = Docx.write(model);
    for (const path in written.parts) {
        // Each part is one whole element (nothing left open or over).
        const root = Docx.xml(written.parts[path]);
        expect(root.c).toHaveLength(1);
        expect(written.parts[path].replace(/<\?xml[^>]*\?>\s*/, "").replace(/<[^>]*\/>/g, "").match(/<[^\/!][^>]*>/g)?.length ?? 0)
            .toBe(written.parts[path].match(/<\/[^>]*>/g)?.length ?? 0);
    }
    return { written, model: Docx.parse(written.parts) };
}

test("written and read back: the Word sample is the same document", () => {
    const model = Docx.parse(sample("word"));
    const { written, model: back } = again(model);
    expect(back.paragraphs.length).toBe(model.paragraphs.length);
    back.paragraphs.forEach((paragraph: any, i: number) => {
        const was = JSON.parse(JSON.stringify(model.paragraphs[i]));
        // (A list's number is its place among the lists written.)
        if (was.list)
            was.list.id = paragraph.list.id;
        if (was.cell)
            was.cell.width = Math.round(was.cell.width * 20) / 20;
        expect(paragraph).toEqual(was);
    });
    expect(written.media).toEqual([{ name: "image1.png", path: "word/media/image1.png" }]);
    expect(written.parts["[Content_Types].xml"]).toContain('<Default Extension="png" ContentType="image/png"/>');
    const rels = written.parts["word/_rels/document.xml.rels"];
    expect(rels).toContain('Target="https://example.com/a%20b?q=1&amp;r=2" TargetMode="External"');
    expect(rels).toContain('relationships/image" Target="media/image1.png"');
    expect(rels).toContain('relationships/numbering" Target="numbering.xml"');
    // A link is Word's own element, in Word's link style.
    expect(written.parts["word/document.xml"]).toMatch(/<w:hyperlink r:id="rId\d+" w:history="1"><w:r><w:rPr><w:rStyle w:val="Hyperlink"\/>/);
    expect(written.parts["word/numbering.xml"].match(/<w:abstractNum /g)).toHaveLength(3);
    expect(written.parts["word/numbering.xml"]).toContain('<w:lvl w:ilvl="1"><w:start w:val="1"/><w:numFmt w:val="lowerLetter"/><w:lvlText w:val="%2."/>');
});

test("written and read back: Cocoa's RTF samples keep their text, looks, links, lists and tables", () => {
    for (const name of ["cocoa-plain", "cocoa-styles", "cocoa-scripts", "cocoa-links", "cocoa-table", "cocoa-table-styled", "cocoa-table-merged", "cocoa-table-spans"]) {
        const model = rtf(name);
        const { model: back } = again(model);
        expect(back.paragraphs.map(text)).toEqual(model.paragraphs.map(text));
        back.paragraphs.forEach((paragraph: any, i: number) => {
            const was = JSON.parse(JSON.stringify(model.paragraphs[i]));
            if (was.list)
                was.list.id = paragraph.list.id;
            if (was.cell) {
                // (A .docx has no baseline for a cell, and sizes in halves.)
                was.cell.valign = was.cell.valign === "baseline" ? "top" : was.cell.valign;
                was.cell.width = Math.round(was.cell.width * 20) / 20;
            }
            for (const run of was.runs)
                run.size = Math.round(run.size * 2) / 2;
            expect(paragraph).toEqual(was);
        });
    }
});

test("written: an attachment that is no picture is left out, and said to be held", () => {
    const run = { text: "\ufffc", family: "Helvetica", size: 12, bold: false, italic: false, underline: false, strike: false, color: "", background: "", script: "" };
    const paragraph = (runs: any[]) => ({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs });
    const model = { view: null, paragraphs: [paragraph([Object.assign({}, run, { text: "a" }), Object.assign({}, run, { attachment: "Notes.pdf", width: 32, height: 32 }),
                                                        Object.assign({}, run, { attachment: "Wide Photo.JPG", width: 936, height: 468 }), Object.assign({}, run, { text: "b & <c>" })])] };
    expect(Docx.holdsFiles(model)).toBe(true);
    expect(Docx.isPicture("x.PNG")).toBe(true);
    expect(Docx.isPicture("x.pdf")).toBe(false);
    const { written, model: back } = again(model);
    expect(written.media).toEqual([{ name: "Wide Photo.JPG", path: "word/media/image1.jpg" }]);
    expect(back.paragraphs[0].runs.map((r: any) => r.text)).toEqual(["a", "\ufffc", "b & <c>"]);
    // Wider than the page: as wide as its text, the same shape.
    expect(back.paragraphs[0].runs[1]).toMatchObject({ attachment: "image1.jpg", width: 468, height: 234 });
    expect(Docx.holdsFiles(back)).toBe(false);
});

test("a document's properties: docProps read and written as Cocoa has them (no place for a copyright)", () => {
    const model = rtf("cocoa-properties");
    const written = Docx.write(model);
    expect(written.parts["docProps/core.xml"]).toContain("<dc:title>A Title &amp; &lt;more&gt;</dc:title><dc:subject>The subject; with \\ marks</dc:subject>"
        + "<dc:creator>Ada Author</dc:creator><cp:keywords>first, second word, third, comma</cp:keywords><dc:description>A commentof two lines.</dc:description>");
    expect(written.parts["docProps/app.xml"]).toContain("<Company>Org {Ltd}</Company>");
    const info = Object.assign({}, model.info);
    delete info.copyright;
    expect(Docx.parse(written.parts).info).toEqual(info);
    expect(Docx.parse(Docx.write(rtf("cocoa-plain")).parts).info).toBeUndefined();
});

// Round 140: what Format ▸ Text ▸ Spacing… and Format ▸ List… set, and a
// highlighter's, through this format.
const round140 = () => {
    const doc = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2822\n{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;}\n{\\colortbl;\\red255\\green255\\blue255;}\n"
        + "{\\*\\listtable{\\list\\listtemplateid1\\listhybrid{\\listlevel\\levelnfc0\\levelnfcn0\\leveljc0\\leveljcn0\\levelfollow0\\levelstartat5\\levelspace360\\levelindent0{\\*\\levelmarker (\\{decimal\\})}{\\leveltext\\leveltemplateid1\\'03(\\'00);}{\\levelnumbers\\'02;}\\fi-360\\li720\\lin720 }"
        + "{\\listlevel\\levelnfc4\\levelnfcn4\\leveljc0\\leveljcn0\\levelfollow0\\levelstartat1\\levelspace360\\levelindent0{\\*\\levelmarker \\{lower-alpha\\})}\\levelprepend{\\leveltext\\leveltemplateid2\\'02\\'01);}{\\levelnumbers\\'01;}\\fi-360\\li1440\\lin1440 }{\\listname ;}\\listid1}}\n"
        + "{\\*\\listoverridetable{\\listoverride\\listid1\\listoverridecount0\\ls1}}\n"
        + "\\pard\\sl-400\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 Exactly \\AppleHighlight-1 \\AppleHilightClrSch-2 pink\\AppleHighlight0 \\AppleHilightClrSch0 \\\n"
        + "\\pard\\sl400\\pardirnatural\\partightenfactor0\n\\cf0 At least\\\n"
        + "\\pard\\slleading80\\pardirnatural\\partightenfactor0\n\\cf0 Apart\\\n"
        + "\\pard\\pardirnatural\\partightenfactor0\n\\ls1\\ilvl0\\cf0 {\\listtext\t(5)\t}one\\\n"
        + "\\ls1\\ilvl1{\\listtext\t(5)a)\t}two}";
    return Rtf.parse(doc);
};

test("round 140 in a Word document: a line's height exactly or at least, what is round a list's number, a highlight as colors", () => {
    const model = round140();
    const { written, model: back } = again(model);
    const text = written.parts["word/document.xml"], numbering = written.parts["word/numbering.xml"];
    expect(text).toContain('w:line="400" w:lineRule="exact"');
    expect(text).toContain('w:line="400" w:lineRule="atLeast"');
    expect(numbering).toContain('<w:start w:val="5"/><w:numFmt w:val="decimal"/><w:lvlText w:val="(%1)"/>');
    expect(numbering).toContain('<w:numFmt w:val="lowerLetter"/><w:lvlText w:val="(%1)%2)"/>');
    const [exact, least, apart, one, two] = back.paragraphs;
    expect([exact.lineMin, exact.lineMax, least.lineMin, least.lineMax]).toEqual([20, 20, 20, undefined]);
    // (Word has no room between lines beside a line's height: left out.)
    expect(apart.leading).toBeUndefined();
    expect(one.list).toMatchObject({ marker: "decimal", level: 0, prefix: "(", suffix: ")", start: 5 });
    expect(two.list).toMatchObject({ marker: "lower-alpha", level: 1, suffix: ")", prepend: true });
    expect(two.list.prefix).toBeUndefined();
    const pink = exact.runs.find((r: any) => r.text === "pink");
    expect(pink).toMatchObject({ color: "#ff2d55", background: "#ffe3e8" });
    expect(pink.highlight).toBeUndefined();
});

test("a document's paper in a Word file: its size, on its side when wider than tall", () => {
    const model = Rtf.parse("{\\rtf1\\ansi{\\fonttbl\\f0\\fswiss Helvetica;}\\paperw16840\\paperh11900\\margl1440\\margr1440\n\\f0\\fs24 Hello}");
    const written = Docx.write(model);
    expect(written.parts["word/document.xml"]).toContain('<w:pgSz w:w="16840" w:h="11900" w:orient="landscape"/>');
    expect(Docx.parse(written.parts).paper).toEqual({ width: 842, height: 595 });
    const plain = Docx.write(Object.assign({}, model, { paper: undefined }));
    expect(plain.parts["word/document.xml"]).toContain('<w:pgSz w:w="12240" w:h="15840"/>');
    expect(Docx.parse(plain.parts).paper).toEqual({ width: 612, height: 792 });
});

test("DOCX w:caps uppercase runs, physical indent units (in/cm/mm/pc), and 3-digit/#hex colors parse cleanly", () => {
    const doc = `<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>
  <w:p>
    <w:pPr><w:ind w:left="0.5in" w:right="2.54cm"/></w:pPr>
    <w:r><w:rPr><w:caps/><w:color w:val="#f0a"/></w:rPr><w:t>Heading One</w:t></w:r>
  </w:p>
</w:body></w:document>`;
    const parsed = Docx.parse({ "word/document.xml": doc });
    expect(parsed.paragraphs[0].left).toBeCloseTo(36, 4);
    expect(parsed.paragraphs[0].right).toBeCloseTo(72, 4);
    expect(parsed.paragraphs[0].runs[0].text).toBe("HEADING ONE");
    expect(parsed.paragraphs[0].runs[0].color).toBe("#ff00aa");
});

test("XML reader guards prototype entity/namespace keys, null source, and deep find()", async () => {
    // @ts-ignore
    const Xml = await import("./qml/xml.mjs");
    const root = Xml.xml(`<a xmlns:x="constructor" __proto__="bad">&constructor; &toString;</a>`, {});
    expect(root.c[0].t).toBe("&constructor; &toString;");
    expect(Object.prototype.hasOwnProperty.call(root.c[0].a, "__proto__")).toBe(false);
    expect(Xml.xml(null as any).c).toEqual([]);
    expect(Xml.find(undefined, "x")).toBeUndefined();
    expect(Xml.escaped(null as any)).toBe("");

    // Prototype style/highlight/alignment names and invalid <w:sym> code points do not crash Docx.parse
    const tricky = `<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>
  <w:p>
    <w:pPr><w:pStyle w:val="constructor"/><w:jc w:val="toString"/></w:pPr>
    <w:r><w:rPr><w:highlight w:val="constructor"/></w:rPr><w:sym w:font="Arial" w:char="FFFFFFFF"/><w:t>Safe</w:t></w:r>
  </w:p>
</w:body></w:document>`;
    const parsed = Docx.parse({ "word/document.xml": tricky });
    expect(parsed.paragraphs[0].align).toBe("left");
    expect(parsed.paragraphs[0].runs[0].text).toBe("Safe");
    expect(parsed.paragraphs[0].runs[0].background).toBe("");

    // Huge gridSpan / gridBefore values are clamped to prevent DoS loops
    const hugeTbl = `<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>
  <w:tbl><w:tr><w:trPr><w:gridBefore w:val="999999"/></w:trPr>
    <w:tc><w:tcPr><w:gridSpan w:val="99999999"/></w:tcPr><w:p><w:r><w:t>Cell</w:t></w:r></w:p></w:tc>
  </w:tr></w:tbl>
</w:body></w:document>`;
    const parsedTbl = Docx.parse({ "word/document.xml": hugeTbl });
    expect(parsedTbl.paragraphs[0].cell.column).toBeLessThanOrEqual(64);
    expect(parsedTbl.paragraphs[0].cell.columns).toBeLessThanOrEqual(64);

    // Executable hyperlink schemes are blocked in both fields and external rels
    expect(Docx.linkOf('HYPERLINK "javascript:alert(1)"')).toBe("");
    expect(Docx.linkOf('HYPERLINK "data:text/html,1"')).toBe("");
    expect(Docx.linkOf('HYPERLINK "https://example.com"')).toBe("https://example.com");
    const badRelDoc = Docx.parse({
        "word/document.xml": `<?xml version="1.0"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body><w:p><w:hyperlink r:id="rId1"><w:r><w:t>Click</w:t></w:r></w:hyperlink></w:p></w:body></w:document>`,
        "word/_rels/document.xml.rels": `<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="javascript:alert(1)" TargetMode="External"/></Relationships>`,
    });
    expect(badRelDoc.paragraphs[0].runs[0].link ?? "").toBe("");
});
