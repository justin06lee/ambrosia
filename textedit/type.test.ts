import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";
// @ts-ignore: plain modules, shared with the QML
import * as Rtf from "./qml/rtf.mjs";
// @ts-ignore
import * as Docx from "./qml/docx.mjs";
// @ts-ignore
import * as Odt from "./qml/odt.mjs";
// @ts-ignore
import * as Html from "./qml/html.mjs";

// What the Format menu's Font and Text rows keep in a file beyond the
// font: kerning, ligatures, the baseline, an outline, a paragraph's
// direction, a page break; and how the window showed the document. The
// samples are Cocoa's own RTF (written by an NSTextView's actions and by
// textutil, macOS 27).
const sample = (name: string) => readFileSync(new URL(`./samples/${name}.rtf`, import.meta.url), "latin1");
const text = (paragraph: any) => paragraph.runs.map((run: any) => run.text).join("");
const said = (run: any) => {
    const out: any = { text: run.text };
    for (const key of ["script", "level", "rise", "kern", "ligature", "outline"])
        if (run[key] !== undefined && run[key] !== "")
            out[key] = run[key];
    return out;
};

test("Cocoa's kerning, ligatures, baseline, outline and page breaks are read", () => {
    const model = Rtf.parse(sample("cocoa-type"));
    expect(model.paragraphs.map(text)).toEqual(["plain all of it plain nokern up dn sub2 end", "second", "third", "", "fourth", ""]);
    expect(model.paragraphs.map((p: any) => p.page)).toEqual([undefined, undefined, true, undefined, true, undefined]);
    expect(model.paragraphs[0].runs.map(said)).toEqual([
        { text: "plain " },
        { text: "all of it", script: "super", rise: 3, kern: 1, ligature: 0, outline: true },
        { text: " plain " },
        { text: "nokern", kern: 0 },
        { text: " " },
        { text: "up", rise: 2 },
        { text: " " },
        { text: "dn", rise: -3, outline: true },
        { text: " " },
        { text: "sub2", script: "sub", level: 2, ligature: 2 },
        { text: " end" },
    ]);
});

test("written as Cocoa writes them, and read back the same", () => {
    const model = Rtf.parse(sample("cocoa-type"));
    const rtf = Rtf.write(model);
    expect(rtf).toContain("\\super\\cf2\\cb3\\kerning1\\expnd4\\expndtw20\\up6\\CocoaLigature0\\outl\\strokewidth60 all of it");
    expect(rtf).toContain("\\expnd0\\expndtw0\\kerning0 nokern");
    expect(rtf).toContain("\\sub2");
    expect(rtf).toContain("second\\page third\\\n\\page fourth");
    const back = Rtf.parse(rtf);
    expect(back.paragraphs.map((p: any) => [text(p), p.page])).toEqual(model.paragraphs.map((p: any) => [text(p), p.page]));
    expect(back.paragraphs[0].runs.map(said)).toEqual(model.paragraphs[0].runs.map(said));
    // (The room between letters to the twentieth of a point, rounded down as Cocoa does.)
    const kerned = Rtf.write({ view: null, paragraphs: [Object.assign({}, model.paragraphs[1], {
        runs: [Object.assign({}, model.paragraphs[1].runs[0], { kern: -0.16 }), Object.assign({}, model.paragraphs[1].runs[0], { kern: 0.16 })] })] });
    expect(kerned).toContain("\\kerning1\\expnd-1\\expndtw-4 second\\kerning1\\expnd0\\expndtw3 second");
});

test("a paragraph's writing direction", () => {
    const model = Rtf.parse(sample("cocoa-direction"));
    expect(model.paragraphs.map((p: any) => [text(p), p.direction, p.align])).toEqual([
        ["Hello world again", undefined, "left"], ["second", undefined, "left"], ["third", undefined, "left"], ["fourth", "rtl", "left"]]);
    const rtl = Object.assign({}, model.paragraphs[3], { align: "right" }), ltr = Object.assign({}, model.paragraphs[1], { direction: "ltr" });
    const rtf = Rtf.write({ view: null, paragraphs: [rtl, ltr, model.paragraphs[2]] });
    expect(rtf).toContain("\\rtlpar\\qr\\partightenfactor0");
    expect(rtf).toContain("\\tx6720\\partightenfactor0");
    expect(rtf).toContain("\\pardirnatural\\partightenfactor0");
    expect(Rtf.parse(rtf).paragraphs.map((p: any) => [p.direction, p.align])).toEqual([["rtl", "right"], [undefined, "left"], [undefined, "left"]]);
});

test("how the window showed it: wrapped to pages, its size, not to be edited", () => {
    const model = Rtf.parse(sample("cocoa-view"));
    expect([model.paged, model.zoom, model.readOnly, model.view]).toEqual([true, 150, true, { width: 600, height: 400 }]);
    const rtf = Rtf.write(model);
    expect(rtf).toContain("\\cocoartf2822\n\\readonlydoc1\\cocoatextscaling0");
    expect(rtf).toContain("\\vieww12000\\viewh8000\\viewkind1\\viewscale150\n");
    const plain = Rtf.parse(sample("cocoa-plain"));
    expect([plain.paged, plain.zoom, plain.readOnly]).toEqual([undefined, undefined, undefined]);
    expect(Rtf.write(plain)).toContain("\\viewkind0\n");
});

// A model as each format keeps it: a Word document and an OpenDocument
// text have no ligatures and no levels; a web page neither, nor a page
// break; its kerning is none where it isn't said (as Cocoa reads one).
const model = () => {
    const from = Rtf.parse(sample("cocoa-type"));
    from.paragraphs[4].direction = "rtl";
    from.paragraphs[4].align = "right";
    return from;
};
const looks = (m: any, keys: string[]) => m.paragraphs.filter((p: any) => text(p) !== "").map((p: any) => ({
    text: text(p), page: p.page, direction: p.direction, align: p.align,
    runs: p.runs.map((run: any) => { const all = said(run); const out: any = {}; for (const k of ["text"].concat(keys)) if (all[k] !== undefined) out[k] = all[k]; return out; }) }));

test("a Word document keeps kerning, the baseline, an outline, page breaks and direction", () => {
    const written = Docx.write(model());
    const xml = written.parts["word/document.xml"];
    expect(xml).toContain("<w:outline/>");
    expect(xml).toContain('<w:spacing w:val="20"/><w:position w:val="6"/>');
    expect(xml).toContain('<w:spacing w:val="0"/>');
    expect(xml).toContain('<w:r><w:br w:type="page"/></w:r>');
    expect(xml).toContain("<w:bidi/>");
    const keys = ["script", "rise", "kern", "outline"];
    expect(looks(Docx.parse(written.parts), keys)).toEqual(looks(model(), keys));
    // As Cocoa writes a page break: in the paragraph it ends.
    const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
    const cocoa = Docx.parse({ "word/document.xml": `<w:document ${w}><w:body><w:p><w:r><w:t>second</w:t><w:br w:type="page"/><w:t>third</w:t></w:r></w:p>`
        + `<w:p><w:r><w:t></w:t><w:br w:type="page"/><w:t>fourth</w:t></w:r></w:p><w:p><w:pPr><w:pageBreakBefore/></w:pPr><w:r><w:t>fifth</w:t></w:r></w:p></w:body></w:document>` });
    expect(cocoa.paragraphs.map((p: any) => [text(p), p.page])).toEqual([["second", undefined], ["third", true], ["fourth", true], ["fifth", true]]);
});

test("an OpenDocument text keeps them too", () => {
    const written = Odt.write(model());
    const xml = written.parts["content.xml"];
    expect(xml).toContain('style:text-outline="true"');
    expect(xml).toContain('fo:letter-spacing="1pt"');
    expect(xml).toContain('fo:letter-spacing="0pt" style:letter-kerning="false"');
    expect(xml).toContain('style:text-position="17% 100%"');
    expect(xml).toContain('fo:break-before="page"');
    expect(xml).toContain('style:writing-mode="rl-tb"');
    // (A baseline moved is kept as a share of the size: to the half point.
    // Raised and superscript at once is superscript alone there.)
    const keys = ["script", "rise", "kern", "outline"];
    const was = looks(model(), keys);
    delete was[0].runs[1].rise;
    expect(looks(Odt.parse(written.parts), keys)).toEqual(was);
    // Cocoa's own way of saying a baseline moved: a measure.
    const cocoa = Odt.parse({ "content.xml": xml.replace('style:text-position="17% 100%"', 'style:text-position="2.0pt 100%"') });
    expect(looks(cocoa, ["rise"])[0].runs[5]).toEqual({ text: "up", rise: 2 });
});

test("a web page keeps them as Cocoa writes them", () => {
    const html = Html.write(model(), { preserve: true });
    expect(html).toContain("vertical-align: 2.0px");
    expect(html).toContain("letter-spacing: 1.0px");
    expect(html).toContain("font-kerning: none");
    expect(html).toContain("font-variant-ligatures: no-common-ligatures");
    expect(html).toContain("color: rgba(0, 0, 0, 0); -webkit-text-stroke: 0.36px");
    expect(html).toContain('<p dir="rtl"');
    const back = Html.parse(html, "");
    const keys = ["script", "rise", "outline"];
    const was = looks(model(), keys).map((p: any) => Object.assign(p, { page: undefined }));
    expect(looks(back, keys)).toEqual(was);
    const runs = back.paragraphs[0].runs;
    expect(runs.map((run: any) => run.kern)).toEqual([0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
    expect([runs[1].ligature, runs[9].ligature]).toEqual([0, undefined]);
});
