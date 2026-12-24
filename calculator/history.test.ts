import { expect, test } from "bun:test";
// @ts-ignore: plain JavaScript, shared with the QML window.
import * as History from "./qml/history.mjs";
// @ts-ignore
import * as Calc from "./qml/calc.mjs";

const at = (year: number, month: number, day: number, hour = 12) => new Date(year, month - 1, day, hour).getTime();
const now = at(2026, 12, 3, 20);
const sum = (asked: string, shown: string, value: number, when: number) => ({ asked, shown, value, at: when });

test("the newest stands first, and no more are kept than asked", () => {
  let list: any[] = [];
  list = History.added(list, sum("2+3", "5", 5, now));
  list = History.added(list, sum("7×6", "42", 42, now));
  expect(list.map(entry => entry.asked)).toEqual(["7×6", "2+3"]);
  expect(History.added(list, sum("1+1", "2", 2, now), 2).map((entry: any) => entry.asked)).toEqual(["1+1", "7×6"]);
  expect(History.removed(list, 0).map((entry: any) => entry.asked)).toEqual(["2+3"]);
  expect(History.removed(list, 5)).toEqual(list);
});

test("headings by how long ago", () => {
  expect(History.heading(at(2026, 12, 3, 0), now)).toBe("Today");
  expect(History.heading(at(2026, 12, 2, 23), now)).toBe("Yesterday");
  expect(History.heading(at(2026, 11, 28), now)).toBe("Previous 7 Days");
  expect(History.heading(at(2026, 11, 10), now)).toBe("Previous 30 Days");
  expect(History.heading(at(2026, 9, 1), now)).toBe("September");
  expect(History.heading(at(2025, 9, 1), now)).toBe("2025");
});

test("rows: each heading once, over its sums", () => {
  const list = [sum("7×6", "42", 42, now), sum("2+3", "5", 5, at(2026, 12, 3, 9)), sum("1+1", "2", 2, at(2026, 12, 2))];
  const rows = History.rows(list, now);
  expect(rows.map((row: any) => row.heading ?? row.entry.asked)).toEqual(["Today", "7×6", "2+3", "Yesterday", "1+1"]);
  expect(rows[2].index).toBe(1);
  expect(History.rows([], now)).toEqual([]);
});

test("a sum chosen is shown again and can be carried on", () => {
  const state = History.restored(sum("7×6", "42", 42, now), { memory: 3, radians: true });
  expect(Calc.display(state)).toEqual({ main: "42", top: "7×6" });
  expect(state.memory).toBe(3);
  expect(Calc.display(Calc.press(Calc.press(state, "+"), "1")).main).toBe("42+1");
  expect(Calc.display(Calc.press(state, "9")).main).toBe("9");
  expect(Calc.clearLabel(state)).toBe("AC");
});

test("kept as text and read back; anything else is no history", () => {
  const list = [sum("7×6", "42", 42, now)];
  expect(History.read(History.written(list))).toEqual(list);
  expect(History.read("")).toEqual([]);
  expect(History.read("{}")).toEqual([]);
  expect(History.read('[{"asked":1},null,{"asked":"1","shown":"1","value":1,"at":5}]')).toEqual([{ asked: "1", shown: "1", value: 1, at: 5 }]);
});

test("several chosen: a click alone, with Command in or out, with Shift a run from the anchor", () => {
  let chosen = History.picked(History.none, 2, "");
  expect(chosen).toEqual({ chosen: [2], anchor: 2, lead: 2 });
  chosen = History.picked(chosen, 4, "toggle");
  expect(chosen.chosen).toEqual([2, 4]);
  chosen = History.picked(chosen, 2, "toggle");
  expect(chosen).toEqual({ chosen: [4], anchor: 2, lead: 2 });
  chosen = History.picked(History.picked(History.none, 3, ""), 1, "range");
  expect(chosen).toEqual({ chosen: [1, 2, 3], anchor: 3, lead: 1 });
  expect(History.picked(History.none, 5, "range").chosen).toEqual([5]);
});

test("the arrows: to the next, kept within the list, and with Shift a run", () => {
  const one = History.picked(History.none, 1, "");
  expect(History.stepped(one, 1, false, 3)).toEqual({ chosen: [2], anchor: 2, lead: 2 });
  expect(History.stepped(History.stepped(one, 1, false, 3), 1, false, 3).chosen).toEqual([2]);
  expect(History.stepped(one, -1, true, 3)).toEqual({ chosen: [0, 1], anchor: 1, lead: 0 });
  expect(History.stepped(History.stepped(one, -1, true, 3), 1, true, 3).chosen).toEqual([1]);
  expect(History.stepped(History.none, 1, false, 3)).toEqual(History.none);
});

test("deleting several, and what the sheet asks (a Mac's words)", () => {
  const list = [sum("a", "1", 1, now), sum("b", "2", 2, now), sum("c", "3", 3, now)];
  expect(History.without(list, [0, 2]).map((entry: any) => entry.asked)).toEqual(["b"]);
  expect(History.deleteWords(1, 3)).toEqual({ title: "Are you sure you want to delete this calculation?", button: "Delete" });
  expect(History.deleteWords(2, 3)).toEqual({ title: "Are you sure you want to delete 2 calculations?", button: "Delete" });
  expect(History.deleteWords(3, 3)).toEqual({ title: "Are you sure you want to delete all calculations?", button: "Clear History" });
  expect(History.deleteWords(1, 1).button).toBe("Delete");
});

test("filtering history rows by expression, result, operator alias, or unit", () => {
  const list = [
    sum("7×6", "42", 42, now),
    Object.assign(sum("10", "10", 10, at(2026, 12, 3, 9)), { unit: "kg", other: 22.046, otherUnit: "lb" }),
    sum("100÷4", "25", 25, at(2026, 12, 2)),
  ];
  const byOp = History.rows(list, now, "7*6");
  expect(byOp.map((r: any) => r.heading ?? r.entry.asked)).toEqual(["Today", "7×6"]);
  expect(byOp[1].index).toBe(0);

  const byUnit = History.rows(list, now, "LB");
  expect(byUnit.map((r: any) => r.heading ?? r.entry.asked)).toEqual(["Today", "10"]);
  expect(byUnit[1].index).toBe(1);

  const bySlash = History.rows(list, now, "/4");
  expect(bySlash.map((r: any) => r.heading ?? r.entry.asked)).toEqual(["Yesterday", "100÷4"]);
  expect(bySlash[1].index).toBe(2);

  // Multi-token AND across value + unit and comma-insensitive number search
  expect(History.rows(list, now, "10 kg").map((r: any) => r.heading ?? r.entry.asked)).toEqual(["Today", "10"]);
  expect(History.rows(list, now, "kg lb").map((r: any) => r.heading ?? r.entry.asked)).toEqual(["Today", "10"]);
  const big = [sum("1,000+250", "1,250", 1250, now)];
  expect(History.rows(big, now, "1250").length).toBe(2);
  expect(History.rows(big, now, "1000").length).toBe(2);

  expect(History.rows(list, now, "99999")).toEqual([]);
});

test("formatEntry and formatTape export grouped plain-text history tape", () => {
  const list = [
    sum("1,000+250", "1,250", 1250, now),
    Object.assign(sum("10", "10", 10, at(2026, 12, 3, 9)), { unit: "kg", other: 22.04622622, otherUnit: "lb" }),
    sum("100÷4", "25", 25, at(2026, 12, 2)),
  ];
  const opts = { places: 4, grouped: true, format: Calc.format, money: Calc.money, ungrouped: Calc.ungrouped };
  expect(History.formatEntry(list[0], opts)).toBe("1,000+250 = 1,250");
  expect(History.formatEntry(list[0], Object.assign({}, opts, { grouped: false }))).toBe("1000+250 = 1250");
  expect(History.formatEntry(list[1], opts)).toBe("10 kg = 22.0462 lb");

  const tape = History.formatTape(list, now, opts);
  expect(tape).toBe(
    "Calculator History\n\nToday\n  1,000+250 = 1,250\n  10 kg = 22.0462 lb\n\nYesterday\n  100÷4 = 25\n"
  );
  expect(History.formatTape([], now, opts)).toBe("");
  expect(History.heading(NaN, now)).toBe("Today");
  expect(History.heading(now, NaN)).toBe("Today");
  expect(History.rows(null as any, now)).toEqual([]);
});
