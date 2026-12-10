import { expect, test } from "bun:test";
import * as Logic from "./qml/photos.mjs";

const at = (y: number, m: number, d: number, h = 12, min = 0) => new Date(y, m - 1, d, h, min).getTime();

test("a count is said with its thousands apart", () => {
  expect(Logic.countText(1)).toBe("1 Photo");
  expect(Logic.countText(0)).toBe("0 Photos");
  expect(Logic.countText(1234)).toBe("1,234 Photos");
  expect(Logic.grouped(1234567)).toBe("1,234,567");
});

test("a day and a time are written as a Mac writes them", () => {
  expect(Logic.dayTitle(at(2026, 12, 10))).toBe("December 10, 2026");
  expect(Logic.timeText(at(2026, 12, 10, 15, 41), false)).toBe("3:41 PM");
  expect(Logic.timeText(at(2026, 12, 10, 0, 5), false)).toBe("12:05 AM");
  expect(Logic.timeText(at(2026, 12, 10, 12, 0), false)).toBe("12:00 PM");
  expect(Logic.timeText(at(2026, 12, 10, 15, 41), true)).toBe("15:41");
  expect(Logic.timeText(at(2026, 12, 10, 7, 3), true)).toBe("07:03");
});

test("a stretch of days says only what differs", () => {
  expect(Logic.rangeTitle(at(2026, 12, 10), at(2026, 12, 10, 18))).toBe("Dec 10, 2026");
  expect(Logic.rangeTitle(at(2026, 12, 8), at(2026, 12, 10))).toBe("Dec 8 – 10, 2026");
  expect(Logic.rangeTitle(at(2026, 11, 28), at(2026, 12, 3))).toBe("Nov 28 – Dec 3, 2026");
  expect(Logic.rangeTitle(at(2025, 12, 30), at(2026, 1, 2))).toBe("Dec 30, 2025 – Jan 2, 2026");
  // (Either way round.)
  expect(Logic.rangeTitle(at(2026, 12, 10), at(2026, 12, 8))).toBe("Dec 8 – 10, 2026");
});

test("megapixels are whole from one up", () => {
  expect(Logic.megapixels(4032, 3024)).toBe("12 MP");
  expect(Logic.megapixels(640, 480)).toBe("0.3 MP");
  expect(Logic.megapixels(0, 480)).toBe("");
});

test("a grid's cells are whole pixels and fill the width", () => {
  for (const width of [640, 878, 1100, 1513]) {
    for (let zoom = 0; zoom < Logic.zooms.length; ++zoom) {
      const lay = Logic.layout(width, zoom, 2);
      expect(Number.isInteger(lay.cell)).toBe(true);
      expect(lay.size).toBe(lay.cell - 2);
      // The pictures and the gaps between them fit, with less than a
      // column's worth of pixels left over.
      const used = lay.columns * lay.cell - 2;
      expect(used).toBeLessThanOrEqual(width);
      expect(width - used).toBeLessThan(lay.columns);
      expect(lay.left).toBeGreaterThanOrEqual(0);
    }
  }
  // More across as the slider goes down.
  expect(Logic.layout(1100, 0, 2).columns).toBeGreaterThan(Logic.layout(1100, 5, 2).columns);
  expect(Logic.layout(40, 5, 2).columns).toBe(1);
});

test("thumbnails come in three sizes", () => {
  expect(Logic.tier(120)).toBe(256);
  expect(Logic.tier(256)).toBe(256);
  expect(Logic.tier(340)).toBe(512);
  expect(Logic.tier(680)).toBe(1024);
});

test("the arrows move by one and by a row, and stay at the edges", () => {
  // Ten pictures, four across: rows 0–3, 4–7, 8–9.
  expect(Logic.step(5, "left", 4, 10)).toBe(4);
  expect(Logic.step(0, "left", 4, 10)).toBe(0);
  expect(Logic.step(9, "right", 4, 10)).toBe(9);
  expect(Logic.step(5, "up", 4, 10)).toBe(1);
  expect(Logic.step(1, "up", 4, 10)).toBe(1);
  expect(Logic.step(5, "down", 4, 10)).toBe(9);
  // Down from above a short last row lands on its last picture.
  expect(Logic.step(7, "down", 4, 10)).toBe(9);
  expect(Logic.step(9, "down", 4, 10)).toBe(9);
  expect(Logic.step(3, "home", 4, 10)).toBe(0);
  expect(Logic.step(3, "end", 4, 10)).toBe(9);
  // With none chosen: the first, or the last going back.
  expect(Logic.step(-1, "right", 4, 10)).toBe(0);
  expect(Logic.step(-1, "left", 4, 10)).toBe(9);
  expect(Logic.step(-1, "right", 4, 0)).toBe(-1);
});

test("a picture fits its view and is never made larger", () => {
  expect(Logic.fit(4000, 3000, 1000, 600)).toEqual({ width: 800, height: 600 });
  expect(Logic.fit(3000, 4000, 1000, 600)).toEqual({ width: 450, height: 600 });
  expect(Logic.fit(200, 100, 1000, 600)).toEqual({ width: 200, height: 100 });
  expect(Logic.fit(0, 100, 1000, 600)).toEqual({ width: 0, height: 0 });
});

test("a new album's name is one no album has", () => {
  expect(Logic.freshName([], "Untitled Album")).toBe("Untitled Album");
  expect(Logic.freshName(["Untitled Album"], "Untitled Album")).toBe("Untitled Album 2");
  expect(Logic.freshName(["Untitled Album", "Untitled Album 2"], "Untitled Album")).toBe("Untitled Album 3");
});

test("the zoom slider multiplies along its length", () => {
  expect(Logic.zoomAt(0, 8)).toBe(1);
  expect(Logic.zoomAt(1, 8)).toBe(8);
  expect(Logic.zoomAt(0.5, 4)).toBeCloseTo(2, 10);
  expect(Logic.placeOf(2, 4)).toBeCloseTo(0.5, 10);
  expect(Logic.placeOf(1, 1)).toBe(0);
  expect(Logic.placeOf(100, 8)).toBe(1);
});
