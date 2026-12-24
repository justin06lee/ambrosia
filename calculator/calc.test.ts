import { expect, test } from "bun:test";
// @ts-ignore: plain JavaScript, shared with the QML window.
import * as Calc from "./qml/calc.mjs";

/** Presses keys one after another: "2+3×4=" and the names in brackets ("[ac]"). */
function typed(keys: string, from = Calc.start()) {
  let state = from;
  for (const key of keys.match(/\[[a-z]+\]|./g) ?? [])
    state = Calc.press(state, key.startsWith("[") ? key.slice(1, -1) : key);
  return state;
}
const main = (keys: string) => Calc.display(typed(keys)).main;

test("× and ÷ come before + and −", () => {
  expect(main("2+3×4=")).toBe("14");
  expect(main("10−6÷3=")).toBe("8");
  expect(main("2×3+4×5=")).toBe("26");
});

test("decimals are held to fifteen figures", () => {
  expect(main(".1+.2=")).toBe("0.3");
  expect(main("1÷3=")).toBe("0.33333333");
  expect(main("0.1×3=")).toBe("0.3");
});

test("the display shows the sum as typed, then the result under it", () => {
  expect(main("12")).toBe("12");
  expect(main("1234.50")).toBe("1,234.50");
  expect(main("2+3×")).toBe("2+3×");
  expect(main("0.")).toBe("0.");
  const done = Calc.display(typed("1000×1000="));
  expect(done.main).toBe("1,000,000");
  expect(done.top).toBe("1,000×1,000");
});

test("a percentage is a hundredth, or a share of what it is added to", () => {
  expect(main("50[pct]=")).toBe("0.5");
  expect(main("200+10[pct]=")).toBe("220");
  expect(main("200−10[pct]=")).toBe("180");
  expect(main("200×10[pct]=")).toBe("20");
  expect(main("200+10[pct]")).toBe("200+10%");
});

test("an operator typed twice is the second; a trailing one is dropped", () => {
  expect(main("2+×3=")).toBe("6");
  expect(main("2+3+=")).toBe("5");
  expect(main("×5=")).toBe("0");
});

test("a result is carried into the next sum, or replaced by a digit", () => {
  expect(main("2+3=×4=")).toBe("20");
  expect(main("2+3=7")).toBe("7");
  expect(main("2+3=[neg]")).toBe("−5");
  expect(main("2+3==")).toBe("5");
});

test("delete takes back one key", () => {
  expect(main("123[back]")).toBe("12");
  expect(main("12+[back]")).toBe("12");
  expect(main("12+3[back]")).toBe("12+");
  expect(main("5[pct][back]")).toBe("5");
  expect(main("1[back]")).toBe("0");
  expect(main("1[back][back]")).toBe("0");
});

test("the sign", () => {
  expect(main("5[neg]")).toBe("−5");
  expect(main("5[neg][neg]")).toBe("5");
  expect(main("8×3[neg]=")).toBe("−24");
});

test("what can't be", () => {
  expect(main("1÷0=")).toBe("Not a number");
  expect(main("0÷0=")).toBe("Not a number");
  expect(main("1÷0=+2=")).toBe("2");
});

test("the very large and the very small", () => {
  expect(main("9999999999×9999999999=")).toBe("1e20");
  expect(main("1÷9999999999=")).toBe("1e−10");
  expect(main("1÷8000000=")).toBe("0.00000013");
  expect(Calc.format(1.5e-12)).toBe("1.5e−12");
  expect(Calc.format(-1234567.25)).toBe("−1,234,567.25");
});

test("a number takes fifteen digits and one point", () => {
  expect(main("12345678901234567890")).toBe("123,456,789,012,345");
  expect(main("1.2.3")).toBe("1.23");
  expect(main("007")).toBe("7");
});

test("copy and paste", () => {
  expect(Calc.copied(typed("1000×1000="))).toBe("1000000");
  expect(Calc.copied(typed("12.5"))).toBe("12.5");
  expect(Calc.copied(typed("5[neg]"))).toBe("-5");
  const state = Calc.pasted(typed("2+"), " 1,250.5 ");
  expect(Calc.display(state).main).toBe("2+1,250.5");
  expect(Calc.display(Calc.press(state, "=")).main).toBe("1,252.5");
  expect(Calc.pasted(typed("2+"), "two")).toBeNull();
  // A digit typed after a paste starts the number again.
  expect(Calc.display(typed("7", state)).main).toBe("2+7");
  expect(Calc.display(typed(".5", state)).main).toBe("2+0.5");
});

test("AC clears everything", () => {
  expect(main("2+3[ac][ac]")).toBe("0");
  expect(main("2+3=[ac]4")).toBe("4");
});

/** The same with any name in brackets: "[sin]30=", "2[^]10=", "[m+]". */
function keyed(keys: string, from = Calc.start()) {
  let state = from;
  for (const key of keys.match(/\[[^\]]+\]|./g) ?? [])
    state = Calc.press(state, key.startsWith("[") ? key.slice(1, -1) : key);
  return state;
}
const sci = (keys: string, from = Calc.start()) => Calc.display(keyed(keys, from)).main;

test("brackets come first, and close themselves at =", () => {
  expect(sci("2×(3+4)=")).toBe("14");
  expect(sci("2×(3+4=")).toBe("14");
  expect(Calc.display(keyed("2×(3+4=")).top).toBe("2×(3+4)");
  expect(sci("((2+3)×(4−1))=")).toBe("15");
  expect(sci("2+(=")).toBe("2");
  // ) with nothing open, or nothing in the bracket, isn't taken.
  expect(sci("2)")).toBe("2");
  expect(sci("(")).toBe("(");
  expect(sci("()")).toBe("(");
});

test("a value begun after another multiplies it", () => {
  expect(sci("2(3+4)=")).toBe("14");
  expect(sci("2[pi]")).toBe("2×π");
  expect(sci("(1+1)(2+2)=")).toBe("8");
  expect(sci("[pi]2")).toBe("π×2");
  expect(sci("3[sq]4=")).toBe("36");
});

test("powers, roots and what follows a number", () => {
  expect(sci("5[sq]=")).toBe("25");
  expect(sci("2[cube]=")).toBe("8");
  expect(sci("4[inv]=")).toBe("0.25");
  expect(sci("5[fact]=")).toBe("120");
  expect(sci("0[fact]=")).toBe("1");
  expect(keyed("0.5[fact]=").result).toBeCloseTo(0.886226925452758, 12);
  expect(sci("2[^]10=")).toBe("1,024");
  expect(sci("2[^]3[^]2=")).toBe("512");
  expect(sci("2×3[sq]=")).toBe("18");
  expect(sci("27[root]3=")).toBe("3");
  expect(sci("8[neg][root]3=")).toBe("−2");
  expect(sci("[sqrt]16=")).toBe("4");
  expect(sci("[cbrt]27=")).toBe("3");
  expect(sci("[exp]1=")).toBe("2.71828183");
  expect(sci("[pow10]3=")).toBe("1,000");
  expect(sci("[pow2]8=")).toBe("256");
  expect(sci("3[ypow]2=")).toBe("8");
  expect(sci("8[logy]2=")).toBe("3");
  expect(sci("5[sq]")).toBe("5²");
  expect(sci("[sqrt]16")).toBe("√(16");
  expect(sci("[pow10]3")).toBe("10^(3");
});

test("logarithms and constants", () => {
  expect(sci("[ln][e]=")).toBe("1");
  expect(sci("[log10]1000=")).toBe("3");
  expect(sci("[log2]8=")).toBe("3");
  expect(sci("[pi]=")).toBe("3.14159265");
  expect(sci("2[pi]=")).toBe("6.28318531");
  expect(sci("[ln]0=")).toBe("Not a number");
});

test("angles in degrees, or radians once asked", () => {
  expect(sci("[sin]30=")).toBe("0.5");
  expect(sci("[cos]60=")).toBe("0.5");
  expect(sci("[tan]45=")).toBe("1");
  expect(sci("[sin]180=")).toBe("0");
  expect(sci("[cos]90=")).toBe("0");
  expect(sci("[tan]90=")).toBe("Not a number");
  expect(sci("[asin]1=")).toBe("90");
  expect(sci("[atan]1=")).toBe("45");
  expect(sci("[rad][sin]([pi]÷2)=")).toBe("1");
  expect(sci("[rad][acos]1=")).toBe("0");
  expect(sci("[sinh]0=")).toBe("0");
  expect(sci("[cosh]0=")).toBe("1");
  expect(sci("[atanh]0=")).toBe("0");
  expect(sci("[sin]30")).toBe("sin(30");
  expect(sci("[asin]1")).toBe("sin⁻¹(1");
  // AC keeps the angle's measure.
  expect(keyed("[rad]5[ac]").radians).toBe(true);
});

test("EE types a power of ten", () => {
  expect(sci("1.5[ee]3")).toBe("1.5E3");
  expect(sci("1.5[ee]3=")).toBe("1,500");
  expect(sci("2[ee]3[neg]")).toBe("2E−3");
  expect(sci("2[ee]3[neg]=")).toBe("0.002");
  expect(sci("2[ee]1234")).toBe("2E123");
  expect(sci("2[ee]3[back][back]")).toBe("2");
  expect(sci("2[ee]=")).toBe("2");
});

test("the memory", () => {
  expect(sci("5[m+]3[m+][ac][mr]=")).toBe("8");
  expect(sci("5[m+]2[m-][ac]10×[mr]=")).toBe("30");
  expect(sci("2+3=[m+][ac][mr]")).toBe("5");
  expect(sci("5[m+][mc][ac][mr]=")).toBe("0");
  expect(sci("2+3[m+][ac][mr]=")).toBe("5");
});

test("delete takes back a bracket, a function or a sign as one", () => {
  expect(sci("2×[sin][back]")).toBe("2×");
  expect(sci("5[sq][back]")).toBe("5");
  expect(sci("(2+3)[back]")).toBe("(2+3");
  expect(sci("2[pi][back][back]")).toBe("2");
});

test("a random number is between 0 and 1", () => {
  const got = keyed("[rand]=").result;
  expect(got).toBeGreaterThanOrEqual(0);
  expect(got).toBeLessThan(1);
});

test("the clear key is C while a sum is being typed: it takes the number, and is AC after", () => {
  expect(Calc.clearLabel(Calc.start())).toBe("AC");
  expect(Calc.clearLabel(typed("5"))).toBe("C");
  expect(Calc.clearLabel(typed("12+"))).toBe("C");
  const cleared = typed("12+3[ac]");
  expect(Calc.display(cleared).main).toBe("12+");
  expect(Calc.clearLabel(cleared)).toBe("AC");
  expect(Calc.display(typed("4=", cleared)).main).toBe("16");
  expect(Calc.display(typed("12+3[ac][ac]")).main).toBe("0");
  expect(Calc.clearLabel(typed("12+3="))).toBe("AC");
  expect(Calc.display(typed("12+3=[ac]")).main).toBe("0");
  expect(Calc.clearLabel(typed("7", typed("12+[ac]")))).toBe("C");
  expect(Calc.display(typed("5[ac]")).main).toBe("0");
});

test("a result has as many places as Decimal Places says, eight unless told (a Mac's answers)", () => {
  expect(Calc.format(2 / 3)).toBe("0.66666667");
  expect(Calc.format(2 / 3, 2)).toBe("0.67");
  expect(Calc.format(1 / 2, 2)).toBe("0.5");
  expect(Calc.format(1.23456, 2)).toBe("1.23");
  expect(Calc.format(2 / 3, 15)).toBe("0.666666666666667");
  expect(Calc.format(1 / 3000, 15)).toBe("0.000333333333333");
  expect(Calc.format(1 / 3e9, 15)).toBe("0.000000000333333");
  expect(Calc.format(2 / 3, 0)).toBe("1");
  expect(Calc.format(1 / 3000)).toBe("0.00033333");
  expect(Calc.format(1234.5 * 2.2046226218487757)).toBe("2,721.60662667");
  // What would be rounded away is written with a power of ten.
  expect(Calc.format(1 / 3000, 2)).toBe("3.33e−4");
  expect(Calc.format(1 / 3, 0)).toBe("3e−1");
  expect(Calc.format(1 / 3e9)).toBe("3.33333333e−10");
  // Never more than fifteen figures in all, and a half goes up.
  expect(Calc.format(1234567.123456789, 15)).toBe("1,234,567.12345679");
  expect(Calc.format(0.000000125)).toBe("0.00000013");
  // Typed numbers stay as typed; Copy takes every figure.
  expect(Calc.display(typed("1.23456"), { places: 2, grouped: true }).main).toBe("1.23456");
  expect(Calc.display(typed("1.23456+0="), { places: 2, grouped: true }).main).toBe("1.23");
  expect(Calc.copied(typed("2÷3="))).toBe("0.666666666666667");
  // A result carried on is written to the same places.
  expect(Calc.display(typed("2÷3=×3"), { places: 3, grouped: true }).main).toBe("0.667×3");
});

test("Hide Thousands Separator runs the thousands together, in the sum and in the result", () => {
  const sum = typed("1234567×1000=");
  expect(Calc.display(sum)).toEqual({ main: "1,234,567,000", top: "1,234,567×1,000" });
  expect(Calc.display(sum, { places: 8, grouped: false })).toEqual({ main: "1234567000", top: "1234567×1000" });
  expect(Calc.display(typed("12345"), { places: 8, grouped: false }).main).toBe("12345");
});

test("money has two places; Convert's other line follows the sum as it stands", () => {
  expect(Calc.money(0)).toBe("0.00");
  expect(Calc.money(1234.5)).toBe("1,234.50");
  expect(Calc.money(2 / 3)).toBe("0.67");
  expect(Calc.money(-0.001)).toBe("0.00");
  expect(Calc.money(-12.345)).toBe("−12.35");
  expect(Calc.valueNow(typed("1234.5"))).toBe(1234.5);
  expect(Calc.valueNow(typed("1234.5+1"))).toBe(1235.5);
  expect(Calc.valueNow(typed("1234.5+"))).toBe(1234.5);
  expect(Calc.valueNow(typed("1234.5+1="))).toBe(1235.5);
  expect(Calc.valueNow(Calc.start())).toBe(0);
});

test("pasted accepts currency symbols, leading +, Unicode minus, and grouped spaces/underscores", () => {
  expect(Calc.display(Calc.pasted(Calc.start(), "$1,234.56")!).main).toBe("1,234.56");
  expect(Calc.display(Calc.pasted(Calc.start(), "-$50.25")!).main).toBe("−50.25");
  expect(Calc.display(Calc.pasted(Calc.start(), "$-50.25")!).main).toBe("−50.25");
  expect(Calc.display(Calc.pasted(Calc.start(), "−€1 234.50")!).main).toBe("−1,234.5");
  expect(Calc.display(Calc.pasted(Calc.start(), "₩10,000")!).main).toBe("10,000");
  expect(Calc.display(Calc.pasted(Calc.start(), "+42.5")!).main).toBe("42.5");
  expect(Calc.display(Calc.pasted(Calc.start(), "1_000_000")!).main).toBe("1,000,000");
  expect(Calc.display(Calc.pasted(Calc.start(), "3.33e−4")!).main).toBe("0.000333");
  expect(Calc.pasted(Calc.start(), "1 + 2")).toBeNull();
  expect(Calc.pasted(Calc.start(), "--5")).toBeNull();
});

test("prototype keys, non-finite factorials, and deep nesting do not corrupt state or overflow", () => {
  const s0 = Calc.start();
  expect(Calc.press(s0, "constructor")).toBe(s0);
  expect(Calc.press(s0, "toString")).toBe(s0);
  expect(Number.isNaN(Calc.factorial(-Infinity))).toBe(true);
  expect(Number.isNaN(Calc.factorial(NaN))).toBe(true);
  const deep = Array.from({ length: 200 }, () => ({ open: "" })).concat([{ digits: "5", neg: false, pct: false }]);
  expect(Number.isNaN(Calc.evaluate(deep))).toBe(true);
  // Clamped decimal places & oversized clipboard paste safety (round 2726)
  expect(Calc.format(1e20, -3)).toBe("1e20");
  expect(Calc.format(1 / 3, -5)).toBe("3e−1");
  expect(Calc.format(1 / 3, 99)).toBe("0.333333333333333");
  expect(Calc.pasted(s0, "1".repeat(500))).toBeNull();
});
