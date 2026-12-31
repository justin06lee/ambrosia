import { afterEach, describe, expect, test } from "bun:test";
import * as Ical from "../kit/ical.mjs";
import * as C from "./qml/calendar.mjs";
import * as W from "./qml/watch.mjs";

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
        // Its alarm is its alert, no longer among its parts.
        expect(standup.alert).toBe(-10);
        expect(standup.parts.length).toBe(0);
        expect(trip.alert).toBe(null);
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
    test("the second Tuesday, the last Friday, and the last day of the month", () => {
        expect(on("FREQ=MONTHLY;BYDAY=2TU", "2026-12-08", "2026-12-01", "2027-02-28")).toEqual(["2026-12-08", "2027-01-12", "2027-02-09"]);
        expect(on("FREQ=MONTHLY;BYDAY=-1FR", "2026-12-25", "2026-12-01", "2027-02-28")).toEqual(["2026-12-25", "2027-01-29", "2027-02-26"]);
        expect(on("FREQ=MONTHLY;BYMONTHDAY=-1", "2027-01-31", "2027-01-01", "2027-04-30")).toEqual(["2027-01-31", "2027-02-28", "2027-03-31", "2027-04-30"]);
        const negRule = C.readRule("FREQ=MONTHLY;BYMONTHDAY=-1");
        expect(negRule.odd).toBe(false);
        expect(negRule.monthDay).toBe(-1);
        expect(C.writeRule(negRule, true)).toBe("FREQ=MONTHLY;BYMONTHDAY=-1");
    });
    test("a leap day in leap years, and yearly nth weekday (Thanksgiving / Memorial Day)", () => {
        expect(on("FREQ=YEARLY", "2024-02-29", "2025-01-01", "2032-12-31")).toEqual(["2028-02-29", "2032-02-29"]);
        expect(on("FREQ=YEARLY;BYMONTH=12;BYMONTHDAY=25", "2020-12-25", "2026-01-01", "2027-12-31")).toEqual(["2026-12-25", "2027-12-25"]);
        expect(on("FREQ=YEARLY;BYMONTH=11;BYDAY=4TH", "2025-11-27", "2025-01-01", "2028-12-31"))
            .toEqual(["2025-11-27", "2026-11-26", "2027-11-25", "2028-11-23"]);
        expect(on("FREQ=YEARLY;BYMONTH=5;BYDAY=-1MO", "2026-05-25", "2026-01-01", "2028-12-31"))
            .toEqual(["2026-05-25", "2027-05-31", "2028-05-29"]);
        const thx = C.readRule("FREQ=YEARLY;BYMONTH=11;BYDAY=4TH");
        expect(thx.odd).toBe(false);
        expect(C.repeatValue(thx)).toBe("custom");
        expect(C.writeRule(thx, true)).toBe("FREQ=YEARLY;BYMONTH=11;BYDAY=4TH");
    });
    test("one that lasts days shows while any of them is in view", () => {
        const each = plain({ allDay: true, start: { date: "2026-12-06", time: "" }, end: { date: "2026-12-08", time: "" }, repeat: C.readRule("FREQ=WEEKLY") });
        expect(C.occurrences(each, "2026-12-08", "2026-12-12")).toEqual(["2026-12-06"]);
        expect(C.occurrences(each, "2026-12-09", "2026-12-12")).toEqual([]);
        expect(C.occurrences(each, "2026-12-15", "2026-12-20")).toEqual(["2026-12-13", "2026-12-20"]);
    });
    test("monthly & yearly BYSETPOS (last/first weekday), yearly positive BYMONTHDAY, and RDATE", () => {
        // Last business day (MO..FR) of each month in Q1 2027: Jan 29 (Fri), Feb 26 (Fri), Mar 31 (Wed)
        expect(on("FREQ=MONTHLY;BYDAY=MO,TU,WE,TH,FR;BYSETPOS=-1", "2027-01-29", "2027-01-01", "2027-03-31"))
            .toEqual(["2027-01-29", "2027-02-26", "2027-03-31"]);
        // First Mon/Tue of each month
        const setRule = C.readRule("FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=1");
        expect(setRule.odd).toBe(false);
        expect(setRule.setPos).toBe(1);
        expect(C.writeRule(setRule, true)).toBe("FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=1");
        expect(on("FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=1", "2027-01-01", "2027-01-01", "2027-03-31"))
            .toEqual(["2027-01-04", "2027-02-01", "2027-03-01"]);
        // Last business day of December each year
        expect(on("FREQ=YEARLY;BYMONTH=12;BYDAY=MO,TU,WE,TH,FR;BYSETPOS=-1", "2026-12-31", "2026-01-01", "2028-12-31"))
            .toEqual(["2026-12-31", "2027-12-31", "2028-12-29"]);
        // YEARLY with positive BYMONTHDAY differing from DTSTART day
        expect(on("FREQ=YEARLY;BYMONTH=7;BYMONTHDAY=4", "2026-07-01", "2026-01-01", "2027-12-31"))
            .toEqual(["2026-07-04", "2027-07-04"]);
        // RDATE explicit additional occurrence dates (preserving round-trip)
        const rdateIcs = [
            "BEGIN:VCALENDAR", "VERSION:2.0", "BEGIN:VEVENT", "UID:rd1", "SUMMARY:Board Review",
            "DTSTART:20261210T090000", "DTEND:20261210T100000",
            "RDATE:20261215T090000,20261222T090000",
            "END:VEVENT", "END:VCALENDAR", "",
        ].join("\r\n");
        const cal = C.parseCalendar(rdateIcs, "rd", now);
        expect(C.occurrences(cal.events[0], "2026-12-01", "2026-12-31")).toEqual(["2026-12-10", "2026-12-15", "2026-12-22"]);
        expect(C.writeCalendar(cal)).toContain("RDATE:20261215T090000,20261222T090000\r\n");
    });
    test("a rule with more to it than is followed says so", () => {
        expect(C.readRule("FREQ=YEARLY;BYWEEKNO=10").odd).toBe(true);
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
        expect(C.whenText({ allDay: false, start: { date: "2026-12-10", time: "09:00" }, end: { date: "2026-12-10", time: "10:30" } }, false)).toBe("Dec 10, 2026, 9:00\u202FAM – 10:30\u202FAM");
        expect(C.whenText({ allDay: true, start: { date: "2026-12-24", time: "" }, end: { date: "2026-12-26", time: "" } }, false)).toBe("Dec 24, 2026 – Dec 26, 2026");
        expect(C.shortTime("09:00", false)).toBe("9\u202FAM");
        expect(C.shortTime("21:30", false)).toBe("9:30\u202FPM");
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

describe("cut, copy and paste", () => {
    test("one time round is taken up and put down on another day, a new event each time", () => {
        const calendar = home();
        const standup = calendar.events[1];
        const taken = C.lifted(standup, "2026-12-14");
        expect([taken.repeat, taken.start, taken.alert]).toEqual([null, { date: "2026-12-14", time: "09:30" }, -10]);
        expect(calendar.events.length).toBe(3);
        const [one, two] = [C.dropped(calendar, taken, "2026-12-19", now), C.dropped(calendar, taken, "2026-12-20", now + 1)];
        expect([one.start, one.end]).toEqual([{ date: "2026-12-19", time: "09:30" }, { date: "2026-12-19", time: "09:45" }]);
        expect(two.start.date).toBe("2026-12-20");
        expect(new Set([standup.uid, one.uid, two.uid]).size).toBe(3);
        // Whole days keep their length.
        const trip = C.dropped(calendar, C.lifted(calendar.events[0], "2026-12-24"), "2027-01-02", now);
        expect([trip.start.date, trip.end.date, trip.allDay]).toEqual(["2027-01-02", "2027-01-04", true]);
        expect(C.writeCalendar(calendar)).toContain("TRIGGER:-PT10M");
    });
});

describe("a year", () => {
    test("counts each day's events, each day of one that lasts several", () => {
        const busy = C.busyDays([home()], "2026-12-01", "2026-12-31");
        expect(busy["2026-12-07"]).toBe(1);
        expect(busy["2026-12-09"]).toBe(1);
        expect(busy["2026-12-11"]).toBe(undefined);
        expect([busy["2026-12-24"], busy["2026-12-25"], busy["2026-12-26"], busy["2026-12-27"]]).toEqual([1, 2, 1, undefined]);
        expect(C.busyDays([home()], "2026-12-01", "2026-12-31", ["home"])).toEqual({});
    });
});

describe("alerts", () => {
    const at = (day: number, hour: number, minute: number) => new Date(2026, 11, day, hour, minute, 0).getTime();
    const alarmed = (lines: string[], more: string[] = []) =>
        ["BEGIN:VCALENDAR", "BEGIN:VEVENT", "UID:x", "SUMMARY:Lunch", "DTSTART:20261210T120000", "DTEND:20261210T130000", ...more,
         "BEGIN:VALARM", ...lines, "END:VALARM", "END:VEVENT", "END:VCALENDAR", ""].join("\r\n");

    test("are read from a file's alarms as minutes from the start", () => {
        const read = (lines: string[], more?: string[]) => C.parseCalendar(alarmed(lines, more), "x", now).events[0].alert;
        expect(read(["ACTION:DISPLAY", "TRIGGER:-PT15M"])).toBe(-15);
        expect(read(["ACTION:AUDIO", "TRIGGER;VALUE=DURATION:-P1DT2H"])).toBe(-1560);
        expect(read(["ACTION:DISPLAY", "TRIGGER:PT0S"])).toBe(0);
        expect(read(["ACTION:DISPLAY", "TRIGGER;RELATED=END:-PT10M"])).toBe(50);
        expect(read(["ACTION:DISPLAY", "TRIGGER;VALUE=DATE-TIME:20261210T113000"])).toBe(-30);
        // A moment is no use to an event that comes round again; a Mac's
        // "no alert" is an alarm that does nothing.
        expect(read(["ACTION:DISPLAY", "TRIGGER;VALUE=DATE-TIME:20261210T113000"], ["RRULE:FREQ=DAILY"])).toBe(null);
        expect(read(["ACTION:NONE", "TRIGGER;VALUE=DATE-TIME:19760401T005545Z"])).toBe(null);
        expect(read(["ACTION:DISPLAY", "TRIGGER:soon"])).toBe(null);
    });

    test("are written as they came until changed, then as an alarm of ours", () => {
        const text = alarmed(["ACTION:AUDIO", "TRIGGER;VALUE=DURATION:-PT15M", "ATTACH;VALUE=URI:Chord"]);
        const calendar = C.parseCalendar(text, "x", now);
        expect(C.writeCalendar(calendar)).toContain("TRIGGER;VALUE=DURATION:-PT15M\r\nATTACH;VALUE=URI:Chord\r\n");
        C.setAlert(calendar.events[0], -60);
        const changed = C.writeCalendar(calendar);
        expect(changed).toContain("BEGIN:VALARM\r\nACTION:DISPLAY\r\nDESCRIPTION:Reminder\r\nTRIGGER:-PT1H\r\nEND:VALARM\r\n");
        expect(changed).not.toContain("Chord");
        C.setAlert(calendar.events[0], null);
        expect(C.writeCalendar(calendar)).not.toContain("VALARM");
        // The times a card gives, as a file says them.
        const said = (alert: number) => {
            const each = plain({ alert: alert });
            const made = C.freshCalendar("c", "C");
            C.insert(made, each);
            return /TRIGGER:(\S+)/.exec(C.writeCalendar(made))![1];
        };
        expect([0, -5, -120, -1440, -2880, 540, -900, -2340, -10080].map(said)).toEqual(
            ["PT0M", "-PT5M", "-PT2H", "-P1D", "-P2D", "PT9H", "-PT15H", "-P1DT15H", "-P7D"]);
        expect(C.parseCalendar(alarmed(["TRIGGER:-P1DT15H"]), "x", now).events[0].alert).toBe(-2340);
    });

    test("the card's choices hold an alert that is none of them", () => {
        expect(C.alertChoices(false, -15)).toBe(C.alerts);
        expect(C.alertChoices(true, null)).toBe(C.dayAlerts);
        expect(C.alertChoices(false, -45).at(-1)).toEqual({ text: "45 minutes before", value: -45 });
        expect([C.alertText(-180), C.alertText(60), C.alertText(-20160), C.alertText(0)]).toEqual(
            ["3 hours before", "1 hour after", "2 weeks before", "At time of event"]);
    });

    test("fall due once, each time an event comes round, but not for a time taken out or changed", () => {
        const calendar = home();
        // Standup: Mondays, Wednesdays and Fridays at 9:30, ten minutes'
        // warning; the 9th was moved to 11:00 (no alert of its own), the
        // 11th taken out.
        const due = (from: number, to: number) => C.alertsDue([calendar], from, to).map(each => [each.title, each.start.date, C.timeOf(each.at)]);
        expect(due(at(7, 9, 0), at(7, 9, 20))).toEqual([["Standup", "2026-12-07", "09:20"]]);
        expect(due(at(7, 9, 20), at(7, 9, 40))).toEqual([]);
        expect(due(at(9, 0, 0), at(9, 23, 0))).toEqual([]);
        expect(due(at(11, 0, 0), at(11, 23, 0))).toEqual([]);
        expect(due(at(13, 0, 0), at(14, 23, 0))).toEqual([["Standup", "2026-12-14", "09:20"]]);
        expect(C.nextAlert([calendar], at(13, 12, 0))).toBe(at(14, 9, 20));
        expect(C.nextAlert([calendar], at(11, 0, 0))).toBe(0);
    });

    test("for whole days go by the day's midnight, and say when in words", () => {
        const calendar = home();
        C.setAlert(calendar.events[0], -900);
        const found = C.alertsDue([calendar], at(23, 8, 0), at(23, 9, 0));
        expect(found.map(each => [each.title, C.timeOf(each.at)])).toEqual([["Trip, with skis", "09:00"]]);
        expect(C.alertBody(found[0], at(23, 9, 0), false)).toBe("Tomorrow");
        const lunch = C.alertsDue([C.parseCalendar(alarmed(["TRIGGER:-PT15M"], ["LOCATION:Corner"]), "x", now)], at(10, 11, 0), at(10, 11, 45))[0];
        expect(C.alertBody(lunch, at(10, 11, 45), false)).toBe("Today at 12:00\u202FPM\nCorner");
        expect(C.alertBody(lunch, at(9, 11, 45), true)).toBe("Tomorrow at 12:00\nCorner");
    });

    test("the watch asks with files, and forgets what is more than a day old", () => {
        const files = [{ id: "home", text: file, stamp: now }];
        expect(W.due(files, at(7, 9, 0), at(7, 9, 30), true)).toEqual(
            [{ key: "home/b//2026-12-07", title: "Standup", body: "Today at 09:30\nRoom 4", day: "2026-12-07" }]);
        expect(W.due(files, at(1, 0, 0), at(14, 12, 0), true).map(each => each.day)).toEqual(["2026-12-14"]);
        expect(W.due(files, at(1, 0, 0), at(15, 12, 0), true)).toEqual([]);
        expect(W.next(files, at(13, 12, 0))).toBe(at(14, 9, 20));
    });
});

// What knows the named zones here: the test's own engine (the app's is
// Qt's).
const zones = {
    here: Intl.DateTimeFormat().resolvedOptions().timeZone,
    offset(name: string, ms: number) {
        try {
            const said = new Intl.DateTimeFormat("en-US", {
                timeZone: name, hourCycle: "h23", year: "numeric", month: "numeric", day: "numeric", hour: "numeric", minute: "numeric", second: "numeric",
            }).formatToParts(new Date(ms));
            const part = (kind: string) => Number(said.find(each => each.type === kind)!.value);
            return (Date.UTC(part("year"), part("month") - 1, part("day"), part("hour"), part("minute"), part("second")) - Math.floor(ms / 1000) * 1000) / 60000;
        } catch {
            return NaN;
        }
    },
};

function zoned(lines: string[]) {
    return C.parseCalendar(["BEGIN:VCALENDAR", "BEGIN:VEVENT", "UID:z", "SUMMARY:Call"].concat(lines, ["END:VEVENT", "END:VCALENDAR", ""]).join("\r\n"), "z", now);
}
const here = (ms: number) => ({ date: C.dayOf(ms), time: C.timeOf(ms) });

describe("time zones", () => {
    afterEach(() => C.useZones(null));

    test("a time written for another zone is turned to here; one for an unknown zone stays as said", () => {
        C.useZones(zones);
        const call = zoned(["DTSTART;TZID=Asia/Tokyo:20261210T090000", "DTEND;TZID=Asia/Tokyo:20261210T100000"]).events[0];
        expect(call.start).toEqual(here(Date.UTC(2026, 11, 10, 0, 0)));
        expect(call.end).toEqual(here(Date.UTC(2026, 11, 10, 1, 0)));
        const odd = zoned(["DTSTART;TZID=Nowhere/Much:20261210T090000", "DTEND;TZID=Nowhere/Much:20261210T100000"]).events[0];
        expect(odd.start).toEqual({ date: "2026-12-10", time: "09:00" });
        // (Whole days are days wherever they are read.)
        expect(zoned(["DTSTART;VALUE=DATE;TZID=Asia/Tokyo:20261210"]).events[0].start).toEqual({ date: "2026-12-10", time: "" });
    });

    test("unchanged, it is written as it came; changed or made here, for this computer's zone", () => {
        C.useZones(zones);
        const calendar = zoned(["DTSTART;TZID=Asia/Tokyo:20261210T090000", "DTEND;TZID=Asia/Tokyo:20261210T100000"]);
        expect(C.writeCalendar(calendar)).toContain("DTSTART;TZID=Asia/Tokyo:20261210T090000");
        const made = C.freshCalendar("m", "M");
        const fresh = plain({});
        C.setRepeat(fresh, C.repeatRule("daily", "2026-12-20"));
        C.insert(made, fresh);
        const text = C.writeCalendar(made);
        expect(text).toContain("DTSTART;TZID=" + zones.here + ":20261210T090000");
        expect(text).toContain("UNTIL=" + new Date(new Date(2026, 11, 20, 23, 59, 59).getTime()).toISOString().replace(/[-:]|\.\d+/g, ""));
        // Read again, it stands where it stood and ends the day it ended.
        const again = C.parseCalendar(text, "m", now).events[0];
        expect(again.start).toEqual({ date: "2026-12-10", time: "09:00" });
        expect(again.repeat.until).toBe("2026-12-20");
        // With nothing knowing the zones, a time is written for none.
        C.useZones(null);
        expect(C.writeCalendar(made)).toContain("DTSTART:20261210T090000");
    });

    test("one that repeats keeps its hour where it was written, when only that place changes its clocks", () => {
        C.useZones(zones);
        // New York, Mondays at nine: its clocks go back on November 1.
        const calendar = zoned(["DTSTART;TZID=America/New_York:20261026T090000", "DTEND;TZID=America/New_York:20261026T093000", "RRULE:FREQ=WEEKLY;COUNT=4"]);
        const starts = [Date.UTC(2026, 9, 26, 13, 0), Date.UTC(2026, 10, 2, 14, 0), Date.UTC(2026, 10, 9, 14, 0), Date.UTC(2026, 10, 16, 14, 0)];
        expect(C.shown([calendar], "2026-10-20", "2026-11-20").map(each => each.start)).toEqual(starts.map(here));
        // Its alert comes at the true moment.
        C.setAlert(calendar.events[0], 0);
        expect(C.alertsDue([calendar], starts[2] - 60000, starts[2]).map(each => each.at)).toEqual([starts[2]]);
    });
});

describe("weeks' numbers", () => {
    test("from Monday as ISO 8601 counts; from Sunday the week of January 1 is the first", () => {
        expect(C.weekNumber("2026-12-10", 1)).toBe(50);
        expect(C.weekNumber("2027-01-01", 1)).toBe(53);
        expect(C.weekNumber("2024-12-30", 1)).toBe(1);
        expect(C.weekNumber("2026-01-01", 0)).toBe(1);
        expect(C.weekNumber("2026-12-10", 0)).toBe(50);
        expect(C.weekNumber("2026-12-28", 0)).toBe(1);
    });
});

describe("the time round before and after", () => {
    test("skip a day taken out and a time a changed copy stands for", () => {
        const calendar = home();
        const standup = calendar.events[1];
        // Mondays, Wednesdays and Fridays from the 7th: the 9th is a changed copy, the 11th taken out.
        expect(C.occurrenceBeside(calendar, standup, "2026-12-07", 1)).toBe("2026-12-14");
        expect(C.occurrenceBeside(calendar, standup, "2026-12-16", -1)).toBe("2026-12-14");
        expect(C.occurrenceBeside(calendar, standup, "2026-12-14", -1)).toBe("2026-12-07");
        expect(C.occurrenceBeside(calendar, standup, "2026-12-07", -1)).toBe("");
        expect(C.occurrenceBeside(calendar, standup, "2027-01-01", 1)).toBe("");
        expect(C.occurrenceBeside(calendar, calendar.events[0], "2026-12-24", 1)).toBe("");
    });
});

const lists = [{
    id: "errands", stamp: now, text: [
        "BEGIN:VCALENDAR", "X-WR-CALNAME:Errands", "X-APPLE-CALENDAR-COLOR:#FF9500",
        "BEGIN:VTODO", "UID:r1", "SUMMARY:Post the parcel", "DUE:20261210T140000", "END:VTODO",
        "BEGIN:VTODO", "UID:r2", "SUMMARY:Water the plants", "DUE;VALUE=DATE:20261210", "RRULE:FREQ=WEEKLY", "END:VTODO",
        "BEGIN:VTODO", "UID:r3", "SUMMARY:Done already", "DUE;VALUE=DATE:20261211", "STATUS:COMPLETED", "COMPLETED:20261209T000000Z", "END:VTODO",
        "BEGIN:VTODO", "UID:r4", "SUMMARY:Some day", "END:VTODO",
        "END:VCALENDAR", "",
    ].join("\r\n"),
}];

describe("reminders among the events", () => {
    test("those with a day show on it, in their list's color; those done only when asked", () => {
        const read = C.readReminders(lists);
        const shown = C.shownReminders(read, "2026-12-07", "2026-12-13", false);
        expect(shown.map(each => [each.title, each.start.date, each.start.time, each.allDay, each.done, each.repeats])).toEqual([
            ["Post the parcel", "2026-12-10", "14:00", false, false, false], ["Water the plants", "2026-12-10", "", true, false, true]]);
        expect(shown[0]).toMatchObject({ key: "@reminders/errands/r1", calendar: "@reminders", color: "#FF9500", list: "Errands", reminder: true });
        expect(C.shownReminders(read, "2026-12-07", "2026-12-13", true).map(each => each.uid)).toEqual(["r1", "r2", "r3"]);
        expect(C.shownReminders(read, "2026-12-11", "2026-12-13", false)).toEqual([]);
        expect(C.isReminder(shown[0].key)).toBe(true);
        expect(C.isReminder("home/b//2026-12-07")).toBe(false);
        expect(C.reminderAt(shown[0].key)).toEqual({ list: "errands", uid: "r1" });
        expect(C.reminderAt("home/b//2026-12-07")).toBe(null);
        expect(C.whenText(shown[0], false)).toBe("Dec 10, 2026, 2:00\u202FPM");
        expect(C.whenText(shown[1], false)).toBe("Dec 10, 2026");
    });

    test("stand among a week's events by when they are: a line, never a bar; a block at its time", () => {
        const days = C.weekOf("2026-12-10", 0);
        const all = C.withReminders(C.shown([home()], days[0], days[6]), C.readReminders(lists), days[0], days[6], false);
        expect(all.filter(each => each.start.date === "2026-12-10").map(each => each.title)).toEqual(["Water the plants", "Post the parcel"]);
        const laid = C.weekLayout(days, all, 4).items.filter(item => item.shown.reminder);
        expect(laid.map(item => [item.shown.uid, item.bar, item.column])).toEqual([["r2", false, 4], ["r1", false, 4]]);
        expect(C.dayBlocks("2026-12-10", all).filter(block => block.shown.reminder).map(block => [block.shown.uid, block.from, block.to])).toEqual([["r1", 840, 840]]);
    });

    test("one ticked is done in its list's file; one that repeats comes due again; ticked again it is not done", () => {
        const done = C.reminderTicked(lists[0].text, "errands", "r1", now);
        const after = C.readReminders([{ id: "errands", text: done, stamp: now }])[0];
        expect(after.reminders.find(each => each.uid === "r1").completed).toBe(now);
        expect(C.shownReminders([after], "2026-12-07", "2026-12-13", false).map(each => each.uid)).toEqual(["r2"]);
        const back = C.readReminders([{ id: "errands", text: C.reminderTicked(done, "errands", "r1", now + 1000), stamp: now }])[0];
        expect(back.reminders.find(each => each.uid === "r1").completed).toBe(0);
        const round = C.readReminders([{ id: "errands", text: C.reminderTicked(lists[0].text, "errands", "r2", now), stamp: now }])[0];
        expect(round.reminders.find(each => each.uid === "r2").due).toEqual({ date: "2026-12-17", time: "" });
        expect(round.reminders.filter(each => each.title === "Water the plants").length).toBe(2);
        expect(C.reminderTicked(lists[0].text, "errands", "nobody", now)).toBe("");
    });

    test("repeating reminders expand future occurrences across the visible span while resolving back to their list & uid", () => {
        const read = C.readReminders(lists);
        const monthShown = C.shownReminders(read, "2026-12-01", "2026-12-31", false).filter(e => e.uid === "r2");
        expect(monthShown.map(e => e.start.date)).toEqual(["2026-12-10", "2026-12-17", "2026-12-24", "2026-12-31"]);
        expect(monthShown[0].key).toBe("@reminders/errands/r2");
        expect(monthShown[0].projected).toBe(false);
        expect(monthShown[1].key).toBe("@reminders/errands/r2@2026-12-17");
        expect(monthShown[1].projected).toBe(true);
        expect(C.isReminder(monthShown[1].key)).toBe(true);
        expect(C.reminderAt(monthShown[1].key)).toEqual({ list: "errands", uid: "r2" });
        // Viewing a future month past the base due date still shows projected occurrences.
        const janShown = C.shownReminders(read, "2027-01-01", "2027-01-20", false).filter(e => e.uid === "r2");
        expect(janShown.map(e => e.start.date)).toEqual(["2027-01-07", "2027-01-14"]);
    });
});

describe("export", () => {
    test("a calendar whole, or one event with the changed copies of its times, under its title", () => {
        const calendar = home();
        expect(C.exportText(calendar)).toBe(C.writeCalendar(calendar));
        const one = C.parseCalendar(C.exportText(calendar, "b"), "x", now);
        expect(one.name).toBe("Standup");
        expect(one.events.map(each => each.title)).toEqual(["Standup", "Standup (late)"]);
        expect(one.others.map(part => part.name)).toEqual(["VTIMEZONE"]);
        // (The calendar itself is as it was.)
        expect(calendar.events.length).toBe(3);
    });
});

describe("quick event parser", () => {
    test("parses relative day, time, duration and location", () => {
        // now is Thu 2026-12-10
        const p1 = C.parseQuickEvent("Lunch with Alex tomorrow at 12:30pm for 45 min at Cafe Blue", now, 60);
        expect(p1).toEqual({
            title: "Lunch with Alex",
            day: "2026-12-11",
            time: "12:30",
            duration: 45,
            allDay: false,
            location: "Cafe Blue",
        });
    });
    test("parses weekday and time range", () => {
        const p2 = C.parseQuickEvent("Design Sync on Friday 2pm-3:30pm", now, 60);
        expect(p2).toEqual({
            title: "Design Sync",
            day: "2026-12-11",
            time: "14:00",
            duration: 90,
            allDay: false,
            location: "",
        });
    });
    test("parses explicit date as all-day when no time given", () => {
        const p3 = C.parseQuickEvent("Flight Home Dec 25", now, 60);
        expect(p3).toEqual({
            title: "Flight Home",
            day: "2026-12-25",
            time: "",
            duration: 60,
            allDay: true,
            location: "",
        });
        // Past month-day without year rolls forward to next year (macOS Calendar behavior)
        const p4 = C.parseQuickEvent("Dentist Jan 5 at noon", now, 60);
        expect(p4).toEqual({
            title: "Dentist",
            day: "2027-01-05",
            time: "12:00",
            duration: 60,
            allDay: false,
            location: "",
        });
        // Relative "in N days" + "tonight"
        const p5 = C.parseQuickEvent("Release prep in 2 weeks", now, 60);
        expect(p5.day).toBe("2026-12-24");
        expect(p5.title).toBe("Release prep");
        const p6 = C.parseQuickEvent("Dinner tonight at Mario's", now, 60);
        expect(p6.day).toBe("2026-12-10");
        expect(p6.time).toBe("19:00");
        expect(p6.location).toBe("Mario's");
    });
});

describe("archive and print builders", () => {
    test("buildArchiveEntries exports every calendar as VCALENDAR text", () => {
        const calA = C.freshCalendar("home", "Home", C.blue, 0);
        const ev = C.freshEvent(now, "2026-12-10", "09:00", 60);
        ev.title = "Standup";
        C.insert(calA, ev);
        const calB = C.freshCalendar("work", "Work", "#CC73E1", 1);
        const entries = C.buildArchiveEntries([calB, calA]);
        expect(entries.length).toBe(2);
        expect(entries[0].id).toBe("home");
        expect(entries[0].text).toContain("BEGIN:VCALENDAR");
        expect(entries[0].text).toContain("SUMMARY:Standup");
        expect(entries[1].id).toBe("work");
    });
    test("buildPrintModel produces month, week, and year payloads", () => {
        const cal = C.freshCalendar("home", "Home", C.blue, 0);
        const ev = C.freshEvent(now, "2026-12-10", "14:00", 45);
        ev.title = "Design Review";
        ev.location = "Room 2";
        C.insert(cal, ev);

        const monthM = C.buildPrintModel("month", "2026-12-10", "2026-12-10", [cal], [], [], false, false, 0, false, true);
        expect(monthM.view).toBe("month");
        expect(monthM.title).toBe("December 2026");
        expect(monthM.weeks.length).toBe(6);
        expect(monthM.weekNums.length).toBe(6);
        expect(monthM.byDay["2026-12-10"].length).toBe(1);
        expect(monthM.byDay["2026-12-10"][0].title).toBe("Design Review");

        const weekM = C.buildPrintModel("week", "2026-12-10", "2026-12-10", [cal], [], [], false, false, 0, false, false);
        expect(weekM.title).toBe("December 2026");
        expect(weekM.sections.length).toBe(7);
        const thu = weekM.sections.find((s: any) => s.day === "2026-12-10");
        expect(thu.events[0].title).toBe("Design Review");
        expect(thu.events[0].location).toBe("Room 2");

        const dayM = C.buildPrintModel("day", "2026-12-10", "2026-12-10", [cal], [], [], false, false, 0, false, false);
        expect(dayM.title).toBe("December 10, 2026");

        const yearM = C.buildPrintModel("year", "2026-12-10", "2026-12-10", [cal], [], [], false, false, 0, false, false);
        expect(yearM.title).toBe("2026");
        expect(yearM.year).toBe(2026);
        expect(yearM.busy["2026-12-10"]).toBe(true);
    });
});

describe("multiple alerts and per-event time zone", () => {
    test("reads, edits, adds, removes and round-trips multiple VALARMs", () => {
        const cal = C.freshCalendar("home", "Home", C.blue, 0);
        const ev = C.freshEvent(now, "2026-12-10", "14:00", 60);
        ev.title = "Flight";
        C.setAlerts(ev, [-15, -1440]);
        C.addAlert(ev, -45);
        expect(C.eventAlerts(ev)).toEqual([-15, -1440, -45]);
        C.insert(cal, ev);
        const ics = C.writeCalendar(cal);
        expect((ics.match(/BEGIN:VALARM/g) ?? []).length).toBe(3);
        const parsed = C.parseCalendar(ics, "home", now).events[0];
        expect(C.eventAlerts(parsed)).toEqual([-15, -1440, -45]);
        C.removeAlertAt(parsed, 0);
        expect(C.eventAlerts(parsed)).toEqual([-1440, -45]);
        C.setAlertAt(parsed, 1, -30);
        expect(C.eventAlerts(parsed)).toEqual([-1440, -30]);
    });
    test("sets and writes per-event TZID via setZone", () => {
        const cal = C.freshCalendar("home", "Home", C.blue, 0);
        const ev = C.freshEvent(now, "2026-12-10", "09:00", 60);
        C.setZone(ev, "America/New_York");
        expect(C.zoneOf(ev)).toBe("America/New_York");
        C.insert(cal, ev);
        const ics = C.writeCalendar(cal);
        expect(ics).toContain("DTSTART;TZID=America/New_York:20261210T090000");
        expect(ics).toContain("DTEND;TZID=America/New_York:20261210T100000");
    });
});

describe("URL, attendees and availability", () => {
    test("round-trips ATTENDEE, TRANSP Busy/Free, URL and indexes them in search", () => {
        const cal = C.freshCalendar("work", "Work", C.blue, 0);
        const ev = C.freshEvent(now, "2026-12-10", "11:00", 60);
        ev.title = "Design Review";
        ev.url = "https://meet.ambrosia.dev/design";
        C.setAvailability(ev, "free");
        expect(C.addAttendee(ev, "Alice Park <alice@ambrosia.dev>")).toBe(true);
        expect(C.addAttendee(ev, "alice@ambrosia.dev")).toBe(false); // duplicate email
        expect(C.addAttendee(ev, "bob@ambrosia.dev")).toBe(true);
        C.insert(cal, ev);

        const ics = C.writeCalendar(cal);
        expect(ics).toContain("URL:https://meet.ambrosia.dev/design");
        expect(ics).toContain("TRANSP:TRANSPARENT");
        expect(ics).toContain("ATTENDEE;CN=Alice Park:mailto:alice@ambrosia.dev");
        expect(ics).toContain("ATTENDEE:mailto:bob@ambrosia.dev");

        const reparsed = C.parseCalendar(ics, "work", now);
        const got = reparsed.events[0];
        expect(got.availability).toBe("free");
        expect(got.url).toBe("https://meet.ambrosia.dev/design");
        expect(got.attendees.length).toBe(2);
        expect(got.attendees[0].name).toBe("Alice Park");
        expect(got.attendees[0].email).toBe("alice@ambrosia.dev");
        expect(C.found([reparsed], "alice@ambrosia.dev", now).length).toBe(1);
        expect(C.found([reparsed], "meet.ambrosia.dev", now).length).toBe(1);

        expect(C.removeAttendee(got, 0)).toBe(true);
        expect(got.attendees.length).toBe(1);
    });
});

describe("travel time and subscribed calendars", () => {
    test("round-trips X-APPLE-TRAVEL-DURATION, adjusts alert firing time, and persists subscriptionUrl", () => {
        const cal = C.freshCalendar("sub", "Team Feed", C.blue, 0);
        cal.subscriptionUrl = "https://example.com/team.ics";
        const ev = C.freshEvent(now, "2026-12-10", "14:00", 60);
        ev.title = "Airport Pickup";
        ev.travelMinutes = 30;
        C.setAlert(ev, -15);
        C.insert(cal, ev);

        const ics = C.writeCalendar(cal);
        expect(ics).toContain("X-AMBROSIA-SUBSCRIPTION-URL:https://example.com/team.ics");
        expect(ics).toContain("X-APPLE-TRAVEL-DURATION;VALUE=DURATION:PT30M");

        const reparsed = C.parseCalendar(ics, "sub", now);
        expect(reparsed.subscriptionUrl).toBe("https://example.com/team.ics");
        expect(reparsed.events[0].travelMinutes).toBe(30);
        expect(C.travelLabel(30)).toBe("30 min travel");
        expect(C.travelLabel(90)).toBe("1 hr 30 min travel");

        // Alert is 15 min before 30-min travel departure -> 13:15
        const t1310 = new Date(2026, 11, 10, 13, 10).getTime();
        const t1320 = new Date(2026, 11, 10, 13, 20).getTime();
        const due = C.alertsDue([reparsed], t1310, t1320);
        expect(due.length).toBe(1);
        expect(due[0].at).toBe(new Date(2026, 11, 10, 13, 15).getTime());
    });
});

describe("built-in US Holidays calendar", () => {
    test("computes accurate fixed, nth-weekday, last-weekday, and Gregorian Easter dates for 2026", () => {
        const hols = C.holidayEvents("2026-01-01", "2026-12-31");
        const byTitle = Object.fromEntries(hols.map((h: any) => [h.title, h.start.date]));
        expect(byTitle["New Year’s Day"]).toBe("2026-01-01");
        expect(byTitle["Martin Luther King Jr. Day"]).toBe("2026-01-19");
        expect(byTitle["Presidents’ Day"]).toBe("2026-02-16");
        expect(byTitle["Easter Sunday"]).toBe("2026-04-05");
        expect(byTitle["Memorial Day"]).toBe("2026-05-25");
        expect(byTitle["Independence Day"]).toBe("2026-07-04");
        expect(byTitle["Labor Day"]).toBe("2026-09-07");
        expect(byTitle["Thanksgiving Day"]).toBe("2026-11-26");
        expect(byTitle["Christmas Day"]).toBe("2026-12-25");
        expect(hols.every((h: any) => h.allDay && h.holiday && h.readOnly && C.isHoliday(h.key) && h.end.date === h.start.date && C.lastDay(h) === h.start.date)).toBe(true);
        const xmas = hols.find((h: any) => h.title === "Christmas Day");
        expect(C.whenText(xmas, false)).toBe("Dec 25, 2026");

        const decOnly = C.withHolidays([], "2026-12-01", "2026-12-31");
        expect(decOnly.map((h: any) => h.start.date)).toEqual(["2026-12-24", "2026-12-25", "2026-12-31"]);
    });
});

describe("Birthdays vCard calendar and system clipboard VEVENT paste", () => {
    test("parses vCard BDAY entries, computes annual ages/leap-year fallback, and parses RFC 5545 clipboard VEVENT", () => {
        const vcf = [
            "BEGIN:VCARD",
            "VERSION:3.0",
            "FN:Ada Lovelace",
            "BDAY:1990-12-10",
            "END:VCARD",
            "BEGIN:VCARD",
            "VERSION:4.0",
            "N:Turing;Alan;;;",
            "BDAY:--02-29",
            "END:VCARD",
        ].join("\r\n");
        const parsed = C.parseVcardBirthdays([vcf]);
        expect(parsed).toEqual([
            { name: "Ada Lovelace", month: 12, day: 10, birthYear: 1990 },
            { name: "Alan Turing", month: 2, day: 29, birthYear: 0 },
        ]);
        const evs = C.birthdayEvents(parsed, "2026-01-01", "2026-12-31");
        expect(evs.map((e: any) => [e.title, e.start.date, e.end.date, e.birthday, C.isBirthday(e.key)])).toEqual([
            ["Ada Lovelace’s 36th Birthday", "2026-12-10", "2026-12-10", true, true],
            ["Alan Turing’s Birthday", "2026-02-28", "2026-02-28", true, true],
        ]);
        expect(C.whenText(evs[0], false)).toBe("Dec 10, 2026");

        const cal = home();
        const exported = C.exportText(cal, "b");
        const pasted = C.parseClipboardEvent(exported, now);
        expect(pasted?.title).toBe("Standup");
        expect(C.parseClipboardEvent("plain non-calendar text", now)).toBeNull();
    });

    test("handles Apple X-APPLE-OMIT-YEAR, grouped vCard props, invalid dates, and unique CJK birthday keys", () => {
        const vcf = "\uFEFF" + [
            "BEGIN:VCARD",
            "VERSION:3.0",
            "item1.FN:Kim\\, Minji",
            "item1.BDAY;X-APPLE-OMIT-YEAR=1604:1604-05-14",
            "END:VCARD",
            "BEGIN:VCARD",
            "VERSION:3.0",
            "FN:김철수",
            "BDAY:1995-08-20",
            "END:VCARD",
            "BEGIN:VCARD",
            "VERSION:3.0",
            "FN:이영희",
            "BDAY:1995-08-20",
            "END:VCARD",
            "BEGIN:VCARD",
            "VERSION:3.0",
            "FN:Invalid Date",
            "BDAY:1995-04-31",
            "END:VCARD",
        ].join("\r\n");
        const parsed = C.parseVcardBirthdays([vcf]);
        expect(parsed).toEqual([
            { name: "Kim, Minji", month: 5, day: 14, birthYear: 0 },
            { name: "김철수", month: 8, day: 20, birthYear: 1995 },
            { name: "이영희", month: 8, day: 20, birthYear: 1995 },
        ]);
        const evs = C.birthdayEvents(parsed, "2026-01-01", "2026-12-31");
        expect(evs.length).toBe(3);
        expect(evs[0].title).toBe("Kim, Minji’s Birthday");
        expect(evs[1].key).not.toBe(evs[2].key);
        expect(evs[1].uid).not.toBe(evs[2].uid);
    });

    test("Calendar found() supports quoted phrases, -negation, and location:/attendee:/calendar:/is:allday/is:repeating", () => {
        const cal = C.freshCalendar("work", "Work", "#007aff", 0);
        cal.events.push(
            C.freshEvent(now, "2026-12-10", "09:00", 30, { title: "Design Review", location: "Room 4B", repeat: { kind: "weekly", every: 1, days: [], nth: null, until: "", count: 0 } }),
            C.freshEvent(now, "2026-12-11", "", 0, { title: "Design Offsite", allDay: true, location: "Seoul HQ" }),
            C.freshEvent(now, "2026-12-12", "14:00", 60, { title: "1:1 Sync", attendees: [{ name: "Alice", email: "alice@example.com" }] }),
        );
        expect(C.found([cal], '"design review" is:repeating', now).map((e: any) => e.title)).toEqual(["Design Review"]);
        expect(C.found([cal], "design -offsite", now).map((e: any) => e.title)).toEqual(["Design Review"]);
        expect(C.found([cal], "location:seoul is:allday", now).map((e: any) => e.title)).toEqual(["Design Offsite"]);
        expect(C.found([cal], "attendee:alice calendar:work", now).map((e: any) => e.title)).toEqual(["1:1 Sync"]);
    });
});

describe("RFC 5545 VTIMEZONE synthesis and in-place Calendar Reminder mutations", () => {
    test("synthesizes VTIMEZONE blocks (fixed-offset and DST) on export without duplication", () => {
        const seoul = C.synthesizeVtimezone("Asia/Seoul", 2026);
        expect(seoul).not.toBeNull();
        expect(seoul.parts.map((p: any) => p.name)).toEqual(["STANDARD"]);

        const ny = C.synthesizeVtimezone("America/New_York", 2026);
        expect(ny).not.toBeNull();
        expect(ny.parts.map((p: any) => p.name)).toEqual(["STANDARD", "DAYLIGHT"]);

        const cal = C.freshCalendar("work", "Work", "#007aff", 0);
        const ev = C.freshEvent(now, "2026-06-15", "10:00", 60, {
            title: "NYC Sync",
            zone: "America/New_York",
        });
        cal.events.push(ev);
        const ics = C.writeCalendar(cal);
        expect(ics).toContain("BEGIN:VTIMEZONE");
        expect(ics).toContain("TZID:America/New_York");
        expect(ics).toContain("BEGIN:STANDARD");
        expect(ics).toContain("BEGIN:DAYLIGHT");
        expect(ics).toContain("TZOFFSETFROM:-0500");
        expect(ics).toContain("TZOFFSETTO:-0400");
        // Round-tripping does not duplicate VTIMEZONE.
        const reparsed = C.parseCalendar(ics, "work", now);
        const ics2 = C.writeCalendar(reparsed);
        expect((ics2.match(/BEGIN:VTIMEZONE/g) ?? []).length).toBe(1);
    });

    test("creates, reschedules (moves), updates, and deletes scheduled reminders in place", () => {
        const created = C.reminderCreated("", "reminders", "Buy milk", "2026-12-10", "09:30", now);
        expect(created.key).toBe(`@reminders/reminders/${created.uid}`);
        let lists = C.readReminders([{ id: "reminders", text: created.text, stamp: now }]);
        let shown = C.shownReminders(lists, "2026-12-01", "2026-12-31", true);
        expect(shown.length).toBe(1);
        expect(shown[0].title).toBe("Buy milk");
        expect(shown[0].start).toEqual({ date: "2026-12-10", time: "09:30" });

        const movedText = C.reminderMoved(created.text, "reminders", created.uid, 2, 90, now + 1000);
        lists = C.readReminders([{ id: "reminders", text: movedText, stamp: now + 1000 }]);
        shown = C.shownReminders(lists, "2026-12-01", "2026-12-31", true);
        expect(shown[0].start).toEqual({ date: "2026-12-12", time: "11:00" });

        const updatedText = C.reminderUpdated(movedText, "reminders", created.uid, {
            title: "Buy oat milk", date: "2026-12-13", time: "", notes: "Organic",
        }, now + 2000);
        lists = C.readReminders([{ id: "reminders", text: updatedText, stamp: now + 2000 }]);
        shown = C.shownReminders(lists, "2026-12-01", "2026-12-31", true);
        expect(shown[0].title).toBe("Buy oat milk");
        expect(shown[0].allDay).toBe(true);
        expect(shown[0].start).toEqual({ date: "2026-12-13", time: "" });

        const deletedText = C.reminderDeleted(updatedText, "reminders", created.uid, now + 3000);
        lists = C.readReminders([{ id: "reminders", text: deletedText, stamp: now + 3000 }]);
        expect(C.shownReminders(lists, "2026-12-01", "2026-12-31", true)).toEqual([]);
    });

    test("weekDays respects 5-day work week and stepped honors scrollBy (day / week / weekToday)", () => {
        // 2026-12-10 is Thursday; full Sunday-start week is Dec 6..12; 5-day work week is Mon Dec 7..Fri Dec 11.
        expect(C.weekDays("2026-12-10", 0, 7)).toEqual([
            "2026-12-06", "2026-12-07", "2026-12-08", "2026-12-09", "2026-12-10", "2026-12-11", "2026-12-12",
        ]);
        expect(C.weekDays("2026-12-10", 0, 5)).toEqual([
            "2026-12-07", "2026-12-08", "2026-12-09", "2026-12-10", "2026-12-11",
        ]);
        expect(C.stepped("week", "2026-12-10", 1, "day", "2026-12-12")).toBe("2026-12-11");
        expect(C.stepped("week", "2026-12-10", 1, "week", "2026-12-12")).toBe("2026-12-17");
        expect(C.stepped("week", "2026-12-10", 1, "weekToday", "2026-12-12")).toBe("2026-12-12");
        expect(C.stepped("week", "2026-12-18", -1, "weekToday", "2026-12-12")).toBe("2026-12-12");
        expect(C.stepped("week", "2026-12-12", 1, "weekToday", "2026-12-12")).toBe("2026-12-19");
    });

    test("alternateDayLabel formats Chinese, Hebrew, Islamic, and Korean calendar dates", () => {
        for (const kind of ["chinese", "hebrew", "islamic", "korean"]) {
            const label = C.alternateDayLabel("2026-12-23", kind);
            expect(label.length).toBeGreaterThan(0);
            expect(label).not.toBe("2026-12-23");
        }
        expect(C.alternateDayLabel("2026-12-23", "")).toBe("");
    });

    test("lists pending ORGANIZER/NEEDS-ACTION invitations and persists Accept/Maybe/Decline PARTSTAT", () => {
        const inviteIcs = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "X-WR-CALNAME:Work",
            "BEGIN:VEVENT",
            "UID:inv-1",
            "SUMMARY:Design Review",
            "DTSTART:20261215T140000",
            "DTEND:20261215T150000",
            "ORGANIZER;CN=Alice Chen:mailto:alice@example.com",
            "ATTENDEE;CN=Justin;PARTSTAT=NEEDS-ACTION:mailto:justin@example.com",
            "END:VEVENT",
            "END:VCALENDAR",
        ].join("\r\n");
        const cal = C.parseCalendar(inviteIcs, "work", now);
        const pending = C.pendingInvitations([cal]);
        expect(pending.length).toBe(1);
        expect(pending[0].title).toBe("Design Review");
        expect(pending[0].organizer).toBe("Alice Chen");

        expect(C.respondInvitation(cal.events[0], "ACCEPTED")).toBe(true);
        expect(C.pendingInvitations([cal])).toEqual([]);

        const written = C.writeCalendar(cal);
        expect(written).toContain("ORGANIZER;CN=Alice Chen:mailto:alice@example.com");
        expect(written).toContain("PARTSTAT=ACCEPTED");
        const reparsed = C.parseCalendar(written, "work", now);
        expect(C.pendingInvitations([reparsed])).toEqual([]);
    });

    test("handles 0MO nth-weekday RRULE, malformed time strings, and prototype-named event UIDs safely", () => {
        const rule = C.readRule("FREQ=MONTHLY;BYDAY=0MO");
        expect(rule?.odd).toBe(true);
        expect(rule?.nth).toBeNull();
        expect(C.minutes("bad")).toBe(0);
        const cal = C.freshCalendar("work", "Work", C.blue, 0);
        const base = C.freshEvent(now, "2026-12-10", "10:00", 60, { uid: "constructor", repeat: C.repeatRule("daily") });
        const override = C.freshEvent(now, "2026-12-11", "11:00", 60, { uid: "constructor", recurrence: { date: "2026-12-11", time: "10:00" } });
        cal.events.push(base, override);
        expect(() => C.shown([cal], "2026-12-10", "2026-12-12")).not.toThrow();
        expect(() => C.alertsDue([cal], now, now + 86400000)).not.toThrow();
        expect(C.addDays("2026-12-10", NaN)).toBe("2026-12-10");
        expect(C.addDays("2026-12-10", 1e12)).toBe("2026-12-10");
        expect(C.timeText(NaN as any, false)).toBe("");
        expect(C.alertText(Infinity)).toBe("");
        const huge = C.parseQuickEvent("Meeting in 999999999999 days", "2026-12-10");
        expect(huge.day).toBe("2026-12-10");
        expect(C.parseQuickEvent("Meeting on 2026-99-99", "2026-12-10").day).toBe("2026-12-10");
        expect(C.parseQuickEvent("Meeting on 2026-02-30", "2026-12-10").day).toBe("2026-12-10");
        expect(C.parseQuickEvent("Meeting on 2026-02-29", "2026-12-10").day).toBe("2026-12-10");
        expect(C.parseQuickEvent("Meeting on 2028-02-29", "2026-12-10").day).toBe("2028-02-29");
        expect(C.parseQuickEvent("Meeting at 0pm", "2026-12-10").time).toBe("");
        expect(Ical.readDate("20260230")).toBeNull();
        expect(Ical.readDate("20260229T100000Z")).toBeNull();
        expect(Ical.readDate("20280229T100000Z")).toEqual({ date: "2028-02-29", time: "10:00", utc: true });
        expect(C.parseQuickEvent("Midnight deploy tomorrow at midnight", new Date(2026, 11, 24, 10, 0))).toEqual({
            title: "Midnight deploy", day: "2026-12-25", time: "00:00", duration: 60, allDay: false, location: "",
        });
        expect(C.parseQuickEvent("Call Mom in 2 hours", new Date(2026, 11, 24, 10, 0))).toEqual({
            title: "Call Mom", day: "2026-12-24", time: "12:00", duration: 60, allDay: false, location: "",
        });
        expect(C.parseQuickEvent("Check oven in 30 mins", new Date(2026, 11, 24, 23, 45))).toEqual({
            title: "Check oven", day: "2026-12-25", time: "00:15", duration: 60, allDay: false, location: "",
        });
        // UTF-8 BOM-prefixed .ics imports cleanly and fold() strips stray newlines
        const bomIcs = "\uFEFFBEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:bom-1\r\nSUMMARY:BOM Event\r\nDTSTART:20261224T100000\r\nDTEND:20261224T110000\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n";
        expect(C.parseCalendar(bomIcs, "bom", now).events.map((e: any) => e.title)).toEqual(["BOM Event"]);
        expect(Ical.fold("SUMMARY:Line1\nLine2")).toBe("SUMMARY:Line1 Line2");
    });

    test("round-trips X-WR-CALDESC and X-AMBROSIA-IGNORE-ALERTS and suppresses alerts when ignoreAlerts is true", () => {
        const muted = C.freshCalendar("muted", "Muted", C.blue, 0);
        muted.description = "Team schedule,\nno pings";
        muted.ignoreAlerts = true;
        const ev1 = C.freshEvent(now, "2026-12-10", "14:00", 60);
        ev1.title = "Quiet Standup";
        C.setAlert(ev1, -15);
        C.insert(muted, ev1);

        const active = C.freshCalendar("active", "Active", C.blue, 1);
        const ev2 = C.freshEvent(now, "2026-12-10", "14:00", 60);
        ev2.title = "Loud Standup";
        C.setAlert(ev2, -15);
        C.insert(active, ev2);

        const ics = C.writeCalendar(muted);
        expect(ics).toContain("X-WR-CALDESC:Team schedule\\,\\nno pings");
        expect(ics).toContain("X-AMBROSIA-IGNORE-ALERTS:TRUE");

        const reparsed = C.parseCalendar(ics, "muted", now);
        expect(reparsed.description).toBe("Team schedule,\nno pings");
        expect(reparsed.ignoreAlerts).toBe(true);

        const t1340 = new Date(2026, 11, 10, 13, 40).getTime();
        const t1350 = new Date(2026, 11, 10, 13, 50).getTime();
        expect(C.alertsDue([reparsed], t1340, t1350)).toEqual([]);
        expect(C.nextAlert([reparsed], t1340)).toBe(0);
        expect(C.alertsDue([reparsed, active], t1340, t1350).map((a: any) => a.title)).toEqual(["Loud Standup"]);
    });

    test("birthdayEvents applies default birthdayAlert offset and clears it when ignored", () => {
        const bdays = [{ name: "Ada Lovelace", month: 12, day: 10, birthYear: 1990 }];
        const withAlert = C.birthdayEvents(bdays, "2026-12-01", "2026-12-31", 540);
        expect(withAlert.length).toBe(1);
        expect(withAlert[0].alert).toBe(540);
        const ignored = C.birthdayEvents(bdays, "2026-12-01", "2026-12-31", null);
        expect(ignored.length).toBe(1);
        expect(ignored[0].alert).toBeNull();
    });
});

describe("ICS import merge (Round TO: RECURRENCE-ID pairing, idempotent re-import, VTIMEZONE/VTODO preservation)", () => {
    test("keeps repeating series and RECURRENCE-ID override on one UID, deduplicates re-imports, and preserves VTIMEZONE + VTODO", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "BEGIN:VTIMEZONE",
            "TZID:Custom/AmbrosiaZone",
            "BEGIN:STANDARD",
            "DTSTART:19700101T000000",
            "TZOFFSETFROM:+0900",
            "TZOFFSETTO:+0900",
            "END:STANDARD",
            "END:VTIMEZONE",
            "BEGIN:VTODO",
            "UID:todo-1",
            "SUMMARY:Bring slides",
            "END:VTODO",
            "BEGIN:VEVENT",
            "UID:series-1",
            "SUMMARY:Weekly Sync",
            "DTSTART;TZID=Custom/AmbrosiaZone:20261207T100000",
            "DTEND;TZID=Custom/AmbrosiaZone:20261207T110000",
            "RRULE:FREQ=WEEKLY;COUNT=3",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "UID:series-1",
            "RECURRENCE-ID;TZID=Custom/AmbrosiaZone:20261214T100000",
            "SUMMARY:Weekly Sync (Moved)",
            "DTSTART;TZID=Custom/AmbrosiaZone:20261215T140000",
            "DTEND;TZID=Custom/AmbrosiaZone:20261215T150000",
            "END:VEVENT",
            "END:VCALENDAR",
        ].join("\r\n");

        const target = C.freshCalendar("work", "Work", C.blue, 0);
        const parsed = C.parseCalendar(ics, "invite.ics", now);
        const first = C.mergeImportedCalendar(target, parsed);
        expect(first.added).toBe(2);
        expect(first.updated).toBe(0);
        expect(first.othersAdded).toBe(2);
        expect(target.events.length).toBe(2);
        // Master and detached RECURRENCE-ID copy MUST share the exact same UID
        expect(target.events[0].uid).toBe("series-1");
        expect(target.events[1].uid).toBe("series-1");
        expect(target.events[1].recurrence?.date).toBe("2026-12-14");
        // Verify original 2026-12-14 occurrence is suppressed by the detached copy
        const nextAfterDec07 = C.occurrenceBeside(target, target.events[0], "2026-12-07", 1);
        expect(nextAfterDec07).toBe("2026-12-21");
        // Custom VTIMEZONE and VTODO survive round-trip write
        const out1 = C.writeCalendar(target);
        expect(out1).toContain("TZID:Custom/AmbrosiaZone");
        expect(out1).toContain("BEGIN:VTODO");
        expect(out1).toContain("SUMMARY:Bring slides");

        // Re-importing the exact same .ics with no newer SEQUENCE/LAST-MODIFIED does NOT overwrite user edits!
        target.events[1].title = "User Edited Title";
        C.touch(target.events[1], now + 5000);
        const reimportOld = C.parseCalendar(ics, "invite.ics", now + 9000);
        const skippedRes = C.mergeImportedCalendar(target, reimportOld);
        expect(skippedRes.added).toBe(0);
        expect(skippedRes.updated).toBe(0);
        expect(skippedRes.skipped).toBe(2);
        expect(target.events.length).toBe(2);
        expect(target.events[1].title).toBe("User Edited Title");

        // Importing a revision with higher SEQUENCE:2 updates in place even over local edit
        const icsSeq2 = ics
            .replace("SUMMARY:Weekly Sync (Moved)", "SEQUENCE:2\r\nSUMMARY:Weekly Sync (Moved v2)");
        const parsedSeq2 = C.parseCalendar(icsSeq2, "invite.ics", now + 1000);
        const second = C.mergeImportedCalendar(target, parsedSeq2);
        expect(second.added).toBe(0);
        expect(second.updated).toBe(1);
        expect(second.skipped).toBe(1);
        expect(second.othersAdded).toBe(0);
        expect(second.othersUpdated).toBe(2);
        expect(target.events.length).toBe(2);
        expect(target.events[1].title).toBe("Weekly Sync (Moved v2)");
        // Importing a stale SEQUENCE:1 with a newer LAST-MODIFIED does NOT downgrade SEQUENCE:2
        const icsStaleSeq1 = ics
            .replace("SUMMARY:Weekly Sync (Moved)", "SEQUENCE:1\r\nLAST-MODIFIED:20990101T000000Z\r\nSUMMARY:Stale Downgrade");
        const staleRes = C.mergeImportedCalendar(target, C.parseCalendar(icsStaleSeq1, "invite.ics", now + 20000));
        expect(staleRes.updated).toBe(0);
        expect(target.events[1].title).toBe("Weekly Sync (Moved v2)");
        const out2 = C.writeCalendar(target);
        expect((out2.match(/TZID:Custom\/AmbrosiaZone/g) ?? []).length).toBe(1);
        expect((out2.match(/BEGIN:VTODO/g) ?? []).length).toBe(1);
    });
});

describe("calendarApplyDiff surgical undo (Round WW)", () => {
    test("restores extra props, non-VTIMEZONE others, and deleted first event position while preserving external events; no-op never returns ok", () => {
        const seedIcs = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//Ambrosia//Calendar//EN",
            "X-WR-CALNAME:Work",
            "X-CUSTOM-CAL:v1",
            "BEGIN:VJOURNAL",
            "SUMMARY:CalNote",
            "END:VJOURNAL",
            "END:VCALENDAR",
        ].join("\r\n");
        const c0 = C.parseCalendar(seedIcs, "work", now);
        c0.events.push(
            C.freshEvent(now, "2026-12-10", "09:00", 60, { uid: "e1", title: "First" }),
            C.freshEvent(now, "2026-12-10", "11:00", 60, { uid: "e2", title: "Second" }),
        );
        const beforeText = C.writeCalendar(c0);

        // Action: delete first event + remove extra & VJOURNAL
        const c1 = C.parseCalendar(beforeText, "work", now);
        c1.events = c1.events.slice(1);
        c1.extra = [];
        c1.others = c1.others.filter((p: any) => p.name !== "VJOURNAL");
        const afterText = C.writeCalendar(c1);

        // External adds e3
        const cCur = C.parseCalendar(afterText, "work", now);
        cCur.events.push(C.freshEvent(now, "2026-12-11", "14:00", 60, { uid: "e3", title: "External" }));
        const curText = C.writeCalendar(cCur);

        const res = C.calendarApplyDiff(curText, "work", beforeText, afterText, now);
        expect(res.status).toBe("ok");
        const undone = C.parseCalendar(res.text, "work", now);
        expect(undone.events.map((e: any) => e.uid)).toEqual(["e1", "e2", "e3"]);
        expect(undone.extra.some((p: any) => p.name === "X-CUSTOM-CAL" && p.value === "v1")).toBe(true);
        expect(undone.others.some((p: any) => p.name === "VJOURNAL")).toBe(true);

        // No-op diff MUST NOT return "ok"
        expect(C.calendarApplyDiff(curText, "work", afterText, afterText, now).status).not.toBe("ok");
    });

    test("Round WX: reminderFingerprint covers url, section, early, rule, status, and extra/params without wiping external edits", () => {
        const created = C.reminderCreated("", "work", "Pay invoice", "2026-12-10", "09:00", now);
        const uid = created.uid;
        const beforeSnap = C.reminderSnapshot(created.text, "work", uid, now);
        // Complete reminder in Calendar
        const completedText = C.reminderTicked(created.text, "work", uid, now + 1000);
        const afterSnap = C.reminderSnapshot(completedText, "work", uid, now + 1000);

        // External edits in Reminders app: url, section, early, rule, extra with params on completed reminder
        const mutations = [
            (t: string) => t.replace("END:VTODO", "URL:https://example.com/inv\r\nEND:VTODO"),
            (t: string) => t.replace("END:VTODO", "X-AMBROSIA-SECTION:sec-1\r\nEND:VTODO"),
            (t: string) => t.replace("END:VTODO", "BEGIN:VALARM\r\nACTION:DISPLAY\r\nDESCRIPTION:Pay\r\nTRIGGER:-PT15M\r\nEND:VALARM\r\nEND:VTODO"),
            (t: string) => t.replace("END:VTODO", "RRULE:FREQ=WEEKLY;BYDAY=MO,WE\r\nEND:VTODO"),
            (t: string) => t.replace("END:VTODO", "X-CUSTOM;LANG=en:hello\r\nEND:VTODO"),
        ];
        for (const mutate of mutations) {
            const mutated = mutate(completedText);
            const res = C.reminderApplySnapshot(mutated, "work", uid, afterSnap, beforeSnap, now + 2000);
            expect(res.status).toBe("conflict");
        }
        // External STATUS change (NEEDS-ACTION -> IN-PROCESS) on an active moved reminder -> MUST conflict!
        const movedText = C.reminderMoved(created.text, "work", uid, 1, 0, now + 1000);
        const movedSnap = C.reminderSnapshot(movedText, "work", uid, now + 1000);
        const statusMutated = movedText.replace("STATUS:NEEDS-ACTION", "STATUS:IN-PROCESS");
        expect(C.reminderApplySnapshot(statusMutated, "work", uid, movedSnap, beforeSnap, now + 2000).status).toBe("conflict");

        // Unrelated reminder added externally -> Undo succeeds cleanly AND preserves extra/params on our reminder!
        const withExtra = created.text.replace("END:VTODO", "X-CUSTOM;LANG=en:keep\r\nEND:VTODO");
        const snapBeforeExtra = C.reminderSnapshot(withExtra, "work", uid, now);
        const movedExtra = C.reminderMoved(withExtra, "work", uid, 1, 0, now + 500);
        const snapAfterExtra = C.reminderSnapshot(movedExtra, "work", uid, now + 500);
        const withSibling = C.reminderCreated(movedExtra, "work", "Sibling", "2026-12-12", "", now + 600).text;
        const okRes = C.reminderApplySnapshot(withSibling, "work", uid, snapAfterExtra, snapBeforeExtra, now + 700);
        expect(okRes.status).toBe("ok");
        expect(okRes.text).toContain("X-CUSTOM;LANG=en:keep");
        expect(okRes.text).toContain("SUMMARY:Sibling");
    });

    test("Round AGA: holidayEvents & birthdayEvents carry last=start.date so MonthView weekLayout draws full span=1 bars (never 0-width slivers) + Korean date/time formatting", () => {
        const hols = C.holidayEvents("2026-12-01", "2027-01-05");
        expect(hols.length).toBeGreaterThanOrEqual(4);
        for (const h of hols) {
            expect(h.last).toBe(h.start.date);
        }
        const weekDec20 = ["2026-12-20", "2026-12-21", "2026-12-22", "2026-12-23", "2026-12-24", "2026-12-25", "2026-12-26"];
        const laid = C.weekLayout(weekDec20, hols, 3);
        expect(laid.items.length).toBe(2);
        for (const item of laid.items) {
            expect(item.bar).toBe(true);
            expect(item.span).toBe(1);
            expect(item.head).toBe(true);
            expect(item.tail).toBe(true);
        }
        // Birthdays also set last === start.date
        const bdays = C.birthdayEvents([{ name: "Ada", month: 12, day: 24, birthYear: 1990 }], "2026-12-01", "2026-12-31", null);
        expect(bdays[0].last).toBe("2026-12-24");

        // Defensive weekLayout: even if an external event omits `last`, span is clamped >= 1 (never 0 or negative)
        const noLast = [{ key: "x", title: "NoLast", allDay: true, start: { date: "2026-12-24", time: "" }, end: { date: "2026-12-24", time: "" } }];
        const laidDef = C.weekLayout(weekDec20, noLast, 3);
        expect(laidDef.items.length).toBe(1);
        expect(laidDef.items[0].span).toBe(1);

        // Korean month title & 12-hour time formatting
        const koLoc = { name: "ko_KR", monthName: (i: number) => `${i + 1}월` };
        expect(C.title("month", "2026-12-31", koLoc)).toEqual({ bold: "2026년 12월", light: "" });
        expect(C.title("day", "2026-12-31", koLoc)).toEqual({ bold: "2026년 12월 31일", light: "" });
        expect(C.shortTime("09:00", false, koLoc)).toBe("오전 9시");
        expect(C.shortTime("13:30", false, koLoc)).toBe("오후 1:30");
        expect(C.hourLabel(12, false, koLoc)).toEqual({ text: "정오", half: "" });
    });
});
