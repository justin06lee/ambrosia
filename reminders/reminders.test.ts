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
    test("parameters, quoted where they hold a colon", () => {
        const [calendar] = Cal.parse("BEGIN:VCALENDAR\r\nDUE;TZID=\"Europe/Rome:x\";VALUE=DATE-TIME:20261210T090000\r\nEND:VCALENDAR\r\n");
        const due = calendar.props[0];
        expect(due.params).toEqual([["TZID", "Europe/Rome:x"], ["VALUE", "DATE-TIME"]]);
        expect(due.value).toBe("20261210T090000");
        expect(Cal.write([calendar])).toContain("DUE;TZID=\"Europe/Rome:x\";VALUE=DATE-TIME:20261210T090000\r\n");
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
        expect(R.dueText({ date: "2026-12-11", time: "09:05" }, now, false)).toBe("Tomorrow, 9:05 AM");
        expect(R.dueText({ date: "2026-12-09", time: "00:30" }, now, false)).toBe("Yesterday, 12:30 AM");
        expect(R.dueText({ date: "2026-12-25", time: "17:00" }, now, false)).toBe("12/25/26, 5:00 PM");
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
        expect([parts[1].rows[0].info, parts[1].rows[0].late]).toEqual(["Work – Today, 9:00 AM", true]);
        expect([parts[2].rows[0].note, parts[2].rows[0].info, parts[2].rows[0].late]).toEqual(["Bring the card", "Home – Today, 3:00 PM", false]);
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
            ["daily", "weekends", "biweekly", "quarterly", "halfyearly", "yearly", "custom", "custom", "custom"]);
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
