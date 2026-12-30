pragma Singleton
import QtQuick
import Ambrosia

// Activity Monitor's sizes and colors, measured from macOS 27's (2026-11-27,
// each tab, a selected row, the inspector and the quit alert, with the
// window behind others, in Dark: the grays there are an inactive window's).
// The light colors are not measured: that Mac stays in Dark.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark

    readonly property int windowRadius: 16
    readonly property int width: 960
    readonly property int height: 858
    readonly property int minWidth: 690
    readonly property int minHeight: 360

    // The toolbar: 52 tall, its capsules 36. From the right: the search,
    // the five tabs (74 each, the chosen one's face 68 by 28), the views'
    // pop-down, and Quit with Inspect in one capsule.
    readonly property int toolbar: 48
    readonly property int control: 36
    readonly property real gap: 7.5
    readonly property real edge: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 17
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real titleX: 108.0
    readonly property real searchWidth: 183.5
    readonly property int tabWidth: 74
    readonly property int tabFace: 28
    readonly property real actionsWidth: 75
    readonly property real viewsWidth: 45.5

    // The table: its header 30 under the toolbar (78 total), rows 24 with 5 above the
    // first, every other one a shade lighter all the way down. An icon is
    // 14, at 29; names begin at 54.5. Between two columns, 17: a number
    // ends 10.5 before the next column's rule, its heading 12.5 before.
    readonly property int header: 30
    readonly property int row: 24
    readonly property int rowsTop: 5
    readonly property int icon: 14
    readonly property real iconX: 29
    readonly property real nameX: 54.5
    readonly property real cellPad: 10.5
    readonly property real headPad: 12.5
    readonly property int trailing: 25
    readonly property int minName: 120
    readonly property int textSize: 11

    // Under the table: a rule, then a box 90 tall and 580 wide (590 on
    // Network) in three panes, 12 under the rule and 14 off the bottom.
    readonly property int panel: 116
    readonly property int box: 90
    readonly property int boxTop: 12
    readonly property int boxWidth: 580
    readonly property int statRow: 20
    readonly property int history: 120

    readonly property color toolbarFill: dark ? Theme.tintGround("#2e2d2d", 0.012) : "#ffffff"
    readonly property color ground: dark ? Theme.tintGround("#252424", 0.015) : "#ffffff"
    readonly property color band: dark ? "#33312f" : "#f4f5f5"
    readonly property color headerRule: Theme.increaseContrast ? (dark ? "#8a8988" : "#969696") : (dark ? "#4c4b4a" : "#e5e5e5")
    readonly property color columnRule: Theme.increaseContrast ? (dark ? "#8d8c8b" : "#969696") : (dark ? "#545352" : "#e5e5e5")
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    // Live active macOS 27.3 Golden Gate Activity Monitor true sRGB (Round 795).
    readonly property color capsule: dark ? "#52514f" : "#fcfcfc"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b2b1ae" : "#8c8c8c") : (dark ? "#82817e" : "#e0e0e0")
    readonly property color capsuleRimBottom: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b2b1ae" : "#8c8c8c") : (dark ? "#6e6b6a" : "#e0e0e0")
    readonly property color capsuleDivider: Theme.increaseContrast ? (dark ? "#a4a3a2" : "#8a8a8a") : (dark ? "#686766" : "#d8d8d8")
    readonly property color tabChosen: dark ? "#656461" : "#e8e8e8"
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    // A toolbar glyph, a tab's name and the title: in the window in front,
    // behind, and when what it does can't be done.
    readonly property color glyph: dark ? "#ffffff" : "#000000"
    readonly property color glyphInactive: dark ? "#8e8e8d" : "#767676"
    readonly property color tabChosenInkInactive: dark ? "#e5e5e4" : "#4f4f4f"
    readonly property color glyphOff: dark ? "#858483" : "#b6b6b6"
    readonly property color title: dark ? "#ececec" : "#4c4c4c"
    readonly property color titleInactive: dark ? "#6a6a68" : "#b1b1b1"
    readonly property color subtitle: dark ? "#9e9e9c" : "#696969"
    readonly property color headText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color sortArrow: dark ? "#898887" : "#a1a1a1"
    readonly property color text: dark ? "#e5e5e5" : "#1d1d1d"
    // The chosen row behind other windows; in front it is the accent.
    readonly property color chosenInactive: dark ? "#464646" : "#e0e0e0"
    readonly property color boxFill: dark ? "#32302e" : "#ffffff"
    readonly property color boxRule: dark ? "#a6a6a6" : "#c5c5c5"
    readonly property color statText: dark ? "#e3e3e2" : "#2c2c2c"
    readonly property color graphTitle: dark ? "#aaa9a9" : "#8b8b8b"
    readonly property color red: dark ? "#ff4245" : "#ff3b30"
    readonly property color blue: dark ? "#3cd3fe" : "#2aa7e8"
    readonly property color green: dark ? "#2bac45" : "#6bd67f"
    readonly property color greenFill: dark ? "#256f2a" : "#b4efb8"
    readonly property color yellow: dark ? "#ffd60a" : "#f5c400"
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: dark ? "#3affffff" : "#22000000"
    readonly property color menuRule: dark ? "#1fffffff" : "#1a000000"
    readonly property int menuRow: 24

    // A process's inspector: 559 by 382 (32 pt title bar + 350 body), true sRGB
    // measured from live macOS 26 Activity Monitor Inspector (Dark & Light).
    readonly property int inspectorWidth: 559
    readonly property int inspectorHeight: 382
    readonly property int inspectorRadius: 16
    readonly property int titleBar: 32
    // Live active macOS 27.3 Golden Gate Activity Monitor Inspector true sRGB (Round 796).
    readonly property color inspectorBar: dark ? Theme.tintGround("#2d2c2c", 0.02) : "#ffffff"
    readonly property color inspectorBarRule: Theme.increaseContrast ? (dark ? "#7a7979" : "#9c9c9c") : (dark ? "#373636" : "#e8e8e8")
    readonly property color inspectorTitle: dark ? "#a3a2a2" : "#565656"
    readonly property color inspectorGround: dark ? Theme.tintGround("#242323", 0.025) : "#ffffff"
    readonly property color inspectorInk: dark ? "#e2e2e2" : "#2b2b2b"
    readonly property color inspectorBox: dark ? "#2d2c2b" : "#f8f8f8"
    readonly property color inspectorBoxRim: Theme.increaseContrast ? (dark ? "#868585" : "#9c9c9c") : (dark ? "#4a4949" : "#efefef")
    readonly property color segments: dark ? "#373636" : "#efefef"
    readonly property color segmentChosen: dark ? "#585757" : "#ffffff"
    readonly property color segmentChosenRim: dark ? "#888686" : "#dedede"
    readonly property color segmentRule: dark ? "#4b4a49" : "#cfcfcf"
    readonly property color link: dark ? "#429cff" : "#0068da"
    readonly property color well: dark ? "#191818" : "#ffffff"

    function chosen(active) {
        return active ? Theme.accent.bg : chosenInactive;
    }
}
