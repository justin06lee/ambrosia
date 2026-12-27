pragma Singleton
import QtQuick
import QtCore

// What Calendar's Settings window and its calendar list set, kept in
// ~/.config/ambrosia/calendar.conf and read live: the weekday a week
// starts on, the hour a day is shown from, how long a new event is, the
// calendar a new event goes to, the alert a new event has, the
// calendars not shown, whether weeks are numbered, whether a year shades
// its busy days, and whether reminders that are done still show.
QtObject {
    // 0 Sunday to 6 Saturday; -1: as this place has it.
    property alias weekStart: saved.weekStart
    // The hour (0 to 23) a day's hours are first shown from.
    property alias dayStart: saved.dayStart
    // A new event's length, in minutes.
    property alias duration: saved.duration
    // A calendar's file name; none: the first shown.
    property alias defaultCalendar: saved.defaultCalendar
    // A new event's alert, in minutes from its start ("": none): for one
    // with times, and for one of whole days (from its day's midnight).
    property alias alert: saved.alert
    property alias dayAlert: saved.dayAlert
    function alertFor(allDay) {
        const said = allDay ? saved.dayAlert : saved.alert;
        return said === "" || isNaN(Number(said)) ? null : Number(said);
    }
    // Each week's number beside it (by month and by week).
    property alias weekNumbers: saved.weekNumbers
    // By year, a day with events is shaded.
    property alias yearEvents: saved.yearEvents
    // Reminders that are done show too, ticked.
    property alias doneReminders: saved.doneReminders
    // Additional macOS 26 Calendar Settings preferences.
    property alias daysPerWeek: saved.daysPerWeek
    property alias scrollBy: saved.scrollBy
    property alias dayEnd: saved.dayEnd
    property alias hoursShown: saved.hoursShown
    property alias showBirthdays: saved.showBirthdays
    property alias showHolidays: saved.showHolidays
    property alias alternateCalendar: saved.alternateCalendar
    property alias alternateCalendarKind: saved.alternateCalendarKind
    property alias birthdayAlert: saved.birthdayAlert
    property alias birthdaysIgnoreAlerts: saved.birthdaysIgnoreAlerts
    property alias timeToLeave: saved.timeToLeave
    property alias showSharedMessages: saved.showSharedMessages
    property alias showInvitationMessages: saved.showInvitationMessages
    property alias timeZoneSupport: saved.timeZoneSupport
    property alias timeZone: saved.timeZone
    property alias timeZoneCity: saved.timeZoneCity
    property alias showInviteeDeclines: saved.showInviteeDeclines
    property alias openInSeparateWindows: saved.openInSeparateWindows
    property alias askBeforeSending: saved.askBeforeSending
    property alias localOnlyAlerts: saved.localOnlyAlerts
    property alias recognizeEventDetails: saved.recognizeEventDetails
    property alias refreshInterval: saved.refreshInterval
    // Recent locations and attendees recorded when editing events; cleared from Settings ▸ Advanced.
    readonly property var recentLocations: {
        try {
            const parsed = JSON.parse(saved.recentLocations || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    readonly property var recentAttendees: {
        try {
            const parsed = JSON.parse(saved.recentAttendees || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    readonly property bool hasRecents: recentLocations.length > 0 || recentAttendees.length > 0
    function noteLocation(value) {
        const clean = String(value || "").trim();
        if (clean === "")
            return;
        const lower = clean.toLowerCase();
        const next = [clean].concat(recentLocations.filter(item => String(item).toLowerCase() !== lower)).slice(0, 30);
        saved.recentLocations = JSON.stringify(next);
    }
    function noteAttendee(value) {
        const clean = String(value || "").trim();
        if (clean === "")
            return;
        const lower = clean.toLowerCase();
        const next = [clean].concat(recentAttendees.filter(item => String(item).toLowerCase() !== lower)).slice(0, 30);
        saved.recentAttendees = JSON.stringify(next);
    }
    function clearRecents() {
        saved.recentLocations = "[]";
        saved.recentAttendees = "[]";
    }
    // The calendars whose boxes are unticked (their file names).
    readonly property var hiddenList: saved.hidden === "" ? [] : saved.hidden.split("/")

    // The calendars' names for the Settings window's pop-up, as the main
    // window has them: [{ text, value }].
    property var calendarNames: []

    function setHidden(id, hide) {
        const rest = hiddenList.filter(each => each !== id);
        saved.hidden = (hide ? rest.concat([id]) : rest).join("/");
    }

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/calendar.conf"
        category: "calendar"
        property int weekStart: -1
        property int dayStart: 8
        property int dayEnd: 18
        property int hoursShown: 12
        property int daysPerWeek: 7
        property string scrollBy: "week"
        property int duration: 60
        property string defaultCalendar: ""
        property string alert: ""
        property string dayAlert: ""
        property string birthdayAlert: ""
        property bool birthdaysIgnoreAlerts: false
        property string hidden: ""
        property bool weekNumbers: false
        property bool yearEvents: false
        property bool doneReminders: false
        property bool showBirthdays: true
        property bool showHolidays: true
        property bool alternateCalendar: false
        property string alternateCalendarKind: "korean"
        property bool timeToLeave: false
        property bool showSharedMessages: false
        property bool showInvitationMessages: false
        property bool timeZoneSupport: false
        property string timeZone: "Korea Standard Time (UTC+9)"
        property string timeZoneCity: "Seoul, South Korea"
        property bool showInviteeDeclines: true
        property bool openInSeparateWindows: false
        property bool askBeforeSending: false
        property bool localOnlyAlerts: false
        property bool recognizeEventDetails: true
        property string refreshInterval: "auto"
        property string recentLocations: "[]"
        property string recentAttendees: "[]"
    }
}
