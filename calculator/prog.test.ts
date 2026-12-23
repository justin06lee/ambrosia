import { describe, expect, test } from "bun:test";
// @ts-ignore: plain JavaScript, shared with the QML window.
import * as Prog from "./qml/prog.mjs";

// The sums here were typed into a Mac's Calculator in Programmer view
// (macOS 27, 2026-12-03) and say what it said.
const keys = (list: string, from = Prog.start()) => list.split(" ").filter(key => key !== "").reduce((state, key) => Prog.press(state, key), from);
const main = (list: string, from = Prog.start()) => Prog.display(keys(list, from)).main;

describe("typing", () => {
    test("nothing typed is 0 in the base", () => {
        expect(Prog.display(Prog.start()).main).toBe("0₁₆");
        expect(Prog.display(Prog.start(10)).main).toBe("0");
        expect(Prog.display(Prog.start(8)).main).toBe("0₈");
    });
    test("digits join the number; FF and 00 are two at once", () => {
        expect(main("1 2 3 4")).toBe("1234₁₆");
        expect(main("1 FF")).toBe("1FF₁₆");
        expect(main("1 FF 00")).toBe("1FF00₁₆");
        expect(main("00")).toBe("0₁₆");
        expect(main("00 5")).toBe("5₁₆");
    });
    test("a base takes only its digits", () => {
        expect(main("9 A", Prog.start(10))).toBe("9");
        expect(main("7 8 FF", Prog.start(8))).toBe("7₈");
        expect(Prog.allowed(10, "A")).toBe(false);
        expect(Prog.allowed(10, "FF")).toBe(false);
        expect(Prog.allowed(8, "8")).toBe(false);
        expect(Prog.allowed(8, "7")).toBe(true);
        expect(Prog.allowed(16, "F")).toBe(true);
        expect(Prog.allowed(8, "AND")).toBe(true);
    });
    test("no more digits than 64 bits hold", () => {
        expect(main("F F F F F F F F F F F F F F F F F")).toBe("FFFFFFFFFFFFFFFF₁₆");
        expect(main("1 8 4 4 6 7 4 4 0 7 3 7 0 9 5 5 1 6 1 5 9", Prog.start(10))).toBe("18,446,744,073,709,551,615");
        expect(main("1 8 4 4 6 7 4 4 0 7 3 7 0 9 5 5 1 6 1 6", Prog.start(10))).toBe("1,844,674,407,370,955,161");
    });
    test("a number is shown in whatever base is chosen", () => {
        const typed = keys("1 0");
        expect(Prog.display(Prog.withBase(typed, 10)).main).toBe("16");
        expect(main("9", Prog.withBase(typed, 10))).toBe("169");
        expect(Prog.display(Prog.withBase(keys("9", Prog.withBase(typed, 10)), 8)).main).toBe("251₈");
        expect(Prog.display(Prog.withBase(keys("9", Prog.withBase(typed, 10)), 16)).main).toBe("A9₁₆");
    });
    test("delete takes a digit, then the number", () => {
        expect(main("1 2 back")).toBe("1₁₆");
        expect(main("1 2 back back")).toBe("0₁₆");
        expect(main("1 + 2 back")).toBe("1₁₆+");
        expect(main("1 + back")).toBe("1₁₆");
    });
});

describe("the sum as shown", () => {
    test("the four signs stand close, the worded ones apart", () => {
        expect(main("5 AND 3 + 1 NOT X<<Y 1 2 flip8 mod 7 NOR 1")).toBe("5₁₆ AND 3₁₆+NOT 1₁₆ << flip₈(12₁₆) mod 7₁₆ NOR 1₁₆");
        expect(main("1 0 + 1 2 3 4 5 6 7", Prog.start(10))).toBe("10+1,234,567");
    });
    test("a shift by one types its 1, which more digits join", () => {
        expect(main("1 <<")).toBe("1₁₆ << 1₁₆");
        expect(main("1 RoR")).toBe("1₁₆ RoR 1₁₆");
        expect(main("1 0 RoR 1")).toBe("10₁₆ RoR 11₁₆");
        expect(main("1 X<<Y 4")).toBe("1₁₆ << 4₁₆");
    });
    test("NOT and NEG stand before the value, flips around it", () => {
        expect(main("1 NEG")).toBe("NEG 1₁₆");
        expect(main("1 + 2 NOT")).toBe("1₁₆+NOT 2₁₆");
        expect(main("( 1 + 2 ) NOT")).toBe("NOT (1₁₆+2₁₆)");
        expect(main("NEG")).toBe("NEG 0₁₆");
        expect(main("NEG 5")).toBe("NEG 5₁₆");
        expect(main("1 2 3 4 flip8")).toBe("flip₈(1234₁₆)");
        expect(main("flip8")).toBe("flip₈(");
        expect(main("flip8 1 2 3 4")).toBe("flip₈(1234₁₆");
    });
    test("the result stands under the sum that gave it", () => {
        const shown = Prog.display(keys("1 2 3 4 flip8 ="));
        expect(shown.main).toBe("3412₁₆");
        expect(shown.top).toBe("flip₈(1234₁₆)");
        expect(Prog.display(keys("flip8 1 2 3 4 =")).top).toBe("flip₈(1234₁₆)");
    });
});

describe("arithmetic", () => {
    test("whole numbers of 64 bits, without a sign", () => {
        expect(main("1 NEG =")).toBe("FFFFFFFFFFFFFFFF₁₆");
        expect(Prog.display(Prog.withBase(keys("1 NEG ="), 10)).main).toBe("18,446,744,073,709,551,615");
        expect(Prog.display(Prog.withBase(keys("1 NEG ="), 8)).main).toBe("1777777777777777777777₈");
        expect(main("1 NOT =")).toBe("FFFFFFFFFFFFFFFE₁₆");
        expect(main("5 − 9 =")).toBe("FFFFFFFFFFFFFFFC₁₆");
        expect(main("NEG 5 =")).toBe("FFFFFFFFFFFFFFFB₁₆");
        expect(main("F F F F F F F F × F F F F F F F F =")).toBe("FFFFFFFE00000001₁₆");
        expect(main("F F F F F F F F F F F F F F F F × 2 =")).toBe("FFFFFFFFFFFFFFFE₁₆");
        expect(main("1 2 3 4 5 6 7 8 9 × 9 8 7 6 5 4 3 2 1 =", Prog.start(10))).toBe("121,932,631,112,635,269");
    });
    test("division keeps the whole part; by nothing it is 0, and mod leaves the number", () => {
        expect(main("7 ÷ 2 =")).toBe("3₁₆");
        expect(main("7 mod 3 =")).toBe("1₁₆");
        expect(main("7 ÷ 0 =")).toBe("0₁₆");
        expect(main("9 mod 0 =")).toBe("9₁₆");
        expect(main("1 8 4 4 6 7 4 4 0 7 3 7 0 9 5 5 1 6 1 5 ÷ 1 0 0 0 =", Prog.start(10))).toBe("18,446,744,073,709,551");
        expect(main("1 8 4 4 6 7 4 4 0 7 3 7 0 9 5 5 1 6 1 5 mod 1 0 0 0 =", Prog.start(10))).toBe("615");
    });
    test("bits", () => {
        expect(main("7 AND 3 =")).toBe("3₁₆");
        expect(main("5 NOR 3 =")).toBe("FFFFFFFFFFFFFFF8₁₆");
        expect(main("5 XOR 3 =")).toBe("6₁₆");
        expect(main("1 << =")).toBe("2₁₆");
        expect(main("1 X<<Y 4 =")).toBe("10₁₆");
        expect(main("8 0 >> =")).toBe("40₁₆");
        expect(main("1 0 0 X>>Y 4 =")).toBe("10₁₆");
        expect(main("1 RoL =")).toBe("2₁₆");
        expect(main("1 RoR =")).toBe("8000000000000000₁₆");
        expect(main("8 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 RoL =")).toBe("3₁₆");
        expect(main("1 0 RoR 1 XOR 1 =")).toBe("8000000000001₁₆");
        expect(main("1 X<<Y 4 0 =")).toBe("0₁₆");
        expect(main("1 X<<Y 3 F =")).toBe("8000000000000000₁₆");
    });
    test("bytes and words turned end for end, over as many as the value takes", () => {
        expect(main("1 2 3 4 5 6 7 8 flip8 =")).toBe("78563412₁₆");
        expect(main("1 2 3 4 5 6 7 8 flip16 =")).toBe("56781234₁₆");
        expect(main("1 2 3 flip8 =")).toBe("2301₁₆");
        expect(main("1 2 3 4 5 flip16 =")).toBe("23450001₁₆");
        expect(main("1 2 3 4 5 6 7 8 9 A B C flip8 =")).toBe("BC9A78563412₁₆");
        expect(main("1 2 3 4 5 6 7 8 9 A B C flip16 =")).toBe("9ABC56781234₁₆");
        expect(main("1 2 flip8 =")).toBe("12₁₆");
        expect(main("1 2 flip16 =")).toBe("12₁₆");
    });
    test("what binds tighter", () => {
        expect(main("1 + 2 × 3 =")).toBe("7₁₆");
        expect(main("1 + 2 AND 3 =")).toBe("3₁₆");
        expect(main("1 + 2 AND 4 =")).toBe("1₁₆");
        expect(main("8 − 3 AND 1 =")).toBe("7₁₆");
        expect(main("2 × 3 AND 1 =")).toBe("0₁₆");
        expect(main("1 AND 3 × 2 =")).toBe("0₁₆");
        expect(main("9 ÷ 3 AND 1 =")).toBe("1₁₆");
        expect(main("7 mod 3 AND 2 =")).toBe("0₁₆");
        expect(main("7 mod 4 × 2 =")).toBe("6₁₆");
        expect(main("6 OR 1 + 1 =")).toBe("6₁₆");
        expect(main("2 X<<Y 1 + 1 =")).toBe("8₁₆");
        expect(main("1 RoL + 1 =")).toBe("4₁₆");
        expect(main("1 AND 3 X<<Y 1 =")).toBe("2₁₆");
        expect(main("1 X<<Y 3 AND 1 =")).toBe("2₁₆");
        expect(main("1 X<<Y 1 OR 2 =")).toBe("2₁₆");
        expect(main("4 OR 1 X<<Y 1 =")).toBe("6₁₆");
        expect(main("1 XOR 1 X<<Y 1 =")).toBe("3₁₆");
        expect(main("1 + 1 XOR 1 =")).toBe("3₁₆");
        expect(main("6 XOR 3 AND 1 =")).toBe("7₁₆");
        expect(main("6 OR 3 AND 1 =")).toBe("7₁₆");
        expect(main("1 OR 2 XOR 3 =")).toBe("1₁₆");
        expect(main("6 NOR 3 AND 1 =")).toBe("FFFFFFFFFFFFFFF8₁₆");
        expect(main("1 OR 2 NOR 4 =")).toBe("FFFFFFFFFFFFFFF8₁₆");
        expect(main("5 AND 3 + 1 NOT X<<Y 1 2 flip8 mod 7 NOR 1 =")).toBe("E₁₆");
        expect(main("( 1 + 2 ) NOT =")).toBe("FFFFFFFFFFFFFFFC₁₆");
        expect(main("1 + 2 NOT =")).toBe("FFFFFFFFFFFFFFFE₁₆");
    });
});

describe("after a result", () => {
    test("a digit begins a new sum, a sign carries the result on", () => {
        expect(main("( 1 + 2 ) NOT = 7")).toBe("7₁₆");
        expect(main("3 = + 1")).toBe("3₁₆+1₁₆");
        expect(main("1 5 = NOT")).toBe("NOT 15₁₆");
        expect(main("1 5 = NOT =")).toBe("FFFFFFFFFFFFFFEA₁₆");
        expect(main("1 5 = flip8")).toBe("flip₈(15₁₆)");
    });
    test("= with nothing to work out changes nothing", () => {
        const state = keys("1 2 =");
        expect(Prog.press(state, "=")).toBe(state);
        expect(Prog.press(Prog.start(), "=")).toEqual(Prog.start());
    });
});

describe("C and AC", () => {
    test("C takes the number being typed and is AC after", () => {
        expect(Prog.clearLabel(Prog.start())).toBe("AC");
        expect(Prog.clearLabel(keys("4 1"))).toBe("C");
        expect(Prog.clearLabel(keys("1 0 +"))).toBe("C");
        const cleared = keys("1 0 + 2 ac");
        expect(Prog.display(cleared).main).toBe("10₁₆+");
        expect(Prog.clearLabel(cleared)).toBe("AC");
        expect(main("5 =", cleared)).toBe("15₁₆");
        expect(keys("1 0 + 2 ac ac")).toEqual(Prog.start());
        expect(keys("4 1 ac")).toEqual(Prog.start());
        expect(Prog.clearLabel(keys("1 2 ="))).toBe("AC");
        expect(keys("1 2 = ac")).toEqual(Prog.start());
        expect(keys("1 2 ac", Prog.start(10))).toEqual(Prog.start(10));
    });
    test("after C on an operator the key is AC, and typing makes it C again", () => {
        const waiting = keys("1 0 + ac");
        expect(Prog.display(waiting).main).toBe("10₁₆+");
        expect(Prog.clearLabel(waiting)).toBe("AC");
        expect(Prog.clearLabel(keys("7", waiting))).toBe("C");
    });
});

describe("the bits", () => {
    const ones = (state: any) => Prog.bits(state).map((bit: number, at: number) => bit ? 63 - at : -1).filter((bit: number) => bit >= 0);
    test("are the number being typed, or the result", () => {
        expect(ones(keys("4 1"))).toEqual([6, 0]);
        expect(ones(keys("1 0 +"))).toEqual([]);
        expect(ones(keys("1 0 + 1 2 3 4 5 6 7", Prog.start(10)))).toEqual([20, 17, 15, 14, 12, 10, 9, 7, 2, 1, 0]);
        expect(ones(keys("5 AND 3 + 1 NOT X<<Y 1 2 flip8 mod 7 NOR 1 ="))).toEqual([3, 2, 1]);
        expect(Prog.bits(keys("1 NEG =")).every((bit: number) => bit === 1)).toBe(true);
        expect(ones(keys("1 RoR ="))).toEqual([63]);
    });
    test("a click turns one over", () => {
        let state = Prog.toggled(Prog.start(), 0);
        expect(Prog.display(state).main).toBe("1₁₆");
        state = Prog.toggled(state, 4);
        expect(Prog.display(state).main).toBe("11₁₆");
        state = Prog.toggled(state, 0);
        expect(Prog.display(state).main).toBe("10₁₆");
        state = Prog.toggled(state, 63);
        expect(Prog.display(state).main).toBe("8000000000000010₁₆");
        const waiting = Prog.press(state, "+");
        expect(Prog.toggled(waiting, 1)).toBe(waiting);
        expect(Prog.display(Prog.toggled(keys("3 ="), 2)).main).toBe("7₁₆");
    });
});

describe("characters, the clipboard", () => {
    test("the character a value is", () => {
        expect(Prog.character(keys("4 1"), "ascii")).toBe("A");
        expect(Prog.character(keys("4 1"), "unicode")).toBe("A");
        expect(Prog.character(keys("4 1"), "none")).toBe("");
        expect(Prog.character(keys("3 B 1"), "unicode")).toBe("α");
        expect(Prog.character(keys("3 B 1"), "ascii")).toBe("");
        expect(Prog.character(keys("1 F 6 0 0"), "unicode")).toBe("😀");
        expect(Prog.character(keys("A"), "ascii")).toBe("");
        expect(Prog.character(Prog.start(), "ascii")).toBe("");
        expect(Prog.character(keys("D 8 0 0"), "unicode")).toBe("");
    });
    test("Copy takes the digits, Paste a number in the base", () => {
        expect(Prog.copied(keys("1 NEG ="))).toBe("FFFFFFFFFFFFFFFF");
        expect(Prog.copied(Prog.withBase(keys("1 0 0 0"), 10))).toBe("4096");
        expect(Prog.display(Prog.pasted(Prog.start(), " 0xff ")!).main).toBe("FF₁₆");
        expect(Prog.display(Prog.pasted(Prog.start(10), "1,234")!).main).toBe("1,234");
        expect(Prog.pasted(Prog.start(10), "ff")).toBe(null);
        expect(Prog.pasted(Prog.start(), "1FFFFFFFFFFFFFFFF")).toBe(null);
        expect(Prog.display(Prog.pasted(keys("1 +"), "2")!).main).toBe("1₁₆+2₁₆");
        expect(main("3", Prog.pasted(keys("1 +"), "2")!)).toBe("1₁₆+3₁₆");
        expect(Prog.display(Prog.pasted(Prog.start(16), "DEADBEEF₁₆")!).main).toBe("DEADBEEF₁₆");
        expect(Prog.display(Prog.pasted(Prog.start(8), "0o755")!).main).toBe("755₈");
        expect(Prog.display(Prog.pasted(Prog.start(8), "755₈")!).main).toBe("755₈");
        expect(Prog.display(Prog.pasted(Prog.start(10), "-1")!).main).toBe("18,446,744,073,709,551,615");
        expect(Prog.display(Prog.pasted(Prog.start(10), "−1")!).main).toBe("18,446,744,073,709,551,615");
        expect(Prog.display(Prog.pasted(Prog.start(10), "+42")!).main).toBe("42");
        expect(Prog.pasted(Prog.start(10), "0o755")).toBe(null);
    });
    test("invalid bases, prototype keys, and deeply nested expressions do not loop or crash", () => {
        expect(Prog.digits([0, 42], 1)).toBe("0");
        expect(Prog.digits([0, 42], 0)).toBe("0");
        expect(Prog.digits([0, 42], 17)).toBe("0");
        expect(Prog.parsed("10", 1)).toBeNull();
        expect(Prog.parsed("10", 0)).toBeNull();
        const s0 = Prog.start(16);
        expect(Prog.press(s0, "constructor")).toBe(s0);
        expect(Prog.press(s0, "toString")).toBe(s0);
        const r0 = Prog.rpnStart(16);
        expect(Prog.rpnPress(r0, "constructor")).toBe(r0);
        const deep = Array.from({ length: 200 }, () => ({ open: "" })).concat([{ n: [0, 7], typed: true }]);
        expect(Prog.evaluate(deep)).toEqual([0, 0]);
    });
});
