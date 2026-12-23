import { describe, expect, test } from "bun:test";
import * as Markup from "./qml/markup.mjs";

const style = { color: "#e0312f", width: 3, fill: "", size: 18 };

describe("a new mark", () => {
    test("stands in the middle of what is seen", () => {
        expect(Markup.made("line", 200, 100, 120, style)).toEqual({ kind: "line", color: "#e0312f", width: 3, x1: 140, y1: 100, x2: 260, y2: 100 });
        expect(Markup.made("rect", 200, 100, 120, style)).toEqual({ kind: "rect", color: "#e0312f", width: 3, x: 140, y: 60, w: 120, h: 80, fill: "" });
        const words = Markup.made("text", 200, 100, 120, style);
        expect(words.text).toBe("Text");
        expect([words.x, words.w, words.size]).toEqual([140, 120, 18]);
    });
});

describe("what a press lands on", () => {
    const line = { kind: "line", color: "red", width: 4, x1: 10, y1: 10, x2: 110, y2: 10 };
    const box = { kind: "rect", color: "red", width: 2, x: 20, y: 40, w: 100, h: 60, fill: "" };
    const oval = { kind: "oval", color: "red", width: 2, x: 200, y: 40, w: 100, h: 60, fill: "" };
    const words = { kind: "text", color: "red", width: 0, x: 20, y: 200, w: 80, h: 24, text: "Hi", size: 18 };
    const sketch = { kind: "sketch", color: "red", width: 2, points: [300, 300, 320, 310, 340, 300] };

    test("a line within its width, and a little more", () => {
        expect(Markup.on(line, 60, 12, 0)).toBe(true);
        expect(Markup.on(line, 60, 15, 0)).toBe(false);
        expect(Markup.on(line, 60, 15, 4)).toBe(true);
        expect(Markup.on(line, 120, 10, 4)).toBe(false);
    });
    test("a box by its edge, or anywhere when filled", () => {
        expect(Markup.on(box, 20, 70, 2)).toBe(true);
        expect(Markup.on(box, 70, 70, 2)).toBe(false);
        expect(Markup.on(Object.assign({}, box, { fill: "blue" }), 70, 70, 2)).toBe(true);
        expect(Markup.on(box, 140, 70, 2)).toBe(false);
    });
    test("an oval by its edge", () => {
        expect(Markup.on(oval, 200, 70, 2)).toBe(true);
        expect(Markup.on(oval, 250, 40, 2)).toBe(true);
        expect(Markup.on(oval, 250, 70, 2)).toBe(false);
        expect(Markup.on(oval, 202, 42, 2)).toBe(false);
        expect(Markup.on(Object.assign({}, oval, { fill: "blue" }), 250, 70, 2)).toBe(true);
    });
    test("words in their box, a sketch along its line", () => {
        expect(Markup.on(words, 50, 210, 0)).toBe(true);
        expect(Markup.on(words, 150, 210, 0)).toBe(false);
        expect(Markup.on(sketch, 310, 305, 1)).toBe(true);
        expect(Markup.on(sketch, 320, 290, 1)).toBe(false);
    });
    test("the topmost of those under the pointer", () => {
        const over = Object.assign({}, box, { fill: "blue" });
        expect(Markup.hit([line, box, over], 20, 70, 2)).toBe(2);
        expect(Markup.hit([line, box], 60, 10, 2)).toBe(0);
        expect(Markup.hit([line, box], 400, 400, 2)).toBe(-1);
    });
});

describe("moving and reshaping", () => {
    const line = { kind: "line", color: "red", width: 4, x1: 10, y1: 10, x2: 110, y2: 10 };
    const box = { kind: "rect", color: "red", width: 2, x: 20, y: 40, w: 100, h: 60, fill: "" };
    const sketch = { kind: "sketch", color: "red", width: 2, points: [0, 0, 10, 20, 20, 0] };
    const words = { kind: "text", color: "red", width: 0, x: 20, y: 200, w: 80, h: 24, text: "Hi", size: 18 };

    test("a move takes every point along", () => {
        expect(Markup.moved(line, 5, -5)).toMatchObject({ x1: 15, y1: 5, x2: 115, y2: 5 });
        expect(Markup.moved(box, 5, -5)).toMatchObject({ x: 25, y: 35, w: 100, h: 60 });
        expect(Markup.moved(sketch, 1, 2).points).toEqual([1, 2, 11, 22, 21, 2]);
        expect(sketch.points).toEqual([0, 0, 10, 20, 20, 0]);
    });
    test("a line by its ends", () => {
        expect(Markup.handles(line).map(h => h.name)).toEqual(["a", "b"]);
        expect(Markup.resized(line, "b", 50, 60)).toMatchObject({ x1: 10, y1: 10, x2: 50, y2: 60 });
    });
    test("a box by its corners and sides, never inside out", () => {
        expect(Markup.handles(box).length).toBe(8);
        expect(Markup.resized(box, "se", 150, 120)).toMatchObject({ x: 20, y: 40, w: 130, h: 80 });
        expect(Markup.resized(box, "n", 0, 20)).toMatchObject({ x: 20, y: 20, w: 100, h: 80 });
        expect(Markup.resized(box, "w", 500, 0)).toMatchObject({ x: 119, w: 1 });
    });
    test("a sketch is stretched with its box", () => {
        expect(Markup.bounds(sketch)).toEqual({ x: 0, y: 0, w: 20, h: 20 });
        expect(Markup.resized(sketch, "se", 40, 10).points).toEqual([0, 0, 20, 10, 40, 0]);
    });
    test("words by their sides alone", () => {
        expect(Markup.handles(words).map(h => h.name)).toEqual(["w", "e"]);
        expect(Markup.resized(words, "e", 200, 999)).toMatchObject({ x: 20, y: 200, w: 180, h: 24 });
    });
    test("Shift-constrain snaps lines to 45° and keeps squares/loupes 1:1; loupe zoom clamps", () => {
        const snapped = Markup.resized(line, "b", 110, 22, true);
        expect(snapped.y2).toBe(10); // snapped horizontally to 0°
        const diag = Markup.resized(line, "b", 110, 105, true);
        expect(Math.abs((diag.x2 - diag.x1) - (diag.y2 - diag.y1))).toBeLessThanOrEqual(1); // 45° diagonal
        const sq = Markup.resized(box, "se", 150, 90, true);
        expect(sq.w).toBe(sq.h);
        const loupe = Markup.made("loupe", 100, 100, 80, style);
        const bigLoupe = Markup.resized(loupe, "se", 220, 140, false);
        expect(bigLoupe.w).toBe(bigLoupe.h);
        expect(Markup.styled(loupe, "zoom", 10).zoom).toBe(4.0);
        expect(Markup.styled(loupe, "zoom", 0.5).zoom).toBe(1.25);
    });
});

describe("how a mark is drawn", () => {
    test("paths", () => {
        expect(Markup.outline({ kind: "line", x1: 1, y1: 2, x2: 3, y2: 4 })).toBe("M1 2L3 4");
        expect(Markup.outline({ kind: "rect", x: 1, y: 2, w: 10, h: 5 })).toBe("M1 2h10v5h-10z");
        expect(Markup.outline({ kind: "sketch", points: [0, 0, 10, 10, 20, 0, 30, 10] })).toBe("M0 0Q10 10 15 5Q20 0 25 5L30 10");
        expect(Markup.outline({ kind: "oval", x: 0, y: 0, w: 20, h: 10 })).toBe("M0 5a10 5 0 1 0 20 0a10 5 0 1 0 -20 0z");
    });
    test("an arrow's head ends at the line's end, the line inside it", () => {
        const arrow = { kind: "arrow", width: 2, x1: 0, y1: 0, x2: 100, y2: 0 };
        const head = Markup.head(arrow);
        expect(head.tip).toEqual([100, 0]);
        expect(head.left[0]).toBeCloseTo(86);
        expect(head.left[1]).toBeCloseTo(6.3);
        expect(head.right[1]).toBeCloseTo(-6.3);
        expect(Markup.outline(arrow)).toBe("M0 0L88.8 0");
        expect(Markup.headPath(arrow)).toBe("M100 0L86 6.3L86 -6.3z");
    });
    test("a sketch's points are thinned, its last kept", () => {
        expect(Markup.thinned([0, 0, 1, 0, 2, 0, 5, 0, 6, 0, 6.5, 0], 3)).toEqual([0, 0, 5, 0, 6.5, 0]);
    });
    test("a look is changed only where the kind has it", () => {
        const line = { kind: "line", color: "red", width: 2, x1: 0, y1: 0, x2: 1, y2: 1 };
        expect(Markup.styled(line, "fill", "blue")).toBe(line);
        expect(Markup.styled(line, "width", 5).width).toBe(5);
        expect(Markup.styled({ kind: "rect", fill: "" }, "fill", "blue").fill).toBe("blue");
    });
    test("star, polygon, speech bubble, mask, loupe, and normalized signatures", () => {
        const style = { color: "#e0312f", width: 3, fill: "#ff0", size: 18 };
        for (const kind of ["star", "polygon", "bubble", "mask", "loupe"]) {
            const m = Markup.made(kind, 100, 100, 80, style);
            expect(m.kind).toBe(kind);
            expect(Markup.outline(m).startsWith("M")).toBe(true);
            expect(Markup.bounds(m).w).toBeGreaterThan(0);
        }
        const norm = Markup.normalizeSignature([[10, 20, 60, 40, 110, 20]]);
        expect(norm).toEqual([[0, 0, 0.5, 1, 1, 0]]);
        const sig = Markup.madeSignature(150, 100, 120, norm, style);
        expect(sig.kind).toBe("signature");
        expect(Markup.outline(sig)).toContain("Q");
        expect(Markup.on(sig, 150, 100, 4)).toBe(true);
    });
    test("lassoBounds clamps polygon bounds and lassoSvgPath formats open and closed paths", () => {
        const pts = [10.4, 20.2, 60.8, 25.1, 35.0, 79.6];
        expect(Markup.lassoBounds(pts, 100, 100)).toEqual({ x: 10, y: 20, w: 51, h: 60 });
        expect(Markup.lassoBounds([-5, -2, 120, 90], 100, 80)).toEqual({ x: 0, y: 0, w: 100, h: 80 });
        expect(Markup.lassoSvgPath([10, 20, 30, 40, 20, 50], 2, false)).toBe("M20.0 40.0L60.0 80.0L40.0 100.0");
        expect(Markup.lassoSvgPath([10, 20, 30, 40, 20, 50], 0.5, true)).toBe("M5.0 10.0L15.0 20.0L10.0 25.0Z");
    });
    test("line dashes, double arrowheads, and text style attributes", () => {
        const dbl = Markup.made("arrow", 50, 50, 100, { color: "#e0312f", width: 2, dash: "dashed", ends: "both", size: 18 });
        expect(dbl.dash).toBe("dashed");
        expect(Markup.arrowEnds(dbl)).toBe("both");
        // Double-ended arrow trims BOTH ends and emits two triangle heads
        expect(Markup.outline(dbl)).toBe("M11.2 50L88.8 50");
        expect(Markup.headPath(dbl).split("z").filter(Boolean).length).toBe(2);

        const line = Markup.made("line", 50, 50, 100, { color: "#000", width: 2, size: 18 });
        expect(Markup.arrowEnds(line)).toBe("none");
        expect(Markup.headPath(Markup.styled(line, "ends", "end"))).toContain("M100 50");

        const txt = Markup.made("text", 100, 100, 120, { color: "#000", width: 2, size: 24, bold: true, italic: true, underline: true, align: "center", font: "serif" });
        expect([txt.bold, txt.italic, txt.underline, txt.align, txt.font]).toEqual([true, true, true, "center", "serif"]);
        expect(Markup.styled(txt, "align", "right").align).toBe("right");
        expect(Markup.styled(line, "bold", true)).toBe(line);
    });
});
