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

    readonly property int windowRadius: 26
    readonly property int width: 960
    readonly property int height: 858
    readonly property int minWidth: 690
    readonly property int minHeight: 360

    // The toolbar: 52 tall, its capsules 36. From the right: the search,
    // the five tabs (74 each, the chosen one's face 68 by 28), the views'
    // pop-down, and Quit with Inspect in one capsule.
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property real gap: 9
    readonly property real edge: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real titleX: 108.5
    readonly property real searchWidth: 182
    readonly property int tabWidth: 74
    readonly property int tabFace: 28
    readonly property real actionsWidth: 73
    readonly property real viewsWidth: 44

    // The table: its header 28 under the toolbar, rows 24 with 5 above the
    // first, every other one a shade lighter all the way down. An icon is
    // 14, at 29; names begin at 54.5. Between two columns, 17: a number
    // ends 10.5 before the next column's rule, its heading 12.5 before.
    readonly property int header: 28
    readonly property int row: 24
    readonly property int rowsTop: 5
    readonly property int icon: 14
    readonly property real iconX: 29
    readonly property real nameX: 54.5
    readonly property real cellPad: 10.5
    readonly property real headPad: 12.5
    readonly property int trailing: 26
    readonly property int minName: 150
    readonly property int textSize: 12

    // Under the table: a rule, then a box 90 tall and 580 wide (590 on
    // Network) in three panes, 12 under the rule and 14 off the bottom.
    readonly property int panel: 116
    readonly property int box: 90
    readonly property int boxTop: 12
    readonly property int boxWidth: 580
    readonly property int statRow: 20
    readonly property int history: 120

    readonly property color toolbarFill: dark ? "#2d2d2c" : "#f7f7f7"
    readonly property color ground: dark ? "#242323" : "#ffffff"
    readonly property color band: dark ? "#313030" : "#f5f6f6"
    readonly property color headerRule: dark ? "#4a4a49" : "#e0e0e0"
    readonly property color columnRule: dark ? "#535352" : "#dbdbdb"
    readonly property color rim: dark ? "#33ffffff" : "#26000000"
    readonly property color capsule: dark ? "#434342" : "#ffffff"
    readonly property color capsuleRim: dark ? "#14ffffff" : "#ffffff"
    readonly property color capsuleDivider: dark ? "#605f5d" : "#e6e6e6"
    readonly property color tabChosen: dark ? "#595958" : "#ececec"
    readonly property color pressed: dark ? "#22ffffff" : "#14000000"
    // A toolbar glyph, a tab's name and the title: in the window in front,
    // behind, and when what it does can't be done.
    readonly property color glyph: dark ? "#e3e3e3" : "#545454"
    readonly property color glyphInactive: dark ? "#797978" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#676766" : "#cdcdcd"
    readonly property color title: dark ? "#e9e9e9" : "#2b2b2b"
    readonly property color titleInactive: dark ? "#6a6a68" : "#b1b1b1"
    readonly property color subtitle: dark ? "#a4a4a2" : "#898989"
    readonly property color headText: dark ? "#ffffff" : "#2b2b2b"
    readonly property color sortArrow: dark ? "#858584" : "#979797"
    readonly property color text: dark ? "#e1e1e1" : "#2b2b2b"
    // The chosen row behind other windows; in front it is the accent.
    readonly property color chosenInactive: dark ? "#464646" : "#e0e0e0"
    readonly property color boxFill: dark ? "#302e2e" : "#f7f7f7"
    readonly property color boxRule: dark ? "#a6a6a6" : "#c1c1c1"
    readonly property color statText: dark ? "#e3e2e2" : "#2b2b2b"
    readonly property color graphTitle: dark ? "#a9a9a9" : "#797979"
    readonly property color red: dark ? "#ff4245" : "#ff3b30"
    readonly property color blue: dark ? "#3cd3fe" : "#2aa7e8"
    readonly property color green: dark ? "#2fd157" : "#34c759"
    readonly property color yellow: dark ? "#ffd60a" : "#f5c400"
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: dark ? "#3affffff" : "#22000000"
    readonly property color menuRule: dark ? "#1fffffff" : "#1a000000"
    readonly property int menuRow: 24

    // A process's inspector: 559 by 338 under a title bar 32 tall, labels
    // at 20.5 and what they name at 109, 22 a line; three tabs on one face
    // over a box.
    readonly property int inspectorWidth: 559
    readonly property int inspectorHeight: 338
    readonly property int inspectorRadius: 16
    readonly property int titleBar: 32
    readonly property color inspectorBar: dark ? "#2e2d2d" : "#f7f7f7"
    readonly property color inspectorGround: dark ? "#262423" : "#efefef"
    readonly property color inspectorBox: dark ? "#2e2d2c" : "#e9e9e9"
    readonly property color inspectorBoxRim: dark ? "#4c4b4a" : "#d8d8d8"
    readonly property color segments: dark ? "#393837" : "#e2e2e2"
    readonly property color segmentChosen: dark ? "#4a4948" : "#ffffff"
    readonly property color link: dark ? "#419cff" : "#0068d9"
    readonly property color well: dark ? "#1c1c1a" : "#ffffff"

    function chosen(active) {
        return active ? Theme.accent.bg : chosenInactive;
    }
}
