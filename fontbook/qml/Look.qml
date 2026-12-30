pragma Singleton
import QtQuick
import Ambrosia

// Font Book's sizes and colors, measured from macOS 27's (2026-11-28: the
// grid, samples and list views, a typeface's page, the info pane and a
// font file's preview, with the window behind others, in Dark: the grays
// there are an inactive window's). The light colors are not measured: that
// Mac stays in Dark.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark

    readonly property int windowRadius: 16
    readonly property int width: 1000
    readonly property int height: 650
    readonly property int minWidth: 640
    readonly property int minHeight: 380

    // The toolbar: 52 tall, its capsules 36, 7 apart and 8 off the edge.
    // From the right: the search, the size slider with the info button in
    // one capsule (154), the views (three faces 32 by 28 in 115).
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property real gap: 7
    readonly property real edge: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property int sidebarButtonX: 106
    readonly property int titleAfterSidebar: 20
    readonly property real searchWidth: 257.5
    readonly property real sizeWidth: 154
    readonly property real segment: 35.33
    readonly property real segmentFace: 32
    readonly property real stylesWidth: 129

    // The sidebar: 150 wide, flush and full height. Its headings 32 tall
    // (the words 22 down), rows 32 with the chosen one's fill 10 off each
    // side; a glyph at 22, the name at 47.5.
    readonly property int sidebarWidth: 150
    readonly property int sidebarTop: 39
    readonly property int sidebarRow: 32
    readonly property int sidebarInset: 10
    readonly property real sidebarGlyphX: 22
    readonly property real sidebarTextX: 46.0

    // The views begin 26 under the toolbar and 26 from the left, and end
    // 43 short of the right (26 and the scroller's 17). A card is 115
    // square with corners of 13, at least 18 from the next; rows of cards
    // 167 apart. A sample's card is 196 tall with a line of 34, 8 from the
    // next. The list's headings are 28 tall; its rows 27 apart, every other
    // one on a band 26 tall, 10 in from each side.
    readonly property int pad: 26
    readonly property int padRight: 43
    readonly property int card: 115
    readonly property int cardRadius: 13
    readonly property int cardGap: 18
    readonly property int cardLabel: 52
    readonly property int sampleGap: 8
    readonly property int header: 28
    readonly property int listRow: 27
    readonly property real listTop: 9.5
    readonly property int listInset: 10
    readonly property int scroller: 17
    readonly property int infoWidth: 250
    readonly property int infoPad: 16

    // A font file's preview: 500 by 432 under a title bar 32 tall; two
    // pop-ups 230 by 24 at 16, 48; the buttons' bar 45 tall.
    readonly property int previewWidth: 500
    readonly property int previewHeight: 432
    readonly property int previewRadius: 16
    readonly property int titleBar: 32
    readonly property int previewBar: 45

    readonly property color toolbarFill: dark ? Theme.tintGround("#2e2d2d", 0.015, true) : "#ffffff"
    readonly property color sidebarFill: dark ? Theme.tintGround("#2c2a29", 0.03, true) : "#f0efef"
    readonly property color sidebarCardRim: dark ? "#20ffffff" : "#12000000"
    readonly property color sidebarRule: Theme.increaseContrast ? (dark ? "#8c8884" : "#8c8b8b") : (dark ? "#4e4a46" : "#dbdada")
    readonly property color ground: dark ? Theme.tintGround("#242323", 0.018, true) : "#ffffff"
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#7c7c7b" : "#9c9c9c") : (dark ? "#383837" : "#e8e8e8")
    readonly property color cardFill: dark ? "#2e2e2e" : "#ffffff"
    readonly property color cardRim: Theme.increaseContrast ? (dark ? "#858585" : "#9c9c9c") : (dark ? "#474747" : "#eaeaea")
    readonly property color glyphBoxRim: Theme.increaseContrast ? (dark ? "#858585" : "#969696") : (dark ? "#474747" : "#e5e5e5")
    readonly property color cardLock: dark ? "#666666" : "#b5b6b6"
    readonly property color sampleFill: dark ? "#2d2b28" : "#ffffff"
    readonly property color sampleRim: dark ? "#4b4946" : "#eaeaea"
    readonly property color sampleSelectedRim: dark ? "#474747" : "transparent"
    readonly property color styleSelectedFill: dark ? "#383838" : "#e9eaea"
    readonly property color styleSelectedRim: dark ? "#545454" : "transparent"
    readonly property color stylePill: dark ? "#2f2c29" : "#fdfdfd"
    readonly property color band: dark ? "#32312f" : "#f4f5f5"
    readonly property color headerRule: Theme.increaseContrast ? (dark ? "#8c8a86" : "#969696") : (dark ? "#514f4b" : "#e6e6e6")
    readonly property color listHeaderFill: dark ? Theme.tintGround("#292827", 0.025, true) : "#ffffff"
    readonly property color listHeaderTopRule: dark ? "#3e3b39" : "#e8e8e8"
    readonly property color listGround: dark ? Theme.tintGround("#242323", 0.018, true) : "#ffffff"
    readonly property color listSecondary: dark ? "#a5a5a4" : "#8b8b8b"
    readonly property color infoFill: dark ? Theme.tintGround("#2c2a29", 0.03, true) : "#f0efee"
    readonly property color infoLeftRule: Theme.increaseContrast ? (dark ? "#8c8784" : "#8c8b8b") : (dark ? "#4e4946" : "#dad9d9")
    readonly property color infoTopRule: Theme.increaseContrast ? (dark ? "#807b79" : "#8c8b8a") : (dark ? "#403b39" : "#dad9d8")
    readonly property color infoRule: Theme.increaseContrast ? (dark ? "#827d7a" : "#969594") : (dark ? "#46413e" : "#dfdedd")
    readonly property color infoHeading: dark ? "#827d7c" : "#939291"
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color capsule: dark ? "#514f4d" : "#fdfdfd"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#a4a3a3" : "#8c8c8c") : (dark ? "#7d7b79" : "#11000000")
    readonly property color capsuleRimBottom: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#a4a3a3" : "#8c8c8c") : (dark ? "#6b6967" : "#11000000")
    readonly property color capsuleDivider: Theme.increaseContrast ? (dark ? "#adaaa9" : "#8a8a8a") : (dark ? "#81807f" : "#cfcfcf")
    readonly property color segmentChosen: dark ? "#666463" : "#eaeaea"
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    readonly property color track: dark ? "#626060" : "#e2e2e2"
    readonly property color trackFilled: dark ? "#727271" : "#bcbcbc"
    readonly property color trackFilledActive: Theme.accentName === "blue" ? (dark ? "#1b7df9" : "#007aff") : Theme.accent.bg
    readonly property color knob: "#ffffff"
    // A toolbar glyph and the title: in the window in front, behind, and
    // when what it does can't be done.
    readonly property color glyph: dark ? "#ffffff" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#8e8e8d" : "#767676"
    readonly property color segmentChosenInactive: dark ? "#e5e5e4" : "#4f4f4f"
    readonly property color glyphOff: dark ? "#656463" : "#cdcdcd"
    readonly property color title: dark ? "#ececec" : "#484848"
    readonly property color titleInactive: dark ? "#6a6a68" : "#b1b1b1"
    readonly property color subtitle: dark ? "#9e9e9c" : "#808080"
    // What a view says: a name, what stands under it, a heading.
    readonly property color text: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color textInactive: dark ? "#a9a9a8" : "#656565"
    readonly property color note: dark ? "#a19f9e" : "#808080"
    readonly property color heading: dark ? "#827d7c" : "#909090"
    readonly property color pageHeading: dark ? "#a5a5a4" : "#8b8b8b"
    readonly property color sidebarHeading: dark ? "#686561" : "#a5a4a4"
    readonly property color sidebarHeadingInactive: dark ? "#676362" : "#b9b9b9"
    readonly property color sidebarText: dark ? "#ffffff" : "#000000"
    readonly property color sidebarTextInactive: dark ? "#7c7776" : "#a4a4a4"
    readonly property color sidebarActive: Theme.accentName === "blue" ? (dark ? "#007aff" : "#0170f5") : Theme.accent.bg
    readonly property color sidebarChosen: dark ? "#504b4b" : "#dddcdc"
    readonly property color sidebarChosenInactive: dark ? "#3f3a39" : "#e7e7e7"
    readonly property color chosenInactive: dark ? "#464646" : "#e0e0e0"
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: dark ? "#3affffff" : "#22000000"
    readonly property color menuRule: dark ? "#1fffffff" : "#1a000000"
    readonly property int menuRow: 24
    readonly property color previewTitleFill: dark ? "#2e2d2c" : "#ffffff"
    readonly property color previewTitleRule: dark ? "#3b3938" : "#e8e8e8"
    readonly property color previewBarFill: dark ? "#2f2b2b" : "#ecebea"
    readonly property color previewGround: dark ? "#2a2726" : "#ffffff"
    readonly property color previewRule: dark ? "#424140" : "#e9e9e9"
    readonly property color previewOuterRim: dark ? "#4a4744" : "#14000000"
    readonly property color popUp: dark ? "#3d3a39" : "#efefef"
    readonly property color popUpOff: dark ? "#33312f" : "#f6f6f6"
    readonly property color cardSelectedFill: dark ? "#2a2a2a" : "#f4f5f5"
    readonly property color cardSelectedRim: dark ? "#434343" : "transparent"
    readonly property color cardSelectedFocusedFill: dark
        ? (Theme.accentName === "blue" ? "#2f425a" : Qt.tint("#242323", Qt.alpha(Theme.accent.bg, 0.30)))
        : (Theme.accentName === "blue" ? "#dcebfd" : Qt.tint("#ffffff", Qt.alpha(Theme.accent.bg, 0.14)))
    readonly property color cardSelectedFocusedRim: dark
        ? (Theme.accentName === "blue" ? "#485b6e" : Qt.tint("#474747", Qt.alpha(Theme.accent.bg, 0.42)))
        : (Theme.accentName === "blue" ? "#a8ccf7" : Qt.alpha(Theme.accent.bg, 0.35))
    readonly property color sampleSelectedFill: dark ? "#282828" : "#f4f5f5"

    function chosen(active) {
        return active ? Theme.accent.bg : chosenInactive;
    }
}
