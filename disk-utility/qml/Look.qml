pragma Singleton
import QtQuick
import Ambrosia

// Disk Utility's sizes and colors, measured from macOS 27's (2026-11-28: a
// volume's page and a disk's, both ways of listing, the Erase and First Aid
// sheets and the Info window, with the window behind others, in Dark: the
// grays there are an inactive window's; the front window's are Font Book's,
// which were). The light colors are not measured: that Mac stays in Dark.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark

    readonly property int windowRadius: 16
    readonly property int width: 898
    readonly property int height: 485
    readonly property int minWidth: 780
    readonly property int minHeight: 400

    // The toolbar: 66 tall, its round buttons 36 across from 8 down, each
    // over its name (11 points, centered 54 down). The View button, 46
    // wide, stands 9 after the sidebar and the title 14.5 after that.
    readonly property int toolbar: 66
    readonly property int control: 36
    readonly property int controlY: 8
    readonly property real labelY: 54
    readonly property real edge: 6.5
    readonly property real toolGap: 0
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property int viewAfterSidebar: 8
    readonly property int viewWidth: 49
    readonly property real titleAfterView: 11
    readonly property int volumeWidth: 74

    // The sidebar: 144 wide by default (user-resizable), flush and full height.
    // Its headings 32 tall (the words 23 down, 16 in), rows 32 with the chosen
    // one's fill 10 off each side; at each level 16.0 further in: the chevron
    // at 19.0, the glyph centered at 43, the name at 63. The eject mark is
    // centered 25 from the right.
    readonly property int sidebarWidth: 144
    readonly property int sidebarMinWidth: 144
    readonly property int sidebarMaxWidth: 320
    readonly property int sidebarTop: 53
    readonly property int sidebarRow: 32
    readonly property int sidebarInset: 10
    readonly property real sidebarIndent: 16.0
    readonly property real sidebarChevronX: 19.0
    readonly property real sidebarGlyphX: 43
    readonly property real sidebarTextX: 63
    readonly property real sidebarEjectX: 25.0

    // A page, from the sidebar's edge and the toolbar's foot: 32 in at each
    // side. The picture 64 square 24 down; the name (24 bold) 114.5 in on
    // a baseline 46 down, the two lines under it on 61.5 and 78.5; the
    // capacity's box 120 by 40 at the right, 34.5 down. A rule 111.5
    // down. The bar 24 tall 139 down (2 in at the left, 6 at the right),
    // its legend's squares 10 across 174 down in columns 261 apart, each
    // name 16.5 after its square and its size 21 under. The table 57 under
    // the legend's last row: rows 31 apart, its halves split by a rule that
    // stops 10 short of top and bottom.
    readonly property int pad: 32
    readonly property int padRight: 31
    readonly property int iconY: 24
    readonly property int icon: 64
    readonly property real titleX: 114.0
    readonly property real titleBase: 46
    readonly property real subtitleBase: 63.5
    readonly property real thirdBase: 79.5
    readonly property real boxY: 34.5
    readonly property int boxWidth: 120
    readonly property int boxHeight: 39
    readonly property real ruleY: 111.5
    readonly property int barY: 139
    readonly property int barHeight: 24
    readonly property int barInsetLeft: 2
    readonly property int barInsetRight: 6
    readonly property int legendY: 174
    readonly property int legendColumn: 261
    readonly property int legendRow: 46
    readonly property int tableAfterLegend: 57
    readonly property int tableRow: 31
    readonly property int tablePad: 10

    // A sheet with a form (Erase): 485 wide, the picture 64 at 19, 19, the
    // words from 91; a field 256 by 24 from 145, its name ending at 138;
    // buttons 70 by 24, 12 apart, 19 from the right and the bottom. An
    // alert (First Aid): 260 wide, the picture at 19, 19, its words from 21
    // at 99 down, its two buttons 110 by 28 side by side.
    readonly property int sheetWidth: 485
    // The Save sheet of a new image, a Mac's small one (370 wide there;
    // 60 wider here, for the longest choice of its form): Save As and
    // Where 26 tall from 99 to 39 short of the right, 19 and 55 down, their
    // names ending at 93; a rule 18 under them; buttons 79 by 26, 8 apart,
    // 19 from the right and 18 from the foot, a rule 21 over them.
    readonly property int saveWidth: 431
    readonly property color saveRule: dark ? "#4e4945" : "#e8e8e8"
    readonly property int sheetRadius: 16
    readonly property int alertWidth: 260
    readonly property int alertRadius: 26

    // The Info window: 480 by 302 under a title bar 32 tall, rows 19
    // apart, every other one on a band; a name from 18, what it is from 258.
    readonly property int infoWidth: 480
    readonly property int infoHeight: 302
    readonly property int infoRadius: 16
    readonly property int titleBar: 32
    readonly property int infoRow: 19

    readonly property color toolbarFill: dark ? "#2e2d2c" : "#ffffff"
    readonly property color sidebarFill: dark ? "#302a26" : "#f1f0ef"
    readonly property color sidebarCardRim: dark ? "#20ffffff" : "#12000000"
    readonly property color ground: dark ? "#262322" : "#ffffff"
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#8b8786" : "#8c8c8a") : (dark ? "#4d4948" : "#dbdbd9")
    readonly property color toolbarHairline: Theme.increaseContrast ? (dark ? "#7c7b79" : "#9c9c9c") : (dark ? "#383735" : "#e8e8e8")
    readonly property color rule: Theme.increaseContrast ? (dark ? "#82807f" : "#9c9c9c") : (dark ? "#464443" : "#e8e8e8")
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")
    readonly property color capsule: dark ? "#504f4d" : "#fcfcfc"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#aeacab" : "#8c8c8c") : (dark ? "#7b7978" : "#e0e0e0")
    readonly property color capsuleRimBottom: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#b2b0af" : "#8c8c8c") : (dark ? "#6c6a68" : "#e0e0e0")
    readonly property color capsuleDivider: Theme.increaseContrast ? (dark ? "#aeadaa" : "#8a8a8a") : (dark ? "#858482" : "#cfcfcf")
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    // A toolbar glyph, its name and the title: in the window in front,
    // behind, and when what it does can't be done.
    readonly property color glyph: dark ? "#ffffff" : "#000000"
    readonly property color glyphInactive: dark ? "#7a7878" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#848382" : "#b6b6b6"
    readonly property color glyphOffInactive: dark ? "#555454" : "#d9d9d9"
    readonly property color toolLabel: dark ? "#9f9e9e" : "#7d7d7d"
    readonly property color toolLabelInactive: dark ? "#696868" : "#b9b9b9"
    readonly property color toolLabelOff: dark ? "#696867" : "#c5c5c5"
    readonly property color toolLabelOffInactive: dark ? "#505050" : "#d6d6d6"
    readonly property color title: dark ? "#ececec" : "#575757"
    readonly property color titleInactive: dark ? "#696868" : "#b1b1b1"
    // What a page says.
    readonly property color text: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color note: dark ? "#a5a4a4" : "#8b8b8b"
    readonly property color faint: dark ? "#8c8b8a" : "#717171"
    readonly property color boxRim: dark ? "#a6a5a4" : "#8b8b8b"
    readonly property color tableFill: dark ? "#312e2d" : "#ffffff"
    readonly property color tableRim: Theme.increaseContrast ? (dark ? "#b4b4b4" : "#858585") : (dark ? "#808080" : "#d1d1d1")
    // The bar: true sRGB borders and fills measured from live macOS 26 Disk Utility (Dark & Light).
    readonly property var partColors: dark
        ? ({ blue: "#19adf8", red: "#ff3a30", orange: "#ff9500", yellow: "#fbd300", green: "#2fd157", purple: "#c163f0", pink: "#f85396", teal: "#39cbd1", other: "#b2b2b2" })
        : ({ blue: "#17a1e9", red: "#e8382d", orange: "#ee8414", yellow: "#e6b800", green: "#2faa4a", purple: "#9a4ad0", pink: "#e23a78", teal: "#2aa3ab", other: "#686868" })
    readonly property var partFills: dark
        ? ({ blue: "#276d97", other: "#797878" })
        : ({ blue: "#19adf8", other: "#8f8f8f" })
    function partLine(name) {
        return name === "free" ? tableRim : partColors[name] ?? partColors.other;
    }
    function partFill(name) {
        if (name === "free")
            return tableFill;
        if (partFills[name])
            return partFills[name];
        const line = Qt.color(partColors[name] ?? partColors.other);
        if (!dark)
            return line;
        const under = Qt.color(ground);
        return Qt.rgba((line.r + under.r) / 2, (line.g + under.g) / 2, (line.b + under.b) / 2, 1);
    }

    readonly property color sidebarHeading: dark ? "#837e7b" : "#949392"
    readonly property color sidebarHeadingInactive: dark ? "#666360" : "#b9b9b9"
    readonly property color sidebarText: dark ? "#ffffff" : "#000000"
    readonly property color sidebarTextInactive: dark ? "#bfbcba" : "#757575"
    readonly property color sidebarDim: dark ? "#696460" : "#ababaa"
    readonly property color sidebarDimInactive: dark ? "#605b59" : "#c7c7c7"
    readonly property color sidebarGlyph: Theme.accent.bg
    readonly property color sidebarChevron: dark ? "#a5a19e" : "#706f6e"
    readonly property color sidebarEject: dark ? "#575553" : "#bfbfbf"
    readonly property color sidebarGlyphInactive: dark ? "#a2a09e" : "#a4a4a4"
    readonly property color sidebarChosen: Theme.accentName === "blue" ? (dark ? "#007aff" : "#0170f5") : Theme.accent.bg
    readonly property color sidebarChosenInactive: dark ? "#52504e" : "#d5d4d4"

    readonly property color sheetFill: dark ? "#2b2827" : "#ffffff"
    readonly property color alertFill: dark ? "#3e3e3b" : "#efefee"
    readonly property color sheetRim: dark ? "#737271" : "#ffffff"
    readonly property color formRim: dark ? "#2b2827" : "#ffffff"
    readonly property color formPush: dark ? "#3e3b3a" : "#efefef"
    readonly property color dim: dark ? "#20000000" : "#2d000000"
    readonly property color field: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: dark ? "#3c3733" : "#eeeeee"
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#2b6e9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color logFill: dark ? "#1d1c1b" : "#f7f7f7"

    readonly property color infoBar: dark ? "#31302e" : "#ffffff"
    readonly property color infoGround: dark ? "#282726" : "#ffffff"
    readonly property color infoBand: dark ? "#343332" : "#f4f5f5"
    readonly property color infoHairline: dark ? "#3a3938" : "#e8e8e8"
    readonly property color infoTitle: dark ? "#a6a5a4" : "#565656"
    readonly property color infoText: dark ? "#e2e1e1" : "#2c2c2c"
    readonly property color infoScrollTrack: dark ? "#343332" : "#f5f5f5"
    readonly property color infoScrollThumb: dark ? "#abaaaa" : "#858585"
    readonly property color infoScrollCorner: dark ? "#363433" : "#fafafa"
}
