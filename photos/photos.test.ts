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
  expect(Logic.timeText(at(2026, 12, 10, 15, 41), false)).toBe("3:41\u202FPM");
  expect(Logic.timeText(at(2026, 12, 10, 0, 5), false)).toBe("12:05\u202FAM");
  expect(Logic.timeText(at(2026, 12, 10, 12, 0), false)).toBe("12:00\u202FPM");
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

test("a dragged rectangle chooses the pictures it crosses", () => {
  // Ten pictures, four across; cells of 102 holding pictures of 100.
  const band = (x0: number, y0: number, x1: number, y1: number) => Logic.banded(x0, y0, x1, y1, 4, 102, 100, 10);
  // Inside the first picture.
  expect(band(10, 10, 20, 20)).toEqual([[0, 0]]);
  // In the hair between the first two: neither.
  expect(band(100.5, 10, 101.5, 20)).toEqual([]);
  // From the first picture's last pixel into the second.
  expect(band(99, 10, 102, 20)).toEqual([[0, 1]]);
  // Dragged up and leftwards: the same as down and rightwards.
  expect(band(250, 150, 50, 50)).toEqual([[0, 2], [4, 6]]);
  // The last line holds two: a run stops at the last picture.
  expect(band(0, 210, 500, 300)).toEqual([[8, 9]]);
  // Past the last picture in its line: nothing there.
  expect(band(220, 210, 400, 300)).toEqual([]);
  // From before the first picture and above the first line.
  expect(band(-40, -60, 5, 5)).toEqual([[0, 0]]);
  // Wholly outside.
  expect(band(-40, 0, -5, 50)).toEqual([]);
  expect(band(0, 400, 50, 500)).toEqual([]);
});

test("a rectangle adds to the choice with Shift and turns it over with Command", () => {
  const before = { a: true, b: true };
  expect(Logic.bandChoice(before, ["b", "c"], "only")).toEqual({ picked: { b: true, c: true }, count: 2 });
  expect(Logic.bandChoice(before, ["b", "c"], "add")).toEqual({ picked: { a: true, b: true, c: true }, count: 3 });
  expect(Logic.bandChoice(before, ["b", "c"], "toggle")).toEqual({ picked: { a: true, c: true }, count: 2 });
  expect(Logic.bandChoice(before, [], "toggle")).toEqual({ picked: { a: true, b: true }, count: 2 });
  expect(Logic.bandChoice({}, [], "only")).toEqual({ picked: {}, count: 0 });
  // What was chosen before is left as it was.
  expect(before).toEqual({ a: true, b: true });
});

test("a slideshow goes round", () => {
  expect(Logic.slideAfter(0, 1, 3)).toBe(1);
  expect(Logic.slideAfter(2, 1, 3)).toBe(0);
  expect(Logic.slideAfter(0, -1, 3)).toBe(2);
  expect(Logic.slideAfter(0, 1, 1)).toBe(0);
  expect(Logic.slideAfter(0, 1, 0)).toBe(-1);
});

test("films are counted apart, and their length is written as a clock's", () => {
  expect(Logic.countText(12, 0)).toBe("12 Photos");
  expect(Logic.countText(13, 1)).toBe("12 Photos, 1 Video");
  expect(Logic.countText(2, 1)).toBe("1 Photo, 1 Video");
  expect(Logic.countText(3, 3)).toBe("3 Videos");
  expect(Logic.countText(1, 1)).toBe("1 Video");
  expect(Logic.countText(0)).toBe("0 Photos");
  expect(Logic.clock(0)).toBe("0:00");
  expect(Logic.clock(7400)).toBe("0:07");
  expect(Logic.clock(65000)).toBe("1:05");
  expect(Logic.clock(3723000)).toBe("1:02:03");
  expect(Logic.clock(599600)).toBe("10:00");
});

test("keywords parse, deduplicate case-insensitively, and format cleanly", () => {
  expect(Logic.parseKeywords("Travel, sunset, travel,  Japan ; Sunset")).toEqual(["Travel", "sunset", "Japan"]);
  expect(Logic.parseKeywords("   , , ")).toEqual([]);
  expect(Logic.formatKeywords(["Travel", "Japan"])).toBe("Travel, Japan");
});

test("slideshow transition and speed cyclers wrap cleanly across all options", () => {
  expect(Logic.slideshowTransitions).toEqual(["Dissolve", "Slide", "Push", "Fade"]);
  expect(Logic.nextChoice(Logic.slideshowTransitions, "Dissolve")).toBe("Slide");
  expect(Logic.nextChoice(Logic.slideshowTransitions, "Fade")).toBe("Dissolve");
  expect(Logic.nextChoice(Logic.slideshowSpeeds, 4500)).toBe(7000);
  expect(Logic.nextChoice(Logic.slideshowSpeeds, 7000)).toBe(3000);
});

test("video playback speed formatting and trim range clamping", () => {
  expect(Logic.videoSpeeds).toEqual([0.5, 1, 1.5, 2]);
  expect(Logic.formatSpeed(1)).toBe("1×");
  expect(Logic.formatSpeed(0.5)).toBe("0.5×");
  expect(Logic.formatSpeed(1.5)).toBe("1.5×");
  expect(Logic.nextChoice(Logic.videoSpeeds, 1)).toBe(1.5);
  expect(Logic.nextChoice(Logic.videoSpeeds, 2)).toBe(0.5);
  expect(Logic.clampTrimRange(-500, 5000, 10000)).toEqual({ start: 0, end: 5000 });
  expect(Logic.clampTrimRange(4000, 4050, 10000)).toEqual({ start: 4000, end: 4250 });
  expect(Logic.clampTrimRange(9900, 12000, 10000)).toEqual({ start: 9750, end: 10000 });
});

test("slideshow export filename, music label, and total duration formatting", () => {
  expect(Logic.slideshowTargetName("Summer / 2026?")).toBe("Summer   2026.mp4");
  expect(Logic.slideshowTargetName("")).toBe("Slideshow.mp4");
  expect(Logic.slideshowTargetName("..")).toBe("Slideshow.mp4");
  expect(Logic.slideshowTargetName(".hidden")).toBe("hidden.mp4");
  expect(Logic.slideshowTargetName("...")).toBe("Slideshow.mp4");
  expect(Logic.clock(NaN)).toBe("0:00");
  expect(Logic.dayTitle(NaN)).toBe("");
  expect(Logic.banded(0, 0, 100, 100, 0, 0, 50, 10)).toEqual([]);
  expect(Logic.slideshowMusicLabel("")).toBe("Music");
  expect(Logic.slideshowMusicLabel("/home/u/Music/Chill Vibes.m4a")).toBe("Chill Vibes");
  expect(Logic.formatSlideshowDuration(10, 4500)).toBe("0:45");
  expect(Logic.formatSlideshowDuration(20, 4500)).toBe("1:30");
  expect(Logic.formatSlideshowDuration(1000, 4500)).toBe("1:15:00");
  expect(Logic.formatSlideshowDuration(Infinity, 4500)).toBe("0:00");
  expect(Logic.formatSpeed(Infinity)).toBe("1×");
  expect(Logic.megapixels(Infinity, NaN)).toBe("");
});
