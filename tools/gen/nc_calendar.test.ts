import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { parseTodayEvents, parseDueReminders, formatClock12, completeTodoInIcs, parseHiddenCalendars } from "../../shell/nc_calendar.mjs";

describe("Notification Center Calendar & Reminders widgets", () => {
    test("extracts today's one-off and repeating events in chronological order", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "X-APPLE-CALENDAR-COLOR:#ff3b30",
            "BEGIN:VEVENT",
            "SUMMARY:Design Review",
            "DTSTART;TZID=Asia/Seoul:20261222T143000",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Daily Standup",
            "DTSTART:20261201T093000",
            "RRULE:FREQ=DAILY",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Company Holiday",
            "DTSTART;VALUE=DATE:20261222",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Skipped Meeting",
            "DTSTART:20261201T110000",
            "RRULE:FREQ=DAILY",
            "EXDATE:20261222T110000",
            "END:VEVENT",
            "END:VCALENDAR",
        ].join("\r\n");

        const events = parseTodayEvents([ics], "2026-12-22");
        expect(events).toEqual([
            { title: "Company Holiday", time: "", timeLabel: "All day", allDay: true, color: "#ff3b30" },
            { title: "Daily Standup", time: "09:30", timeLabel: "9:30 AM", allDay: false, color: "#ff3b30" },
            { title: "Design Review", time: "14:30", timeLabel: "2:30 PM", allDay: false, color: "#ff3b30" },
        ]);
        expect(formatClock12("00:05")).toBe("12:05 AM");
        expect(formatClock12("12:00")).toBe("12:00 PM");
        const events24 = parseTodayEvents([ics], "2026-12-22", true);
        expect(events24[2].timeLabel).toBe("14:30");
    });

    test("extracts incomplete due-today and overdue reminders", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "X-APPLE-CALENDAR-COLOR:#007aff",
            "BEGIN:VTODO",
            "SUMMARY:Ship release",
            "DUE:20261222T170000",
            "END:VTODO",
            "BEGIN:VTODO",
            "SUMMARY:Pay invoice",
            "DUE;VALUE=DATE:20261220",
            "END:VTODO",
            "BEGIN:VTODO",
            "SUMMARY:Already done",
            "DUE;VALUE=DATE:20261222",
            "STATUS:COMPLETED",
            "END:VTODO",
            "BEGIN:VTODO",
            "SUMMARY:Next week",
            "DUE;VALUE=DATE:20261229",
            "END:VTODO",
            "END:VCALENDAR",
        ].join("\r\n");

        const rems = parseDueReminders([ics], "2026-12-22");
        expect(rems).toEqual([
            { title: "Pay invoice", dueDate: "2026-12-20", overdue: true, timeLabel: "Overdue", color: "#007aff" },
            { title: "Ship release", dueDate: "2026-12-22", overdue: false, timeLabel: "5:00 PM", color: "#007aff" },
        ]);
    });

    test("captures UID/file metadata and marks a VTODO completed in-place", () => {
        const ics = [
            "X-AMBROSIA-FILE:/tmp/list.ics",
            "BEGIN:VCALENDAR",
            "BEGIN:VTODO",
            "UID:todo-42",
            "SUMMARY:Call Alice",
            "DUE:20261222T153000",
            "END:VTODO",
            "BEGIN:VTODO",
            "UID:todo-99",
            "SUMMARY:Keep open",
            "DUE:20261222T180000",
            "END:VTODO",
            "END:VCALENDAR",
        ].join("\r\n");

        const due = parseDueReminders([ics], "2026-12-22", true);
        expect(due[0].uid).toBe("todo-42");
        expect(due[0].file).toBe("/tmp/list.ics");
        expect(due[0].timeLabel).toBe("15:30");

        const updated = completeTodoInIcs(ics, "todo-42", "20261222T063000Z");
        const remaining = parseDueReminders([updated], "2026-12-22", true);
        expect(remaining.length).toBe(1);
        expect(remaining[0].uid).toBe("todo-99");
    });

    test("supports RFC 5545 WEEKLY BYDAY, RRULE COUNT limits, and multi-day DTEND spans", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "SUMMARY:Weekday Standup",
            "DTSTART:20261221T100000", // Mon Dec 21
            "RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:3-Day Sprint",
            "DTSTART:20261221T110000",
            "RRULE:FREQ=DAILY;COUNT=3", // Dec 21, 22, 23 only
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Winter Conference",
            "DTSTART;VALUE=DATE:20261220",
            "DTEND;VALUE=DATE:20261224", // Dec 20, 21, 22, 23 (exclusive end)
            "END:VEVENT",
            "END:VCALENDAR",
        ].join("\r\n");

        // Wed Dec 23: all 3 events occur
        expect(parseTodayEvents([ics], "2026-12-23").map((e: any) => e.title)).toEqual([
            "Winter Conference",
            "Weekday Standup",
            "3-Day Sprint",
        ]);
        // Thu Dec 24: only Weekday Standup (Sprint ended after COUNT=3, Conference DTEND is exclusive)
        expect(parseTodayEvents([ics], "2026-12-24").map((e: any) => e.title)).toEqual([
            "Weekday Standup",
        ]);
        // Sat Dec 26: none (BYDAY is weekdays only)
        expect(parseTodayEvents([ics], "2026-12-26")).toEqual([]);
    });

    test("supports MONTHLY BYDAY/BYMONTHDAY=-1 and YEARLY BYMONTH+BYDAY recurrences", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "SUMMARY:Month-End Close",
            "DTSTART;VALUE=DATE:20260131",
            "RRULE:FREQ=MONTHLY;BYMONTHDAY=-1",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Last Friday Demo",
            "DTSTART:20260130T160000",
            "RRULE:FREQ=MONTHLY;BYDAY=-1FR",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "SUMMARY:Thanksgiving",
            "DTSTART;VALUE=DATE:20251127",
            "RRULE:FREQ=YEARLY;BYMONTH=11;BYDAY=4TH",
            "END:VEVENT",
            "END:VCALENDAR",
        ].join("\r\n");

        // Feb 28, 2026 (last day of Feb)
        expect(parseTodayEvents([ics], "2026-02-28").map((e: any) => e.title)).toEqual(["Month-End Close"]);
        // Feb 27, 2026 (last Friday of Feb 2026)
        expect(parseTodayEvents([ics], "2026-02-27").map((e: any) => e.title)).toEqual(["Last Friday Demo"]);
        // Nov 26, 2026 (4th Thursday of Nov 2026)
        expect(parseTodayEvents([ics], "2026-11-26").map((e: any) => e.title)).toEqual(["Thanksgiving"]);
        // Nov 19, 2026 (3rd Thursday) -> not Thanksgiving
        expect(parseTodayEvents([ics], "2026-11-19")).toEqual([]);
    });

    test("ignores nested VALARM SUMMARY/UID, unescapes \\\\n in one pass, and updates PERCENT-COMPLETE on completion", () => {
        const ics = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "SUMMARY:Path C:\\\\notes\\, draft",
            "DTSTART:20261224T100000",
            "BEGIN:VALARM",
            "ACTION:EMAIL",
            "SUMMARY:Alarm should not overwrite event title",
            "END:VALARM",
            "END:VEVENT",
            "BEGIN:VTODO",
            "UID;VALUE=TEXT:rem-7",
            "SUMMARY:Ship\\\\nFix",
            "DUE:20261224T110000",
            "PERCENT-COMPLETE:25",
            "BEGIN:VALARM",
            "ACTION:DISPLAY",
            "SUMMARY:Alarm text",
            "END:VALARM",
            "END:VTODO",
            "END:VCALENDAR",
        ].join("\r\n");

        const ev = parseTodayEvents([ics], "2026-12-24", true);
        expect(ev.length).toBe(1);
        expect(ev[0].title).toBe("Path C:\\notes, draft");

        const rems = parseDueReminders([ics], "2026-12-24", true);
        expect(rems.length).toBe(1);
        expect(rems[0].title).toBe("Ship\\nFix");
        expect(rems[0].uid).toBe("rem-7");

        const done = completeTodoInIcs(ics, "rem-7", "20261224T020000Z");
        expect(done).toContain("STATUS:COMPLETED");
        expect(done).toContain("PERCENT-COMPLETE:100");
        expect(parseDueReminders([done], "2026-12-24", true)).toEqual([]);
        expect(parseTodayEvents(null as any, "2026-12-24")).toEqual([]);
        expect(parseDueReminders(0 as any, "2026-12-24")).toEqual([]);
    });

    test("handles case-insensitive RFC 5545 BEGIN/END markers and inserts PERCENT-COMPLETE:100 when absent", () => {
        const ics = [
            "begin:vcalendar",
            "x-apple-calendar-color:#34c759",
            "begin:vevent",
            "summary:Lowercase Event",
            "dtstart:20261224T090000",
            "begin:valarm",
            "summary:Ignored Alarm",
            "end:valarm",
            "end:vevent",
            "begin:vtodo",
            "uid:lower-todo-1",
            "summary:Lowercase Task",
            "due:20261224T100000",
            "end:vtodo",
            "end:vcalendar",
        ].join("\r\n");

        const ev = parseTodayEvents([ics], "2026-12-24", true);
        expect(ev).toEqual([{ title: "Lowercase Event", time: "09:00", timeLabel: "09:00", allDay: false, color: "#34c759" }]);
        const rems = parseDueReminders([ics], "2026-12-24", true);
        expect(rems.length).toBe(1);
        expect(rems[0].uid).toBe("lower-todo-1");

        const done = completeTodoInIcs(ics, "lower-todo-1", "20261224T030000Z");
        expect(done).toContain("STATUS:COMPLETED");
        expect(done).toContain("COMPLETED:20261224T030000Z");
        expect(done).toContain("PERCENT-COMPLETE:100");
        expect(parseDueReminders([done], "2026-12-24", true)).toEqual([]);
    });

    test("parses calendar.conf hidden calendars and excludes them from Notification Center events", () => {
        const conf = "[calendar]\nweekNumbers=true\nhidden=work/team-noisy\n[other]\nhidden=home\n";
        const hidden = parseHiddenCalendars(conf);
        expect(hidden).toEqual(["work", "team-noisy"]);
        expect(parseHiddenCalendars("")).toEqual([]);

        const homeIcs = "X-AMBROSIA-CALID:home\nBEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY:Dinner\nDTSTART:20261224T190000\nEND:VEVENT\nEND:VCALENDAR";
        const workIcs = "X-AMBROSIA-CALID:work\nBEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY:Hidden Standup\nDTSTART:20261224T090000\nEND:VEVENT\nEND:VCALENDAR";
        const shown = parseTodayEvents([homeIcs, workIcs], "2026-12-24", true, hidden);
        expect(shown.map((e: any) => e.title)).toEqual(["Dinner"]);
    });
});
