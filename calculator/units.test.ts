import { expect, test } from "bun:test";
// @ts-ignore: plain JavaScript, shared with the QML window.
import * as Units from "./qml/units.mjs";
// @ts-ignore
import * as Calc from "./qml/calc.mjs";

const to = (value: number, from: string, into: string, rates?: Record<string, number>) => Calc.format(Units.converted(value, from, into, rates));

test("the kinds and their units are a Mac's, in its order", () => {
  expect(Units.categories.map((c: any) => c.name)).toEqual([
    "Angle", "Area", "Currency", "Data", "Energy", "Force", "Fuel", "Length", "Power", "Pressure", "Speed", "Temperature", "Time", "Volume", "Weight",
  ]);
  expect(Units.unitsOf("Weight").map((u: any) => u.name)).toEqual([
    "Dram", "Gram", "Kilogram", "Long Ton", "Metric Ton", "Milligram", "Ounce", "Pound", "Short Ton", "Slug", "Stone",
  ]);
  expect(Units.unitsOf("Fuel").map((u: any) => u.symbol)).toEqual(["gal/100mi", "km/L", "L/100km", "mpg"]);
  // Every unit has its own id, and every partner is a unit of the same kind.
  const ids = Units.categories.flatMap((c: any) => c.units.map((u: any) => u.id));
  expect(new Set(ids).size).toBe(ids.length);
  for (const id of ids)
    expect(Units.categoryOf(Units.partnerOf(id))).toBe(Units.categoryOf(id));
});

test("weights, as a Mac's Calculator answered", () => {
  expect(to(1234.5, "kilogram", "pound")).toBe("2,721.60662667");
  expect(to(1235.5, "kilogram", "pound")).toBe("2,723.81124929");
  expect(to(1235.5, "pound", "kilogram")).toBe("560.41337314");
  expect(to(7, "pound", "kilogram")).toBe("3.17514659");
});

test("lengths, areas, volumes and the rest", () => {
  expect(to(1, "mile", "kilometer")).toBe("1.609344");
  expect(to(100, "centimeter", "inch")).toBe("39.37007874");
  expect(to(1, "hectare", "acre")).toBe("2.47105381");
  expect(to(1, "gallon", "liter")).toBe("3.78541178");
  expect(to(1, "uk pint", "milliliter")).toBe("568.26125");
  expect(to(1, "gibibyte", "megabyte")).toBe("1,073.741824");
  expect(to(1, "kilowatt hour", "kilojoule")).toBe("3,600");
  expect(to(1, "horsepower", "watt")).toBe("745.69987158");
  expect(to(1, "atmosphere", "torr")).toBe("760");
  expect(to(100, "kilometer per hour", "mile per hour")).toBe("62.13711922");
  expect(to(1, "week", "hour")).toBe("168");
  expect(to(180, "degree", "radian")).toBe("3.14159265");
  expect(to(5, "kilogram", "kilogram")).toBe("5");
});

test("temperatures have their own noughts", () => {
  expect(to(100, "celsius", "fahrenheit")).toBe("212");
  expect(to(32, "fahrenheit", "celsius")).toBe("0");
  expect(to(0, "kelvin", "celsius")).toBe("−273.15");
  expect(to(-40, "celsius", "fahrenheit")).toBe("−40");
});

test("fuel turns over: more miles to the gallon is fewer liters to the 100 kilometers", () => {
  expect(to(30, "mile per gallon", "liter per 100 kilometers")).toBe("7.84048611");
  expect(to(5, "liter per 100 kilometers", "kilometer per liter")).toBe("20");
  expect(to(20, "kilometer per liter", "mile per gallon")).toBe("47.04291667");
  expect(to(2, "gallon per 100 miles", "mile per gallon")).toBe("50");
});

test("money goes through the euro, by the rates given; without one there is no answer", () => {
  const rates = { USD: 1.25, KRW: 1500, JPY: 150 };
  expect(to(3000, "KRW", "EUR", rates)).toBe("2");
  expect(to(2, "EUR", "USD", rates)).toBe("2.5");
  expect(to(10, "USD", "JPY", rates)).toBe("1,200");
  expect(Number.isNaN(Units.converted(10, "USD", "JPY", {}))).toBe(true);
  expect(Number.isNaN(Units.converted(10, "USD", "JPY", undefined))).toBe(true);
  expect(Number.isNaN(Units.converted(10, "USD", "kilogram", rates))).toBe(true);
});

test("a unit of another kind brings its partner; the other line's own unit changes places with it", () => {
  expect(Units.chosen({ from: "KRW", to: "EUR" }, "from", "kilogram")).toEqual({ from: "kilogram", to: "pound" });
  expect(Units.chosen({ from: "kilogram", to: "pound" }, "to", "gram")).toEqual({ from: "kilogram", to: "gram" });
  expect(Units.chosen({ from: "kilogram", to: "pound" }, "to", "kilogram")).toEqual({ from: "pound", to: "kilogram" });
  expect(Units.chosen({ from: "kilogram", to: "pound" }, "to", "celsius")).toEqual({ from: "fahrenheit", to: "celsius" });
  expect(Units.opening("KRW")).toEqual({ from: "KRW", to: "EUR" });
  expect(Units.opening("EUR")).toEqual({ from: "EUR", to: "USD" });
  expect(Units.opening("XXX")).toEqual({ from: "USD", to: "EUR" });
});

test("a search looks through every kind", () => {
  const pounds = Units.found("pound").map((u: any) => u.name);
  expect(pounds.slice(0, 4)).toEqual(["Pound", "Pound-Force", "Poundal", "Pound per Square Inch"]);
  expect(pounds).toContain("British Pound");
  expect(pounds).toContain("Foot Pound");
  expect(pounds).toContain("Egyptian Pound");
  expect(Units.unitsOf("Currency").length).toBeGreaterThanOrEqual(150);
  expect(Units.found("VND").map((u: any) => u.id)).toEqual(["VND"]);
  expect(Units.found("AED").map((u: any) => u.id)).toEqual(["AED"]);
  expect(Units.found("kilogram").map((u: any) => u.name)).toEqual(["Kilogram", "Kilogram-Force"]);
  expect(Units.found("kg").map((u: any) => u.id)).toEqual(["kilogram"]);
  expect(Units.found("temperature").map((u: any) => u.id)).toEqual(["celsius", "fahrenheit", "kelvin"]);
  // Accent-folded and multi-word AND unit search
  expect(Units.found("korea won").map((u: any) => u.id)).toEqual(["KRW"]);
  expect(Units.found("sao tome").map((u: any) => u.id)).toEqual(["STN"]);
  expect(Units.found("iceland krona").map((u: any) => u.id)).toEqual(["ISK"]);
  expect(Units.found("km hour").map((u: any) => u.id)).toContain("kilometer per hour");
  expect(Units.found("  ")).toEqual([]);
});

test("the picker's foot says how old the rates are", () => {
  const now = 1_800_000_000_000;
  expect(Units.updated(0, now)).toBe("No rates yet");
  expect(Units.updated(now - 20_000, now)).toBe("Updated just now");
  expect(Units.updated(now - 60_000, now)).toBe("Updated 1 minute ago");
  expect(Units.updated(now - 3_600_000, now)).toBe("Updated 1 hour ago");
  expect(Units.updated(now - 5 * 3_600_000, now)).toBe("Updated 5 hours ago");
  expect(Units.updated(now - 49 * 3_600_000, now)).toBe("Updated 2 days ago");
});

test("recent units deduplicate, cap length, and unclosedParens counts open brackets", () => {
  let rec: string[] = [];
  rec = Units.pushRecentUnit(rec, "kilogram", 3);
  rec = Units.pushRecentUnit(rec, "USD", 3);
  rec = Units.pushRecentUnit(rec, "meter", 3);
  rec = Units.pushRecentUnit(rec, "kilogram", 3);
  expect(rec).toEqual(["kilogram", "meter", "USD"]);
  rec = Units.pushRecentUnit(rec, "celsius", 3);
  expect(rec).toEqual(["celsius", "kilogram", "meter"]);
  expect(Units.recentUnits(rec).map((u: any) => u.id)).toEqual(["celsius", "kilogram", "meter"]);
  expect(Units.unclosedParens("sin(30")).toBe(1);
  expect(Units.unclosedParens("((2+3)×(4")).toBe(2);
  expect(Units.unclosedParens("(2+3)")).toBe(0);
});

test("prototype keys, invalid rates, and non-finite timestamps are safely handled", () => {
  expect(Units.unitOf("constructor")).toBeUndefined();
  expect(Units.categoryOf("toString")).toBe("");
  expect(Units.partnerOf("toString")).toBe("");
  expect(Units.partnerOf("constructor", { measurement: "uk" })).toBe("");
  expect(Number.isNaN(Units.converted(10, "USD", "EUR", { USD: 0 }))).toBe(true);
  expect(Number.isNaN(Units.converted(10, "USD", "EUR", { USD: -1.5 }))).toBe(true);
  expect(Units.updated(1_800_000_000_000, NaN)).toBe("No rates yet");
  expect(Units.updated(Infinity, 1_800_000_000_000)).toBe("No rates yet");
});

test("region-aware partners and defaultPair honor temperature and measurement preferences", () => {
  expect(Units.partnerOf("liter", { measurement: "uk" })).toBe("uk gallon");
  expect(Units.partnerOf("milliliter", { measurement: "uk" })).toBe("uk fluid ounce");
  expect(Units.partnerOf("liter", { measurement: "metric" })).toBe("gallon");
  expect(Units.chosen({ from: "USD", to: "EUR" }, "from", "liter", { measurement: "uk" })).toEqual({ from: "liter", to: "uk gallon" });
  expect(Units.defaultPair("Temperature", { temperature: "fahrenheit" })).toEqual({ from: "fahrenheit", to: "celsius" });
  expect(Units.defaultPair("Temperature", { temperature: "celsius" })).toEqual({ from: "celsius", to: "fahrenheit" });
  expect(Units.defaultPair("Length", { measurement: "us" })).toEqual({ from: "mile", to: "kilometer" });
  expect(Units.defaultPair("Volume", { measurement: "uk" })).toEqual({ from: "uk gallon", to: "liter" });
  expect(Units.defaultPair("Weight", { measurement: "metric" })).toEqual({ from: "kilogram", to: "pound" });
});
