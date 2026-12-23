import { expect, test } from "bun:test";
// @ts-ignore: plain JavaScript, shared with the QML window.
import * as Rpn from "./qml/rpn.mjs";

/** Presses keys one after another: digits, signs, and names in brackets ("[enter]"). */
function typed(keys: string, from = Rpn.start()) {
  let state = from;
  for (const key of keys.match(/\[[a-z0-9+-]+\]|./g) ?? [])
    state = Rpn.press(state, key.startsWith("[") ? key.slice(1, -1) : key);
  return state;
}
const rows = (keys: string) => Rpn.rows(typed(keys));
const label = (keys: string) => Rpn.clearLabel(typed(keys));

// Each of these was pressed on a Mac's Calculator in RPN Mode and its rows read back.

test("enter puts a copy on the stack, and the next digit takes the copy's place", () => {
  expect(rows("")).toEqual(["0"]);
  expect(rows("12")).toEqual(["12"]);
  expect(rows("12[enter]")).toEqual(["12", "12"]);
  expect(rows("12[enter]34[enter]5")).toEqual(["12", "34", "5"]);
  expect(rows("12[enter]34[enter]512[enter]")).toEqual(["12", "34", "512", "512"]);
  expect(rows("12[enter]34[enter]512[enter]3")).toEqual(["12", "34", "512", "3"]);
  expect(rows("2060[enter][enter]")).toEqual(["2,060", "2,060", "2,060"]);
  expect(rows("2060[enter][enter]7")).toEqual(["2,060", "2,060", "7"]);
  expect(rows(".5[enter]")).toEqual(["0.5", "0.5"]);
});

test("an operator works on the last two and leaves what they come to; a digit after it begins a new number", () => {
  expect(rows("12[enter]34[enter]512[enter]3+")).toEqual(["12", "34", "515"]);
  expect(rows("12[enter]34[enter]512[enter]3+4")).toEqual(["12", "34", "515", "4"]);
  expect(rows("12[enter]34[enter]512[enter]3+4×")).toEqual(["12", "34", "2,060"]);
  expect(rows("12[enter]34[enter]2060[enter]7−")).toEqual(["12", "34", "2,053"]);
  expect(rows("12[enter]34[enter]2060[enter]2053−−")).toEqual(["12", "27"]);
  expect(rows("12[enter]34[enter]2060[enter]2053−−−")).toEqual(["−15"]);
  expect(rows("5[enter]×")).toEqual(["25"]);
});

test("with one number an operator does nothing", () => {
  expect(rows("15[neg]+")).toEqual(["−15"]);
  expect(rows("5−")).toEqual(["5"]);
  expect(rows("5+")).toEqual(["5"]);
});

test("C takes the last number and says AC; AC empties the stack", () => {
  expect(label("")).toBe("AC");
  expect(label("5")).toBe("C");
  expect(label("1[enter]2+")).toBe("C");
  expect(rows("12[enter]34[ac]")).toEqual(["12", "0"]);
  expect(label("12[enter]34[ac]")).toBe("AC");
  expect(rows("12[enter]34[ac][ac]")).toEqual(["0"]);
  expect(rows("12[enter]34[ac]9")).toEqual(["12", "9"]);
  expect(rows("5+[ac]")).toEqual(["0"]);
  expect(rows("2[enter]4[enter]3[back][ac]")).toEqual(["0"]);
});

test("delete takes a typed figure at a time, a number put there whole", () => {
  expect(rows("12[enter]34[back]")).toEqual(["12", "3"]);
  expect(label("12[enter]34[back]")).toBe("C");
  expect(rows("12[enter]34[back][back]")).toEqual(["12", "0"]);
  expect(label("12[enter]34[back][back]")).toBe("AC");
  expect(rows("12[enter]34[back][back][back]")).toEqual(["12", "0"]);
  expect(rows("1[enter]2+[back]")).toEqual(["0"]);
  expect(label("1[enter]2+[back]")).toBe("AC");
  expect(rows("1[enter]2+[back]9")).toEqual(["9"]);
  expect(rows("1[enter]2[enter]3[enter]4[swap][drop][back]")).toEqual(["1", "2", "0"]);
});

test("the stack's own keys: swap, the two turns, drop; a digit after them begins a new number", () => {
  const four = "1[enter]2[enter]3[enter]4";
  expect(rows(four)).toEqual(["1", "2", "3", "4"]);
  expect(rows(four + "[swap]")).toEqual(["1", "2", "4", "3"]);
  expect(rows(four + "[swap][down]")).toEqual(["3", "1", "2", "4"]);
  expect(rows(four + "[swap][down][up]")).toEqual(["1", "2", "4", "3"]);
  expect(rows(four + "[swap][down][up][up]")).toEqual(["2", "4", "3", "1"]);
  expect(rows(four + "[swap][down][up][up][drop]")).toEqual(["2", "4", "3"]);
  expect(rows("1[enter]2[enter]3[drop]9")).toEqual(["1", "2", "9"]);
  expect(rows("1[enter]2[swap]9")).toEqual(["2", "1", "9"]);
  expect(rows("1[enter]2[down]9")).toEqual(["2", "1", "9"]);
});

test("a percentage is a share of the number before it, which stays; alone, a hundredth", () => {
  expect(rows("200[enter]10[pct]")).toEqual(["200", "20"]);
  expect(rows("200[enter]10[pct]+")).toEqual(["220"]);
  expect(rows("5[pct]")).toEqual(["0.05"]);
});

test("the sign of the last number, typed or not", () => {
  expect(rows("200[enter]10[pct]+[neg]")).toEqual(["−220"]);
  expect(rows("200[enter]10[pct]+[neg]5[neg]")).toEqual(["−220", "−5"]);
  expect(rows("200[enter]10[pct]+[neg]5[neg][enter]×")).toEqual(["−220", "25"]);
});

test("what can't be worked out says Undefined, and the next digit takes its place", () => {
  expect(rows("1[enter]0÷")).toEqual(["Undefined"]);
  expect(label("1[enter]0÷")).toBe("C");
  expect(rows("220[neg][enter]25[enter]0÷")).toEqual(["−220", "Undefined"]);
  expect(rows("220[neg][enter]25[enter]0÷3")).toEqual(["−220", "3"]);
});

test("the scientific keys work on the last number, powers and roots on the last two", () => {
  expect(rows("30[sin]")).toEqual(["0.5"]);
  expect(rows("30[sin]2[enter]3^")).toEqual(["0.5", "8"]);
  expect(rows("30[sin]2[enter]3^[sq]")).toEqual(["0.5", "64"]);
  expect(rows("64[enter]8[enter]3[root]")).toEqual(["64", "2"]);
  expect(rows("64[enter]2[pi]")).toEqual(["64", "2", "π"]);
  expect(rows("64[enter]2[pi][fact]")).toEqual(["64", "2", "7.18808273"]);
  expect(rows("5(")).toEqual(["5"]);
  expect(rows("52[ee]3")).toEqual(["52E3"]);
  expect(rows("52[ee]3[enter]")).toEqual(["52,000", "52,000"]);
  expect(rows("100[enter][ypow]")).toEqual(["1e200"]);
});

test("the memory, copy and paste, and how numbers are written", () => {
  expect(rows("5[m+]7[mr]")).toEqual(["5", "7", "5"]);
  expect(typed("5[m+][mc]").memory).toBe(0);
  expect(Rpn.copied(typed("2[enter]3÷"))).toBe("0.666666666666667");
  expect(Rpn.rows(Rpn.pasted(typed("1[enter]2+"), "1,234.5"))).toEqual(["3", "1,234.5"]);
  expect(Rpn.pasted(typed("1"), "nonsense")).toBe(null);
  expect(Rpn.rows(typed("2[enter]3÷"), { places: 2, grouped: true })).toEqual(["0.67"]);
  expect(Rpn.rows(typed("1234567[enter]"), { places: 8, grouped: false })).toEqual(["1234567", "1234567"]);
});

test("an empty stack is a sum calc.mjs can show too, and an empty sum of its a stack", async () => {
  // @ts-ignore
  const Calc = await import("./qml/calc.mjs");
  expect(Calc.display(Rpn.start())).toEqual({ main: "0", top: "" });
  expect(Rpn.rows(Calc.start())).toEqual(["0"]);
  expect(Rpn.clearLabel(Calc.start())).toBe("AC");
});

test("RPN topValue supports live View ▸ Convert and Programmer RPN supports 64-bit hex/dec/oct stacks", async () => {
  expect(Rpn.topValue(typed("12[enter]3+"))).toBe(15);
  expect(Rpn.topValue(Rpn.start())).toBe(0);

  // @ts-ignore
  const Prog = await import("./qml/prog.mjs");
  let s = Prog.rpnStart(16);
  for (const k of ["F", "F", "enter", "1", "0", "AND"])
    s = Prog.rpnPress(s, k);
  expect(Prog.rpnRows(s)).toEqual(["10"]);
  s = Prog.rpnWithBase(s, 10);
  expect(Prog.rpnRows(s)).toEqual(["16"]);
  s = Prog.rpnPress(s, "enter");
  s = Prog.rpnPress(s, "4");
  s = Prog.rpnPress(s, "+");
  expect(Prog.rpnRows(s)).toEqual(["20"]);
  s = Prog.rpnPress(s, "<<");
  expect(Prog.rpnRows(s)).toEqual(["40"]);
  s = Prog.rpnToggled(s, 0);
  expect(Prog.rpnRows(s)).toEqual(["41"]);
  expect(Prog.rpnCopied(s)).toBe("41");
  const pasted = Prog.rpnPasted(s, "0x1A");
  expect(pasted).toBeNull(); // base 10 rejects 0x1A
  const hexPasted = Prog.rpnPasted(Prog.rpnWithBase(s, 16), "0x1A");
  expect(Prog.rpnRows(hexPasted)).toEqual(["29", "1A"]);
  expect(Prog.rpnRows(Prog.rpnPasted(Prog.rpnStart(8), "0o755"))).toEqual(["755"]);
  expect(Prog.rpnRows(Prog.rpnPasted(Prog.rpnStart(16), "DEAD₁₆"))).toEqual(["DEAD"]);
  expect(Rpn.rows(Rpn.pasted(Rpn.start(), "$1,234.56")!)).toEqual(["1,234.56"]);
  expect(Rpn.rows(Rpn.pasted(Rpn.start(), "−€99.50")!)).toEqual(["−99.5"]);
  expect(Rpn.pasted(Rpn.start(), "1 + 2")).toBeNull();
  expect(Rpn.copied({})).toBe("0");
  expect(Rpn.copied(null)).toBe("0");
});
