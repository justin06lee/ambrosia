import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { parseWttrJson, weatherKind } from "../../shell/nc_weather.mjs";

const SAMPLE = JSON.stringify({
    current_condition: [{
        temp_C: "18",
        temp_F: "64",
        FeelsLikeC: "17",
        FeelsLikeF: "63",
        humidity: "54",
        uvIndex: "5",
        windspeedKmph: "14",
        windspeedMiles: "9",
        weatherCode: "116",
        weatherDesc: [{ value: "Partly Cloudy" }],
        localObsDateTime: "2026-12-23 02:30 PM",
    }],
    nearest_area: [{
        areaName: [{ value: "Cupertino" }],
    }],
    weather: [
        {
            date: "2026-12-23",
            maxtempC: "21",
            mintempC: "11",
            maxtempF: "70",
            mintempF: "52",
            astronomy: [{ sunrise: "07:19 AM", sunset: "04:55 PM" }],
            hourly: [
                { time: "900", tempC: "15", tempF: "59", weatherCode: "113", chanceofrain: "10" },
                { time: "1200", tempC: "18", tempF: "64", weatherCode: "116", chanceofrain: "20" },
                { time: "1500", tempC: "21", tempF: "70", weatherCode: "113", chanceofrain: "5" },
                { time: "1800", tempC: "17", tempF: "63", weatherCode: "296", chanceofrain: "65" },
                { time: "2100", tempC: "13", tempF: "55", weatherCode: "119", chanceofrain: "30" },
            ],
        },
        {
            date: "2026-12-24",
            maxtempC: "23",
            mintempC: "10",
            maxtempF: "73",
            mintempF: "50",
            hourly: [{ time: "1200", tempC: "20", tempF: "68", weatherCode: "113" }],
        },
        {
            date: "2026-12-25",
            maxtempC: "16",
            mintempC: "8",
            maxtempF: "61",
            mintempF: "46",
            hourly: [{ time: "1200", tempC: "14", tempF: "57", weatherCode: "296" }],
        },
    ],
});

describe("Notification Center Weather widget parser", () => {
    test("parses wttr.in JSON in Celsius and Fahrenheit with hourly & 3-day forecast", () => {
        const c = parseWttrJson(SAMPLE, false, false);
        expect(c?.city).toBe("Cupertino");
        expect(c?.temp).toBe("18°");
        expect(c?.feelsLike).toBe("17°");
        expect(c?.humidity).toBe("54%");
        expect(c?.uvIndex).toBe("5");
        expect(c?.wind).toBe("14 km/h");
        expect(c?.sunrise).toBe("07:19 AM");
        expect(c?.sunset).toBe("04:55 PM");
        expect(c?.precipChance).toBe("65%");
        expect(c?.high).toBe("H:21°");
        expect(c?.low).toBe("L:11°");
        expect(c?.kind).toBe("partly");
        expect(c?.night).toBe(false);
        expect(c?.hourly.length).toBe(5);
        expect(c?.hourly[0]).toEqual({ label: "9AM", temp: "15°", kind: "sun", glyph: "☀" });
        expect(c?.hourly[3]?.kind).toBe("rain");
        expect(c?.daily.length).toBe(3);
        expect(c?.daily[0]?.label).toBe("Today");
        expect(c?.daily[1]?.label).toBe("Thu");
        expect(c?.daily[2]?.label).toBe("Fri");
        expect(c?.daily[2]?.kind).toBe("rain");
        expect(c?.daily[2]?.barStart).toBe(0);
        expect(c?.daily[1]?.barEnd).toBe(1);

        const f = parseWttrJson(SAMPLE, true, true);
        expect(f?.temp).toBe("64°");
        expect(f?.feelsLike).toBe("63°");
        expect(f?.wind).toBe("9 mph");
        expect(f?.high).toBe("H:70°");
        expect(f?.low).toBe("L:52°");
        expect(f?.hourly[0]?.label).toBe("09");
        expect(f?.hourly[2]?.temp).toBe("70°");
        expect(f?.daily[1]?.high).toBe("73°");
        expect(f?.sunrise).toBe("07:19");
        expect(f?.sunset).toBe("16:55");
    });

    test("handles condition codes and malformed input safely", () => {
        expect(weatherKind("113")).toBe("sun");
        expect(weatherKind("200")).toBe("storm");
        expect(weatherKind("338")).toBe("snow");
        expect(weatherKind("248")).toBe("fog");
        expect(parseWttrJson("")).toBeNull();
        expect(parseWttrJson("{invalid")).toBeNull();
    });

    test("slices upcoming 5 hourly slots wrapping into tomorrow and uses sunrise/sunset for night glyphs", () => {
        const fullDay = JSON.stringify({
            current_condition: [{
                temp_C: "9",
                temp_F: "48",
                weatherCode: "113",
                weatherDesc: [{ value: "Clear" }],
                localObsDateTime: "2026-12-23 05:30 PM",
            }],
            nearest_area: [{ areaName: [{ value: "Seoul" }] }],
            weather: [
                {
                    date: "2026-12-23",
                    maxtempC: "12",
                    mintempC: "2",
                    astronomy: [{ sunrise: "07:44 AM", sunset: "05:17 PM" }],
                    hourly: [0, 300, 600, 900, 1200, 1500, 1800, 2100].map(t => ({
                        time: String(t), tempC: "9", tempF: "48", weatherCode: "113",
                    })),
                },
                {
                    date: "2026-12-24",
                    maxtempC: "10",
                    mintempC: "1",
                    hourly: [0, 300, 600, 900].map(t => ({
                        time: String(t), tempC: "3", tempF: "37", weatherCode: "113",
                    })),
                },
            ],
        });
        const w = parseWttrJson(fullDay, false, false);
        expect(w?.night).toBe(true); // 5:30 PM > 5:17 PM sunset
        expect(w?.glyph).toBe("☽");
        expect(w?.hourly.map((h: any) => h.label)).toEqual(["3PM", "6PM", "9PM", "12AM", "3AM"]);
        expect(w?.hourly[0]?.glyph).toBe("☀"); // 3PM daytime
        expect(w?.hourly[1]?.glyph).toBe("☽"); // 6PM after 5:17 PM sunset
        expect(w?.hourly[3]?.glyph).toBe("☽"); // 12AM tomorrow night
    });
});
