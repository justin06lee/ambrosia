pragma Singleton
import QtQuick
import QtCore

// What Notes' Settings window and its View menu set, kept in
// ~/.config/ambrosia/notes.conf and read live: how the list is sorted and
// whether its notes stand under dates, and the kind of a new note's first
// line.
QtObject {
    // "edited", "created" or "title".
    property alias sortBy: saved.sortBy
    property alias grouped: saved.grouped
    // "title", "heading", "subheading" or "body".
    property alias firstLine: saved.firstLine
    // Red dots under a word no dictionary has, as it is typed.
    property alias spelling: saved.spelling
    property alias autoCorrect: saved.autoCorrect
    // Curly quotes and a long dash for two hyphens as they are typed
    // (Edit ▸ Substitutions).
    property alias smartQuotes: saved.smartQuotes
    property alias smartDashes: saved.smartDashes
    property alias smartLinks: saved.smartLinks
    property alias dataDetectors: saved.dataDetectors
    property alias textReplacement: saved.textReplacement
    // Additional macOS 26 Notes Settings preferences.
    property alias defaultAccount: saved.defaultAccount
    property alias resumeQuickNote: saved.resumeQuickNote
    property alias lastQuickNote: saved.lastQuickNote
    property alias sortCheckedItems: saved.sortCheckedItems
    property alias mentionNotifications: saved.mentionNotifications
    property alias onMyMacAccount: saved.onMyMacAccount
    property alias textSizeStep: saved.textSizeStep
    property alias darkBackgrounds: saved.darkBackgrounds
    property alias lockedNotesMode: saved.lockedNotesMode
    property alias showWordCount: saved.showWordCount
    // macOS 26/27 Notes Format ▸ Math Results: "insert" | "suggest" | "off"
    property alias mathResults: saved.mathResults

    property Settings saved: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/notes.conf"
        category: "notes"
        property string sortBy: "edited"
        property bool grouped: true
        property string firstLine: "title"
        property bool spelling: true
        property bool autoCorrect: true
        property bool smartQuotes: true
        property bool smartDashes: true
        property bool smartLinks: true
        property bool dataDetectors: true
        property bool textReplacement: true
        property string defaultAccount: "icloud"
        property bool resumeQuickNote: true
        property string lastQuickNote: ""
        property bool sortCheckedItems: false
        property bool mentionNotifications: true
        property bool onMyMacAccount: false
        property int textSizeStep: 1
        property bool darkBackgrounds: true
        property string lockedNotesMode: "login"
        property bool showWordCount: false
        property string mathResults: "insert"
    }
}
