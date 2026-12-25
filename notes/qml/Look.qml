pragma Singleton
import QtQuick
import Ambrosia

// Notes' sizes and colors, measured from macOS 27's (2026-11-28, in Dark,
// its window behind others: the grays there are an inactive window's; the
// front window's and the light colors are ours, not measured: that Mac
// stays in Dark). Only the frame was looked at: the bars, the sidebar's
// and the list's rows by their runs of color, the Format menu.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark
    readonly property bool hiContrast: Theme.increaseContrast
    readonly property bool borders: Theme.increaseContrast || Theme.showBorders
    // Notes Settings: "Use dark backgrounds for note content" (only affects Dark mode).
    readonly property bool noteDark: dark && Prefs.darkBackgrounds
    // Notes Settings: 5-step Default text size scale (step 1 = 1.0x default).
    readonly property real noteTextScale: [0.88, 1.0, 1.12, 1.25, 1.40][Math.max(0, Math.min(4, Prefs.textSizeStep))]

    readonly property int windowRadius: 16
    readonly property int width: 1000
    readonly property int height: 660
    readonly property int minWidth: 620
    readonly property int minHeight: 320

    // The bar: 52 tall, its round buttons 36 across from 8 down, 8 from
    // a column's edge and 8 from each other. The lights 14 across from (19, 19).
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property int controlY: 8
    readonly property real edge: 8
    readonly property int gap: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    // The sidebar: 228 wide, flush and full height. A heading 19 tall (11
    // bold, 17 in), rows 32 with the chosen one's fill 10 off each side and
    // 1 off top and bottom, cornered by 8: the glyph from 16, the name from
    // 40, the count ending 19 from the right.
    readonly property int sidebarWidth: 228
    readonly property int sidebarHeading: 19
    readonly property int sidebarRow: 32
    readonly property int sidebarInset: 10
    readonly property real sidebarGlyphX: 16
    readonly property real sidebarTextX: 40
    readonly property real sidebarCountInset: 19

    // The list: 280 wide. Its name in the bar 21 in (13 bold on a baseline
    // 24 down, the count 11 on 38). A heading 40 tall, 15 bold from 17 on
    // a baseline 24.5 down, the one at the top held under the bar on the
    // bar's color; 10 over the first heading, 20 between a section and the
    // next heading. A row 56 tall on a fill 10 off each side cornered by
    // 8: its name 13 bold from 35 on a baseline 24, the line under it 12
    // on 39.5; a rule under each from 35 to 16 short of the right.
    readonly property int listWidth: 280
    readonly property real listTitleX: 20
    readonly property real listTitleBase: 24.5
    readonly property real listCountBase: 38.0
    readonly property int listHeading: 40
    readonly property real listHeadingX: 17
    readonly property real listHeadingBase: 24.5
    readonly property int listTop: 10
    readonly property int listSectionGap: 20
    readonly property int listRow: 56
    readonly property int listInset: 10
    readonly property real listTextX: 35
    readonly property real listNameBase: 24
    readonly property real listLineBase: 39.5
    readonly property real listRuleEnd: 16

    // The note: its text 24 in from each side; over it the date, 12, its
    // middle 15.5 down. New Note 8.5 after the list's edge; the Format
    // group 43 after that, each of its buttons 39 wide.
    readonly property int noteInset: 24
    readonly property real noteDateY: 15.5
    readonly property int noteTextY: 36
    readonly property real composeX: 8.5
    readonly property int groupAfterCompose: 43
    readonly property int groupCell: 39

    // The Format menu: 178 wide, cornered by 18; B I U S 29 apart from
    // 21.5 in, 19 down; a rule 38 down; the kinds from 36.5 in, the first
    // centered 59 down and each 29.3 under the last, the current one's
    // check centered 22 in; a rule, then Block Quote.
    readonly property int formatWidth: 178
    readonly property int formatRadius: 18
    readonly property real formatMarkX: 21.5
    readonly property real formatMarkPitch: 29
    readonly property real formatMarkY: 19
    readonly property real formatRule: 38
    readonly property real formatFirst: 59
    readonly property real formatPitch: 29.3
    readonly property real formatTextX: 36.5
    readonly property real formatCheckX: 22

    readonly property color sidebarFill: dark ? "#2c2b28" : "#f5f3f3"
    readonly property color listFill: dark ? "#242323" : "#ffffff"
    readonly property color listBar: dark ? "#2b2a2b" : "#ffffff"
    readonly property color noteFill: noteDark ? "#1e1e1e" : "#ffffff"
    readonly property color noteBar: noteDark ? "#252423" : "#ffffff"
    readonly property color hairline: hiContrast ? (dark ? "#888885" : "#8c8c8b") : (dark ? "#4b4946" : "#e0dfde")
    readonly property color divider: hiContrast ? (dark ? "#807e7e" : "#9c9c9c") : (dark ? "#434241" : "#e8e8e8")
    readonly property color rule: hiContrast ? (dark ? "#807e7e" : "#9c9c9c") : (dark ? "#454343" : "#e8e8e8")
    readonly property color rim: hiContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color capsule: dark ? "#444443" : "#f2f2f2"
    readonly property color capsuleRim: borders ? (dark ? "#9c9b9b" : "#8c8c8c") : (dark ? "#1b1b1a" : "#d3d3d3")
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    readonly property color glyph: dark ? "#ffffff" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#7a7a78" : "#aeaeae"
    readonly property color glyphOff: dark ? "#656463" : "#cccccc"
    readonly property color title: dark ? "#ececec" : "#1e1e1e"
    readonly property color titleInactive: dark ? "#686767" : "#bfbfbf"
    readonly property color subtitle: dark ? "#9e9e9e" : "#808080"

    // Notes' own color: the insertion point, a ticked item, the chosen
    // folder's glyph, and the chosen note while the list has the keys.
    readonly property color tint: dark ? "#ffd60a" : "#e3ac00"
    readonly property color chosenNote: dark ? "#a68927" : "#ffe495"
    readonly property color chosenNoteQuiet: dark ? "#504f4f" : "#e2e2e2"
    readonly property color chosenNoteInactive: dark ? "#464646" : "#e9e9e9"
    readonly property color selection: dark ? "#66ffd60a" : "#80ffd60a"
    readonly property color selectionInactive: dark ? "#424242" : "#e0e0e0"
    // In a note, opaque (the same over the note's ground): the selection
    // is colored twice over, by the TextEdit and under it
    // (kit/selection.h).
    readonly property color noteSelection: Qt.tint(noteFill, noteDark ? "#66ffd60a" : "#80ffd60a")

    readonly property color sidebarHeadingInk: dark ? "#959190" : "#959595"
    readonly property color sidebarHeadingInactive: dark ? "#676563" : "#b9b9b9"
    readonly property color sidebarText: dark ? "#e3e3e3" : "#2b2b2b"
    readonly property color sidebarTextInactive: dark ? "#9f9e9c" : "#757575"
    readonly property color sidebarCount: dark ? "#959190" : "#959595"
    readonly property color sidebarCountInactive: dark ? "#666461" : "#b9b9b9"
    readonly property color sidebarGlyphInactive: dark ? "#9d9b9a" : "#a4a4a4"
    readonly property color sidebarChosen: dark ? "#4f4c4a" : "#dddcdb"
    readonly property color sidebarChosenInactive: dark ? "#3e3b39" : "#e7e7e7"

    readonly property color text: dark ? "#e1e1e1" : "#2b2b2b"
    readonly property color note: dark ? "#a2a2a2" : "#898989"
    readonly property color faint: dark ? "#797979" : "#aaaaaa"
    readonly property color chevron: dark ? "#808080" : "#aaaaaa"
    readonly property color noteText: noteDark ? "#dcdcdc" : "#202020"
    readonly property color ring: dark ? "#878787" : "#b1b1b1"
    readonly property color quoteBar: dark ? "#797979" : "#c0c0c0"

    // A table (ours: a Mac's Notes can't be opened to measure). The room
    // round a cell's text is the Editor's (cellPad in editor.cpp).
    readonly property int cellPad: 7
    readonly property int tableRadius: 5
    readonly property color tableLine: dark ? "#545454" : "#d8d8d8"
    readonly property color cellChosen: dark ? "#33ffd60a" : "#40ffd60a"
    readonly property int handle: 12
    readonly property int handleGap: 3
    readonly property color handleFill: dark ? "#505050" : "#e0e0e0"
    readonly property color handleDots: dark ? "#afafaf" : "#898989"
    readonly property color handleDotsChosen: dark ? "#1e1e1e" : "#ffffff"

    readonly property color menuFill: dark ? "#333231" : "#f7f7f7"
    readonly property color menuRim: dark ? "#33ffffff" : "#26000000"
    readonly property color menuLit: dark ? "#1affffff" : "#12000000"
    readonly property color sheetFill: dark ? "#2c2823" : "#ffffff"
    readonly property color dim: dark ? "#20000000" : "#2d000000"
    readonly property color field: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#313030" : "#eeeeee"
    readonly property color focusRing: dark ? "#8a7316" : "#f3d76d"
}
