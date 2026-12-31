import { describe, expect, test } from "bun:test";
import * as Cal from "../kit/ical.mjs";
import * as R from "./qml/reminders.mjs";
import * as Watch from "./qml/watch.mjs";

// Thursday 10 December 2026, 10:30 in the morning, here.
const now = new Date(2026, 11, 10, 10, 30, 0).getTime();
const reminder = (title: string, more: object = {}) => R.freshReminder(now, { uid: title.toLowerCase().replace(/\s+/g, "-"), title, ...more });
const list = (id: string, name: string, reminders: object[], more: object = {}) =>
    Object.assign(R.freshList(id, name, "#007AFF", 0), { reminders }, more);
const titles = (parts: { title: string; rows: { title: string }[] }[]) => parts.map(part => [part.title, part.rows.map(row => row.title)]);

describe("an iCalendar file", () => {
    test("is read into components with their properties in order", () => {
        const [calendar] = Cal.parse("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VTODO\r\nUID:a\r\nSUMMARY:Milk\r\nEND:VTODO\r\nEND:VCALENDAR\r\n");
        expect(calendar.name).toBe("VCALENDAR");
        expect(calendar.props.map(each => each.name)).toEqual(["VERSION"]);
        expect(calendar.parts[0].props.map(each => [each.name, each.value])).toEqual([["UID", "a"], ["SUMMARY", "Milk"]]);
    });
    test("a folded line is one line, with bare newlines too", () => {
        const [calendar] = Cal.parse("BEGIN:VCALENDAR\nX-A:one\n  two\n\tthree\nEND:VCALENDAR\n");
        expect(calendar.props[0].value).toBe("one twothree");
    });
    test("parameters, quoted where they hold a colon, and RFC 6868 caret escaping", () => {
        const [calendar] = Cal.parse("BEGIN:VCALENDAR\r\nDUE;TZID=\"Europe/Rome:x\";VALUE=DATE-TIME:20261210T090000\r\nEND:VCALENDAR\r\n");
        const due = calendar.props[0];
        expect(due.params).toEqual([["TZID", "Europe/Rome:x"], ["VALUE", "DATE-TIME"]]);
        expect(due.value).toBe("20261210T090000");
        expect(Cal.write([calendar])).toContain("DUE;TZID=\"Europe/Rome:x\";VALUE=DATE-TIME:20261210T090000\r\n");
        // Verify RFC 6868 round-trip for double quotes, carets, and newlines in parameter values
        const [rt] = Cal.parse("BEGIN:VCALENDAR\r\nATTENDEE;CN=\"Dr. ^'Al^'^^2^nRoom 4\":mailto:al@example.com\r\nEND:VCALENDAR\r\n");
        expect(rt.props[0].params[0]).toEqual(["CN", "Dr. \"Al\"^2\nRoom 4"]);
        const serialized = Cal.write([rt]);
        expect(serialized).toContain("CN=Dr. ^'Al^'^^2^nRoom 4:");
        expect(Cal.parse(serialized)[0].props[0].params[0]).toEqual(["CN", "Dr. \"Al\"^2\nRoom 4"]);
    });
    test("a long line is folded at 75 octets and never inside a character", () => {
        const text = "SUMMARY:" + "é".repeat(60);
        const folded = Cal.fold(text);
        for (const piece of folded.split("\r\n"))
            expect(new TextEncoder().encode(piece).length).toBeLessThanOrEqual(75);
        expect(folded.split("\r\n ").join("")).toBe(text);
        expect(Cal.parse("BEGIN:X\r\n" + folded + "\r\nEND:X\r\n")[0].props[0].value).toBe("é".repeat(60));
    });
    test("text is escaped and comes back", () => {
        const words = "Eggs, milk; a back\\slash\nand a second line with a separator";
        expect(Cal.escape(words)).toBe("Eggs\\, milk\\; a back\\\\slash\\nand a second line with a separator");
        expect(Cal.unescape(Cal.escape(words))).toBe(words);
    });
    test("dates and moments", () => {
        expect(Cal.readDate("20261210")).toEqual({ date: "2026-12-10", time: "", utc: false });
        expect(Cal.readDate("20261210T093000Z")).toEqual({ date: "2026-12-10", time: "09:30", utc: true });
        expect(Cal.readDate("soon")).toBeNull();
        expect(Cal.stamp(Date.UTC(2026, 11, 10, 9, 5, 7))).toBe("20261210T090507Z");
        expect(Cal.moment("20261210T090507Z")).toBe(Date.UTC(2026, 11, 10, 9, 5, 7));
        expect(Cal.moment("20261210T090507")).toBe(new Date(2026, 11, 10, 9, 5, 7).getTime());
    });
    test("an END with no BEGIN, and words that are no line, are passed over", () => {
        const top = Cal.parse("nonsense\r\nEND:VTODO\r\nBEGIN:VCALENDAR\r\nVERSION:2.0\r\nEND:VCALENDAR\r\n");
        expect(top.length).toBe(1);
        expect(top[0].props.length).toBe(1);
    });
});

describe("a list's file", () => {
    test("a list is written as a calendar of VTODOs and read back the same", () => {
        const made = list("home", "Home, sweet", [
            reminder("Milk", { notes: "Two liters\nwhole", due: { date: "2026-12-10", time: "" }, flagged: true, priority: 1 }),
            reminder("Call", { due: { date: "2026-12-11", time: "09:30" } }),
            reminder("Done", { completed: Date.UTC(2026, 11, 9, 8, 0, 0) }),
        ], { color: "#FF9500", order: 3 });
        const text = R.writeList(made);
        expect(text.startsWith("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//Ambrosia//Reminders//EN\r\nX-WR-CALNAME:Home\\, sweet\r\nX-APPLE-CALENDAR-COLOR:#FF9500\r\nX-AMBROSIA-ORDER:3\r\n")).toBe(true);
        expect(text).toContain("SUMMARY:Milk\r\nDESCRIPTION:Two liters\\nwhole\r\nDUE;VALUE=DATE:20261210\r\nSTATUS:NEEDS-ACTION\r\nPRIORITY:1\r\nX-AMBROSIA-FLAGGED:TRUE\r\n");
        expect(text).toContain("DUE:20261211T093000\r\n");
        expect(text).toContain("STATUS:COMPLETED\r\nCOMPLETED:20261209T080000Z\r\nPERCENT-COMPLETE:100\r\n");
        const back = R.parseList(text, "home", 0);
        expect(back.name).toBe("Home, sweet");
        expect(back.color).toBe("#FF9500");
        expect(back.order).toBe(3);
        expect(back.reminders.map(each => [each.title, each.notes, each.due, each.flagged, each.priority, each.completed])).toEqual([
            ["Milk", "Two liters\nwhole", { date: "2026-12-10", time: "" }, true, 1, 0],
            ["Call", "", { date: "2026-12-11", time: "09:30" }, false, 0, 0],
            ["Done", "", null, false, 0, Date.UTC(2026, 11, 9, 8, 0, 0)],
        ]);
        expect(R.writeList(back)).toBe(text);
    });
    test("what another program wrote is kept: properties, alarms, events, a zone", () => {
        const text = [
            "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Other//EN", "CALSCALE:GREGORIAN", "X-WR-CALNAME:Work", "X-APPLE-CALENDAR-COLOR:#FF2968FF",
            "BEGIN:VTIMEZONE", "TZID:Europe/Rome", "END:VTIMEZONE",
            "BEGIN:VTODO", "UID:one", "DTSTAMP:20261201T080000Z", "SUMMARY:Report", "DTSTART;TZID=Europe/Rome:20261210T080000",
            "DUE;TZID=Europe/Rome:20261210T090000", "RELATED-TO:zero", "X-APPLE-SORT-ORDER:12", "STATUS:IN-PROCESS",
            "BEGIN:VALARM", "ACTION:DISPLAY", "TRIGGER:-PT15M", "END:VALARM",
            "END:VTODO",
            "BEGIN:VEVENT", "UID:party", "SUMMARY:Party", "END:VEVENT",
            "END:VCALENDAR", "",
        ].join("\r\n");
        const read = R.parseList(text, "work", 0);
        expect(read.color).toBe("#FF2968");
        expect(read.reminders[0].due).toEqual({ date: "2026-12-10", time: "09:00" });
        const out = R.writeList(read);
        for (const kept of ["CALSCALE:GREGORIAN", "BEGIN:VTIMEZONE\r\nTZID:Europe/Rome\r\nEND:VTIMEZONE", "DTSTART;TZID=Europe/Rome:20261210T080000",
                            "DUE;TZID=Europe/Rome:20261210T090000", "RELATED-TO:zero", "X-APPLE-SORT-ORDER:12", "STATUS:IN-PROCESS",
                            "BEGIN:VALARM\r\nACTION:DISPLAY\r\nTRIGGER:-PT15M\r\nEND:VALARM", "BEGIN:VEVENT\r\nUID:party\r\nSUMMARY:Party\r\nEND:VEVENT"])
            expect(out).toContain(kept);
        // A changed date is written plainly, and the start that went with the old one goes.
        read.reminders[0].due = { date: "2026-12-12", time: "09:00" };
        const moved = R.writeList(read);
        expect(moved).toContain("DUE:20261212T090000\r\n");
        expect(moved).not.toContain("DTSTART");
    });
    test("a date in UTC is this computer's day and time", () => {
        const at = new Date(2026, 11, 10, 23, 15, 0);
        const read = R.parseList("BEGIN:VCALENDAR\r\nBEGIN:VTODO\r\nUID:x\r\nSUMMARY:Late\r\nDUE:" + Cal.stamp(at.getTime()) + "\r\nEND:VTODO\r\nEND:VCALENDAR\r\n", "x", 0);
        expect(read.reminders[0].due).toEqual({ date: "2026-12-10", time: "23:15" });
        expect(read.name).toBe("x");
        expect(read.color).toBe("#007AFF");
    });
    test("done is told by the status, the date or the percent", () => {
        const one = (line: string) => R.parseList("BEGIN:VCALENDAR\r\nBEGIN:VTODO\r\nUID:x\r\nLAST-MODIFIED:20261201T080000Z\r\n" + line + "\r\nEND:VTODO\r\nEND:VCALENDAR\r\n", "x", 0).reminders[0];
        expect(one("STATUS:COMPLETED").completed).toBe(Date.UTC(2026, 11, 1, 8, 0, 0));
        expect(one("COMPLETED:20261202T080000Z").completed).toBe(Date.UTC(2026, 11, 2, 8, 0, 0));
        expect(one("PERCENT-COMPLETE:100").completed).not.toBe(0);
        expect(one("PERCENT-COMPLETE:40").completed).toBe(0);
    });
    test("a list's file name is its name in plain letters, unlike the others", () => {
        expect(R.listId("Groceries & Co.", [])).toBe("groceries-co");
        expect(R.listId("Home", ["home", "home-2"])).toBe("home-3");
        expect(R.listId("日本", [])).toBe("list");
        expect(R.uid(now)).not.toBe(R.uid(now));
    });
});

describe("days", () => {
    test("sums of days hold across months and years", () => {
        expect(R.addDays("2026-12-31", 1)).toBe("2027-01-01");
        expect(R.addDays("2026-03-01", -1)).toBe("2026-02-28");
        expect(R.daysBetween("2026-12-10", "2027-01-10")).toBe(31);
        expect(R.weekdayOf("2026-12-10")).toBe(4);
    });
    test("a due date in words", () => {
        expect(R.dueText({ date: "2026-12-10", time: "" }, now, false)).toBe("Today");
        expect(R.dueText({ date: "2026-12-11", time: "09:05" }, now, false)).toBe("Tomorrow, 9:05\u202FAM");
        expect(R.dueText({ date: "2026-12-09", time: "00:30" }, now, false)).toBe("Yesterday, 12:30\u202FAM");
        expect(R.dueText({ date: "2026-12-25", time: "17:00" }, now, false)).toBe("12/25/26, 5:00\u202FPM");
        expect(R.dueText({ date: "2026-12-25", time: "17:00" }, now, true)).toBe("12/25/26, 17:00");
        expect(R.dueText({ date: "2026-12-25", time: "" }, now, false, (day: string) => "25.12." + day.slice(0, 4))).toBe("25.12.2026");
    });
    test("late: a time once passed, a day once over", () => {
        expect(R.late(reminder("a", { due: { date: "2026-12-10", time: "" } }), now)).toBe(false);
        expect(R.late(reminder("a", { due: { date: "2026-12-09", time: "" } }), now)).toBe(true);
        expect(R.late(reminder("a", { due: { date: "2026-12-10", time: "10:00" } }), now)).toBe(true);
        expect(R.late(reminder("a", { due: { date: "2026-12-10", time: "11:00" } }), now)).toBe(false);
        expect(R.late(reminder("a", { due: { date: "2026-12-09", time: "" }, completed: now }), now)).toBe(false);
        expect(R.late(reminder("a"), now)).toBe(false);
    });
    test("Mark Due Date As", () => {
        expect(R.postponed({ date: "2026-12-01", time: "09:00" }, "today", now)).toEqual({ date: "2026-12-10", time: "09:00" });
        expect(R.postponed(null, "tomorrow", now)).toEqual({ date: "2026-12-11", time: "" });
        expect(R.postponed(null, "weekend", now)).toEqual({ date: "2026-12-12", time: "" });
        expect(R.postponed(null, "nextWeek", now)).toEqual({ date: "2026-12-14", time: "" });
        expect(R.postponed({ date: "2026-12-01", time: "" }, "none", now)).toBeNull();
        const saturday = new Date(2026, 11, 12, 9, 0, 0).getTime(), sunday = new Date(2026, 11, 13, 9, 0, 0).getTime();
        expect(R.postponed(null, "weekend", saturday)!.date).toBe("2026-12-13");
        expect(R.postponed(null, "weekend", sunday)!.date).toBe("2026-12-19");
        expect(R.postponed(null, "nextWeek", sunday)!.date).toBe("2026-12-14");
    });
});

describe("what is listed", () => {
    const home = () => list("home", "Home", [
        reminder("Milk", { due: { date: "2026-12-10", time: "" } }),
        reminder("Rent", { due: { date: "2026-12-08", time: "" }, flagged: true }),
        reminder("Dentist", { due: { date: "2026-12-10", time: "15:00" }, notes: "\nBring the card\nand the form" }),
        reminder("Paint", {}),
        reminder("Swept", { completed: now - 3600000 }),
    ], { order: 1 });
    const work = () => list("work", "Work", [
        reminder("Standup", { due: { date: "2026-12-10", time: "09:00" }, priority: 1 }),
        reminder("Dinner", { due: { date: "2026-12-10", time: "19:30" } }),
        reminder("Review", { due: { date: "2026-12-12", time: "" }, priority: 9 }),
        reminder("Offsite", { due: { date: "2026-12-28", time: "" } }),
        reminder("Taxes", { due: { date: "2027-02-01", time: "" }, flagged: true }),
        reminder("Filed", { completed: now - 20 * 86400000 }),
    ], { order: 2, color: "#FF3B30" });
    const both = () => [work(), home()];

    test("the tiles' counts and each list's", () => {
        expect(R.counts(both(), now)).toEqual({ today: 5, scheduled: 8, all: 9, flagged: 2, completed: 2, lists: { home: 4, work: 5 } });
    });
    test("Today: what is late or has no time first, then Morning, Afternoon, Tonight", () => {
        const parts = R.sections(both(), "today", now, { groupByTime: true });
        expect(titles(parts)).toEqual([["", ["Rent", "Milk"]], ["Morning", ["Standup"]], ["Afternoon", ["Dentist"]], ["Tonight", ["Dinner"]]]);
        expect(parts[0].rows[0].late).toBe(true);
        expect([parts[0].rows[0].note, parts[0].rows[0].info]).toEqual(["", "Home – 12/8/26"]);
        expect([parts[1].rows[0].info, parts[1].rows[0].late]).toEqual(["Work – Today, 9:00\u202FAM", true]);
        expect([parts[2].rows[0].note, parts[2].rows[0].info, parts[2].rows[0].late]).toEqual(["Bring the card", "Home – Today, 3:00\u202FPM", false]);
        // The three stand though nothing is in them.
        expect(titles(R.sections([home()], "today", now, { groupByTime: true })).map(part => part[0])).toEqual(["", "Morning", "Afternoon", "Tonight"]);
        expect(titles(R.sections([list("x", "X", [])], "today", now, { groupByTime: true }))).toEqual([["Morning", []], ["Afternoon", []], ["Tonight", []]]);
        expect(titles(R.sections(both(), "today", now, {}))).toEqual([["", ["Rent", "Milk", "Standup", "Dentist", "Dinner"]]]);
    });
    test("Scheduled: a heading for each day, then for each month", () => {
        expect(titles(R.sections(both(), "scheduled", now, {}))).toEqual([
            ["December 8", ["Rent"]], ["Today", ["Milk", "Standup", "Dentist", "Dinner"]], ["Saturday", ["Review"]],
            ["Rest of December", ["Offsite"]], ["February 2027", ["Taxes"]],
        ]);
        // Today stands though nothing is due.
        expect(titles(R.sections([list("x", "X", [reminder("Old", { due: { date: "2026-12-09", time: "" } }), reminder("New", { due: { date: "2026-12-11", time: "" } })])], "scheduled", now, {})))
            .toEqual([["Yesterday", ["Old"]], ["Today", []], ["Tomorrow", ["New"]]]);
    });
    test("All: every list under its name; a list alone has no heading", () => {
        const all = R.sections(both(), "all", now, {});
        expect(titles(all)).toEqual([["Home", ["Milk", "Rent", "Dentist", "Paint"]], ["Work", ["Standup", "Dinner", "Review", "Offsite", "Taxes"]]]);
        expect(all[1].color).toBe("#FF3B30");
        expect(all[0].rows[0].info).toBe("Today");
        expect(R.sections([list("p", "P", [reminder("Plain")])], "flagged", now, {})[0].rows).toEqual([]);
        expect(R.sections([list("p", "P", [reminder("Plain", { flagged: true })])], "flagged", now, {})[0].rows[0].info).toBe("P");
        expect(titles(R.sections(both(), "list:home", now, {}))).toEqual([["", ["Milk", "Rent", "Dentist", "Paint"]]]);
        expect(titles(R.sections(both(), "list:home", now, { showCompleted: true }))).toEqual([["", ["Milk", "Rent", "Dentist", "Paint", "Swept"]]]);
    });
    test("Flagged and Completed", () => {
        expect(titles(R.sections(both(), "flagged", now, {}))).toEqual([["", ["Rent", "Taxes"]]]);
        expect(titles(R.sections(both(), "completed", now, {}))).toEqual([["Today", ["Swept"]], ["Previous 30 Days", ["Filed"]]]);
    });
    test("one just ticked stays while it is kept", () => {
        const lists = [home()];
        R.setCompleted(lists[0].reminders[0], true, now);
        expect(titles(R.sections(lists, "list:home", now, {}))[0][1]).toEqual(["Rent", "Dentist", "Paint"]);
        const kept = R.sections(lists, "list:home", now, { keep: ["home/milk"] });
        expect(titles(kept)[0][1]).toEqual(["Milk", "Rent", "Dentist", "Paint"]);
        expect(kept[0].rows[0].completed).toBe(true);
        R.setCompleted(lists[0].reminders[0], false, now);
        expect(lists[0].reminders[0].completed).toBe(0);
    });
    test("sorted by due date, priority, title", () => {
        const order = (sort: string) => titles(R.sections(both(), "list:work", now, { sort }))[0][1];
        expect(order("manual")).toEqual(["Standup", "Dinner", "Review", "Offsite", "Taxes"]);
        expect(order("title")).toEqual(["Dinner", "Offsite", "Review", "Standup", "Taxes"]);
        expect(order("priority")).toEqual(["Standup", "Review", "Dinner", "Offsite", "Taxes"]);
        expect(titles(R.sections(both(), "list:home", now, { sort: "due" }))[0][1]).toEqual(["Rent", "Milk", "Dentist", "Paint"]);
    });
    test("a search looks in every list's titles and notes", () => {
        expect(titles(R.sections(both(), "today", now, { query: "  the CARD " }))).toEqual([["Home", ["Dentist"]]]);
        expect(titles(R.sections(both(), "list:home", now, { query: "e" }))).toEqual([["Home", ["Rent", "Dentist"]], ["Work", ["Dinner", "Review", "Offsite", "Taxes"]]]);
        expect(R.sections(both(), "all", now, { query: "zebra" })).toEqual([]);
    });
});

describe("changes", () => {
    test("a new reminder goes after the chosen one, or last", () => {
        const made = list("a", "A", [reminder("One"), reminder("Two")]);
        R.insert(made, reminder("Between"), "one");
        R.insert(made, reminder("Last"));
        R.insert(made, reminder("Also last"), "nowhere");
        expect(made.reminders.map(each => each.title)).toEqual(["One", "Between", "Two", "Last", "Also last"]);
        expect(R.remove(made, "two")!.title).toBe("Two");
        expect(R.remove(made, "two")).toBeNull();
        expect(R.locate([made], "a/last")!.index).toBe(2);
        expect(R.locate([made], "b/last")).toBeNull();
        expect(R.locate([made], "nothing")).toBeNull();
    });
    test("what a new reminder starts with in each view", () => {
        expect(R.startFor("today", now)).toEqual({ due: { date: "2026-12-10", time: "" } });
        expect(R.startFor("flagged", now)).toEqual({ flagged: true });
        expect(R.startFor("list:a", now)).toEqual({});
    });
    test("every reminder past its day is put on today, its time kept", () => {
        const made = [list("a", "A", [
            reminder("Old", { due: { date: "2026-12-01", time: "08:00" } }),
            reminder("Earlier today", { due: { date: "2026-12-10", time: "08:00" } }),
            reminder("Done", { due: { date: "2026-12-01", time: "" }, completed: now }),
        ])];
        expect(R.overdueToToday(made, now)).toBe(1);
        expect(made[0].reminders.map(each => each.due)).toEqual([{ date: "2026-12-10", time: "08:00" }, { date: "2026-12-10", time: "08:00" }, { date: "2026-12-01", time: "" }]);
    });
    test("priority's names and marks", () => {
        expect([0, 1, 3, 5, 9].map(R.priorityName)).toEqual(["none", "high", "high", "medium", "low"]);
        expect(["none", "low", "medium", "high"].map(R.priorityValue)).toEqual([0, 9, 5, 1]);
        expect([0, 9, 5, 1].map(R.priorityMarks)).toEqual(["", "!", "!!", "!!!"]);
    });
});

describe("what falls due", () => {
    const at = (h: number, m: number, day = 10) => new Date(2026, 11, day, h, m, 0).getTime();
    const files = () => [{ id: "home", stamp: 0, text: R.writeList(list("home", "Home", [
        reminder("Standup", { due: { date: "2026-12-10", time: "09:00" } }),
        reminder("Dentist", { due: { date: "2026-12-10", time: "15:00" }, notes: "\nBring the card" }),
        reminder("Milk", { due: { date: "2026-12-10", time: "" } }),
        reminder("Done", { due: { date: "2026-12-10", time: "14:00" }, completed: now }),
        reminder("Old", { due: { date: "2026-11-20", time: "08:00" } }),
        reminder("Someday"),
    ])) }];
    test("a time at its moment, a day at the day's hour, each once", () => {
        expect(Watch.due(files(), at(8, 0), at(9, 0), "09:00")).toEqual([
            { key: "home/standup", title: "Standup", body: "Home" }, { key: "home/milk", title: "Milk", body: "Home" },
        ]);
        expect(Watch.due(files(), at(9, 0), at(14, 59), "09:00")).toEqual([]);
        expect(Watch.due(files(), at(14, 59), at(15, 0), "09:00")).toEqual([{ key: "home/dentist", title: "Dentist", body: "Bring the card" }]);
        // With no hour for a day's reminders they are not told of.
        expect(Watch.due(files(), at(8, 0), at(9, 0), "").map(each => each.title)).toEqual(["Standup"]);
    });
    test("the Dock's count is what Today holds", () => {
        // Standup, Dentist, Milk and Old; not what is done or has no day.
        expect(Watch.badge(files(), at(10, 30))).toBe(4);
        expect(Watch.badge(files(), at(10, 30, 9))).toBe(1);
    });
    test("after a long rest, only the last week's", () => {
        expect(Watch.due(files(), 0, at(10, 0), "09:00").map(each => each.title)).toEqual(["Standup", "Milk"]);
    });
    test("the next moment something falls due", () => {
        expect(Watch.next(files(), at(8, 0), "10:00")).toBe(at(9, 0));
        expect(Watch.next(files(), at(9, 0), "10:00")).toBe(at(10, 0));
        expect(Watch.next(files(), at(9, 0), "")).toBe(at(15, 0));
        expect(Watch.next(files(), at(15, 0), "09:00")).toBe(0);
    });
    test("done from the banner, or put off an hour", () => {
        const [file] = files();
        const done = R.parseList(Watch.completed(file.text, "home", "dentist", at(15, 1)), "home", 0);
        expect(done.reminders[1].completed).toBe(at(15, 1));
        const put = R.parseList(Watch.later(file.text, "home", "dentist", at(23, 30)), "home", 0);
        expect(put.reminders[1].due).toEqual({ date: "2026-12-11", time: "00:30" });
        expect(put.reminders[1].completed).toBe(0);
        expect(Watch.completed(file.text, "home", "nothing", now)).toBe("");
    });
});

describe("a reminder that repeats", () => {
    const day = (date: string, time = "") => ({ date, time });
    test("is read from its rule and written back as it came, or as the way chosen", () => {
        const text = ["BEGIN:VCALENDAR", "BEGIN:VTODO", "UID:a", "SUMMARY:Water the plants", "DUE;VALUE=DATE:20261210",
                      "RRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=TH", "END:VTODO", "BEGIN:VTODO", "UID:b", "SUMMARY:Rent", "DUE;VALUE=DATE:20261225",
                      "RRULE:FREQ=MONTHLY;BYMONTHDAY=25;COUNT=12", "END:VTODO", "BEGIN:VTODO", "UID:c", "SUMMARY:No day", "RRULE:FREQ=DAILY", "END:VTODO",
                      "END:VCALENDAR", ""].join("\r\n");
        const read = R.parseList(text, "home", now);
        expect(read.reminders.map(each => each.repeat)).toEqual(["weekly", "custom", "none"]);
        const again = R.writeList(read);
        expect(again).toContain("RRULE:FREQ=WEEKLY;INTERVAL=1;BYDAY=TH\r\n");
        expect(again).toContain("RRULE:FREQ=MONTHLY;BYMONTHDAY=25;COUNT=12\r\n");
        R.setRepeat(read.reminders[0], "weekdays");
        R.setRepeat(read.reminders[1], "none");
        const changed = R.writeList(read);
        expect(changed).toContain("RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR\r\n");
        expect(changed).not.toContain("COUNT=12");
        expect(["FREQ=DAILY", "FREQ=WEEKLY;BYDAY=SU,SA", "FREQ=WEEKLY;INTERVAL=2;WKST=MO", "FREQ=MONTHLY;INTERVAL=3", "FREQ=MONTHLY;INTERVAL=6",
                "FREQ=YEARLY;BYMONTH=12;BYMONTHDAY=25", "FREQ=HOURLY", "FREQ=WEEKLY;BYDAY=MO,WE", "FREQ=DAILY;UNTIL=20270101"].map(R.repeatOf)).toEqual(
            ["daily", "weekends", "biweekly", "quarterly", "halfyearly", "yearly", "hourly", "custom", "custom"]);
    });
    test("is next due the first time round that hasn't passed", () => {
        // (Now is Thursday the 10th, 10:30.)
        expect(R.dueAgain(day("2026-12-10"), "daily", now)).toEqual(day("2026-12-11"));
        expect(R.dueAgain(day("2026-12-05"), "daily", now)).toEqual(day("2026-12-10"));
        expect(R.dueAgain(day("2026-12-10", "09:00"), "daily", now)).toEqual(day("2026-12-11", "09:00"));
        expect(R.dueAgain(day("2026-12-09", "15:00"), "daily", now)).toEqual(day("2026-12-10", "15:00"));
        expect(R.dueAgain(day("2026-12-11"), "weekdays", now)).toEqual(day("2026-12-14"));
        expect(R.dueAgain(day("2026-12-10"), "weekends", now)).toEqual(day("2026-12-12"));
        expect(R.dueAgain(day("2026-12-10"), "biweekly", now)).toEqual(day("2026-12-24"));
        expect(R.dueAgain(day("2027-01-31"), "monthly", now)).toEqual(day("2027-02-28"));
        expect(R.dueAgain(day("2026-11-30"), "quarterly", now)).toEqual(day("2027-02-28"));
        expect(R.dueAgain(day("2024-02-29"), "yearly", now)).toEqual(day("2027-02-28"));
        expect(R.dueAgain(day("2026-12-10"), "custom", now)).toBe(null);
        expect(R.dueAgain(null, "daily", now)).toBe(null);
    });
    test("ticked, stays for the next time and leaves a done one behind", () => {
        const made = list("home", "Home", [reminder("Plants", { due: day("2026-12-10"), repeat: "weekly", flagged: true }), reminder("Milk")]);
        const copy = R.complete(made, made.reminders[0], now);
        expect(made.reminders.map(each => [each.title, each.completed !== 0, each.repeat, each.due?.date ?? ""])).toEqual(
            [["Plants", false, "weekly", "2026-12-17"], ["Plants", true, "none", "2026-12-10"], ["Milk", false, "none", ""]]);
        expect(copy.uid).not.toBe("plants");
        expect(R.complete(made, made.reminders[2], now)).toBe(null);
        expect(made.reminders[2].completed).toBe(now);
        // Its row says how it comes round; the watch's Complete does the same.
        const rows = R.sections([made], "list:home", now, {})[0].rows;
        expect(rows[0].info).toBe("12/17/26, ↻ Weekly");
        const put = R.parseList(Watch.completed(R.writeList(made), "home", "plants", now), "home", now);
        expect(put.reminders.filter(each => each.title === "Plants").map(each => [each.completed !== 0, each.due.date])).toEqual(
            [[false, "2026-12-24"], [true, "2026-12-17"], [true, "2026-12-10"]]);
    });
});

describe("subtasks", () => {
    const file = "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nX-WR-CALNAME:Home\r\n"
        + "BEGIN:VTODO\r\nUID:trip\r\nSUMMARY:Trip\r\nEND:VTODO\r\n"
        + "BEGIN:VTODO\r\nUID:milk\r\nSUMMARY:Milk\r\nEND:VTODO\r\n"
        + "BEGIN:VTODO\r\nUID:pack\r\nSUMMARY:Pack\r\nRELATED-TO:trip\r\nEND:VTODO\r\n"
        + "BEGIN:VTODO\r\nUID:book\r\nSUMMARY:Book\r\nRELATED-TO;RELTYPE=PARENT:trip\r\nRELATED-TO;RELTYPE=SIBLING:milk\r\nEND:VTODO\r\n"
        + "END:VCALENDAR\r\n";
    const read = () => R.parseList(file, "home", now);
    const shape = (made: { reminders: { title: string; parent: string }[] }) => made.reminders.map(each => each.parent === "" ? each.title : "  " + each.title);
    const shown = (made: object, options: object = {}) =>
        R.sections([made], "list:home", now, options)[0].rows.map((row: { depth: number; title: string }) => "  ".repeat(row.depth) + row.title);

    test("a file's RELATED-TO names the parent, and is written back", () => {
        const made = read();
        expect(made.reminders.map(each => [each.title, each.parent])).toEqual([["Trip", ""], ["Milk", ""], ["Pack", "trip"], ["Book", "trip"]]);
        const text = R.writeList(made);
        expect(text).toContain("RELATED-TO:trip\r\n");
        // (What names no parent is kept as it came.)
        expect(text).toContain("RELATED-TO;RELTYPE=SIBLING:milk\r\n");
        expect(text.split("RELATED-TO").length).toBe(4);
        expect(R.parseList(text, "home", now).reminders.map(each => each.parent)).toEqual(["", "", "trip", "trip"]);
    });
    test("stand under their parent in a list, wherever the file has them", () => {
        const made = read();
        expect(shown(made)).toEqual(["Trip", "  Pack", "  Book", "Milk"]);
        const rows = R.sections([made], "list:home", now, {})[0].rows;
        expect(rows.map(row => [row.kids, row.parent])).toEqual([[2, ""], [0, "trip"], [0, "trip"], [0, ""]]);
        // Sorted, the subtasks are in order among themselves.
        expect(shown(made, { sort: "title" })).toEqual(["Milk", "Trip", "  Book", "  Pack"]);
        // Put away.
        expect(shown(made, { folded: ["home/trip"] })).toEqual(["Trip", "Milk"]);
        expect(R.sections([made], "list:home", now, { folded: ["home/trip"] })[0].rows[0]).toMatchObject({ kids: 2, folded: true });
        // In All too; in a smart list each stands by itself.
        expect(titles(R.sections([made], "all", now, {}))).toEqual([["Home", ["Trip", "Pack", "Book", "Milk"]]]);
        made.reminders[2].flagged = true;
        expect(R.sections([made], "flagged", now, {})[0].rows.map(row => [row.title, row.depth])).toEqual([["Pack", 0]]);
    });
    test("one whose parent isn't shown stands by itself; deeper ones under the topmost", () => {
        const made = read();
        R.setCompleted(made.reminders[0], true, now);
        expect(shown(made)).toEqual(["Milk", "Pack", "Book"]);
        const deep = read();
        deep.reminders[1].parent = "pack";
        expect(shown(deep)).toEqual(["Trip", "  Milk", "  Pack", "  Book"]);
        // Two that name each other are both there.
        const round = read();
        round.reminders[0].parent = "milk";
        round.reminders[1].parent = "trip";
        expect(shown(round).length).toBe(4);
    });
    test("a parent ticked takes its subtasks with it; one that repeats leaves them", () => {
        const made = read();
        R.complete(made, made.reminders[0], now);
        expect(made.reminders.map(each => each.completed !== 0)).toEqual([true, false, true, true]);
        const again = read();
        again.reminders[0].due = { date: "2026-12-10", time: "" };
        again.reminders[0].repeat = "daily";
        R.complete(again, again.reminders[0], now);
        expect(again.reminders.filter(each => each.parent === "trip").map(each => each.completed !== 0)).toEqual([false, false]);
    });
    test("a parent goes with its subtasks", () => {
        const made = read();
        expect(R.subtasks(made, "trip").map(each => each.title)).toEqual(["Pack", "Book"]);
        expect(R.removeWith(made, "trip")).toBe(3);
        expect(made.reminders.map(each => each.title)).toEqual(["Milk"]);
    });
    test("placed before another, under one, or last", () => {
        const made = read();
        // Milk before Trip.
        expect(R.place([made], ["home/milk"], { list: "home", parent: "", before: "trip" }, now)).toEqual(["home"]);
        expect(shape(made)).toEqual(["Milk", "Trip", "  Pack", "  Book"]);
        // Milk under Trip, before Book.
        R.place([made], ["home/milk"], { list: "home", parent: "trip", before: "book" }, now);
        expect(shape(made)).toEqual(["Trip", "  Pack", "  Milk", "  Book"]);
        // Dropped onto a subtask: under its parent, last.
        const other = read();
        R.place([other], ["home/milk"], { list: "home", parent: "pack", before: "" }, now);
        expect(shape(other)).toEqual(["Trip", "  Pack", "  Book", "  Milk"]);
        expect(other.reminders[3].parent).toBe("trip");
        // A subtask taken to the top level, last.
        R.place([other], ["home/pack"], { list: "home", parent: "", before: "" }, now);
        expect(shape(other)).toEqual(["Trip", "  Book", "  Milk", "Pack"]);
        // The order within a parent.
        R.place([other], ["home/milk"], { list: "home", parent: "trip", before: "book" }, now);
        expect(shape(other)).toEqual(["Trip", "  Milk", "  Book", "Pack"]);
    });
    test("a parent is placed with its subtasks, and not under itself", () => {
        const made = read();
        expect(R.place([made], ["home/trip"], { list: "home", parent: "pack", before: "" }, now)).toEqual([]);
        expect(R.place([made], ["home/trip"], { list: "home", parent: "nobody", before: "" }, now)).toEqual([]);
        R.place([made], ["home/trip"], { list: "home", parent: "", before: "" }, now);
        expect(shape(made)).toEqual(["Milk", "Trip", "  Pack", "  Book"]);
        // Under another, its subtasks are that one's too (one level).
        R.place([made], ["home/trip"], { list: "home", parent: "milk", before: "" }, now);
        expect(shape(made)).toEqual(["Milk", "  Trip", "  Pack", "  Book"]);
        expect(made.reminders.map(each => each.parent)).toEqual(["", "milk", "milk", "milk"]);
    });
    test("placed in another list, several at once in the order shown", () => {
        const home = read();
        const work = list("work", "Work", [reminder("Report")], { order: 1 });
        expect(R.place([home, work], ["home/milk", "home/trip"], { list: "work", parent: "", before: "report" }, now).sort()).toEqual(["home", "work"]);
        expect(home.reminders).toEqual([]);
        expect(shape(work)).toEqual(["Trip", "  Pack", "  Book", "Milk", "Report"]);
        // A subtask alone leaves its parent behind.
        R.place([home, work], ["work/pack"], { list: "home", parent: "", before: "" }, now);
        expect(shape(home)).toEqual(["Pack"]);
        expect(shape(work)).toEqual(["Trip", "  Book", "Milk", "Report"]);
        // Named with its parent, it follows it.
        R.place([home, work], ["work/book", "work/trip"], { list: "home", parent: "", before: "pack" }, now);
        expect(shape(home)).toEqual(["Trip", "  Book", "Pack"]);
    });
    test("outdented, stands after its parent's others", () => {
        const made = read();
        expect(R.outdent(made, "pack", now)).toBe(true);
        expect(shape(made)).toEqual(["Trip", "  Book", "Pack", "Milk"]);
        expect(R.outdent(made, "milk", now)).toBe(false);
    });
});

describe("tags", () => {
    test("are a file's CATEGORIES, read and written", () => {
        const text = "BEGIN:VCALENDAR\r\nBEGIN:VTODO\r\nUID:a\r\nSUMMARY:Milk\r\nCATEGORIES:errands,To\\, buy\r\nCATEGORIES:Errands,home\r\nEND:VTODO\r\nEND:VCALENDAR\r\n";
        const made = R.parseList(text, "home", now);
        expect(made.reminders[0].tags).toEqual(["errands", "To, buy", "home"]);
        const written = R.writeList(made);
        expect(written).toContain("CATEGORIES:errands,To\\, buy,home\r\n");
        expect(written.split("CATEGORIES").length).toBe(2);
        expect(R.writeList(list("x", "X", [reminder("Plain")]))).not.toContain("CATEGORIES");
    });
    test("typed in a title, they are taken out of it", () => {
        expect(R.takeTags("Buy milk #errands #Home")).toEqual({ title: "Buy milk", tags: ["errands", "Home"] });
        expect(R.takeTags("Issue #42 for C# code")).toEqual({ title: "Issue #42 for C# code", tags: [] });
        expect(R.takeTags("#errands")).toEqual({ title: "#errands", tags: [] });
        expect(R.takeTags("  Plain  words ")).toEqual({ title: "Plain  words", tags: [] });
        expect(R.readTags("#home errands,  #Home, work")).toEqual(["home", "errands", "work"]);
        expect(R.tagText(["home", "work"])).toBe("#home #work");
    });
    test("every tag there is, and what has one", () => {
        const home = list("home", "Home", [reminder("Milk", { tags: ["errands"] }), reminder("Call", { tags: ["Work", "errands"] }), reminder("Nap")]);
        const work = list("work", "Work", [reminder("Report", { tags: ["work"], completed: now })], { order: 1 });
        expect(R.allTags([home, work])).toEqual(["errands", "Work"]);
        expect(titles(R.sections([home, work], "tag:errands", now, {}))).toEqual([["Home", ["Milk", "Call"]]]);
        expect(titles(R.sections([home, work], "tag:WORK", now, { showCompleted: true }))).toEqual([["Home", ["Call"]], ["Work", ["Report"]]]);
        expect(titles(R.sections([home, work], "tags", now, {}))).toEqual([["Home", ["Milk", "Call"]]]);
        const row = R.sections([home, work], "list:home", now, {})[0].rows[1];
        expect(row.tags).toBe("#Work #errands");
        // Found by a search; a new one made there has it.
        expect(titles(R.sections([home, work], "all", now, { query: "#work" }))).toEqual([["Home", ["Call"]]]);
        expect(R.startFor("tag:errands", now)).toEqual({ tags: ["errands"] });
    });
    test("one taken off everything", () => {
        const home = list("home", "Home", [reminder("Milk", { tags: ["errands"] }), reminder("Call", { tags: ["Work", "Errands"] })]);
        const work = list("work", "Work", [reminder("Report", { tags: ["work"] })]);
        expect(R.dropTag([home, work], "errands", now)).toEqual(["home"]);
        expect(home.reminders.map(each => each.tags)).toEqual([[], ["Work"]]);
        expect(R.allTags([home, work])).toEqual(["Work"]);
    });
    test("renaming a tag across lists and merging duplicates", () => {
        const home = list("home", "Home", [reminder("Milk", { tags: ["errands"] }), reminder("Call", { tags: ["Work", "Errands", "chores"] })]);
        const work = list("work", "Work", [reminder("Report", { tags: ["work"] })]);
        expect(R.renameTag([home, work], "errands", "#chores", now)).toEqual(["home"]);
        expect(home.reminders.map(each => each.tags)).toEqual([["chores"], ["Work", "chores"]]);
        expect(R.allTags([home, work])).toEqual(["chores", "Work"]);
    });
    test("multi-tag filtering supports All and Any modes and startFor", () => {
        const home = list("home", "Home", [
            reminder("Milk", { tags: ["errands"] }),
            reminder("Call", { tags: ["Work", "errands"] }),
            reminder("Spec", { tags: ["Work"] }),
        ]);
        const allView = R.formatTagView(["Work", "errands"], "all");
        const anyView = R.formatTagView(["Work", "errands"], "any");
        expect(allView).toBe("tags-all:Work,errands");
        expect(anyView).toBe("tags-any:Work,errands");
        expect(titles(R.sections([home], allView, now, {}))).toEqual([["Home", ["Call"]]]);
        expect(titles(R.sections([home], anyView, now, {}))).toEqual([["Home", ["Milk", "Call", "Spec"]]]);
        expect(R.startFor(allView, now)).toEqual({ tags: ["Work", "errands"] });
    });
    test("buildPrintModel serializes active sections for PDF printing", () => {
        const home = list("home", "Home", [reminder("Buy milk", { flagged: true, priority: 1, tags: ["errands"] })]);
        const parts = R.sections([home], "list:home", now, {});
        const model = R.buildPrintModel("Home", R.blue, parts);
        expect(model.title).toBe("Home");
        expect(model.sections.length).toBe(1);
        expect(model.sections[0].items[0].title).toBe("Buy milk");
        expect(model.sections[0].items[0].flagged).toBe(true);
        expect(model.sections[0].items[0].priority).toBe(1);
        expect(model.sections[0].items[0].tags).toBe("#errands");
    });
});

describe("hourly and custom interval repeats", () => {
    test("hourly repeat rolls over midnight and catches up past now", () => {
        const late = { date: "2026-12-10", time: "23:30" };
        expect(R.dueAgain(late, "hourly", new Date(2026, 11, 10, 23, 35).getTime())).toEqual({ date: "2026-12-11", time: "00:30" });
        expect(R.repeatOf("FREQ=HOURLY")).toBe("hourly");
        expect(R.repeatName("hourly")).toBe("Hourly");
    });
    test("custom interval RRULE advances and formats cleanly", () => {
        const due = { date: "2026-12-10", time: "09:00" };
        expect(R.dueAgain(due, "custom", new Date(2026, 11, 10, 9, 5).getTime(), "FREQ=DAILY;INTERVAL=3")).toEqual({ date: "2026-12-13", time: "09:00" });
        expect(R.dueAgain(due, "custom", new Date(2026, 11, 10, 9, 5).getTime(), "FREQ=HOURLY;INTERVAL=2")).toEqual({ date: "2026-12-10", time: "11:00" });
        expect(R.repeatName("custom", "FREQ=DAILY;INTERVAL=3")).toBe("Every 3 Days");
        expect(R.repeatName("custom", "FREQ=HOURLY;INTERVAL=2")).toBe("Every 2 Hours");
        expect(R.repeatName("custom", "FREQ=WEEKLY;BYDAY=MO,WE")).toBe("Every Mon, Wed");
        expect(R.repeatName("custom", "FREQ=YEARLY;BYWEEKNO=10")).toBe("Custom");
    });
});

describe("natural-language dates and URL links", () => {
    test("extracts relative day, time, weekday, and explicit dates from typed titles", () => {
        // now is Thu 2026-12-10
        expect(R.takeDate("Pay rent tomorrow at 5pm", now)).toEqual({
            title: "Pay rent",
            due: { date: "2026-12-11", time: "17:00" },
        });
        expect(R.takeDate("Doctor on Friday 3:30pm", now)).toEqual({
            title: "Doctor",
            due: { date: "2026-12-11", time: "15:30" },
        });
        expect(R.takeDate("Follow up in 3 days", now)).toEqual({
            title: "Follow up",
            due: { date: "2026-12-13", time: "" },
        });
        // Past month-day without explicit year rolls forward to next year (macOS Reminders behavior)
        expect(R.takeDate("Tax filing Apr 15", now)).toEqual({
            title: "Tax filing",
            due: { date: "2027-04-15", time: "" },
        });
        expect(R.takeDate("Tax filing Apr 15, 2026", now)).toEqual({
            title: "Tax filing",
            due: { date: "2026-04-15", time: "" },
        });
        // Hourly, quarterly, every-other, and custom interval natural-language repeats
        expect(R.takeDate("Drink water every hour", now)).toEqual({
            title: "Drink water",
            due: { date: "2026-12-10", time: "" },
            repeat: "hourly",
        });
        expect(R.takeDate("Water plants every 3 days at 9am", now)).toEqual({
            title: "Water plants",
            due: { date: "2026-12-10", time: "09:00" },
            repeat: "custom",
            rule: "FREQ=DAILY;INTERVAL=3",
        });
        expect(R.takeDate("Quarterly review every 3 months", now)).toEqual({
            title: "Quarterly review",
            due: { date: "2026-12-10", time: "" },
            repeat: "quarterly",
        });
        expect(R.takeDate("Gym every other day", now)).toEqual({
            title: "Gym",
            due: { date: "2026-12-10", time: "" },
            repeat: "custom",
            rule: "FREQ=DAILY;INTERVAL=2",
        });
        // Bare date words alone stay as title
        expect(R.takeDate("Tomorrow", now)).toEqual({ title: "Tomorrow", due: null });

        // Recurrence, relative hours/minutes/weeks, next week, this weekend, noon/part-of-day
        const standup = R.takeDate("Team standup every monday at 9am", now);
        expect(standup).toEqual({
            title: "Team standup",
            due: { date: "2026-12-14", time: "09:00" },
            repeat: "weekly",
        });
        expect(R.takeDate("Take vitamins daily at 8am", now)).toEqual({
            title: "Take vitamins",
            due: { date: "2026-12-10", time: "08:00" },
            repeat: "daily",
        });
        expect(R.takeDate("Pay rent monthly", now)).toEqual({
            title: "Pay rent",
            due: { date: "2026-12-10", time: "" },
            repeat: "monthly",
        });
        const base1030 = new Date(2026, 11, 10, 10, 30).getTime();
        expect(R.takeDate("Check oven in 25 mins", base1030)).toEqual({
            title: "Check oven",
            due: { date: "2026-12-10", time: "10:55" },
        });
        expect(R.takeDate("Submit report next week at noon", now)).toEqual({
            title: "Submit report",
            due: { date: "2026-12-14", time: "12:00" },
        });
        expect(R.takeDate("Hike this weekend morning", now)).toEqual({
            title: "Hike",
            due: { date: "2026-12-12", time: "09:00" },
        });
        expect(R.takeDate("Renew passport in 2 weeks", now)).toEqual({
            title: "Renew passport",
            due: { date: "2026-12-24", time: "" },
        });
        // Relative "in an hour", "in a month", "day after tomorrow", "end of month", and invalid date/clock guards
        expect(R.takeDate("Call back in an hour", base1030)).toEqual({
            title: "Call back",
            due: { date: "2026-12-10", time: "11:30" },
        });
        expect(R.takeDate("Dentist in a month", now)).toEqual({
            title: "Dentist",
            due: { date: "2027-01-10", time: "" },
        });
        expect(R.takeDate("Ship package day after tomorrow", now)).toEqual({
            title: "Ship package",
            due: { date: "2026-12-12", time: "" },
        });
        expect(R.takeDate("Close books end of month", now)).toEqual({
            title: "Close books",
            due: { date: "2026-12-31", time: "" },
        });
        expect(R.takeDate("Invalid 2026-02-31", now)).toEqual({ title: "Invalid 2026-02-31", due: null });
        expect(R.takeDate("Bad clock 15pm", now)).toEqual({ title: "Bad clock 15pm", due: null });
    });
    test("custom BYDAY / BYMONTHDAY=-1 / nth-weekday RRULEs step cleanly and label clearly", () => {
        expect(R.repeatName("custom", "FREQ=WEEKLY;BYDAY=MO,WE,FR")).toBe("Every Mon, Wed, Fri");
        expect(R.repeatName("custom", "FREQ=MONTHLY;BYMONTHDAY=-1")).toBe("Monthly (Last Day)");
        // Thu Dec 10 -> Fri Dec 11; Fri Dec 11 -> Mon Dec 14
        expect(R.stepDue({ date: "2026-12-10", time: "09:00" }, "custom", "FREQ=WEEKLY;BYDAY=MO,WE,FR"))
            .toEqual({ date: "2026-12-11", time: "09:00" });
        expect(R.stepDue({ date: "2026-12-11", time: "09:00" }, "custom", "FREQ=WEEKLY;BYDAY=MO,WE,FR"))
            .toEqual({ date: "2026-12-14", time: "09:00" });
        // Last day of month: Jan 31 -> Feb 28 -> Mar 31
        expect(R.stepDue({ date: "2027-01-31", time: "" }, "custom", "FREQ=MONTHLY;BYMONTHDAY=-1"))
            .toEqual({ date: "2027-02-28", time: "" });
        expect(R.stepDue({ date: "2027-02-28", time: "" }, "custom", "FREQ=MONTHLY;BYMONTHDAY=-1"))
            .toEqual({ date: "2027-03-31", time: "" });
        // 2nd Tuesday of month: Dec 8 2026 -> Jan 12 2027
        expect(R.stepDue({ date: "2026-12-08", time: "10:00" }, "custom", "FREQ=MONTHLY;BYDAY=2TU"))
            .toEqual({ date: "2027-01-12", time: "10:00" });
    });
    test("exposes reminder URL and compact host label on rows and search", () => {
        const home = list("home", "Home", [reminder("Read Qt docs", { url: "https://www.doc.qt.io/qt-6/" })]);
        const row = R.sections([home], "list:home", now, {})[0].rows[0];
        expect(row.url).toBe("https://www.doc.qt.io/qt-6/");
        expect(row.urlLabel).toBe("doc.qt.io/qt-6");
        expect(titles(R.sections([home], "all", now, { query: "qt.io" }))).toEqual([["Home", ["Read Qt docs"]]]);
    });
});

describe("early reminders", () => {
    test("round-trips VALARM triggers and schedules both early and on-time notifications", () => {
        const home = list("home", "Home", [
            reminder("Flight check-in", { due: { date: "2026-12-10", time: "14:00" }, early: "-PT15M" }),
        ]);
        const ics = R.writeList(home);
        expect(ics).toContain("BEGIN:VALARM");
        expect(ics).toContain("TRIGGER:-PT15M");
        const reparsed = R.parseList(ics, "home", now);
        expect(reparsed.reminders[0].early).toBe("-PT15M");
        const t1340 = new Date(2026, 11, 10, 13, 40).getTime();
        const t1350 = new Date(2026, 11, 10, 13, 50).getTime();
        const t1405 = new Date(2026, 11, 10, 14, 5).getTime();
        expect(R.nextDue([reparsed], t1340, "09:00")).toBe(new Date(2026, 11, 10, 13, 45).getTime());
        const earlyHits = R.fallingDue([reparsed], t1340, t1350, "09:00");
        expect(earlyHits.length).toBe(1);
        expect(earlyHits[0].early).toBe(true);
        expect(earlyHits[0].earlyLabel).toBe("15 minutes before");
        const onTimeHits = R.fallingDue([reparsed], t1350, t1405, "09:00");
        expect(onTimeHits.length).toBe(1);
        expect(onTimeHits[0].early).toBe(false);
    });
});

describe("list sections", () => {
    test("persists X-AMBROSIA-SECTIONS/X-AMBROSIA-SECTION, groups rows, supports collapse, rename and delete", () => {
        const work = list("work", "Work", [
            reminder("Inbox item"),
            reminder("Design spec"),
            reminder("Ship binary"),
        ]);
        const design = R.addSection(work, "Design", now);
        const ship = R.addSection(work, "Release", now + 1);
        work.reminders[1].section = design.id;
        work.reminders[2].section = ship.id;

        const ics = R.writeList(work);
        expect(ics).toContain("X-AMBROSIA-SECTIONS:");
        expect(ics).toContain("X-AMBROSIA-SECTION:");
        const reparsed = R.parseList(ics, "work", now);
        expect(reparsed.sections.map((s: any) => s.name)).toEqual(["Design", "Release"]);
        expect(titles(R.sections([reparsed], "list:work", now, {}))).toEqual([
            ["", ["Inbox item"]],
            ["Design", ["Design spec"]],
            ["Release", ["Ship binary"]],
        ]);

        // Collapse one section
        const collapsed = R.sections([reparsed], "list:work", now, { collapsedSections: ["work/" + design.id] });
        expect(collapsed[1].collapsed).toBe(true);
        expect(collapsed[1].count).toBe(1);
        expect(collapsed[1].rows.length).toBe(0);

        // Rename & delete move items back to unsectioned without losing reminders
        expect(R.renameSection(reparsed, ship.id, "Launch")).toBe(true);
        expect(R.deleteSection(reparsed, design.id)).toBe(true);
        expect(titles(R.sections([reparsed], "list:work", now, {}))).toEqual([
            ["", ["Inbox item", "Design spec"]],
            ["Launch", ["Ship binary"]],
        ]);
    });
});

describe("list templates", () => {
    test("saves open reminders, sections & subtask hierarchy into a template and instantiates fresh UIDs", () => {
        const src = list("trip", "Packing List", [
            reminder("Passport", { flagged: true, priority: 1, tags: ["travel"] }),
            reminder("Check expiry", { parent: "" }),
            reminder("Already done", { completed: now - 1000 }),
        ]);
        const docs = R.addSection(src, "Documents", now);
        src.reminders[0].section = docs.id;
        src.reminders[1].parent = src.reminders[0].uid;
        src.reminders[1].section = docs.id;

        const tmpl = R.makeTemplate(src, "Travel Template", "travel-template", now + 10);
        expect(tmpl.name).toBe("Travel Template");
        expect(tmpl.sections.length).toBe(1);
        expect(tmpl.reminders.length).toBe(2); // completed item dropped
        expect(tmpl.reminders[0].uid).not.toBe(src.reminders[0].uid);
        expect(tmpl.reminders[1].parent).toBe(tmpl.reminders[0].uid); // subtask parent remapped!

        const reparsed = R.parseList(R.writeList(tmpl), "travel-template", now + 20);
        const created = R.instantiateTemplate(reparsed, "trip-2", "Tokyo Trip", 5, now + 30);
        expect(created.id).toBe("trip-2");
        expect(created.name).toBe("Tokyo Trip");
        expect(created.order).toBe(5);
        expect(created.reminders[0].uid).not.toBe(tmpl.reminders[0].uid);
        expect(created.reminders[1].parent).toBe(created.reminders[0].uid);
        expect(created.reminders[0].flagged).toBe(true);
        expect(created.reminders[0].tags).toEqual(["travel"]);
    });
});

describe("list groups", () => {
    test("round-trips X-AMBROSIA-GROUP, builds collapsible sidebar rows, and aggregates group view", () => {
        const work = list("work", "Work", [reminder("Quarterly deck"), reminder("Done task", { completed: now - 100 })]);
        work.order = 1;
        const home = list("home", "Home", [reminder("Buy milk")]);
        home.order = 2;
        const inbox = list("inbox", "Reminders", [reminder("Call mom")]);
        inbox.order = 3;

        let g = R.addGroup([], "Projects");
        const gid = g.id;
        work.group = gid;
        home.group = gid;

        // iCalendar round-trip preserves X-AMBROSIA-GROUP
        const parsedWork = R.parseList(R.writeList(work), "work", now);
        expect(parsedWork.group).toBe(gid);

        // JSON persistence round-trip
        const restored = R.parseGroups(R.saveGroups(g.groups));
        expect(restored).toEqual([{ id: gid, name: "Projects" }]);

        // Expanded sidebar rows: group header (count=2 open) + 2 indented members + ungrouped inbox
        const expanded = R.sidebarRows([parsedWork, home, inbox], restored, {});
        expect(expanded.map(r => `${r.kind}:${r.id}:${r.indented ? "in" : "top"}`)).toEqual([
            `group:${gid}:top`,
            "list:work:in",
            "list:home:in",
            "list:inbox:top",
        ]);
        expect(expanded[0].count).toBe(2);

        // Collapsed group hides member lists
        const collapsed = R.sidebarRows([parsedWork, home, inbox], restored, { [gid]: true });
        expect(collapsed.map(r => `${r.kind}:${r.id}`)).toEqual([`group:${gid}`, "list:inbox"]);

        // Group view aggregates only member lists under their list headings
        const secs = R.sections([parsedWork, home, inbox], "group:" + gid, now, {});
        expect(secs.map(s => [s.title, s.rows.map(r => r.title)])).toEqual([
            ["Work", ["Quarterly deck"]],
            ["Home", ["Buy milk"]],
        ]);

        // Rename and remove group cleanly
        const renamed = R.renameGroup(restored, gid, "Active Projects");
        expect(renamed[0].name).toBe("Active Projects");
        expect(R.removeGroup(renamed, gid)).toEqual([]);
    });
});

describe("rich copy/paste and repeating subtask reset", () => {
    test("formatCopiedReminders & parsePastedReminders round-trip priority, flag, tags, due, url, notes, and subtasks", () => {
        const parent = reminder("Launch beta", {
            notes: "Verify checksums\nNotify testers",
            url: "https://ambrosia.os/release",
            due: { date: "2026-12-25", time: "14:30" },
            flagged: true,
            priority: 1,
            tags: ["release", "urgent"],
        });
        const sub1 = reminder("Build packages", { priority: 5, completed: now - 1000, parent: parent.uid });
        const sub2 = reminder("Upload ISO", { url: "https://ambrosia.os/dl", parent: parent.uid });

        const text = R.formatCopiedReminders([{ reminder: parent, subtasks: [sub1, sub2] }]);
        expect(text).toContain("!!! Launch beta #release #urgent [flagged] (due: 2026-12-25 14:30)");
        expect(text).toContain("  url: https://ambrosia.os/release");
        expect(text).toContain("  notes: Verify checksums\\nNotify testers");
        expect(text).toContain("  - [x] !! Build packages");

        const parsed = R.parsePastedReminders(text, now);
        expect(parsed.length).toBe(1);
        expect(parsed[0].title).toBe("Launch beta");
        expect(parsed[0].priority).toBe(1);
        expect(parsed[0].flagged).toBe(true);
        expect(parsed[0].tags).toEqual(["release", "urgent"]);
        expect(parsed[0].due).toEqual({ date: "2026-12-25", time: "14:30" });
        expect(parsed[0].url).toBe("https://ambrosia.os/release");
        expect(parsed[0].notes).toBe("Verify checksums\nNotify testers");
        expect(parsed[0].subtasks.length).toBe(2);
        expect(parsed[0].subtasks[0].title).toBe("Build packages");
        expect(parsed[0].subtasks[0].priority).toBe(5);
        expect(parsed[0].subtasks[0].completed).toBe(true);
        expect(parsed[0].subtasks[1].url).toBe("https://ambrosia.os/dl");

        // Plain bulleted list still parses cleanly (and preserves natural-language recurrence)
        const plain = R.parsePastedReminders("- Buy coffee\n* [x] Walk dog #home\n- Take vitamins daily at 8am", now);
        expect(plain.map(p => [p.title, p.completed, p.tags, p.repeat])).toEqual([
            ["Buy coffee", false, [], "none"],
            ["Walk dog", true, ["home"], "none"],
            ["Take vitamins", false, [], "daily"],
        ]);
    });

    test("repeating parent resets completed subtasks for the next occurrence and archives them under the done copy", () => {
        const weekly = list("chore", "Chores", [
            reminder("Weekly review", { uid: "rev", due: { date: "2026-12-10", time: "09:00" }, repeat: "weekly" }),
            reminder("Clear inbox", { uid: "k1", parent: "rev", completed: now - 5000 }),
            reminder("Update roadmap", { uid: "k2", parent: "rev", completed: 0 }),
        ]);
        const doneCopy = R.complete(weekly, weekly.reminders[0], now);
        expect(doneCopy).not.toBeNull();
        expect(weekly.reminders[0].due.date).toBe("2026-12-17");
        // Live subtasks under repeating parent are reset to incomplete
        const liveKids = weekly.reminders.filter(r => r.parent === "rev");
        expect(liveKids.map(k => [k.title, k.completed === 0])).toEqual([
            ["Clear inbox", true],
            ["Update roadmap", true],
        ]);
        // Completed subtask was archived under the completed copy
        const archivedKids = weekly.reminders.filter(r => r.parent === doneCopy.uid);
        expect(archivedKids.length).toBe(1);
        expect(archivedKids[0].title).toBe("Clear inbox");
        expect(archivedKids[0].completed).not.toBe(0);
    });

    test("importIcsList imports VTODO files into unique list ids and ignores empty calendars", () => {
        const src = list("errands", "Errands", [
            reminder("Pick up dry cleaning", { flagged: true, tags: ["home"] }),
            reminder("Bring ticket", { parent: "pick-up-dry-cleaning" }),
        ]);
        const ics = R.writeList(src);
        const imported = R.importIcsList(ics, "Fallback", ["errands"], 4, now);
        expect(imported).not.toBeNull();
        expect(imported.name).toBe("Errands");
        expect(imported.id).not.toBe("errands");
        expect(imported.order).toBe(4);
        expect(imported.reminders.length).toBe(2);
        expect(imported.reminders[0].tags).toEqual(["home"]);
        expect(R.importIcsList("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nEND:VCALENDAR\r\n", "Empty", [], 0, now)).toBeNull();
    });

    test("Smart Groceries auto-categorizes items into aisle sections and persists X-AMBROSIA-LIST-TYPE", () => {
        expect(R.groceryCategory("Organic Milk")).toBe("Dairy, Eggs & Cheese");
        expect(R.groceryCategory("Bananas")).toBe("Produce");
        expect(R.groceryCategory("Sourdough Bread")).toBe("Bakery & Bread");
        expect(R.groceryCategory("Chicken Breast")).toBe("Meat & Seafood");
        expect(R.groceryCategory("Paper Towels")).toBe("Household");
        expect(R.groceryCategory("Pay electricity bill")).toBe("");

        const groc = list("groceries", "Groceries", [
            reminder("Milk"),
            reminder("Spinach"),
            reminder("Eggs"),
            reminder("Olive oil"),
        ]);
        groc.listType = "groceries";
        const moved = R.categorizeGroceries(groc, now);
        expect(moved).toBe(4);
        expect(groc.sections.map(s => s.name)).toEqual(["Dairy, Eggs & Cheese", "Produce", "Pantry"]);
        // Milk and Eggs share the same Dairy section
        expect(groc.reminders[0].section).toBe(groc.reminders[2].section);

        // Round-trip X-AMBROSIA-LIST-TYPE:GROCERIES through ICS
        const ics = R.writeList(groc);
        expect(ics).toContain("X-AMBROSIA-LIST-TYPE:GROCERIES");
        const reread = R.parseList(ics, "groceries", now);
        expect(reread.listType).toBe("groceries");
        expect(reread.sections.map(s => s.name)).toEqual(["Dairy, Eggs & Cheese", "Produce", "Pantry"]);
    });
});

describe("custom smart lists", () => {
    test("persists and evaluates custom smart list rules (match all/any, tags, date, priority, flagged, keyword)", () => {
        const work = list("work", "Work", [
            reminder("Ship v1", { tags: ["work", "urgent"], priority: 1, flagged: true, due: { date: "2026-12-10", time: "" } }),
            reminder("Read paper", { tags: ["work"], priority: 9, flagged: false }),
            reminder("Buy coffee", { tags: ["errands"], flagged: true, due: { date: "2026-12-15", time: "" } }),
            reminder("Finished item", { tags: ["work", "urgent"], priority: 1, flagged: true, completed: now - 10 }),
        ]);

        const defs = R.parseSmartLists(R.saveSmartLists([
            { id: "sm-1", name: "Urgent Work", color: R.red, matchMode: "all", tags: ["work", "urgent"], dateFilter: "today", priority: "high", flaggedOnly: true, text: "ship" },
            { id: "sm-2", name: "Flagged or Low", color: R.orange, matchMode: "any", tags: [], dateFilter: "any", priority: "low", flaggedOnly: true, text: "" },
        ]));
        expect(defs.length).toBe(2);
        expect(R.countCustomSmartList([work], defs[0], now)).toBe(1);
        expect(R.countCustomSmartList([work], defs[1], now)).toBe(3);

        const secs = R.sections([work], "smart:sm-1", now, { customSmartLists: defs });
        expect(secs.length).toBe(1);
        expect(secs[0].rows.map(r => r.title)).toEqual(["Ship v1"]);

        const anySecs = R.sections([work], "smart:sm-2", now, { customSmartLists: defs });
        expect(anySecs[0].rows.map(r => r.title)).toEqual(["Ship v1", "Read paper", "Buy coffee"]);
    });

    test("prototype-named repeat kinds and reminder UIDs do not throw or corrupt hierarchy", () => {
        expect(R.stepDue({ date: "2026-12-10", time: "" }, "constructor", "")).toBeNull();
        const l = list("work", "Work", [
            reminder("Parent", { uid: "constructor" }),
            reminder("Child", { uid: "toString", parent: "constructor" }),
        ]);
        expect(() => R.arrange(l)).not.toThrow();
        expect(R.subtasks(l, "constructor").map((r: any) => r.uid)).toEqual(["toString"]);
        expect(R.sections([l], "list:work", now, {})[0].rows.length).toBe(2);
        const tmpl = R.makeTemplate(l, "Copy", "copy", now);
        expect(tmpl.reminders[1].parent).toBe(tmpl.reminders[0].uid);
        expect(R.takeDate("Midnight deploy tomorrow at midnight", now)).toEqual({
            title: "Midnight deploy",
            due: { date: "2026-12-11", time: "00:00" },
        });
    });

    test("Reminders search supports quoted phrases, -negation, and is:flagged/is:scheduled/priority:/list:", () => {
        const work = list("work", "Work", [
            reminder("Ship design review", { flagged: true, priority: 1, due: { date: "2026-12-10", time: "10:00" } }),
            reminder("Review coffee order", { flagged: false, priority: 9 }),
        ]);
        const homeList = list("home", "Home", [
            reminder("Ship gift box", { flagged: true, priority: 5 }),
        ]);
        const q1 = R.sections([work, homeList], "all", now, { query: '"design review" is:flagged priority:high' });
        expect(q1.flatMap((s: any) => s.rows.map((r: any) => r.title))).toEqual(["Ship design review"]);
        const q2 = R.sections([work, homeList], "all", now, { query: "ship -gift is:scheduled list:work" });
        expect(q2.flatMap((s: any) => s.rows.map((r: any) => r.title))).toEqual(["Ship design review"]);
        const q3 = R.sections([work, homeList], "all", now, { query: "priority:medium -is:scheduled" });
        expect(q3.flatMap((s: any) => s.rows.map((r: any) => r.title))).toEqual(["Ship gift box"]);
    });

    test("weeklyDaysOf and setWeeklyDays round-trip RFC 5545 BYDAY rules", () => {
        const mon = reminder("Standup", { due: { date: "2026-12-28", time: "" }, repeat: "weekly" });
        expect(R.weeklyDaysOf(mon)).toEqual([false, true, false, false, false, false, false]);

        R.setWeeklyDays(mon, [false, true, false, true, false, true, false]);
        expect(mon.repeat).toBe("custom");
        expect(mon.rule).toBe("FREQ=WEEKLY;BYDAY=MO,WE,FR");
        expect(R.weeklyDaysOf(mon)).toEqual([false, true, false, true, false, true, false]);

        R.setWeeklyDays(mon, [false, true, true, true, true, true, false]);
        expect(mon.repeat).toBe("weekdays");
        expect(R.weeklyDaysOf(mon)).toEqual([false, true, true, true, true, true, false]);

        R.setWeeklyDays(mon, [true, false, false, false, false, false, true]);
        expect(mon.repeat).toBe("weekends");
        expect(R.weeklyDaysOf(mon)).toEqual([true, false, false, false, false, false, true]);

        // Preserves INTERVAL, COUNT, UNTIL when toggling days — must NOT collapse to a preset
        const every3 = reminder("Triweekly", {
            due: { date: "2026-12-28", time: "" },
            repeat: "custom",
            rule: "FREQ=WEEKLY;INTERVAL=3;UNTIL=20270601T000000Z;BYDAY=MO",
        });
        R.setWeeklyDays(every3, [false, true, false, true, false, false, false]);
        expect(every3.repeat).toBe("custom");
        expect(every3.rule).toBe("FREQ=WEEKLY;INTERVAL=3;UNTIL=20270601T000000Z;BYDAY=MO,WE");

        // Even when Mon-Fri are selected, extra INTERVAL/UNTIL prevents collapsing to "weekdays"
        R.setWeeklyDays(every3, [false, true, true, true, true, true, false]);
        expect(every3.repeat).toBe("custom");
        expect(every3.rule).toBe("FREQ=WEEKLY;INTERVAL=3;UNTIL=20270601T000000Z;BYDAY=MO,TU,WE,TH,FR");
    });
});

describe("listApplyDiff surgical undo (Round WW)", () => {
    test("restores reordered list while keeping externally added reminder, and flags conflicting external reorder", () => {
        const l0 = list("work", "Work", [
            reminder("One", { uid: "one" }),
            reminder("Two", { uid: "two" }),
            reminder("Three", { uid: "three" }),
        ]);
        const beforeText = R.writeList(l0);

        // Action: reorder one,two,three -> three,two,one
        const l1 = R.parseList(beforeText, "work", now);
        l1.reminders = [l1.reminders[2], l1.reminders[1], l1.reminders[0]];
        const afterText = R.writeList(l1);

        // External addition of a 4th reminder
        const lCur = R.parseList(afterText, "work", now);
        lCur.reminders.push(reminder("Outside", { uid: "ext" }));
        const curText = R.writeList(lCur);

        const res = R.listApplyDiff(curText, "work", beforeText, afterText, now);
        expect(res.status).toBe("ok");
        const undone = R.parseList(res.text, "work", now);
        expect(undone.reminders.map((r: any) => r.uid)).toEqual(["one", "two", "three", "ext"]);

        // External also reordered three,two,one -> two,three,one -> MUST conflict
        const lConflict = R.parseList(afterText, "work", now);
        lConflict.reminders = [lConflict.reminders[1], lConflict.reminders[0], lConflict.reminders[2]];
        expect(R.listApplyDiff(R.writeList(lConflict), "work", beforeText, afterText, now).status).toBe("conflict");
    });

    test("restores deleted first reminder at index 0 (not last) even after external add", () => {
        const l0 = list("work", "Work", [
            reminder("One", { uid: "one" }),
            reminder("Two", { uid: "two" }),
            reminder("Three", { uid: "three" }),
        ]);
        const beforeText = R.writeList(l0);

        // Delete first reminder ("one")
        const l1 = R.parseList(beforeText, "work", now);
        l1.reminders = l1.reminders.slice(1);
        const afterText = R.writeList(l1);

        // External adds "ext"
        const lCur = R.parseList(afterText, "work", now);
        lCur.reminders.push(reminder("Outside", { uid: "ext" }));
        const curText = R.writeList(lCur);

        const res = R.listApplyDiff(curText, "work", beforeText, afterText, now);
        expect(res.status).toBe("ok");
        const undone = R.parseList(res.text, "work", now);
        expect(undone.reminders.map((r: any) => r.uid)).toEqual(["one", "two", "three", "ext"]);
    });

    test("restores deleted section, extra props, and others subcomponents while keeping external reminder; no-op never returns ok", () => {
        const seedIcs = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//Ambrosia//Reminders//EN",
            "X-WR-CALNAME:Work",
            "X-CUSTOM-PROP:keep-me",
            "BEGIN:VJOURNAL",
            "SUMMARY:Note",
            "END:VJOURNAL",
            "BEGIN:VTODO",
            "UID:one",
            "SUMMARY:One",
            "END:VTODO",
            "END:VCALENDAR",
        ].join("\r\n");
        const l0 = R.parseList(seedIcs, "work", now);
        const sec = R.addSection(l0, "Urgent", now);
        const beforeText = R.writeList(l0);

        // Action: delete section, drop extra & others
        const l1 = R.parseList(beforeText, "work", now);
        R.deleteSection(l1, sec.id);
        l1.extra = [];
        l1.others = [];
        const afterText = R.writeList(l1);

        // External adds a reminder
        const lCur = R.parseList(afterText, "work", now);
        lCur.reminders.push(reminder("Outside", { uid: "ext" }));
        const curText = R.writeList(lCur);

        const res = R.listApplyDiff(curText, "work", beforeText, afterText, now);
        expect(res.status).toBe("ok");
        const undone = R.parseList(res.text, "work", now);
        expect(undone.sections.map((s: any) => s.name)).toEqual(["Urgent"]);
        expect(undone.extra.some((p: any) => p.name === "X-CUSTOM-PROP" && p.value === "keep-me")).toBe(true);
        expect(undone.others.some((c: any) => c.name === "VJOURNAL")).toBe(true);
        expect(undone.reminders.map((r: any) => r.uid)).toEqual(["one", "ext"]);

        // No-op diff (beforeText === afterText) MUST NEVER say "ok"
        expect(R.listApplyDiff(curText, "work", afterText, afterText, now).status).not.toBe("ok");
    });

    test("Round AGE: Reminders formats Korean/Arabic dueText & dayHeading cleanly while keeping English defaults", () => {
        const koLoc = { name: "ko_KR", dayName: (d: number) => ["일요일", "월요일", "화요일", "수요일", "목요일", "금요일", "토요일"][d] };
        const arLoc = { name: "ar_SA", dayName: () => "الخميس" };
        const baseNow = new Date(2026, 11, 31, 9, 0).getTime();
        expect(R.dueText({ date: "2026-12-31", time: "15:00" }, baseNow, false, null, koLoc)).toBe("오늘, 오후 3:00");
        expect(R.dueText({ date: "2027-01-01", time: "09:30" }, baseNow, false, null, koLoc)).toBe("내일, 오전 9:30");
        expect(R.dueText({ date: "2026-12-31", time: "15:00" }, baseNow, false, null, arLoc)).toBe("اليوم، 3:00\u202Fم");
        expect(R.dayHeading("2026-12-31", baseNow, koLoc)).toBe("오늘");
        // English default preserved
        expect(R.dueText({ date: "2026-12-31", time: "15:00" }, baseNow, false, null)).toBe("Today, 3:00\u202FPM");
    });
});
