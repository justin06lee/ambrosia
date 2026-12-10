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

    readonly property int windowRadius: 26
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
    readonly property int titleAfterSidebar: 21
    readonly property real searchWidth: 257.5
    readonly property real sizeWidth: 154
    readonly property real segment: 35.33
    readonly property real segmentFace: 32
    readonly property real stylesWidth: 129

    // The sidebar: 150 wide, flush and full height. Its headings 32 tall
    // (the words 22 down), rows 32 with the chosen one's fill 10 off each
    // side; a glyph at 22, the name at 47.5.
    readonly property int sidebarWidth: 150
    readonly property int sidebarTop: 40
    readonly property int sidebarRow: 32
    readonly property int sidebarInset: 10
    readonly property real sidebarGlyphX: 22
    readonly property real sidebarTextX: 47.5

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
    readonly property int infoPad: 17

    // A font file's preview: 500 by 432 under a title bar 32 tall; two
    // pop-ups 230 by 24 at 16, 48; the buttons' bar 45 tall.
    readonly property int previewWidth: 500
    readonly property int previewHeight: 432
    readonly property int previewRadius: 16
    readonly property int titleBar: 32
    readonly property int previewBar: 45

    readonly property color toolbarFill: dark ? "#2d2d2c" : "#f7f7f7"
    readonly property color sidebarFill: dark ? "#2f2b28" : "#f2f2f2"
    readonly property color sidebarRule: dark ? "#464342" : "#e0e0e0"
    readonly property color ground: dark ? "#242322" : "#ffffff"
    readonly property color hairline: dark ? "#383735" : "#e6e6e6"
    readonly property color cardFill: dark ? "#2e2e2e" : "#f6f6f6"
    readonly property color cardRim: dark ? "#474747" : "#e4e4e4"
    readonly property color sampleFill: dark ? "#2b2827" : "#f8f8f8"
    readonly property color sampleRim: dark ? "#494745" : "#e4e4e4"
    readonly property color band: dark ? "#313030" : "#f5f6f6"
    readonly property color headerRule: dark ? "#504d4c" : "#e0e0e0"
    readonly property color rim: dark ? "#33ffffff" : "#26000000"
    readonly property color capsule: dark ? "#454342" : "#ffffff"
    readonly property color capsuleRim: dark ? "#14ffffff" : "#ffffff"
    readonly property color capsuleDivider: dark ? "#605f5d" : "#e6e6e6"
    readonly property color segmentChosen: dark ? "#5a5958" : "#ececec"
    readonly property color pressed: dark ? "#22ffffff" : "#14000000"
    readonly property color track: dark ? "#595857" : "#e0e0e0"
    readonly property color trackFilled: dark ? "#727271" : "#bcbcbc"
    readonly property color trackFilledActive: dark ? "#aaaaa9" : "#959595"
    readonly property color knob: dark ? "#f8f8f8" : "#ffffff"
    // A toolbar glyph and the title: in the window in front, behind, and
    // when what it does can't be done.
    readonly property color glyph: dark ? "#e3e3e3" : "#545454"
    readonly property color glyphInactive: dark ? "#787776" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#656463" : "#cdcdcd"
    readonly property color title: dark ? "#e9e9e9" : "#2b2b2b"
    readonly property color titleInactive: dark ? "#6a6a68" : "#b1b1b1"
    readonly property color subtitle: dark ? "#a4a4a2" : "#898989"
    // What a view says: a name, what stands under it, a heading.
    readonly property color text: dark ? "#e2e2e2" : "#2b2b2b"
    readonly property color textInactive: dark ? "#a9a9a8" : "#656565"
    readonly property color note: dark ? "#a19f9e" : "#898989"
    readonly property color heading: dark ? "#827d7c" : "#959595"
    readonly property color sidebarHeading: dark ? "#959190" : "#959595"
    readonly property color sidebarHeadingInactive: dark ? "#676362" : "#b9b9b9"
    readonly property color sidebarText: dark ? "#e3e3e3" : "#2b2b2b"
    readonly property color sidebarTextInactive: dark ? "#7c7776" : "#a4a4a4"
    readonly property color sidebarChosen: dark ? "#484342" : "#e2e2e2"
    readonly property color sidebarChosenInactive: dark ? "#3f3a39" : "#e7e7e7"
    readonly property color chosenInactive: dark ? "#464646" : "#e0e0e0"
    readonly property color menu: dark ? "#31302e" : "#f5f5f5"
    readonly property color menuRim: dark ? "#3affffff" : "#22000000"
    readonly property color menuRule: dark ? "#1fffffff" : "#1a000000"
    readonly property int menuRow: 24
    readonly property color previewBarFill: dark ? "#2e2d2c" : "#f7f7f7"
    readonly property color previewGround: dark ? "#2a2726" : "#efefef"
    readonly property color previewRule: dark ? "#424140" : "#dbdbdb"
    readonly property color popUp: dark ? "#3d3a39" : "#ffffff"
    readonly property color popUpOff: dark ? "#33312f" : "#f2f2f2"

    function chosen(active) {
        return active ? Theme.accent.bg : chosenInactive;
    }
}
