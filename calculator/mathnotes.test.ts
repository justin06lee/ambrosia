import { describe, expect, test } from "bun:test";
// @ts-expect-error pure ESM helper shared with QML
import { evaluateExpr, evaluateMathNotes, formatNotesExport } from "./qml/mathnotes.mjs";

describe("Calculator Math Notes", () => {
    test("evaluates arithmetic, percentages, functions, powers, and implicit multiplication", () => {
        expect(evaluateExpr("2 + 3 * 4")).toBe(14);
        expect(evaluateExpr("2^3^2")).toBe(512);
        expect(evaluateExpr("sqrt(3^2 + 4^2)")).toBe(5);
        expect(evaluateExpr("5!")).toBe(120);
        expect(evaluateExpr("18% * 200")).toBeCloseTo(36, 8);
        expect(evaluateExpr("2pi", { pi: Math.PI })).toBeCloseTo(Math.PI * 2, 8);
        expect(evaluateExpr("3(4 + 5)")).toBe(27);
    });

    test("evaluates multi-line variables, trailing '=' lines, and ans chaining", () => {
        const note = [
            "# Monthly budget",
            "rent = 1850",
            "utilities = 140",
            "groceries = 420",
            "total = rent + utilities + groceries",
            "total * 12 =",
            "ans / 365 =",
        ].join("\n");
        const solved = evaluateMathNotes(note, { places: 2, grouped: true });
        expect(solved.lines[0].showInline).toBe(false);
        expect(solved.lines[1].showInline).toBe(false); // plain literal assignment
        expect(solved.lines[4].showInline).toBe(true);
        expect(solved.lines[4].formatted).toBe("2,410");
        expect(solved.lines[5].formatted).toBe("28,920");
        expect(solved.lines[6].formatted).toBe("79.23");
    });

    test("exports formatted math notes with solved answers", () => {
        const note = "price = 80\ntax = 10%\nprice * (1 + tax) =";
        const exported = formatNotesExport(note, { places: 2, grouped: true });
        expect(exported).toContain("price * (1 + tax) = 88");
    });

    test("evaluates currency-prefixed budget notes and sum/avg/hyperbolic/angle functions", () => {
        const budget = "rent = $1,800\nfood = $450\nutilities = $150\nsum(rent, food, utilities) =\navg(rent, food, utilities) =";
        const solved = evaluateMathNotes(budget, { places: 2, grouped: true });
        expect(solved.lines[0].showInline).toBe(false);
        expect(solved.lines[3].formatted).toBe("2,400");
        expect(solved.lines[4].formatted).toBe("800");
        expect(evaluateExpr("hypot(3, 4)")).toBe(5);
        expect(evaluateExpr("pow(2, 10)")).toBe(1024);
        expect(evaluateExpr("min(10, 20, 5)")).toBe(5);
        expect(evaluateExpr("max(10, 20, 5)")).toBe(20);
        expect(evaluateExpr("deg(pi)", { pi: Math.PI })).toBeCloseTo(180, 8);
        expect(evaluateExpr("rad(180)")).toBeCloseTo(Math.PI, 8);
        expect(evaluateExpr("cosh(0)")).toBe(1);
    });

    test("blocks prototype property invocation and deep nesting stack overflow", () => {
        expect(Number.isNaN(evaluateExpr("constructor(1)"))).toBe(true);
        expect(Number.isNaN(evaluateExpr("toString(1)"))).toBe(true);
        const deep = "(".repeat(200) + "1" + ")".repeat(200);
        expect(Number.isNaN(evaluateExpr(deep))).toBe(true);
        const solved = evaluateMathNotes("__proto__ = 7\n__proto__ + 3 =");
        expect(({} as any).polluted).toBeUndefined();
        expect(solved.lines[1].formatted).toBe("10");
    });

    test("supports inline +/- percentages, hex/bin/oct literals, and median/mod/gcd/lcm/clamp", () => {
        expect(evaluateExpr("150 + 20%")).toBeCloseTo(180, 8);
        expect(evaluateExpr("200 - 15%")).toBeCloseTo(170, 8);
        expect(evaluateExpr("0xff + 1")).toBe(256);
        expect(evaluateExpr("0b1010 + 0o10")).toBe(18);
        expect(evaluateExpr("median(10, 2, 8, 4)")).toBe(6);
        expect(evaluateExpr("median(9, 1, 5)")).toBe(5);
        expect(evaluateExpr("mod(-1, 5)")).toBe(4);
        expect(evaluateExpr("gcd(48, 18)")).toBe(6);
        expect(evaluateExpr("lcm(12, 18)")).toBe(36);
        expect(evaluateExpr("clamp(150, 0, 100)")).toBe(100);
    });
});
