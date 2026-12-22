import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { parseTodayEvents, parseDueReminders, formatClock12 } from "../../shell/nc_calendar.mjs";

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
});
