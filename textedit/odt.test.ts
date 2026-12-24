import { expect, test } from "bun:test";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { fileURLToPath } from "node:url";
// @ts-ignore: plain modules, shared with the QML
import * as Odt from "./qml/odt.mjs";
// @ts-ignore
import * as Rtf from "./qml/rtf.mjs";
// @ts-ignore
import * as Xml from "./qml/xml.mjs";

// An .odt unzipped (samples/odt/NAME): its XML parts, each under its path
// in the zip, as the app's C++ side hands them over. `office` is made by
// samples/odt/make-office.py in the shapes LibreOffice's own files have
// (styles that come from others, lists' styles, a table whose cells share
// their lines, a picture, a footnote, a text box); the cocoa ones are
// Cocoa's own (textutil, macOS 27).
function sample(name: string) {
    const parts: Record<string, string> = {};
    const walk = (folder: string, under: string) => {
        for (const entry of readdirSync(folder)) {
            const path = folder + "/" + entry;
            if (statSync(path).isDirectory())
                walk(path, under + entry + "/");
            else if (/\.xml$/.test(entry))
                parts[under + entry] = readFileSync(path, "utf8");
        }
    };
    walk(fileURLToPath(new URL(`./samples/odt/${name}`, import.meta.url)), "");
    return parts;
}
const text = (paragraph: any) => paragraph.runs.map((run: any) => run.text).join("");
const rtf = (name: string) => Rtf.parse(readFileSync(new URL(`./samples/${name}.rtf`, import.meta.url), "latin1"));
const attachmentChar = String.fromCharCode(0xfffc), lineEnd = String.fromCharCode(0x2028);
const office = () => Odt.parse(sample("office"));
const by = (model: any, words: string) => model.paragraphs.find((p: any) => text(p).startsWith(words));

test("XML with words and elements in turn: each where it stands", () => {
    const root = Xml.xml(`<p xmlns:x="urn:oasis:names:tc:opendocument:xmlns:text:1.0">one <x:span>two</x:span> three<![CDATA[<4>]]></p>`,
                         { "urn:oasis:names:tc:opendocument:xmlns:text:1.0": "text" }, true);
    expect(root.c[0].c.map((c: any) => [c.n, c.t])).toEqual([["#", "one "], ["text:span", ""], ["#", " three"], ["#", "<4>"]]);
    expect(root.c[0].c[1].c).toEqual([{ n: "#", a: {}, c: [], t: "two" }]);
    expect(root.c[0].t).toBe("");
});

test("no OpenDocument text: null", () => {
    expect(Odt.parse({})).toBeNull();
    expect(Odt.parse({ "word/document.xml": "<w:document/>" })).toBeNull();
    expect(Odt.parse({ "content.xml": "<office:document-content xmlns:office=\"urn:oasis:names:tc:opendocument:xmlns:office:1.0\"><office:body><office:spreadsheet/></office:body></office:document-content>" })).toBeNull();
});

test("measures: inches, centimeters, points", () => {
    expect(Odt.length("0.5in")).toBe(36);
    expect(Odt.length("2.54cm")).toBe(72);
    expect(Odt.length("25.4mm")).toBe(72);
    expect(Odt.length("12pt")).toBe(12);
    expect(Odt.length("-0.25in")).toBe(-18);
    expect(Odt.length("50%")).toBeUndefined();
    expect(Odt.length(undefined)).toBeUndefined();
});

test("styles: a heading's from the styles it comes from, a size as a share, the document's defaults", () => {
    const model = office();
    expect(model.view).toBeNull();
    // Heading 1 comes from Heading (Liberation Sans, 14 points): 130% of it, bold.
    expect(by(model, "The Title")).toMatchObject({ align: "left", before: 11.99, after: 6.01, spacing: 1 });
    expect(by(model, "The Title").runs).toEqual([{ text: "The Title", family: "Liberation Sans", size: 18.2, bold: true, italic: false, underline: false,
                                                   strike: false, color: "", background: "", script: "" }]);
    expect(by(model, "Lists").runs[0]).toMatchObject({ family: "Liberation Sans", size: 16.1, bold: true });
    // Text body: the default font, lines of 115%.
    expect(by(model, "Plain")).toMatchObject({ before: 0, after: 7, spacing: 1.15, left: 0, first: 0, tabs: [], list: null });
    expect(by(model, "Plain").runs[0]).toMatchObject({ text: "Plain ", family: "Liberation Serif", size: 12, bold: false, color: "" });
    // A paragraph's own style over the style it names; a line height that is a measure is single.
    expect(by(model, "Centered")).toMatchObject({ align: "center", after: 7, spacing: 1.15 });
    expect(by(model, "A picture")).toMatchObject({ align: "right", before: 18, spacing: 1 });
    expect(by(model, "A picture").runs[0]).toMatchObject({ family: "Liberation Mono", size: 9 });
    expect(by(model, "Quoted")).toMatchObject({ left: 28.35, right: 28.35, after: 14.15 });
});

test("spans: their looks, one inside another, hidden words left out", () => {
    const runs = by(office(), "Plain").runs;
    const look = (words: string) => runs.find((run: any) => run.text === words);
    expect(runs.map((run: any) => run.text).join("")).toBe("Plain bold red italic under struck x2 H2O strong and stressed but not here loud code");
    expect(look("bold")).toMatchObject({ bold: true, italic: false });
    expect(look("red italic")).toMatchObject({ italic: true, color: "#c9211e" });
    expect(look("under")).toMatchObject({ underline: true });
    expect(look("struck")).toMatchObject({ strike: true });
    expect(runs.filter((run: any) => run.text === "2").map((run: any) => [run.script, run.background])).toEqual([["super", ""], ["sub", "#ffff00"]]);
    expect(look("strong ")).toMatchObject({ bold: true, italic: false });
    expect(look("and stressed ")).toMatchObject({ bold: true, italic: true });
    // (What the inner span turns off is off; what it says nothing of stays.)
    expect(look("but not here")).toMatchObject({ bold: false, italic: true, underline: false, background: "" });
    // A style that comes from another: bold from that one, half as large again.
    expect(look("loud")).toMatchObject({ bold: true, color: "#c9211e", size: 18 });
    expect(look("code")).toMatchObject({ family: "Liberation Mono", size: 12 });
});

test("links, and a footnote: its mark raised where it stands, its words at the end", () => {
    const model = office();
    const runs = by(model, "Centered").runs;
    expect(runs.map((run: any) => [run.text, run.link ?? ""])).toEqual([
        ["Centered, a ", ""], ["link ", "https://example.com/a%20b?q=1&r=2"], ["in bold", "https://example.com/a%20b?q=1&r=2"],
        // (A link to a place in the document is no link here.)
        [" and one to a place, a note", ""], ["1", ""], [".", ""]]);
    // A link's own style (its blue, its line) is the reader's to draw.
    expect(runs[1]).toMatchObject({ color: "", underline: false });
    expect(runs[2]).toMatchObject({ bold: true, color: "" });
    expect(runs[4]).toMatchObject({ script: "super" });
    const last = model.paragraphs[model.paragraphs.length - 1];
    expect(last.runs.map((run: any) => [run.text, run.script])).toEqual([["1", "super"], [" The note's words.", ""]]);
    expect(last).toMatchObject({ left: 16.95, first: -16.95 });
    expect(last.runs[1].size).toBe(10);
    expect(last.cell).toBeUndefined();
});

test("tabs, line ends and spaces: tab stops from the paragraph's indent, spaces as a reader counts them", () => {
    const model = office();
    const tabs = by(model, "Tabs");
    expect(text(tabs)).toBe("Tabs\tone\ttwo" + lineEnd + "next line,   three spaces ");
    // (Stops at 1 and 2.5 inches from an indent of half an inch.)
    expect(tabs).toMatchObject({ left: 36, tabs: [108, 216] });
    // Spaces and line ends one after another are one space; none begins or ends a paragraph.
    expect(text(by(model, "Spread"))).toBe("Spread over lines, as some write them.");
    expect(by(model, "Spread").runs.map((run: any) => [run.text, run.bold])).toEqual([["Spread over lines, ", false], ["as some", true], [" write them.", false]]);
    // Text marked as deleted is not the document's; what a field shows is.
    expect(model.paragraphs.map(text).join("\n")).not.toContain("taken out");
    expect(model.paragraphs.map(text).join("\n")).not.toContain("A header");
    expect(text(by(model, "A picture"))).toBe("A picture " + attachmentChar + " in a line, page 3");
    // An empty paragraph has a run: what will be typed there.
    expect(model.paragraphs[5].runs).toEqual([{ text: "", family: "Liberation Serif", size: 12, bold: false, italic: false, underline: false, strike: false,
                                                 color: "", background: "", script: "" }]);
});

test("lists: markers and first numbers from their styles, one going on from another", () => {
    const model = office();
    const item = (words: string) => { const p = by(model, words); return [p.list?.marker ?? "", p.list?.level ?? -1, p.list?.id ?? 0, p.list?.start ?? 0, p.left]; };
    expect(item("One")).toEqual(["disc", 0, 1, 0, 0]);
    expect(item("Two")).toEqual(["disc", 0, 1, 0, 0]);
    // What an item goes on with stands under it, with no marker.
    expect(item("More of two")).toEqual(["", -1, 0, 0, 40]);
    expect(item("Nested")).toEqual(["circle", 1, 1, 0, 0]);
    expect(item("Deeper")).toEqual(["square", 2, 1, 0, 0]);
    expect(item("A heading in the list")).toEqual(["", -1, 0, 0, 40]);
    expect(item("Fourth")).toEqual(["decimal", 0, 2, 4, 0]);
    expect(item("Fifth")).toEqual(["decimal", 0, 2, 4, 0]);
    expect(item("Roman")).toEqual(["lower-roman", 1, 2, 0, 0]);
    // (A level whose style has no number.)
    expect(item("No marker")).toEqual(["", -1, 0, 0, 120]);
    expect(item("Between")).toEqual(["", -1, 0, 0, 0]);
    // A list that goes on from an earlier one is that one.
    expect(item("Sixth")).toEqual(["decimal", 0, 2, 4, 0]);
    // An item that says its number begins a list at it.
    expect(item("Ninth")).toEqual(["decimal", 0, 4, 9, 0]);
    expect(item("Tenth")).toEqual(["decimal", 0, 4, 9, 0]);
    // (A list keeps its items' indents itself.)
    expect(by(model, "One")).toMatchObject({ left: 0, first: 0, tabs: [], after: 7 });
});

test("tables: columns' widths, merged cells, a line between two cells said by either", () => {
    const model = office();
    const cells = model.paragraphs.filter((p: any) => p.cell);
    expect(cells.map((p: any) => [text(p), p.cell.table, p.cell.row, p.cell.column, p.cell.rows, p.cell.columns])).toEqual([
        ["Tall", 1, 0, 0, 2, 1], ["Head", 1, 0, 1, 1, 1], ["Last", 1, 0, 2, 1, 1], ["Second line", 1, 0, 2, 1, 1],
        ["Wide", 1, 1, 1, 1, 2], ["in\tside", 1, 1, 1, 1, 2],
        ["A3", 1, 2, 0, 1, 1], ["In a cell", 1, 2, 1, 1, 1], ["", 1, 2, 2, 1, 1],
        ["Ruled", 2, 0, 0, 1, 1], ["only", 2, 0, 1, 1, 1]]);
    // LibreOffice gives a line to one of the two cells it lies between:
    // every cell of the first table has all four.
    expect(cells.filter((p: any) => p.cell.table === 1).map((p: any) => p.cell.border)).toEqual([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5]);
    // A table from margin to margin with columns all alike: its cells
    // share the width there is.
    expect(by(model, "Tall").cell).toEqual({ table: 1, row: 0, column: 0, rows: 2, columns: 1, width: 0, border: 0.5, borderColor: "#000000",
                                            fill: "#ffff00", valign: "top" });
    expect(by(model, "Wide").cell).toMatchObject({ width: 0, valign: "bottom", fill: "" });
    expect(by(model, "Last").cell).toMatchObject({ valign: "middle" });
    expect(by(model, "Head")).toMatchObject({ align: "center" });
    expect(by(model, "Head").runs[0].bold).toBe(true);
    expect(by(model, "In a cell").list).toMatchObject({ marker: "disc", level: 0 });
    // Rules above and below only: the cell's four sides, each its own.
    // (A table at the left, columns of 2 inches: less the cell's padding
    // and its widest line.)
    expect(by(model, "Ruled").cell).toMatchObject({ border: 1, width: 133, edges: [
        { w: 1, color: "#000000" }, { w: 0, color: "#000000" }, { w: 0.5, color: "#000000" }, { w: 0, color: "#000000" }] });
    // Written and read back, they are as they were (one of ours says each
    // cell's own sides).
    const ruled = again({ paragraphs: model.paragraphs.filter((p: any) => p.cell?.table === 2), paper: model.paper });
    expect(ruled.written.parts["content.xml"]).toContain('fo:border-top="1pt solid #000000" fo:border-left="none" fo:border-bottom="0.5pt solid #000000" fo:border-right="none"');
    expect(ruled.model.paragraphs.map((p: any) => p.cell.edges)).toEqual([by(model, "Ruled").cell.edges, by(model, "only").cell.edges]);
    expect(by(model, "After the table").cell).toBeUndefined();
});

test("pictures by their names in the zip; a text box's words after its paragraph; sections and contents read through", () => {
    const model = office();
    const picture = by(model, "A picture").runs[1];
    expect(picture).toMatchObject({ text: attachmentChar, attachment: "10000001000000600000004031C4A7B2.png", width: 72, height: 47.99, family: "Liberation Mono" });
    // (A formula or chart, which has only a stand-in picture, is left out.)
    const texts = model.paragraphs.map(text);
    expect(texts.slice(texts.indexOf("Boxed:"), texts.indexOf("Boxed:") + 5)).toEqual(["Boxed:", "Figure 1: a caption", "Quoted, in a section", "Contents", "The Title\t1"]);
    expect(model.paragraphs.reduce((n: number, p: any) => n + p.runs.filter((run: any) => run.attachment).length, 0)).toBe(1);
});

test("a picture that floats over its paragraph: what follows it stands under it; a paragraph that only holds a text box is the box's words", () => {
    const NS = 'xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:draw="urn:oasis:names:tc:opendocument:xmlns:drawing:1.0" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0"';
    const model = Odt.parse({ "content.xml": `<office:document-content ${NS}><office:body><office:text>`
        + `<text:p><draw:frame text:anchor-type="paragraph" svg:width="1in" svg:height="1in"><draw:text-box><text:p><draw:frame text:anchor-type="paragraph" svg:width="1in" svg:height="0.5in"><draw:image xlink:href="Pictures/a.png"/></draw:frame> Figure 1: a moon</text:p></draw:text-box></draw:frame></text:p>`
        + `<text:p>In a line <draw:frame text:anchor-type="as-char" svg:width="10pt" svg:height="10pt"><draw:image xlink:href="Pictures/b.svg"/><draw:image xlink:href="Pictures/b.png"/></draw:frame> it stays.</text:p>`
        + `</office:text></office:body></office:document-content>` });
    expect(model.paragraphs.map(text)).toEqual([attachmentChar + lineEnd + "Figure 1: a moon", "In a line " + attachmentChar + " it stays."]);
    // (Of a picture kept in two kinds, the one this can show.)
    expect(model.paragraphs[1].runs[1]).toMatchObject({ attachment: "b.png", width: 10, height: 10 });
});

test("paragraphs of one style that leave out the space between them", () => {
    const NS = 'xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0"';
    const model = Odt.parse({
        "styles.xml": `<office:document-styles ${NS}><office:styles><style:style style:name="Standard" style:family="paragraph"/>`
            + `<style:style style:name="List_20_Paragraph" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:margin-top="0.1in" fo:margin-bottom="0.2in" style:contextual-spacing="true"/></style:style>`
            + `<style:style style:name="Body" style:family="paragraph" style:parent-style-name="Standard"><style:paragraph-properties fo:margin-top="0.1in" fo:margin-bottom="0.2in"/></style:style></office:styles></office:document-styles>`,
        "content.xml": `<office:document-content ${NS}><office:automatic-styles><style:style style:name="P1" style:family="paragraph" style:parent-style-name="List_20_Paragraph"><style:text-properties fo:font-weight="bold"/></style:style></office:automatic-styles>`
            + `<office:body><office:text><text:p text:style-name="Body">a</text:p><text:p text:style-name="List_20_Paragraph">b</text:p><text:p text:style-name="P1">c</text:p>`
            + `<text:p text:style-name="List_20_Paragraph">d</text:p><text:p text:style-name="Body">e</text:p><text:p text:style-name="Body">f</text:p></office:text></office:body></office:document-content>`,
    });
    // (A paragraph's own automatic style is the style it comes from, for this.)
    expect(model.paragraphs.map((p: any) => [text(p), p.before, p.after])).toEqual([["a", 7.2, 14.4], ["b", 7.2, 0], ["c", 0, 0], ["d", 0, 14.4], ["e", 7.2, 14.4], ["f", 7.2, 14.4]]);
    expect(model.paragraphs.every((p: any) => !("style" in p) && !("tight" in p))).toBe(true);
});

test("Cocoa's own .odt: its styles, lists and tables", () => {
    const model = Odt.parse(sample("cocoa-styles"));
    expect(model.paragraphs.map(text).slice(0, 4).map((words: string) => words.replace(/^Centered.*\{/, "Centered {"))).toEqual([
        "Plain bold italic under strike red yellow x2 H2O", "Centered {braces} back\\slash", "Right tab", "Justified and spaced, with a line" + lineEnd + "break inside."]);
    expect(model.paragraphs[0]).toMatchObject({ align: "left", after: 16, spacing: 1 });
    expect(model.paragraphs[0].runs.map((run: any) => [run.text, run.family, run.size, run.bold, run.italic, run.underline, run.strike, run.color, run.background, run.script])
        .filter((run: any[]) => run[0].trim() !== "" && run[0] !== "Plain ")).toEqual([
        ["bold", "Helvetica", 16, true, false, false, false, "", "", ""], ["italic", "Helvetica", 16, false, true, false, false, "", "", ""],
        ["under", "Helvetica", 16, false, false, true, false, "", "", ""], ["strike", "Helvetica", 16, false, false, false, true, "", "", ""],
        ["red", "Helvetica", 16, false, false, false, false, "#fb0007", "", ""], ["yellow", "Helvetica", 16, false, false, false, false, "", "#ffff0b", ""],
        [" x", "Helvetica", 16, false, false, false, false, "", "", ""], ["2", "Helvetica", 13.3, false, false, false, false, "", "", "super"],
        [" H", "Helvetica", 16, false, false, false, false, "", "", ""], ["2", "Helvetica", 13.3, false, false, false, false, "", "", "sub"],
        ["O", "Helvetica", 16, false, false, false, false, "", "", ""]]);
    expect(model.paragraphs[1]).toMatchObject({ align: "center", after: 24 });
    expect(model.paragraphs[2]).toMatchObject({ align: "right" });
    expect(model.paragraphs[3]).toMatchObject({ align: "justify", left: 48, first: 24, after: 12 });
    expect(model.paragraphs.slice(4).map((p: any) => [text(p), p.list.marker, p.list.level, p.list.id])).toEqual([
        ["One", "disc", 0, 1], ["Two", "disc", 0, 1], ["Nested", "circle", 1, 1], ["First", "decimal", 0, 2], ["Second", "decimal", 0, 2]]);
    const table = Odt.parse(sample("cocoa-table"));
    expect(table.paragraphs.map((p: any) => [text(p), p.cell ? p.cell.row * 10 + p.cell.column : -1])).toEqual([
        ["Before", -1], ["One", 0], ["Two words", 0], ["", 1], ["A third cell that is long enough to wrap onto more lines than one", 2],
        ["Four", 10], ["", 11], ["Six", 12], ["After", -1]]);
    // Cocoa measures tab stops from the text's edge, whatever the indent.
    expect(table.paragraphs[0].tabs.slice(0, 2)).toEqual([28, 56]);
    expect(table.paragraphs[1]).toMatchObject({ align: "right" });
    expect(table.paragraphs[1].cell).toMatchObject({ width: 0, border: 0 });
    const links = Odt.parse(sample("cocoa-links"));
    expect(links.paragraphs.map(text)).toEqual(["See the site and mail me.", "Plain end"]);
});

// What a model is after it was written and read back: itself, but for
// what an .odt doesn't keep.
function again(model: any) {
    const written = Odt.write(model);
    for (const path in written.parts) {
        if (path === "mimetype")
            continue;
        // Each part is one whole element (nothing left open or over).
        const root = Odt.xml(written.parts[path]);
        expect(root.c).toHaveLength(1);
        expect(written.parts[path].replace(/<\?xml[^>]*\?>\s*/, "").replace(/<[^>]*\/>/g, "").match(/<[^\/!][^>]*>/g)?.length ?? 0)
            .toBe(written.parts[path].match(/<\/[^>]*>/g)?.length ?? 0);
    }
    return { written, model: Odt.parse(written.parts) };
}
// A model as an .odt keeps it: measures to a hundredth of a point from
// inches of four places, a list's number its place among those written.
function kept(model: any, back: any) {
    const near = (value: number) => Math.round(value * 10) / 10;
    // (A table where only some columns share the width comes back with
    // every column's width said: as it was written for the page.)
    const mixed = new Set<number>();
    for (const p of model.paragraphs) {
        if (p.cell && model.paragraphs.some((q: any) => q.cell && q.cell.table === p.cell.table && (q.cell.width > 0) !== (p.cell.width > 0)))
            mixed.add(p.cell.table);
    }
    const tidy = (paragraph: any, like: any) => {
        const was = JSON.parse(JSON.stringify(paragraph));
        for (const key of ["left", "first", "right", "before", "after"])
            was[key] = near(was[key]);
        was.tabs = was.tabs.map(near);
        if (was.list && like.list)
            was.list.id = like.list.id;
        if (was.cell) {
            // (An .odt has no baseline for a cell.)
            was.cell.valign = was.cell.valign === "baseline" ? "top" : was.cell.valign;
            was.cell.width = near(mixed.has(paragraph.cell.table) && like.cell ? like.cell.width : was.cell.width);
        }
        for (const run of was.runs) {
            run.size = near(run.size);
            if (run.width !== undefined)
                run.width = near(run.width);
            if (run.height !== undefined)
                run.height = near(run.height);
        }
        return was;
    };
    return { was: model.paragraphs.map((p: any, i: number) => tidy(p, back.paragraphs[i] ?? p)), now: back.paragraphs.map((p: any) => tidy(p, p)) };
}

test("written: the parts an .odt is made of, its kind first", () => {
    const { written } = again(rtf("cocoa-styles"));
    expect(Object.keys(written.parts)).toEqual(["mimetype", "content.xml", "styles.xml", "meta.xml", "settings.xml", "META-INF/manifest.xml"]);
    expect(written.parts["mimetype"]).toBe("application/vnd.oasis.opendocument.text");
    expect(written.media).toEqual([]);
    const content = written.parts["content.xml"];
    // Each look is written once, as a style of its own.
    expect(content.match(/<style:style style:name="T\d+" style:family="text">/g)!.length).toBeLessThan(content.match(/<text:span /g)!.length - 5);
    expect(content).toContain('<text:list-level-style-bullet text:level="1" text:bullet-char="•">');
    // (Cocoa's sample numbers its list with no period after: none here.)
    expect(content).toContain('<text:list-level-style-number text:level="1" style:num-format="1">');
    expect(content).toContain("<text:line-break/>");
    // Tab stops are from the text's edge: the settings say so to LibreOffice.
    expect(written.parts["settings.xml"]).toContain('config:name="TabsRelativeToIndent" config:type="boolean">false<');
    expect(written.parts["META-INF/manifest.xml"]).toContain('manifest:full-path="/" manifest:version="1.2" manifest:media-type="application/vnd.oasis.opendocument.text"');
});

test("written and read back: the office sample is the same document", () => {
    const model = office();
    const { written, model: back } = again(model);
    expect(back.paragraphs.map(text)).toEqual(model.paragraphs.map(text));
    const { was, now } = kept(model, back);
    was.forEach((paragraph: any, i: number) => {
        for (const run of paragraph.runs) {
            if (run.attachment)
                run.attachment = "image1.png";
        }
        expect(now[i]).toEqual(paragraph);
    });
    expect(written.media).toEqual([{ name: "10000001000000600000004031C4A7B2.png", path: "Pictures/image1.png" }]);
    expect(written.parts["META-INF/manifest.xml"]).toContain('<manifest:file-entry manifest:full-path="Pictures/image1.png" manifest:media-type="image/png"/>');
    const content = written.parts["content.xml"];
    expect(content).toContain('<text:a xlink:type="simple" xlink:href="https://example.com/a%20b?q=1&amp;r=2" text:style-name="Internet_20_link"');
    expect(content).toContain('<draw:image xlink:href="Pictures/image1.png"');
    expect(content).toContain('table:number-rows-spanned="2"');
    expect(content).toContain("<table:covered-table-cell/>");
    // A list that comes again after other text goes on from where it was.
    expect(content).toMatch(/<text:list xml:id="list\d+x2" text:style-name="L\d+" text:continue-list="list\d+x1" text:continue-numbering="true">/);
    expect(content).toContain('text:start-value="4"');
    expect(content).toContain('text:start-value="9"');
});

test("written and read back: Cocoa's RTF samples keep their text, looks, links, lists and tables", () => {
    for (const name of ["cocoa-plain", "cocoa-styles", "cocoa-scripts", "cocoa-links", "cocoa-table", "cocoa-table-styled", "cocoa-table-merged", "cocoa-table-spans"]) {
        const model = rtf(name);
        const { model: back } = again(model);
        expect(back.paragraphs.map(text)).toEqual(model.paragraphs.map(text));
        const { was, now } = kept(model, back);
        was.forEach((paragraph: any, i: number) => expect(now[i]).toEqual(paragraph));
    }
});

test("written: spaces a reader would drop are said one by one; an attachment that is no picture is left out", () => {
    const run = { text: "", family: "Helvetica", size: 12, bold: false, italic: false, underline: false, strike: false, color: "", background: "", script: "" };
    const paragraph = (runs: any[]) => ({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1, tabs: [], list: null, runs });
    const model = { view: null, paragraphs: [
        paragraph([Object.assign({}, run, { text: "  two before, three   inside, a tab\t then one, and two after  " })]),
        paragraph([Object.assign({}, run, { text: "a " }), Object.assign({}, run, { text: " b", bold: true }), Object.assign({}, run, { text: " " })]),
        paragraph([Object.assign({}, run, { text: "a" }), Object.assign({}, run, { text: attachmentChar, attachment: "Notes.pdf", width: 32, height: 32 }),
                   Object.assign({}, run, { text: attachmentChar, attachment: "Wide Photo.JPG", width: 936, height: 468 }), Object.assign({}, run, { text: "b & <c>" })]),
        paragraph([Object.assign({}, run, { text: "" })])] };
    const { written, model: back } = again(model);
    expect(written.parts["content.xml"]).toContain('<text:s text:c="2"/>two before, three <text:s text:c="2"/>inside, a tab<text:tab/><text:s/>then one, and two after<text:s text:c="2"/>');
    expect(back.paragraphs.map(text)).toEqual(["  two before, three   inside, a tab\t then one, and two after  ", "a  b ", "a" + attachmentChar + "b & <c>", ""]);
    expect(back.paragraphs[1].runs.map((r: any) => [r.text, r.bold])).toEqual([["a ", false], [" b", true], [" ", false]]);
    expect(written.media).toEqual([{ name: "Wide Photo.JPG", path: "Pictures/image1.jpg" }]);
    // Wider than the page: as wide as its text, the same shape.
    expect(back.paragraphs[2].runs[1]).toMatchObject({ attachment: "image1.jpg", width: 468, height: 234 });
    expect(Odt.isPicture("x.PNG")).toBe(true);
    expect(Odt.isPicture("Object 1")).toBe(false);
});

test("written: a list that begins deeper than its first level, and one in a table's cell", () => {
    const run = { text: "x", family: "Helvetica", size: 12, bold: false, italic: false, underline: false, strike: false, color: "", background: "", script: "" };
    const item = (words: string, level: number, id: number, marker: string, more?: any) => Object.assign({ align: "left", left: 0, first: 0, right: 0, before: 0, after: 0, spacing: 1,
        tabs: [], list: { marker, level, id }, runs: [Object.assign({}, run, { text: words })] }, more ?? {});
    const cell = { table: 1, row: 0, column: 0, rows: 1, columns: 1, width: 100, border: 1, borderColor: "#ff0000", fill: "#00ff00", valign: "middle" };
    const model = { view: null, paragraphs: [item("deep", 2, 7, "lower-alpha"), item("up", 0, 7, "decimal"), item("down", 1, 7, "upper-roman"),
                                             item("in a cell", 0, 8, "square", { cell })] };
    const { written, model: back } = again(model);
    expect(back.paragraphs.map((p: any) => [text(p), p.list.marker, p.list.level, p.list.id])).toEqual([
        ["deep", "lower-alpha", 2, 1], ["up", "decimal", 0, 1], ["down", "upper-roman", 1, 1], ["in a cell", "square", 0, 2]]);
    expect(back.paragraphs[3].cell).toEqual(cell);
    expect(written.parts["content.xml"]).toContain('fo:border="1pt solid #ff0000" fo:background-color="#00ff00" style:vertical-align="middle"');
});

test("a document's properties: meta.xml read and written as Cocoa has them, a company and a copyright as the user's own", () => {
    const model = rtf("cocoa-properties");
    const written = Odt.write(model);
    expect(written.parts["meta.xml"]).toContain("<dc:title>A Title &amp; &lt;more&gt;</dc:title><dc:description>A commentof two lines.</dc:description>"
        + "<dc:subject>The subject; with \\ marks</dc:subject><meta:initial-creator>Ada Author</meta:initial-creator><meta:keyword>first</meta:keyword>");
    expect(Odt.parse(written.parts).info).toEqual(model.info);
    expect(Odt.parse(Odt.write(rtf("cocoa-plain")).parts).info).toBeUndefined();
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

test("round 140 in an OpenDocument text: a line's height, the room between lines, what is round a list's number, a highlight as colors", () => {
    const model = round140();
    const written = Odt.write(model);
    const content = written.parts["content.xml"];
    expect(content).toContain('fo:line-height="20pt"');
    expect(content).toContain('style:line-height-at-least="20pt"');
    expect(content).toContain('style:line-spacing="4pt"');
    expect(content).toContain('<text:list-level-style-number text:level="1" style:num-prefix="(" style:num-suffix=")" style:num-format="1" text:start-value="5">');
    expect(content).toContain('<text:list-level-style-number text:level="2" style:num-suffix=")" style:num-format="a" text:display-levels="2">');
    const back = Odt.parse(written.parts);
    const [exact, least, apart, one, two] = back.paragraphs;
    expect([exact.lineMin, exact.lineMax, least.lineMin, least.lineMax, apart.leading]).toEqual([20, 20, 20, undefined, 4]);
    expect(one.list).toMatchObject({ marker: "decimal", level: 0, prefix: "(", suffix: ")", start: 5 });
    expect(two.list).toMatchObject({ marker: "lower-alpha", level: 1, suffix: ")", prepend: true });
    const pink = exact.runs.find((r: any) => r.text === "pink");
    expect(pink).toMatchObject({ color: "#ff2d55", background: "#ffe3e8" });
});

test("a document's paper in an OpenDocument text: its size, on its side when wider than tall", () => {
    const model = Rtf.parse("{\\rtf1\\ansi{\\fonttbl\\f0\\fswiss Helvetica;}\\paperw16840\\paperh11900\\margl1440\\margr1440\n\\f0\\fs24 Hello}");
    const written = Odt.write(model);
    expect(written.parts["styles.xml"]).toContain('fo:page-width="11.6944in" fo:page-height="8.2639in" style:print-orientation="landscape"');
    const back = Odt.parse(written.parts).paper;
    expect([Math.round(back.width), Math.round(back.height)]).toEqual([842, 595]);
    const plain = Odt.write(Object.assign({}, model, { paper: undefined }));
    expect(plain.parts["styles.xml"]).toContain('fo:page-width="8.5in" fo:page-height="11in" style:print-orientation="portrait"');
    // A word processor's centimetres.
    const parts = Object.assign({}, plain.parts, { "styles.xml": plain.parts["styles.xml"].replace('fo:page-width="8.5in" fo:page-height="11in"', 'fo:page-width="21.001cm" fo:page-height="29.7cm"') });
    const metric = Odt.parse(parts).paper;
    expect([Math.round(metric.width), Math.round(metric.height)]).toEqual([595, 842]);
});

test("xml handles single-quoted '>' attrs & uppercase &#X...; refs, and ODT accepts #rgb & rgb() colors", () => {
    const parsed = Odt.xml("<root><item note='a > b' label=\"O'Brien > 0\">&#X2713;</item></root>", false);
    const item = parsed.c[0].c[0];
    expect(item.a.note).toBe("a > b");
    expect(item.a.label).toBe("O'Brien > 0");
    expect(item.t).toBe("✓");

    const ns = 'xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0"';
    const content = `<office:document-content ${ns}><office:automatic-styles>`
        + `<style:style style:name="T1" style:family="text"><style:text-properties fo:color="#f0a" fo:background-color="rgb(16, 32, 48)"/></style:style>`
        + `</office:automatic-styles><office:body><office:text><text:p><text:span text:style-name="T1">Color</text:span></text:p></office:text></office:body></office:document-content>`;
    const doc = Odt.parse({ "content.xml": content });
    expect(doc.paragraphs[0].runs[0]).toMatchObject({ text: "Color", color: "#ff00aa", background: "#102030" });

    // Prototype extension/font/style names must not match Object.prototype
    expect(Odt.isPicture("photo.constructor")).toBe(false);
    expect(Odt.isPicture("photo.toString")).toBe(false);
    const tricky = `<office:document-content ${ns}><office:automatic-styles>`
        + `<style:style style:name="P1" style:family="paragraph"><style:paragraph-properties fo:text-align="constructor"/><style:text-properties style:font-name="constructor"/></style:style>`
        + `</office:automatic-styles><office:body><office:text><text:p text:style-name="P1">Safe</text:p></office:text></office:body></office:document-content>`;
    const parsedTricky = Odt.parse({ "content.xml": tricky });
    expect(parsedTricky.paragraphs[0].align).toBe("left");
    expect(parsedTricky.paragraphs[0].runs[0].family).toBe("constructor");

    // Huge table covered-cell repeats & spans are clamped to prevent OOM/DoS
    const hugeOdt = `<office:document-content ${ns} xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0"><office:body><office:text>`
        + `<table:table><table:table-row>`
        + `<table:covered-table-cell table:number-columns-repeated="999999"/>`
        + `<table:table-cell table:number-columns-spanned="999999" table:number-rows-spanned="999999"><text:p>X</text:p></table:table-cell>`
        + `</table:table-row></table:table>`
        + `</office:text></office:body></office:document-content>`;
    const parsedHuge = Odt.parse({ "content.xml": hugeOdt });
    expect(parsedHuge.paragraphs[0].cell.column).toBeLessThanOrEqual(256);
    expect(parsedHuge.paragraphs[0].cell.columns).toBeLessThanOrEqual(64);
    expect(parsedHuge.paragraphs[0].cell.rows).toBeLessThanOrEqual(1000);

    // Executable hyperlink schemes in text:a are dropped
    const badLink = `<office:document-content ${ns} xmlns:xlink="http://www.w3.org/1999/xlink"><office:body><office:text><text:p><text:a xlink:href="javascript:alert(1)">Bad</text:a><text:a xlink:href="https://example.com">Good</text:a></text:p></office:text></office:body></office:document-content>`;
    const parsedLink = Odt.parse({ "content.xml": badLink });
    expect(parsedLink.paragraphs[0].runs.map((r: any) => r.link ?? "")).toEqual(["", "https://example.com"]);
});
