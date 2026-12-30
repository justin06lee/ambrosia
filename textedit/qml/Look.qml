pragma Singleton
import QtQuick
import Ambrosia
import TextEditor

// TextEdit's sizes and colors, measured from macOS 27's TextEdit
// (2026-11-27: a plain text and a rich text document, each in a window
// behind the others, in Dark). The light colors are not measured (that Mac
// stays in Dark): they are Files' and Settings', and the format bar's by
// eye from them.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark
    // The paper under the text is dark too: View ▸ Use Dark Background
    // for Windows, which a Mac's TextEdit has in Dark. Switched off, the
    // text is on white as in Light; the bars and the ruler stay dark.
    readonly property bool paperDark: dark && Prefs.darkBackground

    readonly property int windowRadius: 16
    // A new document's window, plain and rich, and how much of a rich
    // one isn't its text (RTF's \vieww and \viewh say the rest).
    readonly property int plainWidth: 673
    readonly property int plainHeight: 439
    readonly property int richWidth: 603
    readonly property int richHeight: 505
    readonly property int viewAside: 27
    readonly property int viewAbove: 85
    readonly property int minWidth: 320
    readonly property int richMinWidth: 585
    readonly property int minHeight: 180

    // The title bar, the format bar under it (no line between them), the
    // ruler under that: where each ends, from the window's top.
    readonly property real titleBar: 32.5
    readonly property real formatBar: 68.0
    readonly property real ruler: 100.5
    readonly property int lightsX: 9
    readonly property int lightsY: 9
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real titleIconX: 84.5
    readonly property real titleX: 102

    // The format bar's controls: 20 tall from 40 down, corners 6.
    readonly property int controlY: 40
    readonly property int control: 20
    readonly property int controlRadius: 6

    // The ruler: its line at 83, a mark every centimetre (28.35) from 5,
    // the longer ones with their number every second one.
    readonly property real rulerLine: 83
    readonly property real rulerOrigin: 5.5
    readonly property real centimetre: 28.35
    readonly property real inch: 72

    // The text's own margins: rich text starts at the ruler's zero.
    // FreeType's unhinted Helvetica adds 1 pt headroom over CoreText's
    // ascender, so -1.0 pt places line 1 at exact y=204..222 px (2x).
    readonly property int richInset: 5
    readonly property real richTopInset: -1.0
    readonly property int plainInset: 10

    // Live active macOS 27.3 Golden Gate TextEdit true sRGB (Round 791).
    readonly property color bar: dark ? "#2d2c2c" : "#ffffff"
    readonly property color barLine: dark ? "#383735" : "#e8e8e8"
    readonly property color controlFill: dark ? "#4b4a4a" : "#ececec"
    readonly property color controlChosen: Theme.accentName === "blue" ? (dark ? "#1882ff" : "#0072f9") : Theme.accent.bg
    readonly property color controlPressed: dark ? "#525150" : "#dcdcdc"
    readonly property color segmentRule: dark ? "#908e8d" : "#b5b5b5"
    readonly property color field: dark ? "#1a1a19" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8a8988" : "#8c8c8c") : (dark ? "#41403f" : "#e6e6e6")
    readonly property color fieldButton: dark ? "#3f3e3e" : "#ececec"
    readonly property color glyph: dark ? "#efefef" : "#555555"
    readonly property color glyphDim: dark ? "#8a8888" : "#acacac"
    readonly property color controlText: dark ? "#efefef" : "#525252"
    readonly property color rulerFill: dark ? "#242322" : "#ffffff"
    readonly property color rulerMark: dark ? "#636261" : "#c5c5c5"
    readonly property color rulerEdgeTop: Theme.increaseContrast ? (dark ? "#7d7c7a" : "#9c9c9c") : (dark ? "#3f3e3c" : "#e9e9e9")
    readonly property color rulerEdge: Theme.increaseContrast ? (dark ? "#767676" : "#9c9c9c") : (dark ? "#323232" : "#e9e9e9")
    readonly property color rulerNumber: dark ? "#e2e1e1" : "#444444"
    readonly property color marker: dark ? "#a5a5a4" : "#8a8a8a"
    readonly property color page: paperDark ? "#1e1e1e" : "#ffffff"
    // Wrap to Page, measured from macOS 27's TextEdit in Dark (2026-11-28):
    // pages from the window's left edge, 5 apart, the paper's margins an
    // inch; nothing marks a page in Dark but a hairline box one out from
    // its text's rectangle, the ground the page's own color. In Light a
    // Mac's pages are white on gray (its colors here are ours, unmeasured).
    readonly property real pageGap: 5
    readonly property real pageMargin: 72
    readonly property color desk: paperDark ? "#1e1e1e" : "#e7e7e7"
    readonly property color pageLine: paperDark ? "#555555" : "#b3b3b3"
    readonly property color text: paperDark ? "#ffffff" : "#000000"
    readonly property color title: dark ? "#c4c3c2" : "#484848"
    readonly property color titleInactive: dark ? "#6f6d6c" : "#b1b1b1"
    readonly property color titleNote: dark ? "#9c9b99" : "#b0b0b0"
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#33ffffff" : "#26000000")
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: Theme.increaseContrast ? (dark ? "#70ffffff" : "#55000000") : (dark ? "#3affffff" : "#22000000")
    readonly property color menuRule: Theme.increaseContrast ? (dark ? "#4cffffff" : "#44000000") : (dark ? "#1fffffff" : "#1a000000")
    readonly property int menuRow: 24
    // Selected text in the window in front, and behind.
    // Opaque, the accent color over the page: the selection is colored
    // twice over, by the TextEdit and under it (kit/selection.h).
    readonly property color selection: Qt.tint(page, Qt.alpha(Theme.accent.bg, paperDark ? 0.55 : 0.3))
    readonly property color selectionInactive: paperDark ? "#505050" : "#d9d9d9"

    // The colors the text color well offers: black is the text's own
    // color (white in Dark, as a Mac's TextEdit shows it).
    readonly property var textColors: [
        "#000000", "#424242", "#7a7a7a", "#a9a9a9", "#d6d6d6", "#ffffff", "#941100", "#945200",
        "#ff2600", "#ff9300", "#fffb00", "#8efa00", "#00f900", "#00fdff", "#0096ff", "#0433ff",
        "#ff7e79", "#ffd479", "#fffc79", "#d4fb79", "#73fa79", "#73fdff", "#76d6ff", "#7a81ff",
        "#941751", "#531b93", "#011993", "#005493", "#009193", "#009051", "#4f8f00", "#929000",
        "#ff40ff", "#9437ff", "#d783ff", "#ff8ad8", "#ff2f92", "#aa7942", "#fff5d6", "#d5e8d4",
    ]
    // A highlighter's colors; none is the first.
    readonly property var highlights: ["", "#fff176", "#b9f18c", "#a5d8ff", "#ffb3d1", "#d7b8ff", "#ffc98a"]

    // A length on the device's own pixels: 32.5 is 33 at 1x, itself at 2x.
    function snap(length, ratio) {
        return Math.round(length * ratio) / ratio;
    }
}
