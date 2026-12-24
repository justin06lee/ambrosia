import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { convertUnits, evaluateMath, evaluateQuickInfo, formatCountdown, matchSystemStatusQuery, parseDefineQuery, parseDictionaryJson, parseFilePath, parseLocalItems, parseSystemStatus, parseTimerQuery, parseWeatherQuery, parseWebTarget, parseWordNetText, scoreQuery } from "../../shell/search_convert.mjs";

describe("Spotlight unit conversions and natural math", () => {
    test("converts length, compound height, mass, temperature, volume, data, speed, area, time, and angles", () => {
        expect(convertUnits("100 km to mi")?.answer).toBe("62.1371 mi");
        expect(convertUnits("5 ft 10 in to cm")?.answer).toBe("177.8 cm");
        expect(convertUnits("72 F to C")?.answer).toBe("22.2222 °C");
        expect(convertUnits("0 C in K")?.answer).toBe("273.15 K");
        expect(convertUnits("2.5 kg in lb")?.answer).toBe("5.5116 lb");
        expect(convertUnits("16 GB to MB")?.answer).toBe("16000 MB");
        expect(convertUnits("1 GiB to MiB")?.answer).toBe("1024 MiB");
        expect(convertUnits("60 mph to km/h")?.answer).toBe("96.5606 km/h");
        expect(convertUnits("500 ml to cups")?.answer).toBe("2.1134 cups");
        expect(convertUnits("3 hours to minutes")?.answer).toBe("180 min");
        expect(convertUnits("180 deg to rad")?.answer).toBe("3.1416 rad");
        expect(convertUnits("500 kcal to kj")?.answer).toBe("2092 kJ");
        expect(convertUnits("1 kwh to mj")?.answer).toBe("3.6 MJ");
        expect(convertUnits("1 kwh to foobar")).toBeNull();
        expect(convertUnits("1 kwh to kj")?.answer).toBe("3600 kJ");
        expect(convertUnits("1 atm to psi")?.answer).toBe("14.6959 psi");
        expect(convertUnits("100 bar to kpa")?.answer).toBe("10000 kPa");
        expect(convertUnits("100 hp to kw")?.answer).toBe("74.57 kW");
        expect(convertUnits("100 km to kg")).toBeNull();
        // Implicit single-unit conversions respecting regionTemperature
        expect(convertUnits("72 f")?.answer).toBe("22.2222 °C");
        expect(convertUnits("22 c")?.answer).toBe("71.6 °F");
        expect(convertUnits("300 k", null, { temperature: "celsius" })?.answer).toBe("26.85 °C");
        expect(convertUnits("300 k", null, { temperature: "fahrenheit" })?.answer).toBe("80.33 °F");
        expect(convertUnits("5 ft 10 in")?.answer).toBe("177.8 cm");
        expect(convertUnits("10 km")?.answer).toBe("6.2137 mi");
        expect(convertUnits("150 lb")?.answer).toBe("68.0389 kg");
        expect(convertUnits("60 mph")?.answer).toBe("96.5606 km/h");
        expect(convertUnits("100 m2")?.answer).toBe("1076.39 ft²");
        expect(convertUnits("500 sqft")?.answer).toBe("46.4515 m²");
        expect(convertUnits("2 acres")?.answer).toBe("0.809371 ha");
    });

    test("converts currencies using live or default rates, detects web targets, and parses local index lines", () => {
        const rates = { EUR: 1, USD: 1.1, JPY: 165, KRW: 1500 };
        expect(convertUnits("$110 to EUR", rates)?.answer).toBe("100.00 EUR");
        expect(convertUnits("100 EUR in JPY", rates)?.answer).toBe("16,500 JPY");
        expect(convertUnits("1500 won to eur", rates)?.answer).toBe("1.00 EUR");
        expect(parseWebTarget("https://github.com/justin06lee")).toEqual({ url: "https://github.com/justin06lee", display: "github.com/justin06lee" });
        expect(parseWebTarget("apple.com/macos")).toEqual({ url: "https://apple.com/macos", display: "apple.com/macos" });
        expect(parseWebTarget("not a url")).toBeNull();
        expect(parseLocalItems("note\tDesign Spec\tWork\t/tmp/a.md\nevent\tStandup\tHome · 2026-12-23\t/tmp/h.ics\n")).toEqual([
            { kind: "note", title: "Design Spec", detail: "Work", extra: "/tmp/a.md" },
            { kind: "event", title: "Standup", detail: "Home · 2026-12-23", extra: "/tmp/h.ics" },
        ]);
    });

    test("evaluates arithmetic, natural percentages, math functions, and constants", () => {
        expect(evaluateMath("20% of 85")).toBe("17");
        expect(evaluateMath("15% off 200")).toBe("170");
        expect(evaluateMath("sqrt(144) + 3^2")).toBe("21");
        expect(evaluateMath("log10(1000) * 4")).toBe("12");
        expect(evaluateMath("2 * pi")).toBe(String(parseFloat((2 * Math.PI).toPrecision(12))));
        expect(evaluateMath("12 x 8")).toBe("96");
        expect(evaluateMath("10 − 3")).toBe("7");
        expect(evaluateMath("5!")).toBe("120");
        expect(evaluateMath("(2 + 3)!")).toBe("120");
        expect(evaluateMath("3² + 2³")).toBe("17");
        expect(evaluateMath("2(3 + 4)")).toBe("14");
        expect(evaluateMath("(2 + 3)(4 + 5)")).toBe("45");
        expect(evaluateMath("2pi")).toBe(String(parseFloat((2 * Math.PI).toPrecision(12))));
        expect(evaluateMath("2sqrt(9)")).toBe("6");
        expect(evaluateMath("42")).toBeUndefined();
    });

    test("evaluates world time, number bases, hex/rgb colors, date distances, and uuid", () => {
        const refNow = new Date("2026-12-22T15:30:00Z");
        const tokyo = evaluateQuickInfo("time in tokyo", refNow);
        expect(tokyo?.category).toBe("World Clock");
        expect(tokyo?.answer).toContain("12:30 AM");
        expect(tokyo?.detail).toBe("Tokyo (Asia/Tokyo)");

        expect(evaluateQuickInfo("0xff")?.answer).toBe("255");
        expect(evaluateQuickInfo("0b101010")?.answer).toBe("42");
        expect(evaluateQuickInfo("255 in hex")?.answer).toBe("0xFF");
        expect(evaluateQuickInfo("42 to binary")?.answer).toBe("0b101010");

        expect(evaluateQuickInfo("#007aff")?.answer).toBe("rgb(0, 122, 255)");
        expect(evaluateQuickInfo("#007aff")?.swatch).toBe("#007aff");
        expect(evaluateQuickInfo("#07f")?.swatch).toBe("#0077ff");
        expect(evaluateQuickInfo("rgb(0, 122, 255)")?.answer).toBe("#007aff");
        expect(evaluateQuickInfo("hsl(211, 100%, 50%)")?.swatch).toBe("#007bff");

        const until = evaluateQuickInfo("days until 2027-01-01", refNow);
        expect(until?.answer).toBe("10 days");
        expect(evaluateQuickInfo("days to dec 25", refNow)?.answer).toBe("3 days");
        expect(evaluateQuickInfo("days until dec 25", refNow)?.answer).toBe("3 days");
        expect(evaluateQuickInfo("days until christmas", refNow)?.answer).toBe("3 days");
        expect(evaluateQuickInfo("today + 30 days", refNow)?.copyValue).toBe("2027-01-21");
        expect(evaluateQuickInfo("today - 2 weeks", refNow)?.copyValue).toBe("2026-12-08");
        expect(evaluateQuickInfo("100 days from now", refNow)?.copyValue).toBe("2027-04-01");
        expect(evaluateQuickInfo("3 weeks ago", refNow)?.copyValue).toBe("2026-12-01");
        expect(evaluateQuickInfo("what day is 2027-01-01", refNow)?.answer).toBe("Friday");
        expect(evaluateQuickInfo("day of week dec 25", refNow)?.answer).toBe("Friday");
        expect(evaluateQuickInfo("week number", refNow)?.answer).toBe("Week 52");
        expect(evaluateQuickInfo("day of year", refNow)?.answer).toBe("Day 356 of 365");
        expect(evaluateQuickInfo("days left in year", refNow)?.answer).toBe("9 days left");
        expect(evaluateQuickInfo("is 2028 a leap year", refNow)?.copyValue).toBe("Yes");
        expect(evaluateQuickInfo("leap year 2026", refNow)?.copyValue).toBe("No");
        expect(evaluateQuickInfo("u+2318")?.answer).toBe("⌘");
        expect(evaluateQuickInfo("ascii A")?.answer).toBe("65");
        expect(evaluateQuickInfo("char 65")?.answer).toBe("A");
        expect(evaluateQuickInfo("epoch", refNow)?.answer).toBe(String(Math.floor(refNow.getTime() / 1000)));
        expect(evaluateQuickInfo("epoch 1700000000")?.copyValue).toBe("2023-11-14T22:13:20.000Z");
        expect(evaluateQuickInfo("roman 2026")?.answer).toBe("MMXXVI");
        expect(evaluateQuickInfo("MMXXVI to dec")?.answer).toBe("2026");
        expect(evaluateQuickInfo("18% tip on 85")?.answer).toBe("$100.30");
        expect(evaluateQuickInfo("split 120 by 4")?.answer).toBe("$30.00 each");
        expect(evaluateQuickInfo("192.168.1.0/24")?.answer).toBe("254 hosts");
        expect(evaluateQuickInfo("192.168.1.0/24")?.detail).toContain("192.168.1.1 – 192.168.1.254");
        expect(evaluateQuickInfo("10.0.0.5/32")?.answer).toBe("1 host");
        expect(evaluateQuickInfo("b64 hello world")?.answer).toBe("aGVsbG8gd29ybGQ=");
        expect(evaluateQuickInfo("b64 decode aGVsbG8gd29ybGQ=")?.answer).toBe("hello world");
        expect(evaluateQuickInfo("urlencode hello world&a=1")?.answer).toBe("hello%20world%26a%3D1");
        expect(evaluateQuickInfo("urldecode hello%20world%26a%3D1")?.answer).toBe("hello world&a=1");
        expect(evaluateQuickInfo("chmod 755")?.answer).toBe("rwxr-xr-x");
        expect(evaluateQuickInfo("chmod 4755")?.answer).toBe("rwsr-xr-x");
        expect(evaluateQuickInfo("chmod rwxr-x---")?.answer).toBe("0750");
        expect(evaluateQuickInfo("http 418")?.answer).toBe("418 I'm a Teapot");
        expect(evaluateQuickInfo("http 429")?.detail).toBe("HTTP Client Error");
        expect(evaluateQuickInfo("port 22")?.answer).toBe("22 · SSH / SFTP");
        expect(evaluateQuickInfo("port 5432")?.answer).toBe("5432 · PostgreSQL");
        expect(evaluateQuickInfo("ratio 1920x1080")?.answer).toBe("16:9");
        expect(evaluateQuickInfo("aspect 2560x1600")?.answer).toBe("8:5");
        expect(evaluateQuickInfo("aspect 2560x1600")?.detail).toContain("16:10");
        expect(evaluateQuickInfo("5 GB at 100 Mbps")?.answer).toBe("6m 40s");
        expect(evaluateQuickInfo("500 MB at 1 Gbps")?.answer).toBe("4.0s");
        expect(evaluateQuickInfo("days between 2026-01-01 and 2026-12-23")?.answer).toBe("356 days");
        expect(evaluateQuickInfo("unix 2026-12-25")?.answer).toBe("1798156800");
        expect(evaluateQuickInfo("cron 0 9 * * 1-5")?.answer).toBe("At 09:00 · Mon–Fri");
        expect(evaluateQuickInfo("cron */15 * * * *")?.answer).toBe("Every 15 minutes");
        expect(evaluateQuickInfo("pass 20")?.answer.length).toBe(20);
        expect(evaluateQuickInfo("time seoul", refNow)?.detail).toContain("Asia/Seoul");
        expect(evaluateQuickInfo("tokyo time", refNow, { clock24: true })?.copyValue).toMatch(/^\d{2}:\d{2}$/);
        expect(evaluateQuickInfo("3pm utc in kst", refNow)?.answer).toBe("12:00 AM (+1d)");
        expect(evaluateQuickInfo("14:00 utc to kst", refNow, { clock24: true })?.answer).toBe("23:00");
        expect(evaluateQuickInfo("9:30 am est to pst", refNow)?.answer).toBe("6:30 AM");

        const uuid = evaluateQuickInfo("uuid");
        expect(uuid?.answer).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/);
    });

    test("recognizes direct filesystem paths for Spotlight opening and reveal", () => {
        expect(parseFilePath("~/Documents/", "/home/justin")).toEqual({
            path: "/home/justin/Documents",
            name: "Documents",
            parent: "/home/justin",
            display: "~/Documents",
        });
        expect(parseFilePath("~", "/home/justin")).toEqual({
            path: "/home/justin",
            name: "justin",
            parent: "/home",
            display: "~",
        });
        expect(parseFilePath("/etc/hosts", "/home/justin")).toEqual({
            path: "/etc/hosts",
            name: "hosts",
            parent: "/etc",
            display: "/etc/hosts",
        });
        expect(parseFilePath("/", "/home/justin")).toEqual({
            path: "/",
            name: "/",
            parent: "/",
            display: "/",
        });
        expect(parseFilePath("//example.com", "/home/justin")).toBeNull();
        expect(parseFilePath("documents", "/home/justin")).toBeNull();
    });

    test("parses local Spotlight items across Notes, Calendar, Reminders, Mail, Contacts, and Music", () => {
        const items = parseLocalItems([
            "note\tDesign Notes\tWork\t/home/u/.local/share/ambrosia/notes/design.md",
            "mail\tLaunch Plan\tAlice\tmsg-1",
            "contact\tAlice Chen\talice@example.com\talice@example.com",
            "music\tMorning Light\tAmbient\t/home/u/Music/Ambient/Morning Light.flac",
            "unknown\tIgnored\tfoo\tbar",
        ].join("\n"));
        expect(items.map((i: { kind: string }) => i.kind)).toEqual(["note", "mail", "contact", "music"]);
        expect(items[1]).toEqual({ kind: "mail", title: "Launch Plan", detail: "Alice", extra: "msg-1" });
        expect(items[2]).toEqual({ kind: "contact", title: "Alice Chen", detail: "alice@example.com", extra: "alice@example.com" });
        expect(items[3]).toEqual({ kind: "music", title: "Morning Light", detail: "Ambient", extra: "/home/u/Music/Ambient/Morning Light.flac" });
    });

    test("parses Spotlight dictionary define queries, API JSON, and offline WordNet output", () => {
        expect(parseDefineQuery("define serendipity")).toBe("serendipity");
        expect(parseDefineQuery("definition of Ephemeral")).toBe("ephemeral");
        expect(parseDefineQuery("meaning of well-being")).toBe("well-being");
        expect(parseDefineQuery("define")).toBe("");
        expect(parseDefineQuery("define two words")).toBe("");

        const apiJson = JSON.stringify([{
            word: "ephemeral",
            phonetics: [{ text: "/ɪˈfɛm.ə.ɹəl/" }],
            meanings: [{
                partOfSpeech: "adjective",
                synonyms: ["transient", "fleeting"],
                definitions: [
                    { definition: "Lasting for a very short time.", example: "Fashions are ephemeral." },
                    { definition: "Short-lived in nature." },
                ],
            }],
        }]);
        const parsed = parseDictionaryJson("ephemeral", apiJson);
        expect(parsed?.word).toBe("ephemeral");
        expect(parsed?.phonetic).toBe("/ɪˈfɛm.ə.ɹəl/");
        expect(parsed?.partOfSpeech).toBe("adjective");
        expect(parsed?.definition).toBe("Lasting for a very short time.");
        expect(parsed?.synonyms).toEqual(["transient", "fleeting"]);
        expect(parsed?.entries.length).toBe(2);

        const wnOut = [
            "Overview of noun serendipity",
            "1. (2) serendipity -- (good luck in making unexpected and fortunate discoveries)",
        ].join("\n");
        const wn = parseWordNetText("serendipity", wnOut);
        expect(wn?.partOfSpeech).toBe("noun");
        expect(wn?.definition).toBe("good luck in making unexpected and fortunate discoveries");
    });

    test("parses Spotlight countdown timer queries and formats countdown clocks", () => {
        expect(parseTimerQuery("timer 5m")).toEqual({ seconds: 300, label: "", display: "5 min" });
        expect(parseTimerQuery("timer 25 min focus")).toEqual({ seconds: 1500, label: "focus", display: "25 min" });
        expect(parseTimerQuery("set timer for 1h 30m roast")).toEqual({ seconds: 5400, label: "roast", display: "1 hr 30 min" });
        expect(parseTimerQuery("timer 90s")).toEqual({ seconds: 90, label: "", display: "1 min 30 sec" });
        expect(parseTimerQuery("timer 1:30 tea")).toEqual({ seconds: 90, label: "tea", display: "1 min 30 sec" });
        expect(parseTimerQuery("timer 10")).toEqual({ seconds: 600, label: "", display: "10 min" });
        expect(parseTimerQuery("timer")).toBeNull();
        expect(formatCountdown(42)).toBe("00:42");
        expect(formatCountdown(300)).toBe("05:00");
        expect(formatCountdown(3665)).toBe("1:01:05");
    });

    test("evaluates Spotlight text utilities (wc, upper, lower, title, slug, camel, snake, reverse)", () => {
        expect(evaluateQuickInfo("wc Hello brave new world")?.answer).toBe("4 words · 21 chars");
        expect(evaluateQuickInfo("upper hello world")?.answer).toBe("HELLO WORLD");
        expect(evaluateQuickInfo("lower HELLO WORLD")?.answer).toBe("hello world");
        expect(evaluateQuickInfo("title macos golden gate")?.answer).toBe("Macos Golden Gate");
        expect(evaluateQuickInfo("slug Café & Brunch Menu!")?.answer).toBe("cafe-brunch-menu");
        expect(evaluateQuickInfo("camel hello world example")?.answer).toBe("helloWorldExample");
        expect(evaluateQuickInfo("snake helloWorldExample")?.answer).toBe("hello_world_example");
        expect(evaluateQuickInfo("reverse ambrosia")?.answer).toBe("aisorbma");
    });

    test("parses Spotlight city weather queries cleanly", () => {
        expect(parseWeatherQuery("weather Tokyo")).toBe("Tokyo");
        expect(parseWeatherQuery("weather in San Francisco")).toBe("San Francisco");
        expect(parseWeatherQuery("forecast Paris")).toBe("Paris");
        expect(parseWeatherQuery("Seoul weather")).toBe("Seoul");
        expect(parseWeatherQuery("weather")).toBe("");
        expect(parseWeatherQuery("weather today")).toBe("");
        expect(parseWeatherQuery("forecast")).toBe("");
    });

    test("parses and matches live Spotlight system status queries (ip, uptime, ram, disk)", () => {
        const status = parseSystemStatus([
            "host=ambrosia-book",
            "ip=192.168.1.42",
            "uptimeSec=274320",
            "memUsedMb=12698",
            "memTotalMb=32768",
            "diskAvailGb=184",
            "diskTotalGb=500",
        ].join("\n"));
        expect(status.host).toBe("ambrosia-book");
        expect(status.ip).toBe("192.168.1.42");
        expect(status.uptime).toBe("3d 4h 12m");
        expect(status.memSummary).toBe("12.4 GB / 32.0 GB (39%)");
        expect(status.diskSummary).toBe("184 GB available of 500 GB");

        expect(matchSystemStatusQuery("my ip", status)?.answer).toBe("192.168.1.42");
        expect(matchSystemStatusQuery("uptime", status)?.answer).toBe("3d 4h 12m");
        expect(matchSystemStatusQuery("ram", status)?.kind).toBe("memory");
        expect(matchSystemStatusQuery("disk space", status)?.kind).toBe("disk");
        expect(matchSystemStatusQuery("storage", status)?.answer).toBe("184 GB available of 500 GB");
        expect(matchSystemStatusQuery("unknown", status)).toBeNull();
        expect(matchSystemStatusQuery("ip", parseSystemStatus(""))).toBeNull();
    });

    test("evaluates Spotlight discounts, percentages, tip-splits, and date epochs", () => {
        expect(evaluateQuickInfo("25% off $80")?.answer).toBe("$60.00");
        expect(evaluateQuickInfo("25% off 80")?.answer).toBe("60");
        expect(evaluateQuickInfo("increase 80 by 15%")?.answer).toBe("92");
        expect(evaluateQuickInfo("add 10% to $50")?.answer).toBe("$55.00");
        expect(evaluateQuickInfo("what percent of 250 is 40")?.answer).toBe("16%");
        expect(evaluateQuickInfo("40 is what % of 250?")?.answer).toBe("16%");
        expect(evaluateQuickInfo("split $120 by 4 with 20% tip")?.answer).toBe("$36.00 each");
        expect(evaluateQuickInfo("epoch 2027-01-01")?.answer).toBe("1798761600");
    });

    test("evaluates Spotlight CSS typography, display PPI, and MIME type references", () => {
        expect(evaluateQuickInfo("24px to rem")?.answer).toBe("1.5rem");
        expect(evaluateQuickInfo("1.5rem to px")?.answer).toBe("24px");
        expect(evaluateQuickInfo("12pt to px")?.answer).toBe("16px");
        expect(evaluateQuickInfo("16px to pt")?.answer).toBe("12pt");
        expect(evaluateQuickInfo("ppi 3840x2160 27")?.answer).toBe("163.2 PPI");
        expect(evaluateQuickInfo("dpi 2560x1600 13.3")?.answer).toBe("227.0 PPI");
        expect(evaluateQuickInfo("mime pdf")?.answer).toBe("application/pdf");
        expect(evaluateQuickInfo("mime .webp")?.answer).toBe("image/webp");
    });

    test("evaluates Spotlight WCAG color contrast, pure-JS SHA-256, offline JWT decode, and compound interest", () => {
        const c1 = evaluateQuickInfo("contrast #000000 #ffffff");
        expect(c1?.answer).toBe("21.00:1");
        expect(c1?.detail).toContain("AAA Normal");
        const c2 = evaluateQuickInfo("wcag #fff #007aff");
        expect(c2?.answer).toBe("4.02:1");
        expect(c2?.detail).toContain("AA Large Only");

        const sha = evaluateQuickInfo("sha256 hello");
        expect(sha?.copyValue).toBe("2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824");
        expect(sha?.answer).toBe("2cf24dba5fb0a30e…");

        const token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJqdXN0aW4iLCJpc3MiOiJhbWJyb3NpYSIsImV4cCI6MTg5MzQ1NjAwMH0.sig";
        const jwt = evaluateQuickInfo("jwt " + token, new Date("2026-12-23T00:00:00Z"));
        expect(jwt?.answer).toContain("sub=justin");
        expect(jwt?.answer).toContain("iss=ambrosia");
        expect(jwt?.answer).toContain("exp 2030-01-01");

        const comp = evaluateQuickInfo("compound $10000 at 7% for 10 years");
        expect(comp?.answer).toBe("$19,671.51");
        expect(comp?.detail).toContain("+$9,671.51");
    });

    test("evaluates Spotlight mortgage/loan payments, resolution scaling, salary/hourly wage, and dice/random", () => {
        const mort = evaluateQuickInfo("mortgage $400000 at 6.5% for 30 years");
        expect(mort?.answer).toBe("$2,528.27/mo");
        expect(mort?.detail).toContain("360 mo");

        const zeroLoan = evaluateQuickInfo("loan $12000 at 0% for 2 years");
        expect(zeroLoan?.answer).toBe("$500.00/mo");

        const sc1 = evaluateQuickInfo("scale 1920x1080 to width 1280");
        expect(sc1?.answer).toBe("1280×720");
        expect(sc1?.copyValue).toBe("1280x720");
        const sc2 = evaluateQuickInfo("scale 3840x2160 to height 1080");
        expect(sc2?.answer).toBe("1920×1080");
        expect(sc2?.detail).toContain("50%");

        const hr = evaluateQuickInfo("$104k salary to hourly");
        expect(hr?.answer).toBe("$50.00/hr");
        const yr = evaluateQuickInfo("$50/hr to yearly");
        expect(yr?.answer).toBe("$104,000.00/yr");

        const coin = evaluateQuickInfo("flip coin");
        expect(["Heads", "Tails"]).toContain(coin?.answer ?? "");

        const dice = evaluateQuickInfo("roll 2d6+3");
        const diceVal = Number(dice?.answer);
        expect(diceVal).toBeGreaterThanOrEqual(5);
        expect(diceVal).toBeLessThanOrEqual(15);
        expect(dice?.detail).toContain("2d6 + 3");

        const rnd = evaluateQuickInfo("random 10 to 20");
        const rndVal = Number(rnd?.answer);
        expect(rndVal).toBeGreaterThanOrEqual(10);
        expect(rndVal).toBeLessThanOrEqual(20);
    });

    test("evaluates Spotlight BMI, running pace, SemVer comparison, and bidirectional Morse code", () => {
        const bmiMetric = evaluateQuickInfo("bmi 70kg 175cm");
        expect(bmiMetric?.answer).toBe("22.9 (Normal weight)");
        const bmiImp = evaluateQuickInfo("bmi 160lb 5'10\"");
        expect(bmiImp?.answer).toBe("23.0 (Normal weight)");

        const pace1 = evaluateQuickInfo("pace 5km in 25m");
        expect(pace1?.answer).toBe("5:00 /km");
        expect(pace1?.detail).toContain("12.0 km/h");
        const pace2 = evaluateQuickInfo("pace 10k in 48:30");
        expect(pace2?.answer).toBe("4:51 /km");

        const sem1 = evaluateQuickInfo("semver 2.1.0 vs 2.1.10");
        expect(sem1?.answer).toBe("2.1.0 < 2.1.10");
        const sem2 = evaluateQuickInfo("compare 2.0.0 vs 2.0.0-rc.1");
        expect(sem2?.answer).toBe("2.0.0 > 2.0.0-rc.1");

        const enc = evaluateQuickInfo("morse SOS");
        expect(enc?.answer).toBe("... --- ...");
        const dec = evaluateQuickInfo("morse ... --- ...");
        expect(dec?.answer).toBe("SOS");
    });

    test("evaluates Spotlight CIDR alias, direct Roman decode, ASCII/Unicode lookup, IPv4<->Int, and bitrate estimator", () => {
        const c24 = evaluateQuickInfo("cidr 192.168.1.42/24");
        expect(c24?.answer).toBe("254 hosts");
        expect(c24?.detail).toContain("mask 255.255.255.0");

        const r1 = evaluateQuickInfo("roman 2026");
        expect(r1?.answer).toBe("MMXXVI");
        const r2 = evaluateQuickInfo("roman MMXXVI");
        expect(r2?.answer).toBe("2026");

        const u1 = evaluateQuickInfo("unicode U+2318");
        expect(u1?.answer).toBe("⌘");
        const u2 = evaluateQuickInfo("unicode ⌘");
        expect(u2?.answer).toBe("8984 (U+2318)");
        const u3 = evaluateQuickInfo("ascii 65");
        expect(u3?.answer).toBe("A");

        const i1 = evaluateQuickInfo("ip2int 192.168.1.1");
        expect(i1?.answer).toBe("3232235777");
        expect(i1?.detail).toContain("0xC0A80101");
        const i2 = evaluateQuickInfo("int2ip 3232235777");
        expect(i2?.answer).toBe("192.168.1.1");
        const i3 = evaluateQuickInfo("int2ip 0xC0A80101");
        expect(i3?.answer).toBe("192.168.1.1");

        const br = evaluateQuickInfo("bitrate 8 Mbps for 10m");
        expect(br?.answer).toBe("600 MB");
    });

    test("evaluates Spotlight RAID calculator, Ohm's Law, POSIX signals, errno, and ISO week of date", () => {
        const r5 = evaluateQuickInfo("raid5 4x4TB");
        expect(r5?.answer).toBe("12 TB usable");
        expect(r5?.detail).toContain("1 drive fault tolerance");
        const r10 = evaluateQuickInfo("raid10 4x2TB");
        expect(r10?.answer).toBe("4 TB usable");

        const p1 = evaluateQuickInfo("12V 2A");
        expect(p1?.answer).toBe("24 W");
        expect(p1?.detail).toContain("6 Ω");
        const p2 = evaluateQuickInfo("5V 220 ohm");
        expect(p2?.answer).toBe("22.73 mA");

        const s1 = evaluateQuickInfo("sig 9");
        expect(s1?.answer).toBe("SIGKILL (9)");
        const s2 = evaluateQuickInfo("signal SIGTERM");
        expect(s2?.answer).toBe("SIGTERM (15)");

        const e1 = evaluateQuickInfo("errno 2");
        expect(e1?.answer).toBe("ENOENT (2)");
        const e2 = evaluateQuickInfo("errno EACCES");
        expect(e2?.answer).toBe("EACCES (13)");

        const w1 = evaluateQuickInfo("week of 2026-12-25");
        expect(w1?.answer).toBe("Week 52");
        expect(w1?.copyValue).toBe("W52");
    });

    test("evaluates Spotlight umask, musical pitch/MIDI, fuel economy, periodic elements, and IATA airports", () => {
        const um = evaluateQuickInfo("umask 022");
        expect(um?.answer).toBe("Files 644 · Dirs 755");
        expect(um?.detail).toContain("rw-r--r--");

        const n1 = evaluateQuickInfo("note A4");
        expect(n1?.answer).toBe("440.00 Hz");
        expect(n1?.detail).toContain("MIDI 69");
        const m1 = evaluateQuickInfo("midi 60");
        expect(m1?.answer).toContain("C4");
        const hz1 = evaluateQuickInfo("440 hz to note");
        expect(hz1?.answer).toBe("A4 (0¢ (in tune))");

        const f1 = evaluateQuickInfo("30 mpg to l/100km");
        expect(f1?.answer).toBe("7.84 L/100km");
        const f2 = evaluateQuickInfo("8 l/100km in mpg");
        expect(f2?.answer).toBe("29.40 mpg");

        const el1 = evaluateQuickInfo("element 79");
        expect(el1?.answer).toBe("Gold (Au)");
        const el2 = evaluateQuickInfo("element Si");
        expect(el2?.answer).toBe("Silicon (Si)");

        const ap = evaluateQuickInfo("iata ICN");
        expect(ap?.answer).toBe("ICN — Incheon International");
        expect(ap?.detail).toBe("Seoul, KR");
    });

    test("evaluates Spotlight paper sizes, country/dial codes, Kelvin CCT swatch, battery Wh/mAh, and NATO phonetic spelling", () => {
        const p1 = evaluateQuickInfo("paper A4");
        expect(p1?.answer).toBe("A4: 210 × 297 mm");
        expect(p1?.detail).toContain("2480 × 3508 px");

        const c1 = evaluateQuickInfo("country KR");
        expect(c1?.answer).toBe("South Korea (+82)");
        expect(c1?.detail).toContain("Seoul");
        const c2 = evaluateQuickInfo("dial +81");
        expect(c2?.answer).toBe("Japan (+81)");

        const k1 = evaluateQuickInfo("kelvin 2700k");
        expect(k1?.answer).toContain("Warm Incandescent");
        expect(k1?.swatch).toMatch(/^#[0-9a-f]{6}$/);
        const k2 = evaluateQuickInfo("cct 6500");
        expect(k2?.answer).toContain("Daylight D65");

        const b1 = evaluateQuickInfo("10000 mah at 3.7v");
        expect(b1?.answer).toBe("37.00 Wh");
        expect(b1?.detail).toContain("FAA carry-on OK");
        const b2 = evaluateQuickInfo("70 wh at 11.4v");
        expect(b2?.answer).toBe("6140 mAh");

        const n1 = evaluateQuickInfo("nato SFO");
        expect(n1?.answer).toBe("Sierra · Foxtrot · Oscar");
        expect(n1?.copyValue).toBe("Sierra Foxtrot Oscar");

        const t1 = evaluateQuickInfo("time in Dublin", new Date("2026-12-22T15:30:00Z"));
        expect(t1?.detail).toContain("Europe/Dublin");
        const t2 = evaluateQuickInfo("3pm PST to Auckland", new Date("2026-12-22T15:30:00Z"));
        expect(t2?.detail).toContain("Auckland");
    });

    test("evaluates Spotlight service-name port lookup, dB gain, transfer time, prime factorization, GCD/LCM, and duration math", () => {
        const p1 = evaluateQuickInfo("port postgres");
        expect(p1?.answer).toBe("5432 · PostgreSQL");
        const p2 = evaluateQuickInfo("port ssh");
        expect(p2?.answer).toBe("22 · SSH / SFTP");
        const p3 = evaluateQuickInfo("port wireguard");
        expect(p3?.answer).toBe("51820 · WireGuard");

        const db1 = evaluateQuickInfo("db 6");
        expect(db1?.answer).toContain("amplitude");
        expect(db1?.detail).toContain("+6 dB");

        const dl = evaluateQuickInfo("download 50 GB at 500 Mbps");
        expect(dl?.answer).toBe("13m 20s");
        const cp = evaluateQuickInfo("transfer 10 GB at 500 MB/s");
        expect(cp?.answer).toBe("20s");

        const f1 = evaluateQuickInfo("factor 360");
        expect(f1?.answer).toBe("2³ × 3² × 5");
        const f2 = evaluateQuickInfo("isprime 997");
        expect(f2?.answer).toBe("997 is prime");

        const g1 = evaluateQuickInfo("gcd 48 18");
        expect(g1?.answer).toBe("GCD = 6");
        const l1 = evaluateQuickInfo("lcm 12 18");
        expect(l1?.answer).toBe("LCM = 36");

        const d1 = evaluateQuickInfo("2h 45m + 1h 35m");
        expect(d1?.answer).toBe("4h 20m");
        const d2 = evaluateQuickInfo("3h 10m - 45m");
        expect(d2?.answer).toBe("2h 25m");
    });

    test("converts pyeong/sq ft, Mach, bits, micrograms, and expanded world currencies", () => {
        const p1 = convertUnits("32 pyeong to m2");
        expect(p1?.answer).toBe("105.79 m²");
        const p2 = convertUnits("32평");
        expect(p2?.answer).toBe("105.79 m²");
        const p3 = convertUnits("1000 sq ft to sq m");
        expect(p3?.answer).toBe("92.903 m²");
        const m1 = convertUnits("2 mach to km/h");
        expect(m1?.answer).toBe("2450.09 km/h");
        const b1 = convertUnits("1024 bits to bytes");
        expect(b1?.answer).toBe("128 B");
        const c1 = convertUnits("100 USD to THB");
        expect(c1?.answer).toContain("THB");
        const c2 = convertUnits("50 USD to VND");
        expect(c2?.answer).toMatch(/^\d[\d,]* VND$/);
    });

    test("converts frequency, data rate/bandwidth, meteorological pressure, and SI sub-millisecond time", () => {
        expect(convertUnits("1 gbps to mb/s")?.answer).toBe("125 MB/s");
        expect(convertUnits("500 mbps")?.answer).toBe("62.5 MB/s");
        expect(convertUnits("2.4 ghz to mhz")?.answer).toBe("2400 MHz");
        expect(convertUnits("3600 rpm to hz")?.answer).toBe("60 Hz");
        expect(convertUnits("1013.25 hpa to atm")?.answer).toBe("1 atm");
        expect(convertUnits("500 us to ms")?.answer).toBe("0.5 ms");
        expect(convertUnits("0.5 turn to deg")?.answer).toBe("180 °");
    });

    test("blocks prototype property lookups and deep recursion in conversions, math, and world clock", () => {
        expect(convertUnits("10 constructor to m")).toBeNull();
        expect(convertUnits("10 m to constructor")).toBeNull();
        expect(convertUnits("100 constructor")).toBeNull();
        expect(convertUnits("10 toString to kg")).toBeNull();
        expect(evaluateQuickInfo("time in constructor")).toBeNull();
        expect(evaluateQuickInfo("time in toString")).toBeNull();
        expect(evaluateMath("constructor(1)")).toBeUndefined();
        expect(evaluateMath("(".repeat(200) + "1" + ")".repeat(200))).toBeUndefined();
        expect(evaluateMath("-".repeat(200) + "1")).toBeUndefined();
    });

    test("handles overflowing compound interest, mortgage, and huge date offsets without NaN/Infinity/RangeError", () => {
        expect(evaluateQuickInfo("compound $10000 at 50000% for 200 years")).toBeNull();
        expect(evaluateQuickInfo("mortgage $400000 at 1000% for 100 years")).toBeNull();
        expect(evaluateQuickInfo("999999999999999 days from now")).toBeNull();
        expect(evaluateQuickInfo("999999999999999 weeks ago")).toBeNull();
        expect(evaluateQuickInfo("999999999999999 months from now")).toBeNull();
        expect(evaluateQuickInfo("999999999999999 years ago")).toBeNull();
        // JWT with huge out-of-range exp still decodes remaining claims without throwing RangeError
        const hugeExpPayload = Buffer.from(JSON.stringify({ sub: "alice", exp: 1e16 })).toString("base64url");
        const jwtRes = evaluateQuickInfo(`jwt eyJhbGciOiJIUzI1NiJ9.${hugeExpPayload}.sig`);
        expect(jwtRes?.answer).toBe("sub=alice");
    });

    test("supports compact Spotlight timers (1h30m), rejects invalid colon times, accents in weather queries, and rounded disk status", () => {
        expect(parseTimerQuery("timer 1h30m focus")).toEqual({ seconds: 5400, label: "focus", display: "1 hr 30 min" });
        expect(parseTimerQuery("timer 2m30s tea")).toEqual({ seconds: 150, label: "tea", display: "2 min 30 sec" });
        expect(parseTimerQuery("timer 1:75")).toBeNull();
        expect(parseTimerQuery("timer 1:05:60")).toBeNull();
        expect(parseWeatherQuery("weather São Paulo")).toBe("São Paulo");
        expect(parseWeatherQuery("Zürich weather")).toBe("Zürich");
        expect(parseWeatherQuery("forecast Montréal")).toBe("Montréal");
        const st = parseSystemStatus("diskAvailGb=123.4\ndiskTotalGb=500.3\n");
        expect(st.diskDetail).toBe("376.9 GB used (75%) · Open Storage Settings");
    });

    test("validates exact calendar dates, supports accented world clock cities, rejects UTF-16 surrogates, and round-trips 4-byte UTF-8 Base64 emoji", () => {
        const ref = new Date("2026-06-01T12:00:00Z");
        expect(evaluateQuickInfo("days until 2026-02-30", ref)).toBeNull();
        expect(evaluateQuickInfo("days until 2026-99-99", ref)).toBeNull();
        expect(evaluateQuickInfo("days until feb 31", ref)).toBeNull();
        expect(evaluateQuickInfo("epoch 2026-02-30", ref)).toBeNull();
        expect(evaluateQuickInfo("epoch 2028-02-29", ref)?.answer).toBe("1835395200");
        expect(evaluateQuickInfo("time in São Paulo", ref)?.detail).toContain("America/Sao_Paulo");
        expect(evaluateQuickInfo("Zürich time", ref)?.detail).toContain("Europe/Zurich");
        expect(evaluateQuickInfo("time in Montréal", ref)?.detail).toContain("America/Toronto");
        expect(evaluateQuickInfo("3pm pst in Zürich", ref)?.detail).toContain("Zurich");
        expect(evaluateQuickInfo("u+d800", ref)).toBeNull();
        expect(evaluateQuickInfo("char 55296", ref)).toBeNull();
        const enc = evaluateQuickInfo("base64 encode 🍎", ref);
        expect(enc?.answer).toBe("8J+Njg==");
        expect(evaluateQuickInfo("base64 decode 8J+Njg==", ref)?.answer).toBe("🍎");
        expect(evaluateQuickInfo("days between 2026-02-30 and 2026-03-01", ref)).toBeNull();
        expect(evaluateQuickInfo("days between 2028-02-28 and 2028-03-01", ref)?.answer).toBe("2 days");
        expect(evaluateQuickInfo("cron 99 99 * * *", ref)).toBeNull();
        expect(evaluateQuickInfo("cron 0 25 * * *", ref)).toBeNull();
        expect(evaluateQuickInfo("cron */0 * * * *", ref)).toBeNull();
        expect(evaluateQuickInfo("cron 0 9 * * constructor", ref)).toBeNull();
        expect(evaluateQuickInfo("cron */15 * * * *", ref)?.answer).toBe("Every 15 minutes");
        expect(evaluateQuickInfo("cron 0 9 * * 1-5", ref)?.answer).toBe("At 09:00 · Mon–Fri");
    });

    test("normalizes dot-segments in file paths, supports accented define, countdown timers, temp weather, TB disks, and hostname status", () => {
        expect(parseFilePath("~/Documents/../Downloads", "/home/alice")).toEqual({
            path: "/home/alice/Downloads",
            name: "Downloads",
            parent: "/home/alice",
            display: "~/Downloads",
        });
        expect(parseFilePath("/etc/./hosts", "/home/alice")?.path).toBe("/etc/hosts");
        expect(parseDefineQuery("define café")).toBe("café");
        expect(parseDefineQuery("definition of naïve")).toBe("naïve");
        expect(parseTimerQuery("countdown 10m break")).toEqual({ seconds: 600, label: "break", display: "10 min" });
        expect(parseWeatherQuery("temp in Tokyo")).toBe("Tokyo");
        expect(parseWeatherQuery("Seoul temperature")).toBe("Seoul");
        const tb = parseSystemStatus("host=ambrosia-box\nip=10.0.0.5\ndiskAvailGb=1536\ndiskTotalGb=2048\n");
        expect(tb.diskSummary).toBe("1.5 TB available of 2.0 TB");
        expect(matchSystemStatusQuery("hostname", tb)?.answer).toBe("ambrosia-box");
        expect(matchSystemStatusQuery("computer name", tb)?.copyValue).toBe("ambrosia-box");
        expect(evaluateQuickInfo("today + 99999999 days", new Date("2026-06-01T12:00:00Z"))).toBeNull();
        expect(evaluateQuickInfo("ascii 🍎", new Date("2026-06-01T12:00:00Z"))?.answer).toBe("127822");
    });

    test("supports inline +/- percentages, octal/cross-base conversions, and color-prefixed lookups", () => {
        expect(evaluateMath("150 + 20%")).toBe("180");
        expect(evaluateMath("150 - 20%")).toBe("120");
        expect(evaluateMath("$200 + 8.5%")).toBe("217");
        expect(evaluateQuickInfo("0o755")?.answer).toBe("493");
        expect(evaluateQuickInfo("0xff to dec")?.answer).toBe("255");
        expect(evaluateQuickInfo("0b101010 to dec")?.answer).toBe("42");
        expect(evaluateQuickInfo("0b101010 to hex")?.answer).toBe("0x2A");
        expect(evaluateQuickInfo("0o755 to hex")?.answer).toBe("0x1ED");
        expect(evaluateQuickInfo("color #007aff")?.answer).toBe("rgb(0, 122, 255)");
        expect(evaluateQuickInfo("colour rgb(0, 122, 255)")?.answer).toBe("#007aff");
    });

    test("scoreQuery supports macOS Spotlight initials/acronyms and multi-word AND queries", () => {
        expect(scoreQuery("act", "activity monitor", ["activity monitor"])).toBe(3);
        expect(scoreQuery("mon", "activity monitor", ["activity monitor"])).toBe(2);
        expect(scoreQuery("am", "activity monitor", ["activity monitor"])).toBe(2.2);
        expect(scoreQuery("du", "disk utility", ["disk utility"])).toBe(2.2);
        expect(scoreQuery("fb", "font book", ["font book"])).toBe(2.2);
        expect(scoreQuery("vs", "visual studio code", ["visual studio code"])).toBe(1.8);
        expect(scoreQuery("dock auto", "desktop & dock", ["desktop & dock", "size", "autohide", "position"])).toBe(1.6);
        expect(scoreQuery("dock hide", "desktop & dock", ["desktop & dock", "size", "autohide", "position"])).toBe(1.1);
        expect(scoreQuery("dock bluetooth", "desktop & dock", ["desktop & dock", "size", "autohide"])).toBe(0);
    });

    test("generates CSPRNG strong passwords with all character classes + sensitive flag and valid RFC 4122 UUID v4", () => {
        const entropyHex = "0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f20"
            + "2122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f40";
        const pw = evaluateQuickInfo("pass 20", new Date("2026-06-01T12:00:00Z"), { entropyHex });
        expect(pw?.sensitive).toBe(true);
        expect(pw?.answer.length).toBe(20);
        expect(/[A-Z]/.test(pw?.answer ?? "")).toBe(true);
        expect(/[a-z]/.test(pw?.answer ?? "")).toBe(true);
        expect(/[0-9]/.test(pw?.answer ?? "")).toBe(true);
        expect(/[!@#$%^&*_-]/.test(pw?.answer ?? "")).toBe(true);
        // Same CSPRNG entropy produces deterministic output (proving entropyHex is consumed)
        const pw2 = evaluateQuickInfo("pass 20", new Date("2026-06-01T12:00:00Z"), { entropyHex });
        expect(pw2?.answer).toBe(pw?.answer);

        const u = evaluateQuickInfo("uuid", new Date("2026-06-01T12:00:00Z"), { entropyHex });
        expect(u?.answer).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/);
    });

    test("uses exact BigInt LCM, ReDoS-free duration arithmetic (including days), and huge-paste guards", () => {
        expect(evaluateQuickInfo("lcm 999999937 999999929")?.copyValue).toBe("999999866000004473");
        expect(evaluateQuickInfo("gcd 48 18 30")?.copyValue).toBe("6");
        expect(evaluateQuickInfo("2d 4h - 12h")?.answer).toBe("40h");
        expect(evaluateQuickInfo("1h 20m 30s + 40m 45s")?.answer).toBe("2h 1m 15s");
        // Adversarial ReDoS input returns null instantly
        const t0 = performance.now();
        expect(evaluateQuickInfo("1h ".repeat(35) + "+ 1h x")).toBeNull();
        expect(performance.now() - t0).toBeLessThan(100);
        // Huge clipboard pastes short-circuit safely
        expect(evaluateQuickInfo("a".repeat(9000))).toBeNull();
        expect(evaluateMath("1+".repeat(600) + "1")).toBeUndefined();
        expect(convertUnits("100 km to mi " + "a".repeat(260))).toBeNull();
    });

    test("supports implicit single-currency Spotlight queries and guards compound feet/inches overflow", () => {
        const eur = convertUnits("€50");
        expect(eur?.detail).toContain("50");
        expect(eur?.answer).toMatch(/\bUSD$/);
        const krw = convertUnits("₩50000");
        expect(krw?.answer).toMatch(/\bUSD$/);
        const usdDefault = convertUnits("$100");
        expect(usdDefault?.answer).toMatch(/\bEUR$/);
        const usdToPref = convertUnits("$100", null, { currency: "KRW" });
        expect(usdToPref?.answer).toMatch(/\bKRW$/);
        const codeSingle = convertUnits("100 eur");
        expect(codeSingle?.answer).toMatch(/\bUSD$/);
        // Overflow / oversized compound feet/inches never produces Infinity
        expect(convertUnits("9".repeat(250) + " ft 1 in")).toBeNull();
    });
});
