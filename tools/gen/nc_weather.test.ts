import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { parseWttrJson, weatherKind } from "../../shell/nc_weather.mjs";

const SAMPLE = JSON.stringify({
    current_condition: [{
        temp_C: "18",
        temp_F: "64",
        weatherCode: "116",
        weatherDesc: [{ value: "Partly Cloudy" }],
        localObsDateTime: "2026-12-23 02:30 PM",
    }],
    nearest_area: [{
        areaName: [{ value: "Cupertino" }],
    }],
    weather: [{
        maxtempC: "21",
        mintempC: "11",
        maxtempF: "70",
        mintempF: "52",
        hourly: [
            { time: "900", tempC: "15", tempF: "59", weatherCode: "113" },
            { time: "1200", tempC: "18", tempF: "64", weatherCode: "116" },
            { time: "1500", tempC: "21", tempF: "70", weatherCode: "113" },
            { time: "1800", tempC: "17", tempF: "63", weatherCode: "296" },
            { time: "2100", tempC: "13", tempF: "55", weatherCode: "119" },
        ],
    }],
});

describe("Notification Center Weather widget parser", () => {
    test("parses wttr.in JSON in Celsius and Fahrenheit with hourly forecast", () => {
        const c = parseWttrJson(SAMPLE, false, false);
        expect(c?.city).toBe("Cupertino");
        expect(c?.temp).toBe("18°");
        expect(c?.high).toBe("H:21°");
        expect(c?.low).toBe("L:11°");
        expect(c?.kind).toBe("partly");
        expect(c?.night).toBe(false);
        expect(c?.hourly.length).toBe(5);
        expect(c?.hourly[0]).toEqual({ label: "9AM", temp: "15°", kind: "sun", glyph: "☀" });
        expect(c?.hourly[3]?.kind).toBe("rain");

        const f = parseWttrJson(SAMPLE, true, true);
        expect(f?.temp).toBe("64°");
        expect(f?.high).toBe("H:70°");
        expect(f?.low).toBe("L:52°");
        expect(f?.hourly[0]?.label).toBe("09");
        expect(f?.hourly[2]?.temp).toBe("70°");
    });

    test("handles condition codes and malformed input safely", () => {
        expect(weatherKind("113")).toBe("sun");
        expect(weatherKind("200")).toBe("storm");
        expect(weatherKind("338")).toBe("snow");
        expect(weatherKind("248")).toBe("fog");
        expect(parseWttrJson("")).toBeNull();
        expect(parseWttrJson("{invalid")).toBeNull();
    });
});
