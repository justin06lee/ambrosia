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
});
