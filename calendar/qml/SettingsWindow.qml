import QtQuick
import QtQuick.Window
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar's Settings, from the Calendar menu or ⌘,: the kit's window
// calibrated to macOS 26 Calendar Settings (Dark & Light 2× Retina):
// 537 pt wide with Calendar's red accent (#ff4245 / #ff373c) on the active
// toolbar tab and checkboxes, section rules on General, rounded group box
// (#2e2d2c / #f8f8f8) on Alerts, and left-aligned checkboxes on Advanced.
PreferencesWindow {
    id: settings

    wide: 537
    title: tabs[current]?.title ?? "Settings"
    strip: dark ? "#2e2d2d" : "#ffffff"
    ground: dark ? "#262423" : "#ffffff"
    hairline: dark ? "#383837" : "#e8e8e8"
    accent: Look.red
    readonly property color ruleColor: dark ? "#383735" : "#e8e8e8"
    readonly property color boxFill: dark ? "#2e2d2c" : "#f8f8f8"

    tabs: [
        { title: "General", glyph: "gear", page: general },
        // (A bell, drawn here in the kit's 24 box.)
        { title: "Alerts", glyph: { stroke: "M12 3.6a5.4 5.4 0 0 0-5.4 5.4v3.7l-1.9 3.4a.8.8 0 0 0 .7 1.2h13.2a.8.8 0 0 0 .7-1.2l-1.9-3.4V9A5.4 5.4 0 0 0 12 3.6zM9.8 19.3a2.3 2.3 0 0 0 4.4 0" }, page: alerts },
        { title: "Advanced", glyph: "gears", page: advanced },
    ]

    component Name: Text {
        property real mid
        property real rightEdge: 214
        x: rightEdge - implicitWidth
        y: mid - height / 2
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 204
            Name { text: "Start week on:"; mid: 32 }
            PrefPopup {
                x: 223; y: 20; width: 199
                dark: settings.dark
                items: [{ text: "System Setting", value: -1 }, {}, { text: "Sunday", value: 0 }, { text: "Monday", value: 1 }, { text: "Saturday", value: 6 }]
                current: [-1, 0, 1, 6].includes(Prefs.weekStart) ? Prefs.weekStart : -1
                onChosen: (value) => Prefs.weekStart = value
            }
            Rectangle { x: 36; y: 58; width: parent.width - 72; height: 1; color: settings.ruleColor }

            Name { text: "Day starts at:"; mid: 82 }
            PrefPopup {
                x: 223; y: 70; width: 199
                dark: settings.dark
                items: [5, 6, 7, 8, 9, 10, 11, 12].map(hour => ({
                    text: App.hour24 ? String(hour).padStart(2, "0") + ":00" : hour === 12 ? "Noon" : hour + ":00 AM", value: hour }))
                current: Prefs.dayStart
                onChosen: (value) => Prefs.dayStart = value
            }
            Name { text: "Default event duration:"; mid: 114 }
            PrefPopup {
                x: 223; y: 102; width: 199
                dark: settings.dark
                items: [15, 30, 45, 60, 90, 120].map(minutes => ({
                    text: minutes === 60 ? "1 hour" : minutes === 120 ? "2 hours" : minutes + " minutes", value: minutes }))
                current: Prefs.duration
                onChosen: (value) => Prefs.duration = value
            }
            Rectangle { x: 36; y: 140; width: parent.width - 72; height: 1; color: settings.ruleColor }

            Name { text: "Default Calendar:"; mid: 164 }
            PrefPopup {
                x: 223; y: 152; width: 199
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
                x: 36; y: 24
                dark: settings.dark
                front: settings.looksActive
                accent: settings.dark ? "#ff484b" : "#fa373b"
                text: "Show events in year view"
                checked: Prefs.yearEvents
                onToggled: Prefs.yearEvents = !Prefs.yearEvents
            }
            PrefCheck {
                x: 36; y: 46
                dark: settings.dark
                front: settings.looksActive
                accent: settings.dark ? "#ff484b" : "#fa373b"
                text: "Show week numbers"
                checked: Prefs.weekNumbers
                onToggled: Prefs.weekNumbers = !Prefs.weekNumbers
            }
        }
    }
    Component {
        id: alerts
        Item {
            implicitHeight: 132
            Rectangle {
                x: 20; y: 20
                width: parent.width - 40
                height: 98
                radius: 12
                color: settings.boxFill
                Name { text: "Events:"; mid: 32; rightEdge: 184 }
                PrefPopup {
                    x: 193; y: 20; width: 199
                    dark: settings.dark
                    items: Logic.alertChoices(false, Prefs.alertFor(false))
                    current: Prefs.alertFor(false) ?? "none"
                    onChosen: (value) => Prefs.alert = value === "none" ? "" : String(value)
                }
                Name { text: "All Day Events:"; mid: 66; rightEdge: 184 }
                PrefPopup {
                    x: 193; y: 54; width: 199
                    dark: settings.dark
                    items: Logic.alertChoices(true, Prefs.alertFor(true))
                    current: Prefs.alertFor(true) ?? "none"
                    onChosen: (value) => Prefs.dayAlert = value === "none" ? "" : String(value)
                }
            }
        }
    }
}
