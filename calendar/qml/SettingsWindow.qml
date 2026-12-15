import QtQuick
import QtQuick.Window
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar's Settings, from the Calendar menu or ⌘,: the kit's window
// with three pages, General, Alerts and Advanced, as a Mac's Calendar
// names them. Only what our Calendar does is here: the weekday a week
// starts on, the hour a day is shown from, how long a new event is and
// the calendar it goes to; the alert a new event has, with times or of
// whole days; and, in a Mac's words, whether a year shows its events
// (a busy day shaded) and whether weeks are numbered.
// The Mac's own Settings were not measured: the rows are laid out as
// Reminders'.
PreferencesWindow {
    id: settings

    wide: 440
    title: "Settings"
    tabs: [
        { title: "General", glyph: "gear", page: general },
        // (A bell, drawn here in the kit's 24 box.)
        { title: "Alerts", glyph: { stroke: "M12 3.6a5.4 5.4 0 0 0-5.4 5.4v3.7l-1.9 3.4a.8.8 0 0 0 .7 1.2h13.2a.8.8 0 0 0 .7-1.2l-1.9-3.4V9A5.4 5.4 0 0 0 12 3.6zM9.8 19.3a2.3 2.3 0 0 0 4.4 0" }, page: alerts },
        { title: "Advanced", glyph: "gears", page: advanced },
    ]

    component Name: Text {
        property real mid
        x: 196 - implicitWidth
        y: mid - height / 2
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 168
            Name { text: "Start week on:"; mid: 32 }
            PrefPopup {
                x: 205; y: 20; width: 170
                dark: settings.dark
                items: [{ text: "System Setting", value: -1 }, {}, { text: "Sunday", value: 0 }, { text: "Monday", value: 1 }, { text: "Saturday", value: 6 }]
                current: [-1, 0, 1, 6].includes(Prefs.weekStart) ? Prefs.weekStart : -1
                onChosen: (value) => Prefs.weekStart = value
            }
            Name { text: "Day starts at:"; mid: 64 }
            PrefPopup {
                x: 205; y: 52; width: 170
                dark: settings.dark
                items: [5, 6, 7, 8, 9, 10, 11, 12].map(hour => ({
                    text: App.hour24 ? String(hour).padStart(2, "0") + ":00" : hour === 12 ? "Noon" : hour + ":00 AM", value: hour }))
                current: Prefs.dayStart
                onChosen: (value) => Prefs.dayStart = value
            }
            Name { text: "Default event duration:"; mid: 96 }
            PrefPopup {
                x: 205; y: 84; width: 170
                dark: settings.dark
                items: [15, 30, 45, 60, 90, 120].map(minutes => ({ text: minutes + " minutes", value: minutes }))
                current: Prefs.duration
                onChosen: (value) => Prefs.duration = value
            }
            Name { text: "Default Calendar:"; mid: 128 }
            PrefPopup {
                x: 205; y: 116; width: 170
                dark: settings.dark
                items: Prefs.calendarNames
                current: Prefs.calendarNames.some(item => item.value === Prefs.defaultCalendar) ? Prefs.defaultCalendar : Prefs.calendarNames[0]?.value
                onChosen: (value) => Prefs.defaultCalendar = value
            }
        }
    }
    Component {
        id: advanced
        Item {
            implicitHeight: 92
            PrefCheck {
                x: 110; y: 24
                dark: settings.dark
                front: settings.looksActive
                text: "Show events in year view"
                checked: Prefs.yearEvents
                onToggled: Prefs.yearEvents = !Prefs.yearEvents
            }
            PrefCheck {
                x: 110; y: 50
                dark: settings.dark
                front: settings.looksActive
                text: "Show week numbers"
                checked: Prefs.weekNumbers
                onToggled: Prefs.weekNumbers = !Prefs.weekNumbers
            }
        }
    }
    Component {
        id: alerts
        Item {
            implicitHeight: 104
            Name { text: "Events:"; mid: 32 }
            PrefPopup {
                x: 205; y: 20; width: 190
                dark: settings.dark
                items: Logic.alertChoices(false, Prefs.alertFor(false))
                current: Prefs.alertFor(false) ?? "none"
                onChosen: (value) => Prefs.alert = value === "none" ? "" : String(value)
            }
            Name { text: "All Day Events:"; mid: 64 }
            PrefPopup {
                x: 205; y: 52; width: 190
                dark: settings.dark
                items: Logic.alertChoices(true, Prefs.alertFor(true))
                current: Prefs.alertFor(true) ?? "none"
                onChosen: (value) => Prefs.dayAlert = value === "none" ? "" : String(value)
            }
        }
    }
}
