import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";
// @ts-ignore: plain modules, shared with the QML
import * as Html from "./qml/html.mjs";
// @ts-ignore
import * as Rtf from "./qml/rtf.mjs";

// samples/html: page.html and page2.html are web pages of ours, with what
// Cocoa reads from them beside (page.cocoa.rtf: textutil -convert rtf,
// macOS 27); probe-a/b/c.rtf are documents our RTF writer wrote, and
// cocoa-probe-*.html what Cocoa's HTML writer makes of each under
// TextEdit's HTML Saving Options (~/.cache/amb-measure/htmlout.swift);
// cocoa-NAME.html are the same of the RTF samples one folder up;
// cocoa-properties.html is a page Cocoa wrote with every document property
// set (~/.cache/amb-measure/props.swift).
const read = (name: string, how: BufferEncoding = "utf8") => readFileSync(new URL(`./samples/html/${name}`, import.meta.url), how);
const rtf = (name: string) => Rtf.parse(read(name, "latin1"), () => null);
const sampleRtf = (name: string) => Rtf.parse(readFileSync(new URL(`./samples/${name}.rtf`, import.meta.url), "latin1"), () => null);
const text = (paragraph: any) => paragraph.runs.map((run: any) => run.text).join("");
const lineEnd = String.fromCharCode(0x2028);
const by = (model: any, words: string) => model.paragraphs.find((p: any) => text(p).startsWith(words));

test("a page however loosely written: paragraphs, items and cells end where the next begins", () => {
    const root = Html.tree(`<!DOCTYPE html><!-- note --><p>one<p>two <b>bold<ul><li>a<li>b</ul><table><tr><td>x<td>y<tr><td>z</table><script>if (a < b) {}</script>R&amp;D &#233; &eacute; &bogus; <br/>`);
    const names = (node: any): any => node.c.filter((c: any) => c.n).map((c: any) => [c.n, ...names(c)]);
    // (A list ends the paragraph it is met in, and what was open in it.)
    expect(names(root)).toEqual([["p"], ["p", ["b"]], ["ul", ["li"], ["li"]], ["table", ["tr", ["td"], ["td"]], ["tr", ["td"]]], ["script"], ["br"]]);
    expect(root.c[root.c.length - 2].t).toBe("R&D é é &bogus; ");
});

test("CSS: shorthands spelled out, rules by tag, class and id", () => {
    expect(Html.declarations("margin: 1px 2px; font: italic bold 12px/1.5 'Times New Roman', serif; border: 2px solid #f00; color: RED !important"))
        .toEqual({ "margin-top": "1px", "margin-right": "2px", "margin-bottom": "1px", "margin-left": "2px", "font-style": "italic",
                   "font-weight": "bold", "font-size": "12px", "line-height": "1.5", "font-family": "'Times New Roman', serif",
                   "border-top-width": "2px", "border-right-width": "2px", "border-bottom-width": "2px", "border-left-width": "2px",
                   "border-top-style": "solid", "border-right-style": "solid", "border-bottom-style": "solid", "border-left-style": "solid",
                   "border-top-color": "#f00", "border-right-color": "#f00", "border-bottom-color": "#f00", "border-left-color": "#f00",
                   color: "RED" });
    const rules = Html.sheet("/* c */ p.p1, .note { color: red } @media print { p { color: blue } } #top { x: y } div p { no: no } a:hover { no: no }");
    expect(rules.map((r: any) => [r.tag, r.classes, r.id, r.weight])).toEqual([["p", ["p1"], "", 11], ["", ["note"], "", 10], ["", [], "top", 100]]);
    expect(Html.colorOf("#abc")).toBe("#aabbcc");
    expect(Html.colorOf("rgb(0, 128, 0)")).toBe("#008000");
    expect(Html.colorOf("Yellow")).toBe("#ffff00");
    expect(Html.colorOf("transparent")).toBe("");
});

// What Cocoa and we read alike of a paragraph (a size to the half point, as RTF keeps it).
const shape = (p: any) => ({ text: text(p).replaceAll(lineEnd, " "), align: p.align, after: p.after, first: p.first, right: p.right,
                             list: p.list ? [p.list.marker, p.list.level, p.list.start ?? 1] : null,
                             runs: p.runs.filter((r: any) => r.text !== "").map((r: any) => [r.family, Math.round(r.size * 2) / 2, r.bold, r.italic, r.strike]) });

test("a web page read as Cocoa reads it", () => {
    const ours = Html.parse(read("page.html"), "file:///tmp/page.html"), cocoa = rtf("page.cocoa.rtf");
    // Where we differ on purpose: a quote indented whole, a break inside
    // a paragraph kept as one, raised letters at their line's size, no
    // paragraph for a rule's gray line.
    const same = (words: string) => expect(shape(by(ours, words))).toEqual(shape(by(cocoa, words)));
    for (const words of ["Heading one", "First paragraph", "Second paragraph", "Heading two", "Heading three", "A div", "Another div", "pre  text",
                         "  two lines", "one", "two", "nested", "three", "four"])
        same(words);
    expect(by(ours, "First paragraph").runs.find((r: any) => r.text === "a link").link).toBe("https://example.com");
    expect(by(ours, "First paragraph").runs.find((r: any) => r.text === "font")).toMatchObject({ color: "#ff0000", size: 18 });
    expect(by(ours, "Quoted text")).toMatchObject({ left: 40, first: 0, right: 40, after: 12 });
    expect(by(ours, "Centered 12pt")).toMatchObject({ align: "center", left: 32, after: 16 });
    expect(by(ours, "Centered 12pt").runs[0].size).toBe(16);
    expect(text(by(ours, "Bare text"))).toBe("Bare text" + lineEnd + "after break");
    expect(by(ours, "nested").list).toMatchObject({ marker: "circle", level: 1, id: by(ours, "one").list.id });
    expect(by(ours, "three").list.start).toBe(3);
    // The text ends with an empty paragraph, as Cocoa's does.
    expect(text(ours.paragraphs[ours.paragraphs.length - 1])).toBe("");
    expect(text(cocoa.paragraphs[cocoa.paragraphs.length - 1])).toBe("");
});

test("tables, margins, definitions, entities and a styled span, as Cocoa reads them", () => {
    const ours = Html.parse(read("page2.html"), "file:///tmp/dir/page2.html"), cocoa = rtf("page2.cocoa.rtf");
    for (const words of ["Head A", "Head B", "para in cell", "second", "no border", "green", "plain", "Term", "centered", "h4", "h5", "h6", "addr", "right attr"])
        expect(shape(by(ours, words))).toEqual(shape(by(cocoa, words)));
    expect(text(by(ours, "a"))).toBe("a" + lineEnd + "b");
    // (Cocoa leaves a top margin and a line height out; they are read here.)
    expect(by(ours, "margins")).toMatchObject({ first: 10, right: 30, before: 20, after: 5, spacing: 1.67 });
    expect(by(ours, "Head A").cell).toMatchObject({ table: 1, row: 0, column: 0, border: 1, borderColor: "#000000", valign: "middle" });
    expect(by(ours, "cell ").cell).toMatchObject({ row: 1, column: 0, width: 100, fill: "#ffff00" });
    expect(by(ours, "para in cell").cell).toMatchObject({ row: 1, column: 1, valign: "bottom" });
    expect(by(ours, "no border").cell).toMatchObject({ table: 2, border: 0 });
    expect(by(ours, "green").cell).toMatchObject({ table: 2, width: 50, border: 2, borderColor: "#00ff00" });
    expect(by(ours, "item para one").list).toMatchObject({ marker: "disc", level: 0 });
    expect(by(ours, "item para two").list).toBeNull();
    expect(by(ours, "Definition").left).toBe(40);
    const links = by(ours, "relative");
    expect(links.runs[0].link).toBe("file:///tmp/dir/rel/page.html");
    // (No-break spaces among spaces are spaces to be kept, each of them.)
    expect(text(links)).toBe("relative frag ©    — A …");
    expect(links.runs.slice(1).every((r: any) => r.link === undefined)).toBe(true);
    expect(by(ours, "styled span").runs[0]).toMatchObject({ family: "Courier New", bold: true, italic: true, strike: true, color: "#008000", background: "#ffff00" });
});

// Cocoa's colors as it writes them back (its own color space's rounding).
const cocoaColors: Record<string, string> = { "#ffff0b": "#ffff00", "#fb0007": "#ff0000", "#ffec9a": "#ffeeaa" };
const likeOurs = (page: string) => page.split("\n").filter(line => !/name="(Generator|CocoaVersion)"/.test(line)).join("\n")
    .replace(/#[0-9a-f]{6}/g, color => cocoaColors[color] ?? color);
// A model as Cocoa's writer sees it: no right indent, no line height, no first number.
const plainer = (model: any) => {
    for (const p of model.paragraphs) {
        p.right = 0;
        p.spacing = 1;
        if (p.list)
            delete p.list.start;
    }
    return model;
};

test("written as Cocoa writes a page, under each of TextEdit's saving options", () => {
    const modes: [string, any][] = [["", {}], ["-inline", { styling: "inline" }], ["-nocss", { styling: "none" }], ["-xhtml", { type: "xstrict" }]];
    for (const probe of ["a", "b", "c"]) {
        for (const [suffix, options] of modes) {
            const ours = Html.write(plainer(rtf(`probe-${probe}.rtf`)), options);
            expect(likeOurs(ours)).toBe(likeOurs(read(`cocoa-probe-${probe}${suffix}.html`)));
        }
    }
    expect(likeOurs(Html.write(plainer(rtf("probe-a.rtf")), { preserve: true }))).toBe(likeOurs(read("cocoa-probe-a-preserve.html")));
    // The Transitional kinds: a <font> around each stretch of one font,
    // <u> and <s>, align on a paragraph, and a list's first number.
    const plain = (model: any) => {
        for (const p of model.paragraphs) {
            p.right = 0;
            p.spacing = 1;
        }
        return model;
    };
    for (const [probe, suffix, options] of [["a", "-transitional", { type: "transitional" }], ["b", "-transitional", { type: "transitional" }],
                                            ["c", "-transitional", { type: "transitional" }],
                                            ["a", "-transitional-inline", { type: "transitional", styling: "inline" }],
                                            ["a", "-transitional-nocss", { type: "transitional", styling: "none" }],
                                            ["b", "-xtransitional", { type: "xtransitional" }]] as [string, string, any][])
        expect([probe + suffix, likeOurs(Html.write(plain(rtf(`probe-${probe}.rtf`)), options))]).toEqual([probe + suffix, likeOurs(read(`cocoa-probe-${probe}${suffix}.html`))]);
    // (Not the merged and spanned tables: Cocoa writes a width in percent
    // and whether a table's lines are one, which the model doesn't hold.)
    for (const name of ["cocoa-plain", "cocoa-table-styled"])
        expect(likeOurs(Html.write(plainer(sampleRtf(name)), {}))).toBe(likeOurs(read(`${name}.html`)));
});

test("beyond Cocoa: a right indent, a line height, a first number, a title, Latin 1", () => {
    const page = Html.write(rtf("probe-a.rtf"), { title: "A <b> & c" });
    expect(page).toContain("margin: 6.0px 72.0px 10.0px 36.0px; text-indent: 18.0px; line-height: 1.8; font: 12.0px Helvetica");
    expect(page).toContain("<title>A &lt;b&gt; &amp; c</title>");
    expect(Html.write(rtf("probe-a.rtf"), { type: "transitional" }).startsWith(`<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">`)).toBe(true);
    expect(Html.write(rtf("probe-b.rtf"), {})).toContain(`<ol class="ol1" start="3">`);
    const latin = Html.write(rtf("probe-a.rtf"), { charset: "iso-8859-1" });
    expect(latin).toContain("charset=iso-8859-1");
    expect(latin).toContain("é &#8212; &#26085;&#26412;");
});

// A model as a page keeps it: no tab stops, sizes to a tenth of a point
// (as Cocoa writes them), lists numbered from 1 in the order they stand,
// no kerning where the room between letters isn't said (Cocoa reads a
// page's text so).
const kept = (model: any) => {
    const ids: Record<string, number> = {};
    return model.paragraphs.map((p: any) => {
        const out: any = Object.assign({}, p, { tabs: [], runs: p.runs.map((r: any) => Object.assign({}, r, { size: Math.round(r.size * 10) / 10, kern: r.kern ?? 0 })) });
        // (A side with no line has no color to keep.)
        if (p.cell?.edges)
            out.cell = Object.assign({}, p.cell, { edges: p.cell.edges.map((e: any) => e.w > 0 ? e : { w: 0, color: "" }) });
        if (p.list) {
            out.list = Object.assign({}, p.list, { id: ids[p.list.id] ?? (ids[p.list.id] = Object.keys(ids).length + 1) });
            // (A page can't say what is written round a marker.)
            delete out.list.prefix;
            delete out.list.suffix;
            delete out.list.prepend;
        }
        return out;
    });
};

test("what we write, we read back: each document as it was", () => {
    for (const [name, model] of [["probe-a", rtf("probe-a.rtf")], ["probe-b", rtf("probe-b.rtf")], ["probe-c", rtf("probe-c.rtf")],
                                 ["cocoa-styles", sampleRtf("cocoa-styles")], ["cocoa-links", sampleRtf("cocoa-links")],
                                 ["cocoa-table-styled", sampleRtf("cocoa-table-styled")], ["cocoa-table-merged", sampleRtf("cocoa-table-merged")],
                                 ["cocoa-table-spans", sampleRtf("cocoa-table-spans")], ["cocoa-scripts", sampleRtf("cocoa-scripts")]] as [string, any][]) {
        for (const options of [{ preserve: true }, { preserve: true, styling: "inline" }, { preserve: true, type: "xtransitional" }]) {
            const back = Html.parse(Html.write(model, options), "");
            const was = kept(model), now = kept(back);
            // (The page's end is an empty paragraph, which a document that ended in one had already.)
            const end = was[was.length - 1];
            if (was.length > 1 && !end.cell && !end.list && text(end) === "")
                was.pop();
            expect([name, now.length]).toEqual([name, was.length + 1]);
            was.forEach((p: any, i: number) => expect([name, i, now[i]]).toEqual([name, i, p]));
        }
    }
});

test("Cocoa's own pages read back as the documents they were written from", () => {
    // (Its no-break spaces are spaces again; a tab it wrote bare is a space, as any page's.)
    const model = Html.parse(read("cocoa-probe-a.html"), "");
    expect(text(model.paragraphs[1])).toBe(`Two  spaces,   three, a tab and a line${lineEnd}break. Bold italic Times 18 mono`);
    expect(text(model.paragraphs[3])).toBe("  Leading spaces and trailing  ");
    expect(text(Html.parse(read("cocoa-probe-a-preserve.html"), "").paragraphs[1])).toBe(`Two  spaces,   three, a\ttab and a line${lineEnd}break. Bold italic Times 18 mono`);
    expect(model.paragraphs[5]).toMatchObject({ left: 36, first: 18, before: 6, after: 10 });
    expect(model.paragraphs[6]).toMatchObject({ left: 36, first: -36 });
    const lists = Html.parse(read("cocoa-probe-b.html"), "");
    expect(lists.paragraphs.filter((p: any) => p.list).map((p: any) => [text(p), p.list.marker, p.list.level]))
        .toEqual([["disc one", "disc", 0], ["circle nested", "circle", 1], ["square deeper", "square", 2], ["disc two", "disc", 0], ["three", "decimal", 0],
                  ["four", "decimal", 0], ["alpha", "upper-alpha", 1], ["ALPHA", "upper-alpha", 1], ["roman", "lower-roman", 0], ["ROMAN", "upper-roman", 0]]);
    const table = Html.parse(read("cocoa-table-styled.html"), "");
    expect(by(table, "One").cell).toMatchObject({ border: 3, borderColor: "#fb0007", fill: "#ffff88", valign: "bottom" });
    expect(by(table, "One").align).toBe("right");
});

test("a document's properties: the head's title and meta elements, as Cocoa writes them", () => {
    const info = { title: "A Title & <more>", author: "Ada Author", company: "Org {Ltd}", copyright: "© 2026 Somebody", subject: "The subject; with \\ marks",
                   comment: "A comment\nof two lines.", keywords: ["first", "second word", "third", "comma"] };
    const cocoa = read("cocoa-properties.html");
    // (Cocoa itself passes a page's title over; we keep it.)
    expect(Html.parse(cocoa, "").info).toEqual(info);
    const model = Html.parse(cocoa, "");
    const head = (page: string) => page.slice(page.indexOf("<title>"), page.indexOf("<meta name=\"Generator\"")).replace(/\n +/g, "\n");
    expect(head(Html.write(model, {}))).toBe(head(cocoa));
    expect(Html.parse("<p>no head</p>", "").info).toBeUndefined();
    expect(Html.parse("<html><head><title> Two\n  lines </title><meta name=KEYWORDS content='a, b'></head><body>x</body></html>", "").info)
        .toEqual({ title: "Two lines", keywords: ["a", "b"] });
});

test("pictures, where they are asked for: each a run with its address, at any size the page says", () => {
    const page = `<p>Before <img src="red.png" alt="a red box" width="60"> after.</p><p><a href="https://example.com/"><img src="sub/green%20pic.png"></a>`
        + `<img src="data:image/png;base64,AAAA"><img alt="none"><img src=""></p><p><img src="red.png"><img src="red.png"></p>`;
    const model = Html.parse(page, "file:///tmp/dir/page.html", { pictures: true });
    const mark = String.fromCharCode(0xfffc);
    expect(model.paragraphs[0].runs.map((r: any) => [r.text, r.picture])).toEqual([["Before ", undefined], [mark, "file:///tmp/dir/red.png"], [" after.", undefined]]);
    expect(model.paragraphs[1].runs.map((r: any) => [r.picture, r.link])).toEqual([["file:///tmp/dir/sub/green%20pic.png", "https://example.com/"],
                                                                                   ["data:image/png;base64,AAAA", undefined]]);
    expect(model.paragraphs[2].runs.map((r: any) => r.picture)).toEqual(["file:///tmp/dir/red.png", "file:///tmp/dir/red.png"]);
    // Not asked for, a picture is passed over.
    expect(text(Html.parse(page, "file:///tmp/dir/page.html").paragraphs[0])).toBe("Before after.");
});

test("round 140 in a page: a line's height as Cocoa writes it, a highlight as its colors", () => {
    const doc = "{\\rtf1\\ansi\\ansicpg1252\\cocoartf2822\n{\\fonttbl\\f0\\fswiss\\fcharset0 Helvetica;}\n{\\colortbl;\\red255\\green255\\blue255;}\n"
        + "\\pard\\sl400\\pardirnatural\\partightenfactor0\n\n\\f0\\fs24 \\cf0 At least \\AppleHighlight-1 \\AppleHilightClrSch-4 mint\\AppleHighlight0 \\AppleHilightClrSch0 }";
    const page = Html.write(Rtf.parse(doc), {});
    expect(page).toContain("line-height: 20.0px");
    expect(page).toContain("color: #02c8b3");
    expect(page).toContain("background-color: #e3f7f5");
    const back = Html.parse(page, "");
    expect([back.paragraphs[0].lineMin, back.paragraphs[0].lineMax, back.paragraphs[0].spacing]).toEqual([20, 20, 1]);
});

test("CSS Color 4 named colors, hsl/hsla, transparent hex, Greek/math entities, and Windows-1252 numeric refs", () => {
    expect(Html.colorOf("cornflowerblue")).toBe("#6495ed");
    expect(Html.colorOf("darkslategray")).toBe("#2f4f4f");
    expect(Html.colorOf("papayawhip")).toBe("#ffefd5");
    expect(Html.colorOf("hsl(120, 100%, 50%)")).toBe("#00ff00");
    expect(Html.colorOf("hsl(240 100% 50% / 50%)")).toBe("#0000ff");
    expect(Html.colorOf("hsla(0, 100%, 50%, 0)")).toBe("");
    expect(Html.colorOf("hsl(0.5turn, 100%, 50%)")).toBe("#00ffff");
    expect(Html.colorOf("#ff000000")).toBe("");
    expect(Html.colorOf("#f000")).toBe("");
    expect(Html.colorOf("#f00f")).toBe("#ff0000");

    const model = Html.parse("<p>Don&#146;t&#151;&#128;5 &theta;&psi;&Gamma; &forall;x &isin; S &check;</p>", "");
    expect(text(model.paragraphs[0])).toBe("Don’t—€5 θψΓ ∀x ∈ S ✓");
});

test("prototype-key HTML entities and CSS declarations never leak Object.prototype members", () => {
    const model = Html.parse(
        "<p style=\"font-size: constructor; font-family: toString; text-align: valueOf; list-style-type: __proto__; border-width: constructor; __proto__: polluted\">" +
        "safe &constructor; &toString; &hasOwnProperty;</p>",
        ""
    );
    expect(text(model.paragraphs[0])).toBe("safe &constructor; &toString; &hasOwnProperty;");
    expect(model.paragraphs[0].align).toBe("left");
    expect(model.paragraphs[0].runs[0].size).toBe(12);
    expect(Html.declarations(null as any)).toEqual(Object.create(null));

    const xssLinks = Html.parse(
        '<p><a href="vbscript:msgbox(1)">v</a> <a href="data:text/html,<script>1</script>">d</a> <a href="java\tscript:alert(1)">j</a> <a href="https://example.com">ok</a></p>',
        ""
    );
    expect(xssLinks.paragraphs[0].runs.filter((r: any) => r.link).map((r: any) => r.link)).toEqual(["https://example.com"]);
});
