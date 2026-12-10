pragma Singleton
import QtQuick
import QtCore

// What Calendar's Settings window and its calendar list set, kept in
// ~/.config/ambrosia/calendar.conf and read live: the weekday a week
// starts on, the hour a day is shown from, how long a new event is, the
// calendar a new event goes to, and the calendars not shown.
QtObject {
    // 0 Sunday to 6 Saturday; -1: as this place has it.
    property alias weekStart: saved.weekStart
    // The hour (0 to 23) a day's hours are first shown from.
    property alias dayStart: saved.dayStart
    // A new event's length, in minutes.
    property alias duration: saved.duration
    // A calendar's file name; none: the first shown.
    property alias defaultCalendar: saved.defaultCalendar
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
        property int duration: 60
        property string defaultCalendar: ""
        property string hidden: ""
    }
}
