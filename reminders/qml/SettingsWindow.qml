import QtQuick
import QtQuick.Window
import Ambrosia
import Reminders

// Reminders' Settings, from the Reminders menu or ⌘,: the kit's window
// with its one page. Only what our Reminders does is here: the list a new
// reminder goes to when the view names none (in Today, Scheduled,
// Flagged), and the hour a day's reminders are told of (or never). The
// Mac's own Settings were not measured: the rows are laid out as Notes'.
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    wide: 440
    title: qsTr("Reminders Settings")
    tabs: [{ title: qsTr("General"), glyph: "gear", page: general }]

    component Name: Text {
        property real mid
        anchors.left: parent.left
        anchors.leftMargin: 16
        width: 180
        horizontalAlignment: Text.AlignRight
        y: mid - height / 2
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 104
            Name { text: qsTr("Default list:"); mid: 32 }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 205; y: 20; width: 170
                dark: settings.dark
                items: Prefs.listNames
                current: Prefs.listNames.some(item => item.value === Prefs.defaultList) ? Prefs.defaultList : Prefs.listNames[0]?.value
                onChosen: (value) => Prefs.defaultList = value
            }
            // When a reminder for a day, with no time, is told of.
            Name { text: qsTr("Today Notification:"); mid: 64 }
            PrefCheck {
                id: today
                anchors.left: parent.left; anchors.leftMargin: 205; y: 56
                dark: settings.dark
                front: settings.looksActive
                text: ""
                checked: Prefs.todayNotify
                onToggled: Prefs.todayNotify = !Prefs.todayNotify
            }
            StepField {
                anchors.left: parent.left; anchors.leftMargin: 229; y: 54
                kind: "time"
                value: Prefs.todayAt
                opacity: Prefs.todayNotify ? 1 : 0.45
                enabled: Prefs.todayNotify
                onEdited: (value) => Prefs.todayAt = value
            }
        }
    }
}
