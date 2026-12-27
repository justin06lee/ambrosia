import { expect, test } from "bun:test";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
// @ts-ignore: a plain module, shared with the QML
import * as View from "./qml/view.mjs";

const chrome = { side: 0, toolbar: 52, margin: 26, beside: 96, minWidth: 480, minHeight: 300 };
const screen = { width: 1880, height: 950 };

test("fit takes the tighter of the two ways", () => {
    expect(View.fit(1000, 500, 500, 500)).toBe(0.5);
    expect(View.fit(500, 1000, 500, 500)).toBe(0.5);
    expect(View.fit(100, 100, 400, 300)).toBe(3);
    expect(View.fit(0, 100, 400, 300)).toBe(1);
});

test("two steps in double the size, and stepping stops at actual size", () => {
    expect(View.zoomed(View.zoomed(1, 1, 0.1, 16), 1, 0.1, 16)).toBeCloseTo(2);
    expect(View.zoomed(0.8, 1, 0.1, 16)).toBe(1);
    expect(View.zoomed(1.3, -1, 0.1, 16)).toBe(1);
    expect(View.zoomed(1, -1, 0.1, 16)).toBeCloseTo(Math.SQRT1_2);
});

test("zoom stays within its limits", () => {
    expect(View.zoomed(15, 1, 0.1, 16)).toBe(16);
    expect(View.zoomed(0.11, -1, 0.1, 16)).toBe(0.1);
});

test("pages lie one under another, a turned one on its side", () => {
    const sizes = [{ width: 612, height: 792 }, { width: 612, height: 792 }, { width: 612, height: 792 }];
    const plan = View.layout(sizes, {}, 1, 10);
    expect(plan.tops).toEqual([0, 802, 1604]);
    expect(plan.width).toBe(612);
    expect(plan.height).toBe(2396);
    const turned = View.layout(sizes, { 1: 1 }, 0.5, 10);
    expect(turned.tops).toEqual([0, 406, 722]);
    expect(turned.width).toBe(396);
    expect(View.layout([], {}, 1, 10).height).toBe(0);
});

test("two pages to a row, and a row alone", () => {
    const sizes = [{ width: 600, height: 800 }, { width: 600, height: 800 }, { width: 600, height: 400 }, { width: 300, height: 800 }, { width: 600, height: 800 }];
    const one = View.layout(sizes.slice(0, 2), {}, 1, 10);
    expect(one.lefts).toEqual([0, 0]);
    const two = View.layout(sizes, {}, 1, 10, 2);
    expect(two.width).toBe(1210);
    expect(two.tops).toEqual([0, 0, 1010, 810, 1620]);
    // The second row is narrower (600 + 10 + 300) and sits in the middle;
    // the last page keeps the left place of a full row.
    expect(two.lefts).toEqual([0, 610, 150, 760, 0]);
    expect(two.height).toBe(2420);
    const alone = View.layout(sizes, {}, 1, 10, 2, 1);
    expect(alone.width).toBe(910);
    expect(alone.height).toBe(800);
    expect(alone.tops[2]).toBe(200);
    expect(alone.lefts.slice(2, 4)).toEqual([0, 610]);
    const single = View.layout(sizes, {}, 0.5, 10, 1, 2);
    expect(single.width).toBe(300);
    expect(single.height).toBe(200);
    expect(View.rowCount(5, 2)).toBe(3);
    expect(View.rowCount(5, 1)).toBe(5);
    expect(View.rowSize(sizes, {}, 2, 2)).toEqual({ width: 900, height: 800 });
    expect(View.rowSize(sizes, {}, 2, 4)).toEqual({ width: 1200, height: 800 });
    expect(View.rowSize(sizes, { 2: 1 }, 1, 2)).toEqual({ width: 400, height: 600 });
});

test("the page at a height", () => {
    const tops = [0, 802, 1604];
    expect(View.pageAt(tops, 0)).toBe(0);
    expect(View.pageAt(tops, 801)).toBe(0);
    expect(View.pageAt(tops, 802)).toBe(1);
    expect(View.pageAt(tops, 5000)).toBe(2);
    expect(View.pageAt(tops, -40)).toBe(0);
    expect(View.pageAt([], 10)).toBe(0);
});

test("zooming holds the point under the pointer, inside the content", () => {
    // Half way along 1000, shown from 0 in a view of 400: the middle stays in the middle.
    expect(View.hold(0.5, 2000, 0, 200, 400, 2000)).toBe(800);
    expect(View.hold(0, 2000, 0, 200, 400, 2000)).toBe(0);
    expect(View.hold(1, 2000, 0, 200, 400, 2000)).toBe(1600);
});

test("a picture opens at its own size, as a Mac's Preview measured", () => {
    // 1200 by 750 opened in a window 1200 by 854 there.
    expect(View.pictureWindow({ width: 1200, height: 750 }, screen, chrome)).toEqual({ zoom: 1, width: 1200, height: 854 });
});

test("a picture too large for the screen opens fitted, a small one in the smallest window", () => {
    const large = View.pictureWindow({ width: 4000, height: 3000 }, screen, chrome);
    expect(large.zoom).toBeCloseTo(846 / 3000);
    expect(large.height).toBe(950);
    expect(View.pictureWindow({ width: 32, height: 32 }, screen, chrome)).toEqual({ zoom: 1, width: 480, height: 300 });
});

test("a PDF opens at actual size beside its sidebar, as a Mac's Preview measured", () => {
    // Three Letter pages opened 913 wide there, the sidebar 205 of it.
    const opened = View.pagesWindow({ width: 612, height: 792 }, 2396, screen, { ...chrome, side: 205 });
    expect(opened.zoom).toBe(1);
    expect(opened.width).toBe(913);
    expect(opened.height).toBe(950);
    expect(View.pagesWindow({ width: 612, height: 792 }, 792, screen, chrome).height).toBe(844);
});

test("pictures open together, PDFs each in a window of its own", () => {
    const isPdf = (file: string) => file.endsWith(".pdf");
    expect(View.groups(["a.png", "b.pdf", "c.jpg", "d.pdf"], isPdf)).toEqual([["a.png", "c.jpg"], ["b.pdf"], ["d.pdf"]]);
    expect(View.groups(["b.pdf"], isPdf)).toEqual([["b.pdf"]]);
    expect(View.groups([], isPdf)).toEqual([]);
    expect(View.groups(["a.png", "b.pdf", "c.jpg"], isPdf, true)).toEqual([["a.png"], ["c.jpg"], ["b.pdf"]]);
});

test("a PDF at the size of its printout: the screen's density over 72", () => {
    expect(View.printScale(96 / 25.4)).toBeCloseTo(96 / 72, 6);
    expect(View.printScale(109 / 25.4)).toBeCloseTo(109 / 72, 6);
    // No density worth believing: a point for a point.
    expect(View.printScale(0)).toBe(1);
    expect(View.printScale(40)).toBe(1);
});

test("two pages book cover order puts page 0 solo on the right, then pairs 1-2 and 3-4", () => {
    const sizes = [
        { width: 600, height: 800 },
        { width: 600, height: 800 },
        { width: 600, height: 800 },
        { width: 600, height: 800 },
    ];
    expect(View.rowCount(4, 2, true)).toBe(3);
    expect(View.rowOf(0, 2, true)).toBe(0);
    expect(View.rowOf(1, 2, true)).toBe(1);
    expect(View.rowOf(2, 2, true)).toBe(1);
    expect(View.rowOf(3, 2, true)).toBe(2);
    expect(View.rowRange(0, 4, 2, true)).toEqual([0, 0]);
    expect(View.rowRange(1, 4, 2, true)).toEqual([1, 2]);
    expect(View.rowRange(2, 4, 2, true)).toEqual([3, 3]);
    const cover = View.layout(sizes, {}, 1, 10, 2, -1, true);
    expect(cover.width).toBe(1210);
    expect(cover.lefts).toEqual([610, 0, 610, 0]);
    expect(cover.tops).toEqual([0, 810, 810, 1620]);
    expect(View.layout(sizes, {}, 1, 10, 0).tops.length).toBe(4);
    expect(View.pageAt([], 50)).toBe(0);
});

test("control honesty: Preview Toolbar Markup matches canMarkup and every writable Settings Prefs key is consumed", () => {
    const qmlDir = join(import.meta.dir, "qml");
    const tb = readFileSync(join(qmlDir, "Toolbar.qml"), "utf8");
    expect(tb).toContain("usable: toolbar.ready && toolbar.window.canMarkup");
    expect(tb).not.toContain("toolbar.window.canMarkup || toolbar.window.pdf");

    const sw = readFileSync(join(qmlDir, "SettingsWindow.qml"), "utf8");
    const writtenKeys = new Set<string>();
    for (const m of sw.matchAll(/Prefs\.([a-zA-Z0-9_]+)\s*=/g))
        writtenKeys.add(m[1]!);
    const allQml = readdirSync(qmlDir)
        .filter(f => f.endsWith(".qml") && f !== "SettingsWindow.qml")
        .map(f => readFileSync(join(qmlDir, f), "utf8"))
        .join("\n");
    // Strip the property alias/declaration lines in Prefs.qml so we only check real runtime consumers.
    const consumerSrc = allQml.replace(/^\s*property\s+.*$/gm, "");
    for (const key of writtenKeys) {
        const re = new RegExp(`\\b(?:Prefs\\.)?${key}\\b`);
        expect(re.test(consumerSrc)).toBe(true);
    }
    expect(sw).not.toContain("Prefs.show3DBounds");
});

test("AdjustColorCard: real histogram Auto Levels, clamped levels drag, and honest disabled eyedropper", async () => {
    const { computeAutoLevels, clampLevels } = await import(join(import.meta.dir, "qml/adjust.mjs"));

    // Empty / missing histogram does not apply bogus hardcoded values
    expect(computeAutoLevels({}).ok).toBe(false);

    // Narrow mid-range histogram (bins 16..48 of 64) stretches to ~0.25..0.76
    const bins = new Array(64).fill(0);
    for (let i = 16; i <= 48; ++i) bins[i] = 1;
    const res = computeAutoLevels({ r: bins, g: bins, b: bins });
    expect(res.ok).toBe(true);
    expect(res.levelLow).toBeGreaterThan(0.2);
    expect(res.levelLow).toBeLessThan(0.3);
    expect(res.levelHigh).toBeGreaterThan(0.7);
    expect(res.levelHigh).toBeLessThan(0.8);

    // Clamping preserves ordering with minimum 0.05 gap
    expect(clampLevels("low", 0.9, 0.0, 0.5, 1.0).levelLow).toBeCloseTo(0.45, 5);
    expect(clampLevels("high", 0.1, 0.0, 0.5, 1.0).levelHigh).toBeCloseTo(0.55, 5);
    expect(clampLevels("mid", 0.0, 0.2, 0.5, 0.8).levelMid).toBeCloseTo(0.25, 5);

    const card = readFileSync(join(import.meta.dir, "qml/AdjustColorCard.qml"), "utf8");
    expect(card).toContain("Adjust.computeAutoLevels(histogramData)");
    expect(card).toContain("Adjust.clampLevels(");
    expect(card).toContain("White balance eyedropper (not available)");
    expect(card).not.toContain("onClicked: { sheet.temperature = 5000.0; sheet.tint = 0.0; }");
});
