pragma Singleton
import QtQuick
import Ambrosia

// Preview's sizes and colors, measured from macOS 27's Preview (2026-11-27,
// a picture and a three-page PDF, each in a window behind the others, in
// Dark: the grays there are an inactive window's). The light colors are
// Files' and Settings', not measured: that Mac stays in Dark.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark

    readonly property int windowRadius: 16
    readonly property int minWidth: 708
    readonly property int minHeight: 300
    // What a new window leaves of the screen: the menu bar above, the Dock
    // below, a little at the sides.
    readonly property int screenTop: 34
    readonly property int screenBottom: 96
    readonly property int screenSide: 20

    // The toolbar: 52 tall, its capsules 36, 7.5 apart and from the edge.
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property real gap: 7.5
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real sidebarButtonX: 95.5
    readonly property real sidebarButtonWidth: 49
    readonly property real titleX: 164.5
    readonly property int titleAfterSidebar: 22
    readonly property real zoomWidth: 110
    readonly property real highlightWidth: 75
    readonly property real actionPdfWidth: 119.5
    readonly property real actionImgWidth: 77.5
    readonly property real infoShareWidth: 74
    // The Markup toolbar under it (measured live on macOS 26 Preview: 36 pt flush strip, hairline at y = 88).
    readonly property int markupBar: 36
    readonly property int markupControl: 30
    readonly property real searchWidth: 288.5

    // The sidebar: 205 wide, flush and full height; thumbnails 159 across
    // in a highlight 171 across that begins right under the toolbar.
    readonly property int sidebarWidth: 205
    readonly property int thumbWidth: 159
    readonly property int thumbPad: 6
    readonly property int thumbLabel: 19
    readonly property int thumbGap: 10
    readonly property int thumbRadius: 6
    readonly property int thumbHighlightRadius: 10

    // A picture opens with 26 of ground above and below it; a PDF's pages
    // are 10 apart with 96 of ground beside them in a new window.
    readonly property int pictureMargin: 26
    readonly property int pageGap: 10
    readonly property int pagesBeside: 96

    // Live active macOS 27.3 Golden Gate Preview true sRGB (Rounds 792, 809).
    readonly property color toolbarFill: dark ? "#31302e" : "#ffffff"
    readonly property color markupFill: dark ? "#31302e" : "#ffffff"
    readonly property color markupInk: dark ? "#afaeac" : "#6c6c6c"
    readonly property color markupDivider: dark ? "#4b4a49" : "#e8e8e8"
    readonly property color markupLit: Theme.accentName === "blue" ? (dark ? "#007aff" : "#0170f5") : Theme.accent.bg
    readonly property color sidebarFill: dark ? "#302b28" : "#f0efee"
    readonly property color sidebarRule: Theme.increaseContrast ? (dark ? "#948f8e" : "#8c8b8a") : (dark ? "#5a5554" : "#dbdad9")
    readonly property color ground: dark ? "#282726" : "#ffffff"
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#7c7a7a" : "#9c9c9c") : (dark ? "#3a3938" : "#e8e8e8")
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color capsule: dark ? "#52504e" : "#fcfcfc"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b2aeac" : "#8c8c8c") : (dark ? "#7f7d7b" : "#e2e2e2")
    readonly property color capsuleRimBottom: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b2aeac" : "#8c8c8c") : (dark ? "#6c6a68" : "#e2e2e2")
    readonly property color capsuleDivider: Theme.increaseContrast ? (dark ? "#b0adab" : "#8a8a8a") : (dark ? "#888583" : "#cfcfcf")
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    // A toolbar glyph and the title: in the window in front, behind, and
    // when what it does can't be done.
    readonly property color glyph: dark ? "#ffffff" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#787776" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#878482" : "#b6b6b6"
    readonly property color title: dark ? "#ececec" : "#484848"
    readonly property color titleInactive: dark ? "#6a6a68" : "#b1b1b1"
    readonly property color subtitle: dark ? "#9e9e9c" : "#808080"
    readonly property color thumbLabelColor: dark ? "#827e7c" : "#959595"
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: Theme.increaseContrast ? (dark ? "#70ffffff" : "#55000000") : (dark ? "#3affffff" : "#22000000")
    readonly property color menuRule: Theme.increaseContrast ? (dark ? "#4cffffff" : "#44000000") : (dark ? "#1fffffff" : "#1a000000")
    readonly property int menuRow: 24
    // Text found in a page, and the one the search is at.
    readonly property color found: "#66ffe100"
    readonly property color foundCurrent: "#b3ff9d0a"

    // The selected thumbnail's highlight: muted slate accent when the document
    // canvas holds focus (true sRGB macOS 26 Preview: #435370 Dark,
    // #a3b0cb Light), dimmed further when inactive.
    function highlight(active) {
        const accent = Theme.accent.bg;
        if (active)
            return dark ? "#435370" : "#a3b0cb";
        return Qt.rgba(accent.r * 0.20 + (dark ? 0.215 : 0.65), accent.g * 0.20 + (dark ? 0.195 : 0.64), accent.b * 0.20 + (dark ? 0.19 : 0.63), 1);
    }
}
