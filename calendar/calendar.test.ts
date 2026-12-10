import { describe, expect, test } from "bun:test";
import * as C from "./qml/calendar.mjs";

// Calendar's model: what a calendar's file says, when a repeating event
// comes round, and where a month, a week and a day put what they show.

const now = new Date(2026, 11, 10, 10, 0, 0).getTime();

const file = [
    "BEGIN:VCALENDAR",
    "VERSION:2.0",
    "PRODID:-//Apple Inc.//macOS 27.2//EN",
    "X-WR-CALNAME:Home",
    "X-APPLE-CALENDAR-COLOR:#1BADF8FF",
    "X-WR-TIMEZONE:Asia/Seoul",
    "BEGIN:VTIMEZONE",
    "TZID:Asia/Seoul",
    "END:VTIMEZONE",
    "BEGIN:VEVENT",
    "UID:a/1",
    "DTSTAMP:20261201T000000Z",
    "SUMMARY:Trip\\, with skis",
    "DTSTART;VALUE=DATE:20261224",
    "DTEND;VALUE=DATE:20261227",
    "TRANSP:TRANSPARENT",
    "END:VEVENT",
    "BEGIN:VEVENT",
    "UID:b",
    "SUMMARY:Standup",
    "LOCATION:Room 4",
    "DTSTART;TZID=Asia/Seoul:20261207T093000",
    "DTEND;TZID=Asia/Seoul:20261207T094500",
    "RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR;UNTIL=20261231T235959Z",
    "EXDATE;TZID=Asia/Seoul:20261211T093000",
    "BEGIN:VALARM",
    "ACTION:DISPLAY",
    "TRIGGER:-PT10M",
    "END:VALARM",
    "END:VEVENT",
    "BEGIN:VEVENT",
    "UID:b",
    "RECURRENCE-ID;TZID=Asia/Seoul:20261209T093000",
    "SUMMARY:Standup (late)",
    "DTSTART;TZID=Asia/Seoul:20261209T110000",
    "DURATION:PT15M",
    "END:VEVENT",
    "BEGIN:VEVENT",
    "UID:c",
    "SUMMARY:No start",
    "END:VEVENT",
    "END:VCALENDAR",
    "",
].join("\r\n");

function home() {
    return C.parseCalendar(file, "home", now);
}

function plain(more: object) {
    return C.freshEvent(now, "2026-12-10", "09:00", 60, more);
}

describe("a calendar's file", () => {
    test("is read: whole days end on their last, times as said, what is unknown is kept", () => {
        const calendar = home();
        expect(calendar.name).toBe("Home");
        expect(calendar.color).toBe("#1BADF8");
        expect(calendar.events.map(each => each.title)).toEqual(["Trip, with skis", "Standup", "Standup (late)"]);
        const [trip, standup, late] = calendar.events;
        expect(trip.allDay).toBe(true);
        expect(trip.start).toEqual({ date: "2026-12-24", time: "" });
        expect(trip.end).toEqual({ date: "2026-12-26", time: "" });
        expect(standup.start).toEqual({ date: "2026-12-07", time: "09:30" });
        expect(standup.end).toEqual({ date: "2026-12-07", time: "09:45" });
        expect(standup.repeat.freq).toBe("weekly");
        expect(standup.repeat.days).toEqual([1, 3, 5]);
        expect(standup.excluded).toEqual(["2026-12-11"]);
        expect(standup.parts.length).toBe(1);
        expect(late.recurrence).toEqual({ date: "2026-12-09", time: "09:30" });
        expect(late.end).toEqual({ date: "2026-12-09", time: "11:15" });
        // The time zone and the event with no start stay as they came.
        expect(calendar.others.map(part => part.name)).toEqual(["VTIMEZONE", "VEVENT"]);
    });

    test("is written back with its lines as they came", () => {
        const text = C.writeCalendar(home());
        for (const line of ["DTSTART;TZID=Asia/Seoul:20261207T093000", "RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR;UNTIL=20261231T235959Z",
                            "EXDATE;TZID=Asia/Seoul:20261211T093000", "RECURRENCE-ID;TZID=Asia/Seoul:20261209T093000", "DURATION:PT15M",
                            "TRANSP:TRANSPARENT", "DTEND;VALUE=DATE:20261227", "TRIGGER:-PT10M", "X-WR-TIMEZONE:Asia/Seoul", "SUMMARY:No start"])
            expect(text).toContain(line + "\r\n");
        const again = C.parseCalendar(text, "home", now);
        expect(C.writeCalendar(again)).toBe(text);
    });

    test("says a changed event's times anew", () => {
        const calendar = home();
        C.place(calendar.events[1], { date: "2026-12-07", time: "10:00" }, { date: "2026-12-07", time: "10:30" }, false);
        C.place(calendar.events[0], { date: "2026-12-24", time: "" }, { date: "2026-12-24", time: "" }, true);
        const text = C.writeCalendar(calendar);
        expect(text).toContain("DTSTART:20261207T100000\r\nDTEND:20261207T103000\r\n");
        expect(text).toContain("DTSTART;VALUE=DATE:20261224\r\nDTEND;VALUE=DATE:20261225\r\n");
    });

    test("a time in UTC is this computer's", () => {
        const text = "BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:u\r\nDTSTART:20261210T030000Z\r\nDTEND:20261210T040000Z\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n";
        const read = C.parseCalendar(text, "x", now).events[0];
        const at = new Date(Date.UTC(2026, 11, 10, 3, 0, 0));
        expect(read.start).toEqual({ date: C.dayOf(at.getTime()), time: C.timeOf(at.getTime()) });
        expect(C.minutesBetween(read.start, read.end)).toBe(60);
    });
});

describe("an event that repeats", () => {
    const on = (rule: string, start: string, from: string, to: string, more?: object) => {
        const each = plain(Object.assign({ start: { date: start, time: "09:00" }, end: { date: start, time: "10:00" }, repeat: C.readRule(rule), rule: rule }, more ?? {}));
        return C.occurrences(each, from, to);
    };
    test("every other day, three times", () => {
        expect(on("FREQ=DAILY;INTERVAL=2;COUNT=3", "2026-12-10", "2026-12-01", "2027-01-31")).toEqual(["2026-12-10", "2026-12-12", "2026-12-14"]);
    });
    test("every day since long ago, found without counting from the start", () => {
        expect(on("FREQ=DAILY;INTERVAL=3", "2001-01-01", "2026-12-10", "2026-12-16")).toEqual(["2026-12-10", "2026-12-13", "2026-12-16"]);
    });
    test("weekdays of a week, until a day", () => {
        expect(on("FREQ=WEEKLY;BYDAY=MO,WE,FR;UNTIL=20261218T000000Z", "2026-12-09", "2026-12-01", "2026-12-31"))
            .toEqual(["2026-12-09", "2026-12-11", "2026-12-14", "2026-12-16", "2026-12-18"].filter(day => day <= C.readRule("FREQ=WEEKLY;UNTIL=20261218T000000Z").until));
    });
    test("every two weeks, by the week it began in", () => {
        expect(on("FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH", "2026-12-10", "2026-12-01", "2027-01-10"))
            .toEqual(["2026-12-10", "2026-12-22", "2026-12-24", "2027-01-05", "2027-01-07"]);
        expect(on("FREQ=WEEKLY;INTERVAL=2", "2026-12-10", "2027-06-01", "2027-06-30")).toEqual(["2027-06-10", "2027-06-24"]);
    });
    test("the 31st only in months that have one", () => {
        expect(on("FREQ=MONTHLY", "2026-12-31", "2027-01-01", "2027-05-31")).toEqual(["2027-01-31", "2027-03-31", "2027-05-31"]);
    });
    test("the second Tuesday, the last Friday", () => {
        expect(on("FREQ=MONTHLY;BYDAY=2TU", "2026-12-08", "2026-12-01", "2027-02-28")).toEqual(["2026-12-08", "2027-01-12", "2027-02-09"]);
        expect(on("FREQ=MONTHLY;BYDAY=-1FR", "2026-12-25", "2026-12-01", "2027-02-28")).toEqual(["2026-12-25", "2027-01-29", "2027-02-26"]);
    });
    test("a leap day in leap years", () => {
        expect(on("FREQ=YEARLY", "2024-02-29", "2025-01-01", "2032-12-31")).toEqual(["2028-02-29", "2032-02-29"]);
        expect(on("FREQ=YEARLY;BYMONTH=12;BYMONTHDAY=25", "2020-12-25", "2026-01-01", "2027-12-31")).toEqual(["2026-12-25", "2027-12-25"]);
    });
    test("one that lasts days shows while any of them is in view", () => {
        const each = plain({ allDay: true, start: { date: "2026-12-06", time: "" }, end: { date: "2026-12-08", time: "" }, repeat: C.readRule("FREQ=WEEKLY") });
        expect(C.occurrences(each, "2026-12-08", "2026-12-12")).toEqual(["2026-12-06"]);
        expect(C.occurrences(each, "2026-12-09", "2026-12-12")).toEqual([]);
        expect(C.occurrences(each, "2026-12-15", "2026-12-20")).toEqual(["2026-12-13", "2026-12-20"]);
    });
    test("a rule with more to it than is followed says so", () => {
        expect(C.readRule("FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=1").odd).toBe(true);
        expect(C.repeatValue(C.readRule("FREQ=WEEKLY;INTERVAL=2"))).toBe("biweekly");
        expect(C.repeatValue(C.readRule("FREQ=WEEKLY;BYDAY=MO,WE"))).toBe("custom");
        expect(C.writeRule(C.repeatRule("biweekly", "2027-01-31"), false)).toBe("FREQ=WEEKLY;INTERVAL=2;UNTIL=20270131T235959");
        expect(C.readRule("FREQ=SECONDLY")).toBe(null);
    });
});

describe("what shows", () => {
    test("a changed copy stands for its time round; a day taken out is gone", () => {
        const shown = C.shown([home()], "2026-12-07", "2026-12-13");
        expect(shown.map(each => each.start.date + " " + each.start.time + " " + each.title)).toEqual([
            "2026-12-07 09:30 Standup", "2026-12-09 11:00 Standup (late)",
        ]);
        expect(C.shown([home()], "2026-12-07", "2026-12-13", ["home"])).toEqual([]);
    });

    test("a key finds its event again, though its UID holds a slash", () => {
        const calendar = home();
        const trip = C.shown([calendar], "2026-12-24", "2026-12-24")[0];
        expect(trip.key).toBe("home/a/1//2026-12-24");
        const at = C.locate([calendar], trip.key);
        expect(at.event).toBe(calendar.events[0]);
        expect(at.day).toBe("2026-12-24");
        const late = C.shown([calendar], "2026-12-09", "2026-12-09")[0];
        expect(C.locate([calendar], late.key).event).toBe(calendar.events[2]);
        expect(C.locate([calendar], "home/zzz//2026-12-24")).toBe(null);
        expect(C.locate([calendar], "nothing")).toBe(null);
    });

    test("a month is six weeks from the weekday weeks start on", () => {
        const sunday = C.monthWeeks("2026-12-10", 0), monday = C.monthWeeks("2026-12-10", 1);
        expect(sunday.length).toBe(6);
        expect(sunday[0][0]).toBe("2026-11-29");
        expect(sunday[5][6]).toBe("2027-01-09");
        expect(monday[0][0]).toBe("2026-11-30");
        expect(C.weekOf("2026-12-10", 0)).toEqual(["2026-12-06", "2026-12-07", "2026-12-08", "2026-12-09", "2026-12-10", "2026-12-11", "2026-12-12"]);
    });

    test("a week of a month: bars first, each in the first free place, the rest counted", () => {
        const calendar = C.freshCalendar("c", "C");
        const add = (title: string, start: string, end: string, time?: string) => C.insert(calendar, C.freshEvent(now, start, time, 60, {
            title: title, end: time ? { date: end, time: "10:00" } : { date: end, time: "" } }));
        add("long", "2026-12-04", "2026-12-08");
        add("day", "2026-12-07", "2026-12-07");
        add("nine", "2026-12-07", "2026-12-07", "09:00");
        add("other", "2026-12-09", "2026-12-09", "09:00");
        const days = C.weekOf("2026-12-10", 0);
        const all = C.shown([calendar], days[0], days[6]);
        const laid = C.weekLayout(days, all, 4);
        expect(laid.items.map(item => [item.shown.title, item.column, item.span, item.slot, item.bar, item.head, item.tail])).toEqual([
            ["long", 0, 3, 0, true, false, true], ["day", 1, 1, 1, true, true, true], ["nine", 1, 1, 2, false, true, true], ["other", 3, 1, 0, false, true, true],
        ]);
        expect(laid.more).toEqual([0, 0, 0, 0, 0, 0, 0]);
        // With room for two, Monday keeps one and says two more.
        const tight = C.weekLayout(days, all, 2);
        expect(tight.items.map(item => item.shown.title)).toEqual(["long", "other"]);
        expect(tight.more).toEqual([0, 2, 0, 0, 0, 0, 0]);
    });

    test("a day's blocks stand side by side where their times meet", () => {
        const calendar = C.freshCalendar("c", "C");
        const add = (title: string, from: string, to: string, more?: object) => C.insert(calendar, C.freshEvent(now, "2026-12-10", from, 60, Object.assign({
            title: title, end: { date: "2026-12-10", time: to } }, more ?? {})));
        add("a", "09:00", "10:30");
        add("b", "09:30", "10:00");
        add("c", "10:00", "11:00");
        add("d", "13:00", "13:05");
        add("night", "23:00", "01:00", { end: { date: "2026-12-11", time: "01:00" } });
        const all = C.shown([calendar], "2026-12-10", "2026-12-11");
        expect(C.dayBlocks("2026-12-10", all).map(block => [block.shown.title, block.from, block.to, block.lane, block.lanes])).toEqual([
            ["a", 540, 630, 0, 2], ["b", 570, 600, 1, 2], ["c", 600, 660, 1, 2], ["d", 780, 785, 0, 1], ["night", 1380, 1440, 0, 1],
        ]);
        expect(C.dayBlocks("2026-12-11", all).map(block => [block.shown.title, block.from, block.to])).toEqual([["night", 0, 60]]);
    });

    test("a search finds by every word, at the next time round", () => {
        const got = C.found([home()], "standup room", now);
        expect(got.map(each => each.title + " " + each.start.date)).toEqual(["Standup 2026-12-14"]);
        expect(C.found([home()], "  ", now)).toEqual([]);
        expect(C.found([home()], "skis", now, ["home"])).toEqual([]);
    });

    test("titles, steps and hours", () => {
        expect(C.title("month", "2026-12-10")).toEqual({ bold: "December", light: "2026" });
        expect(C.title("day", "2026-12-10")).toEqual({ bold: "December 10,", light: "2026" });
        expect(C.stepped("month", "2027-01-31", 1)).toBe("2027-02-28");
        expect(C.stepped("month", "2026-12-10", 1)).toBe("2027-01-10");
        expect(C.stepped("year", "2024-02-29", 1)).toBe("2025-02-28");
        expect(C.stepped("week", "2026-12-10", -1)).toBe("2026-12-03");
        expect(C.hourLabel(0, false)).toEqual({ text: "12", half: "AM" });
        expect(C.hourLabel(12, false)).toEqual({ text: "Noon", half: "" });
        expect(C.hourLabel(15, true)).toEqual({ text: "15:00", half: "" });
        expect(C.whenText({ allDay: false, start: { date: "2026-12-10", time: "09:00" }, end: { date: "2026-12-10", time: "10:30" } }, false)).toBe("Dec 10, 2026, 9:00 AM – 10:30 AM");
        expect(C.whenText({ allDay: true, start: { date: "2026-12-24", time: "" }, end: { date: "2026-12-26", time: "" } }, false)).toBe("Dec 24, 2026 – Dec 26, 2026");
        expect(C.shortTime("09:00", false)).toBe("9 AM");
        expect(C.shortTime("21:30", false)).toBe("9:30 PM");
        expect(C.plus({ date: "2026-12-31", time: "23:30" }, 45)).toEqual({ date: "2027-01-01", time: "00:15" });
        expect(C.lastDay({ allDay: false, start: { date: "2026-12-10", time: "22:00" }, end: { date: "2026-12-11", time: "00:00" } })).toBe("2026-12-10");
    });
});

describe("changes to an event that repeats", () => {
    test("only this one: a copy that stands for its time", () => {
        const calendar = home();
        const copy = C.detach(calendar, calendar.events[1], "2026-12-14");
        copy.title = "Standup, moved";
        C.place(copy, { date: "2026-12-15", time: "09:30" }, { date: "2026-12-15", time: "09:45" }, false);
        const again = C.parseCalendar(C.writeCalendar(calendar), "home", now);
        expect(C.shown([again], "2026-12-14", "2026-12-16").map(each => each.start.date + " " + each.title)).toEqual([
            "2026-12-15 Standup, moved", "2026-12-16 Standup",
        ]);
        expect(C.writeCalendar(calendar)).toContain("RECURRENCE-ID:20261214T093000\r\n");
    });

    test("this and all after: the old one ends, a new one goes on", () => {
        const calendar = C.freshCalendar("c", "C");
        const each = plain({ repeat: C.readRule("FREQ=DAILY;COUNT=10"), rule: "FREQ=DAILY;COUNT=10" });
        C.insert(calendar, each);
        const next = C.splitAt(calendar, each, "2026-12-14", now);
        next.title = "Changed";
        expect(next.uid).not.toBe(each.uid);
        expect(next.repeat.count).toBe(6);
        expect(C.shown([calendar], "2026-12-01", "2026-12-31").map(shown => shown.start.date.slice(8) + shown.title[0]).join(" "))
            .toBe("10N 11N 12N 13N 14C 15C 16C 17C 18C 19C");
        // At its first time it is the event itself.
        expect(C.splitAt(calendar, each, "2026-12-10", now)).toBe(each);
    });

    test("deleting one time, or that and all after, or all", () => {
        const calendar = C.freshCalendar("c", "C");
        const each = plain({ repeat: C.readRule("FREQ=DAILY"), rule: "FREQ=DAILY" });
        C.insert(calendar, each);
        C.removeOne(calendar, each, "2026-12-12");
        const days = (from: string, to: string) => C.shown([C.parseCalendar(C.writeCalendar(calendar), "c", now)], from, to).map(shown => shown.start.date.slice(8)).join(" ");
        expect(days("2026-12-10", "2026-12-14")).toBe("10 11 13 14");
        C.removeFuture(calendar, each, "2026-12-14");
        expect(days("2026-12-10", "2026-12-20")).toBe("10 11 13");
        C.detach(calendar, each, "2026-12-11");
        C.removeFuture(calendar, each, "2026-12-10");
        expect(calendar.events.length).toBe(0);
    });

    test("moved and made longer", () => {
        const each = plain({});
        C.shift(each, 2, -90);
        expect([each.start, each.end]).toEqual([{ date: "2026-12-12", time: "07:30" }, { date: "2026-12-12", time: "08:30" }]);
        C.stretch(each, 45);
        expect(each.end).toEqual({ date: "2026-12-12", time: "09:15" });
        C.stretch(each, -600);
        expect(each.end).toEqual({ date: "2026-12-12", time: "07:45" });
        const days = plain({ allDay: true, start: { date: "2026-12-10", time: "" }, end: { date: "2026-12-11", time: "" } });
        C.shift(days, -1, 30);
        expect([days.start, days.end]).toEqual([{ date: "2026-12-09", time: "" }, { date: "2026-12-10", time: "" }]);
    });

    test("whole days and back, and once more", () => {
        const each = plain({ end: { date: "2026-12-11", time: "00:00" } });
        C.setAllDay(each, true);
        expect([each.start, each.end]).toEqual([{ date: "2026-12-10", time: "" }, { date: "2026-12-10", time: "" }]);
        C.setAllDay(each, false, "14:00");
        expect([each.start, each.end]).toEqual([{ date: "2026-12-10", time: "14:00" }, { date: "2026-12-10", time: "15:00" }]);
        const calendar = C.freshCalendar("c", "C");
        C.insert(calendar, each);
        C.setRepeat(each, C.repeatRule("weekly"));
        const copy = C.duplicate(calendar, each, "2026-12-17", now);
        expect(copy.repeat).toBe(null);
        expect(copy.start.date).toBe("2026-12-17");
        expect(copy.uid).not.toBe(each.uid);
    });
});
