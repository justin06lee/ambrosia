pragma Singleton
import QtQuick
import Ambrosia

// Reminders' sizes and colors. The sizes are macOS 27's, read from its
// window's frames (2026-12-10, in Dark). The colors are not truly
// measured: a sheet stood over that window and faded what was behind it,
// so the grounds are near what was read there (as sRGB), the tiles are
// the faded ones as seen, and the rest is Notes' or ours; Light is ours
// throughout. To be measured again when the window can be seen bare.
QtObject {
    readonly property bool dark: Theme.dark
    readonly property bool hiContrast: Theme.increaseContrast
    readonly property bool borders: Theme.increaseContrast || Theme.showBorders

    readonly property int windowRadius: 16
    readonly property int width: 1000
    readonly property int height: 660
    readonly property int minWidth: 640
    readonly property int minHeight: 360

    // The bar: 52 tall, its round buttons 36 across. The lights' boxes
    // are 16 from 18 across and down: 14 across from 19.
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property int controlY: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    // Add List and the sidebar's button: cells 44 wide ending 3 short of
    // the sidebar's edge. Add Reminder's cell is 40 wide, before the
    // search field, a capsule 226 by 38 from 7 down, 7 from the edge.
    readonly property int sideCell: 44
    readonly property int sideCellEnd: 3
    readonly property int addCell: 40
    readonly property int searchWidth: 226
    readonly property int searchHeight: 36
    readonly property int searchY: 8
    readonly property int searchEnd: 8

    // The sidebar: its width is the user's (the splitter drags). The
    // tiles 14 in, 3 under the bar, 60 tall and 6 apart in two columns:
    // the glyph 19 from 10, 11; the count 17 bold ending 10 from the
    // right; the name 13 semibold, its baseline 12 over the bottom. 13
    // under them "My Lists" on a row 22 tall, 11 semibold from 21. A
    // list's row 36: a 24 disc from 18, the name from 50, the count
    // ending 23 from the edge.
    readonly property int sidebarWidth: 300
    readonly property int sidebarMin: 240
    readonly property int sidebarMax: 480
    readonly property int tileInset: 14
    readonly property int tileTop: 4
    readonly property int tileHeight: 62
    readonly property int tileGap: 8
    readonly property int tileRadius: 12
    readonly property int tilePad: 10
    readonly property int tileDisc: 26
    readonly property int headingGap: 13
    readonly property int heading: 22
    readonly property int headingX: 21
    readonly property int listRow: 36
    readonly property int listDisc: 24
    readonly property int listDiscX: 18
    readonly property int listTextX: 50
    readonly property int listCountEnd: 23
    readonly property int sidebarInset: 10

    // The list: its name 16 from the splitter on a line 48 tall, about
    // 32 bold in its color; the rows from 57 under the name's top. A row
    // 32 tall with a title alone: a round box 22 from 15 (its middle 16
    // down), the title 13 from 45, 7 down; each line under it 17 tall
    // from 24 down (48 with one). At the right a 22 button ending 14 from
    // the edge. A heading's row 29: 13 bold from 14, a hairline under it
    // 14 short of each side.
    readonly property int titleX: 16
    readonly property int titleHeight: 48
    readonly property int titleSize: 32
    readonly property int rowsTop: 57
    readonly property int row: 32
    readonly property int rowLine: 17
    readonly property int rowLineY: 24
    readonly property int rowTitleY: 7
    readonly property int boxX: 15
    readonly property int box: 22
    readonly property int boxMid: 16
    readonly property int rowTextX: 45
    readonly property int rowButton: 22
    readonly property int rowEnd: 14
    readonly property int section: 29
    readonly property int sectionX: 14
    // A subtask stands in by 30: its box under its parent's title. (Ours:
    // a Mac's subtasks weren't seen.) A parent's fold button is at the
    // row's end, the info button before it.
    readonly property int indent: 30
    readonly property int fold: 22

    readonly property color sidebarFill: dark ? "#302b28" : "#f0efee"
    readonly property color pageFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hairline: hiContrast ? (dark ? "#807e7e" : "#9c9c9c") : (dark ? "#454343" : "#e8e8e8")
    readonly property color divider: hiContrast ? (dark ? "#8a8684" : "#8d8c8b") : (dark ? "#4e4a48" : "#dbdad9")
    readonly property color rim: hiContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color capsule: dark ? "#4f4d4c" : "#fdfdfd"
    readonly property color capsuleRim: borders ? (dark ? "#a4a3a1" : "#66000000") : (dark ? "#6e6d6b" : "#18000000")
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    readonly property color glyph: dark ? "#f0f0ef" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#7b7776" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#656463" : "#cdcdcd"

    readonly property color text: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color textInactive: dark ? "#9f9e9c" : "#757575"
    readonly property color second: dark ? "#a2a2a2" : "#898989"
    readonly property color faint: dark ? "#797979" : "#aaaaaa"
    readonly property color ring: hiContrast ? (dark ? "#a8a8a8" : "#7a7a7a") : (dark ? "#6f6f6f" : "#c2c2c2")
    readonly property color red: dark ? "#ff453a" : "#ff3b30"
    readonly property color orange: dark ? "#ff9f0a" : "#ff9500"
    readonly property color rowChosen: dark ? "#454343" : "#e8e8e8"
    readonly property color rowChosenInactive: dark ? "#302f2e" : "#ececec"
    readonly property color selection: Theme.textHighlight
    // Tags: under a title, and the sidebar's buttons for them (ours).
    readonly property color tag: dark ? "#8d9db4" : "#6f7f96"
    readonly property color pill: dark ? "#3a3635" : "#e2e2e1"
    readonly property color pillInk: dark ? "#dedede" : "#3a3a3a"

    readonly property color sidebarHeadingInk: dark ? "#959190" : "#959595"
    readonly property color sidebarChosen: dark ? "#4f4c4a" : "#dddcdb"
    readonly property color sidebarChosenInactive: dark ? "#3e3b39" : "#e7e7e7"

    readonly property color cardFill: dark ? "#2c2823" : "#ffffff"
    readonly property color formRim: dark ? "#3c3833" : "#e8e8e8"
    readonly property color field: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#313030" : "#eeeeee"
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color dim: dark ? "#20000000" : "#2d000000"

    // A list's color as Dark shows it (a file holds the Light one).
    readonly property var darker: ({
        "#FF3B30": "#ff453a", "#FF9500": "#ff9f0a", "#FFCC00": "#ffd60a", "#34C759": "#30d158", "#5AC8FA": "#64d2ff", "#007AFF": "#0a84ff",
        "#5856D6": "#5e5ce6", "#FF2D55": "#ff375f", "#AF52DE": "#bf5af2", "#A2845E": "#ac8e68", "#8E8E93": "#98989d",
    })
    function shown(color) {
        // (No color: All's, which is the text's.)
        if (color === "")
            return text;
        return dark ? (darker[String(color).toUpperCase()] ?? color) : color;
    }

    // macOS 26 Smart List tiles: neutral elevated cards (#363433 Dark / #ffffff Light)
    // carrying a vibrant 26x26 circular icon disc; ONLY the selected tile fills solid
    // with its vivid accent color and flips its disc to white with an accent glyph.
    readonly property var tileAccentsDark: ({ today: "#0a84ff", scheduled: "#ff453a", all: "#5c5c60", flagged: "#ff9f0a", completed: "#636366" })
    readonly property var tileAccentsLight: ({ today: "#007aff", scheduled: "#ff3b30", all: "#4a4a4e", flagged: "#ff9500", completed: "#6e6e73" })
    function tileAccent(key, color) {
        const map = dark ? tileAccentsDark : tileAccentsLight;
        if (map[key]) return map[key];
        return color === "" ? (dark ? "#636366" : "#6e6e73") : shown(color);
    }
    function tile(key, color, chosen) {
        if (chosen) return tileAccent(key, color);
        return dark ? "#363433" : "#ffffff";
    }
    readonly property color tileRim: dark ? "#464443" : "#dfdedd"
    readonly property color tileInk: dark ? "#ffffff" : "#1d1d1f"
    readonly property color tileName: dark ? "#a6a5a3" : "#636366"
}
