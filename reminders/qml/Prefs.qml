pragma Singleton
import QtQuick
import QtCore

// What Reminders' Settings window and its View menu set, kept in
// ~/.config/ambrosia/reminders.conf and read live: how a list is sorted,
// whether what is done still shows, whether Today stands under Morning,
// Afternoon and Tonight, which smart lists the sidebar has, the list a
// new reminder goes to where the view names none, and when a day's
// reminders are told of.
QtObject {
    // "manual", "due", "created", "priority" or "title".
    property alias sortBy: saved.sortBy
    property alias showCompleted: saved.showCompleted
    property alias groupByTime: saved.groupByTime
    // A list's file name; none: the first list.
    property alias defaultList: saved.defaultList
    property alias showToday: saved.showToday
    property alias showScheduled: saved.showScheduled
    property alias showAll: saved.showAll
    property alias showFlagged: saved.showFlagged
    property alias showDone: saved.showDone
    // A day's reminders are told of at this hour ("09:00"), or not at
    // all: the watch reads these two from the file (src/watch.cpp).
    property alias todayNotify: saved.todayNotify
    property alias todayAt: saved.todayAt
    property alias groupsJson: saved.groupsJson
    property alias customSmartListsJson: saved.customSmartListsJson
    property alias columnsView: saved.columnsView

    // The lists' names for the Settings window's pop-up, as the main
    // window has them: [{ text, value }].
    property var listNames: []

    function shows(key) {
        return key === "today" ? showToday : key === "scheduled" ? showScheduled : key === "all" ? showAll : key === "flagged" ? showFlagged : showDone;
    }
    function setShown(key, on) {
        switch (key) {
        case "today": showToday = on; break;
        case "scheduled": showScheduled = on; break;
        case "all": showAll = on; break;
        case "flagged": showFlagged = on; break;
        default: showDone = on;
        }
    }

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/reminders.conf"
        category: "reminders"
        property string sortBy: "manual"
        property bool showCompleted: false
        property bool groupByTime: true
        property string defaultList: ""
        property bool showToday: true
        property bool showScheduled: true
        property bool showAll: true
        property bool showFlagged: true
        property bool showDone: true
        property bool todayNotify: true
        property string todayAt: "09:00"
        property string groupsJson: "[]"
        property string customSmartListsJson: "[]"
        property bool columnsView: false
    }
}
