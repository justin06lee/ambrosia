pragma Singleton
import QtQuick
import QtCore
import Ambrosia
import TextEditor

// What TextEdit's Settings window sets (TextEdit > Settings… on a Mac),
// kept in ~/.config/ambrosia/textedit.conf and read live by every window:
// a new document's format, window size and fonts, whether the ruler
// shows, and how files are opened and saved. Only what our TextEdit does
// is here (no grammar or links).
QtObject {
    id: prefs

    property alias rich: saved.rich
    property alias columns: saved.columns
    property alias lines: saved.lines
    // "" is the system's fixed-width font.
    property alias plainFamily: saved.plainFamily
    property alias plainSize: saved.plainSize
    property alias richFamily: saved.richFamily
    property alias richSize: saved.richSize
    property alias ruler: saved.ruler
    // A red line under a word no dictionary has, as it is typed.
    property alias spelling: saved.spelling
    property alias grammar: saved.grammar
    property alias autoCorrect: saved.autoCorrect
    property alias dataDetectors: saved.dataDetectors
    property alias spellRichOnly: saved.spellRichOnly
    // Curly quotes and a long dash for two hyphens as they are typed
    // (Edit ▸ Substitutions), in rich text alone unless `smartRichOnly`
    // is off: a Mac's three boxes.
    property alias smartCopyPaste: saved.smartCopyPaste
    property alias smartQuotes: saved.smartQuotes
    property alias smartDashes: saved.smartDashes
    property alias textReplacement: saved.textReplacement
    property alias smartCopyPaste: saved.smartCopyPaste
    property alias smartLinks: saved.smartLinks
    property alias textReplacement: saved.textReplacement
    property alias smartRichOnly: saved.smartRichOnly
    // A new document's window shows it in pages (Format ▸ Wrap to Page).
    property alias wrapToPage: saved.wrapToPage
    // View ▸ Use Dark Background for Windows: in Dark the text is on dark
    // paper (a Mac's own first setting); off, on white.
    property alias darkBackground: saved.darkBackground
    property alias rtfAsCode: saved.rtfAsCode
    property alias htmlAsCode: saved.htmlAsCode
    property alias addTxt: saved.addTxt
    // How a web page is saved (html.mjs's options): "strict",
    // "transitional", "xstrict" or "xtransitional"; "embedded", "inline"
    // or "none"; "utf-8", "utf-16" or "latin1"; white space kept or not.
    property alias htmlType: saved.htmlType
    property alias htmlStyling: saved.htmlStyling
    property alias htmlEncoding: saved.htmlEncoding
    property alias htmlPreserve: saved.htmlPreserve
    // A new document's properties (Settings ▸ New Document ▸ Properties).
    property alias author: saved.author
    property alias company: saved.company
    property alias copyright: saved.copyright
    function newInfo() {
        const info = {};
        for (const key of ["author", "company", "copyright"])
            if (prefs[key].trim() !== "")
                info[key] = prefs[key].trim();
        return info;
    }
    // "auto", "utf-8", "utf-16" or "latin1".
    property alias openEncoding: saved.openEncoding
    property alias saveEncoding: saved.saveEncoding
    // The Styles sheet's favorites of the user's own, as JSON:
    // [{ name, font, whole, style, ruler }] (StylesSheet.qml).
    property alias favoriteStyles: saved.favoriteStyles

    readonly property string plainFont: plainFamily !== "" ? plainFamily : Theme.monoFont

    function restore() {
        rich = true;
        columns = 96;
        lines = 30;
        plainFamily = "";
        plainSize = 11;
        richFamily = "Helvetica";
        richSize = 12;
        ruler = true;
        spelling = true;
        grammar = false;
        autoCorrect = true;
        dataDetectors = false;
        spellRichOnly = false;
        smartCopyPaste = true;
        smartQuotes = true;
        smartDashes = true;
        textReplacement = true;
        smartCopyPaste = true;
        smartLinks = false;
        textReplacement = true;
        smartRichOnly = true;
        wrapToPage = false;
        rtfAsCode = false;
        htmlAsCode = false;
        htmlType = "strict";
        htmlStyling = "embedded";
        htmlEncoding = "utf-8";
        htmlPreserve = true;
        addTxt = true;
        author = "";
        company = "";
        copyright = "";
        openEncoding = "auto";
        saveEncoding = "auto";
    }

    // A new document's window. A Mac's at 96 characters by 30 lines in its
    // own fonts is Look's plain and rich sizes; other numbers and other
    // fonts change the text's share of that in proportion (a character is
    // a digit's width, a line the font's own).
    function windowSize(rich) {
        const now = rich ? richNow : plainNow, first = rich ? richFirst : plainFirst;
        const wide = rich ? Look.richWidth : Look.plainWidth, tall = rich ? Look.richHeight : Look.plainHeight;
        const aside = 37, above = rich ? Look.viewAbove : 49;
        const across = (wide - aside) * (columns / 96) * (now.advanceWidth("0") / first.advanceWidth("0"));
        const down = (tall - above) * (lines / 30) * (now.lineSpacing / first.lineSpacing);
        return Qt.size(Math.round(aside + across), Math.round(above + down));
    }

    property Settings store: Settings {
        id: saved
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/textedit.conf"
        property bool rich: true
        property int columns: 96
        property int lines: 30
        property string plainFamily: ""
        property real plainSize: 11
        property string richFamily: "Helvetica"
        property real richSize: 12
        property bool ruler: true
        property bool spelling: true
        property bool grammar: false
        property bool autoCorrect: true
        property bool dataDetectors: false
        property bool spellRichOnly: false
        property bool smartCopyPaste: true
        property bool smartQuotes: true
        property bool smartDashes: true
        property bool textReplacement: true
        property bool smartCopyPaste: true
        property bool smartLinks: false
        property bool textReplacement: true
        property bool smartRichOnly: true
        property bool wrapToPage: false
        property bool rtfAsCode: false
        property bool htmlAsCode: false
        property string htmlType: "strict"
        property string htmlStyling: "embedded"
        property string htmlEncoding: "utf-8"
        property bool htmlPreserve: true
        property bool addTxt: true
        property string openEncoding: "auto"
        property string saveEncoding: "auto"
        property string author: ""
        property string company: ""
        property string copyright: ""
        property bool darkBackground: true
        property string favoriteStyles: "[]"
    }
    property FontMetrics plainFirst: FontMetrics { font.family: Theme.monoFont; font.pointSize: 11 }
    property FontMetrics plainNow: FontMetrics { font.family: prefs.plainFont; font.pointSize: prefs.plainSize }
    property FontMetrics richFirst: FontMetrics { font.family: "Helvetica"; font.pointSize: 12 }
    property FontMetrics richNow: FontMetrics { font.family: prefs.richFamily; font.pointSize: prefs.richSize }
}
