import { expect, test } from "bun:test";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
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

test("AdjustColorCard Levels handles drag smoothly with real mouse events, preserve grab offset, and never rebuild delegates", () => {
    const root = join(import.meta.dir, "..");
    const runner = "/opt/homebrew/bin/qmltestrunner";
    const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-adjust-"));
    try {
        const tst = join(dir, "tst_adjust_color.qml");
        writeFileSync(
            tst,
            `import QtQuick
import QtTest
import "file://${join(root, "preview-app/qml")}" as Prev

Item {
    width: 400
    height: 600

    QtObject {
        id: fakeWin
        property QtObject view: QtObject {
            property int applyCalls: 0
            function applyColor(p, first) { applyCalls += 1; return true; }
        }
    }

    Prev.AdjustColorCard {
        id: card
        width: 328
        height: 540
        window: fakeWin
        cardShadow: false
    }

    TestCase {
        name: "AdjustColorLevelsDrag"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_mid_drag_preserves_grab_offset_and_does_not_rebuild() {
            card.open();
            wait(20);
            const mid = findByName(card, "levelHandle_mid");
            verify(mid !== null, "levelHandle_mid exists");
            compare(card.levelLow, 0.0);
            compare(card.levelMid, 0.5);
            compare(card.levelHigh, 1.0);

            // Press 3 px off-centre to the right in card coordinates: value must NOT jump on press.
            const p0 = mid.mapToItem(card, mid.width / 2 + 3, mid.height / 2);
            mousePress(card, p0.x, p0.y, Qt.LeftButton);
            wait(20);
            verify(Math.abs(card.levelMid - 0.5) < 1e-6, "off-centre press must not move levelMid: " + card.levelMid);

            // Drag +50 px right in fixed card coordinates; handle must survive (no Repeater rebuild).
            for (let dx = 10; dx <= 50; dx += 10) {
                mouseMove(card, p0.x + dx, p0.y);
                wait(10);
            }
            mouseRelease(card, p0.x + 50, p0.y, Qt.LeftButton);
            wait(60);

            // Track width is 268 px -> +50 px = +0.1866 => ~0.6866
            verify(Math.abs(card.levelMid - (0.5 + 50.0 / 268.0)) < 0.015, "levelMid dragged to ~0.687, got " + card.levelMid);
            verify(findByName(card, "levelHandle_mid") === mid, "mid handle delegate was not recreated during drag");
            verify(fakeWin.view.applyCalls > 0, "applyColor called after drag");
        }

        function test_low_and_high_clamping() {
            card.open();
            wait(20);

            const low = findByName(card, "levelHandle_low");
            const high = findByName(card, "levelHandle_high");
            verify(low !== null && high !== null);

            // Drag low handle past mid (+220 px): must clamp to levelMid - 0.05 = 0.45
            const pLow = low.mapToItem(card, low.width / 2, low.height / 2);
            mousePress(card, pLow.x, pLow.y, Qt.LeftButton);
            mouseMove(card, pLow.x + 220, pLow.y);
            mouseRelease(card, pLow.x + 220, pLow.y, Qt.LeftButton);
            wait(20);
            verify(Math.abs(card.levelLow - 0.45) < 0.01, "low clamped to 0.45, got " + card.levelLow);

            // Drag high handle past mid (-220 px): must clamp to levelMid + 0.05 = 0.55
            const pHigh = high.mapToItem(card, high.width / 2, high.height / 2);
            mousePress(card, pHigh.x, pHigh.y, Qt.LeftButton);
            mouseMove(card, pHigh.x - 220, pHigh.y);
            mouseRelease(card, pHigh.x - 220, pHigh.y, Qt.LeftButton);
            wait(20);
            verify(Math.abs(card.levelHigh - 0.55) < 0.01, "high clamped to 0.55, got " + card.levelHigh);
        }
    }
}
`,
        );
        const run = spawnSync(
            runner,
            [
                "-platform", "offscreen",
                "-import", join(root, "dist/qml"),
                "-import", join(root, "tools/qmlshot/stubs"),
                "-input", dir,
            ],
            { encoding: "utf8", timeout: 20000 },
        );
        if (run.status !== 0) {
            throw new Error(`qmltestrunner AdjustColorCard failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
        }
        expect(run.stdout).toContain("PASS   : qmltestrunner::AdjustColorLevelsDrag::test_mid_drag_preserves_grab_offset_and_does_not_rebuild()");
        expect(run.stdout).toContain("PASS   : qmltestrunner::AdjustColorLevelsDrag::test_low_and_high_clamping()");
        expect(run.stderr).not.toContain("ReferenceError");
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
});

test("PdfEncryptionViewerPane reflects real per-permission flags and gates Edit button with real mouse clicks", () => {
    const root = join(import.meta.dir, "..");
    const runner = "/opt/homebrew/bin/qmltestrunner";
    const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-encview-"));
    try {
        writeFileSync(
            join(dir, "tst_encview.qml"),
            `import QtQuick
import QtTest
import "file://${join(root, "preview-app/qml")}" as Prev

Item {
    width: 340
    height: 430
    property int edits: 0

    Prev.PdfEncryptionViewerPane {
        id: pane
        canEdit: false
        allowPrinting: false
        allowCopying: true
        onEditClicked: edits += 1
    }

    TestCase {
        name: "PdfEncryptionViewerInteractive"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_permissions_and_edit_button() {
            const printBadge = findByName(pane, "permBadge_printing");
            const copyBadge = findByName(pane, "permBadge_copying");
            const editBtn = findByName(pane, "editBtn");
            verify(printBadge !== null && copyBadge !== null && editBtn !== null);

            compare(printBadge.isAllowed, false);
            compare(copyBadge.isAllowed, true);
            verify(printBadge.Accessible.name.indexOf("Not allowed") >= 0);
            verify(copyBadge.Accessible.name.indexOf("Allowed") >= 0);

            // Disabled Edit button ignores real mouse click
            compare(editBtn.enabled, false);
            mouseClick(editBtn, editBtn.width / 2, editBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(edits, 0);

            // Enabling canEdit lets real mouse click emit editClicked
            pane.canEdit = true;
            wait(15);
            compare(editBtn.enabled, true);
            mouseClick(editBtn, editBtn.width / 2, editBtn.height / 2, Qt.LeftButton);
            wait(15);
            compare(edits, 1);
        }
    }
}
`,
        );
        const run = spawnSync(
            runner,
            [
                "-platform", "offscreen",
                "-import", join(root, "dist/qml"),
                "-import", join(root, "tools/qmlshot/stubs"),
                "-input", dir,
            ],
            { encoding: "utf8", timeout: 20000 },
        );
        if (run.status !== 0) {
            throw new Error(`qmltestrunner PdfEncryptionViewerPane failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
        }
        expect(run.stdout).toContain("PASS   : qmltestrunner::PdfEncryptionViewerInteractive::test_permissions_and_edit_button()");
        expect(run.stderr).not.toContain("ReferenceError");
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
});

test("Round TB: PdfEncryptionViewerPane (Inspector Encryption tab) & SearchBanner are reachable and interactive via real qmltestrunner clicks", async () => {
    const root = join(import.meta.dir, "..");
    const { scanReachability } = await import(join(root, "tools/reachability.ts"));
    const reach = scanReachability(root);
    expect(reach.reachableSet.has("preview-app/qml/PdfEncryptionViewerPane.qml")).toBe(true);
    expect(reach.reachableSet.has("preview-app/qml/SearchBanner.qml")).toBe(true);

    const runner = "/opt/homebrew/bin/qmltestrunner";
    const dir = mkdtempSync(join(tmpdir(), "ambrosia-qmltest-tb-preview-"));
    try {
        writeFileSync(
            join(dir, "tst_tb_preview.qml"),
            `import QtQuick
import QtTest
import "file://${join(root, "preview-app/qml")}" as Prev

Item {
    width: 800
    height: 500

    property int prevs: 0
    property int nexts: 0
    property int dones: 0

    Prev.SearchBanner {
        id: banner
        width: 761
        matchSummary: "5 matches"
        onPrevMatch: prevs += 1
        onNextMatch: nexts += 1
        onDoneClicked: dones += 1
    }

    Prev.PdfEncryptionViewerPane {
        id: encPane
        y: 40
        permissionsKnown: false
        allowPrinting: false
        allowCopying: false
        canEdit: false
    }

    TestCase {
        name: "PreviewWiredRoundTB"
        when: windowShown

        function findByName(item, name) {
            if (!item) return null;
            if (item.objectName === name) return item;
            const kids = item.children || [];
            for (let i = 0; i < kids.length; ++i) {
                const hit = findByName(kids[i], name);
                if (hit) return hit;
            }
            return null;
        }

        function test_search_banner_and_unknown_permissions() {
            const rankBtn = findByName(banner, "rankBtn");
            const orderBtn = findByName(banner, "orderBtn");
            const prevBtn = findByName(banner, "prevMatchBtn");
            const nextBtn = findByName(banner, "nextMatchBtn");
            const doneBtn = findByName(banner, "doneBtn");
            verify(rankBtn && orderBtn && prevBtn && nextBtn && doneBtn);

            compare(banner.sortMode, 0);
            mouseClick(orderBtn, orderBtn.width / 2, orderBtn.height / 2, Qt.LeftButton);
            compare(banner.sortMode, 1);
            mouseClick(rankBtn, rankBtn.width / 2, rankBtn.height / 2, Qt.LeftButton);
            compare(banner.sortMode, 0);

            mouseClick(nextBtn, nextBtn.width / 2, nextBtn.height / 2, Qt.LeftButton);
            mouseClick(prevBtn, prevBtn.width / 2, prevBtn.height / 2, Qt.LeftButton);
            mouseClick(doneBtn, doneBtn.width / 2, doneBtn.height / 2, Qt.LeftButton);
            compare(nexts, 1);
            compare(prevs, 1);
            compare(dones, 1);

            // Unknown permissions render Unknown (not Allowed/Not allowed)
            const printBadge = findByName(encPane, "permBadge_printing");
            verify(printBadge !== null);
            compare(printBadge.isKnown, false);
            verify(printBadge.Accessible.name.indexOf("Unknown") >= 0);
        }
    }
}
`,
        );
        const run = spawnSync(
            runner,
            [
                "-platform", "offscreen",
                "-import", join(root, "dist/qml"),
                "-import", join(root, "tools/qmlshot/stubs"),
                "-input", dir,
            ],
            { encoding: "utf8", timeout: 20000 },
        );
        if (run.status !== 0)
            throw new Error(`qmltestrunner PreviewWiredRoundTB failed (${run.status}):\nstdout=${run.stdout}\nstderr=${run.stderr}`);
        expect(run.stdout).toContain("PASS   : qmltestrunner::PreviewWiredRoundTB::test_search_banner_and_unknown_permissions()");
        expect(run.stderr).not.toContain("ReferenceError");
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
});
