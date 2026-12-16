import QtQuick
import QtQuick.Window
import Ambrosia
import Notes

// Notes' Settings, from the Notes menu or ⌘,: calibrated to live macOS 26
// Notes Settings (548 pt wide, left-aligned "Notes Settings" title, 371 pt
// wide pop-ups at x = 157, and Notes' amber checkbox #fcba30/#f7b526 with
// black checkmark and helper caption under "Group notes by date").
PreferencesWindow {
    id: settings

    wide: 548
    title: "Notes Settings"
    strip: dark ? "#2d2d2c" : "#ffffff"
    ground: dark ? "#242323" : "#ffffff"
    hairline: dark ? "#383737" : "#e8e8e8"
    tabs: [{ title: "General", glyph: "gear", page: general }]

    // A row's name, ending where the controls begin, its middle at `mid`.
    component Name: Text {
        property real mid
        x: 148 - implicitWidth
        y: mid - height / 2
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 142
            Name { text: "Sort notes by:"; mid: 27 }
            PrefPopup {
                x: 157; y: 15; width: 371
                dark: settings.dark
                color: settings.dark ? "#383737" : "#efefef"
                items: [{ text: "Date Edited", value: "edited" }, { text: "Date Created", value: "created" }, { text: "Title", value: "title" }]
                current: Prefs.sortBy
                onChosen: (value) => Prefs.sortBy = value
            }
            Name { text: "New notes start with:"; mid: 58 }
            PrefPopup {
                x: 157; y: 46; width: 371
                dark: settings.dark
                color: settings.dark ? "#383737" : "#efefef"
                items: [{ text: "Title", value: "title" }, { text: "Heading", value: "heading" }, { text: "Subheading", value: "subheading" }, { text: "Body", value: "body" }]
                current: Prefs.firstLine
                onChosen: (value) => Prefs.firstLine = value
            }
            PrefCheck {
                x: 157; y: 84
                dark: settings.dark
                front: settings.looksActive
                accent: settings.dark ? "#fcba30" : "#f7b526"
                checkInk: "#000000"
                text: "Group notes by date"
                checked: Prefs.grouped
                enabled: Prefs.sortBy !== "title"
                onToggled: Prefs.grouped = !Prefs.grouped
            }
            Text {
                x: 180; y: 105
                width: 348
                text: "When sorted by Date Edited or Date Created, group notes by date."
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
        }
    }
}
