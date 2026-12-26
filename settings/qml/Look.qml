pragma Singleton
import QtQuick
import Ambrosia

// System Settings' measurements, read from this Mac's System Settings
// (macOS 26) through the accessibility API and its 2x pictures, in points
// (docs/settings/FRAME.md), and the window colors it paints, light and
// dark. Text, accent and window-control colors come from the theme.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark

    // The window: as wide as macOS 27.2.1 System Settings, which only grows taller.
    readonly property int windowWidth: 740
    readonly property int windowHeight: 620
    readonly property int minHeight: 420
    readonly property int windowRadius: 16

    // The flush Liquid Glass sidebar (macOS 27.2.1): 232 pt wide with a crisp
    // vertical hairline along its right edge.
    readonly property int sidebarInset: 0
    readonly property int sidebarWidth: 232
    readonly property int sidebarRadius: 0
    // Its search field and list, in the window's points.
    readonly property int searchX: 10
    readonly property int searchY: 61
    readonly property int searchWidth: 212
    readonly property int searchHeight: 28
    readonly property int searchGlyphX: 20
    readonly property int searchTextX: 40
    readonly property int listTop: 98
    readonly property int row: 32
    readonly property int groupGap: 13
    readonly property int rowX: 10                // the selection's left
    readonly property int rowWidth: 212
    readonly property int rowRadius: 8
    readonly property int rowIconX: 18
    readonly property int rowLabelX: 44
    readonly property int icon: 20
    readonly property int largeRowIcon: 26
    readonly property real iconRadius: 4.5

    // Traffic lights, in the sidebar's top corner: centred in the toolbar
    // band, as far from the panel's edge as from the window's top.
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    // The toolbar: a band 52 tall over the content, the back and forward
    // capsule at (240, 8) and the pane's name after it.
    readonly property int toolbar: 52
    readonly property int navX: 240
    readonly property int navY: 8
    readonly property int navWidth: 73
    readonly property int control: 36
    readonly property int titleX: 325

    // The content: boxes 20 in from the sidebar's column and 20 from the window's
    // right edge (measured from macOS 26 System Settings: card x=252..720).
    readonly property int contentX: 232
    readonly property int margin: 20
    readonly property int displayBand: 158     // Displays' band, under the toolbar
    readonly property int boxWidth: 468
    readonly property int boxRadius: 12
    readonly property int boxGap: 10
    readonly property int boxPadding: 10
    readonly property int headingAbove: 20     // plus the gap between boxes
    readonly property int headingTop: 12       // a page that starts with a heading
    readonly property int textRow: 36          // a row of text, or a switch
    readonly property int controlRow: 37       // a row holding a 24 tall control
    readonly property int navRow: 48           // a row that opens a page (49pt pitch w/ 1pt hairline)
    readonly property real navIconX: 12.5      // from the box's left (macOS 27.3: 12.5pt)
    readonly property int navLabelX: 48
    readonly property real chevronRight: 9.5   // from the box's right
    // A parent pane's header: 164 tall starting 12 below the toolbar (y=64..228,
    // About card at y=238), 51 pt icon at y=25.5, title at y=85, description at y=112.5.
    readonly property int headerHeight: 164
    readonly property int headerIcon: 49
    readonly property real headerIconY: 26.0
    readonly property real headerTitleY: 85.5
    readonly property real headerTextY: 112.5
    readonly property int headerTextWidth: 446
    readonly property int helpGap: 20

    // Controls (measured live at 2x Retina on macOS 27.2.1)
    readonly property int switchWidth: 36
    readonly property int switchHeight: 16
    readonly property int switchKnob: 21      // 13 tall, 1.5 in from the track's edge
    readonly property int switchLargeWidth: 44
    readonly property int switchLargeHeight: 20
    readonly property int switchLargeKnob: 26  // 16 tall
    readonly property int popupHeight: 24
    // A list typed into (Wi-Fi's DNS servers): four 24 rows, a 24 bar of + and −.
    readonly property int editListRows: 4
    readonly property int editListRow: 24
    readonly property int editListBar: 24
    // A pop-up's up-down chevrons on a 20 circle, 3.5 from its right and
    // 12.5 after its text (Sound's Alert sound, Wi-Fi's Other…).
    readonly property int popupChevronWidth: 20
    readonly property int popupChevronHeight: 20
    readonly property real popupEnd: 3.5
    readonly property real popupTextGap: 12.0
    readonly property int sliderKnobWidth: 20
    readonly property int sliderKnobHeight: 16
    readonly property int sliderTrack: 6
    readonly property int sliderWidth: 200
    readonly property int segmented: 24
    readonly property int segmentedRadius: 6
    readonly property int check: 16
    readonly property real checkRadius: 4.5
    readonly property int tableHeader: 28
    readonly property int tableRow: 24
    readonly property int tableNameWidth: 291
    readonly property int help: 24
    readonly property int footerSpacing: 8
    readonly property int menuRow: 24

    // Colors, light and dark (neutral Dark base subtly tinted from Theme.wallpaperColor when wallpaperTint is on).
    readonly property color window: dark ? Theme.tintGround("#242323", 0.018, dark) : "#ffffff"
    readonly property color titleInk: dark ? "#ecebeb" : "#575756"
    readonly property color sidebar: dark ? "#2f2a27" : "#f0efee"
    // The sidebar as glass (the window in front, where the compositor has
    // our effect): its color over what shows through.
    readonly property color sidebarGlass: Theme.reduceTransparency ? sidebar : Qt.rgba(sidebar.r, sidebar.g, sidebar.b, dark ? 0.88 : 0.90)
    readonly property color sidebarRim: Theme.increaseContrast ? (dark ? "#8c8785" : "#8c8b8b") : (dark ? "#4e4a48" : "#dad9d9")
    readonly property color search: dark ? "#66615d" : "#eeedec"
    readonly property color selectionInactive: dark ? "#4a4949" : "#e0e0e0"
    // Under a sheet the sidebar's labels fade to this, its icons and search
    // to the second, and the selection is this gray (dark measured on the
    // Mac, light a guess).
    readonly property real sheetFade: 0.12
    readonly property real sheetFadeIcon: 0.2
    readonly property color selectionUnderSheet: dark ? "#333232" : "#eeeeee"
    readonly property color box: dark ? Theme.tintGround("#2d2d2c", 0.018, dark) : "#f8f8f8"
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#807e7d" : "#969696") : (dark ? "#393837" : "#eeeeee")
    readonly property color capsule: dark ? "#484644" : "#fcfcfb"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#a4a2a0" : "#8c8c8c") : (dark ? "#676664" : "#ffffff")
    readonly property color capsuleDivider: Theme.increaseContrast ? (dark ? "#a8a6a5" : "#8a8a8a") : (dark ? "#7e7c7b" : "#cfcfcf")
    readonly property color lightInactive: dark ? "#54544f" : "#e0e0e0"
    // A control's face: a button, a pop-up's chevrons, a segment not chosen.
    readonly property color face: dark ? "#403f3d" : "#e7e7e7"
    readonly property color windowFace: dark ? "#383737" : "#efefef"
    readonly property color faceDisabled: dark ? "#373634" : "#efefef"
    readonly property color inkDisabled: dark ? "#6e6d6d" : "#b8b8b8"
    readonly property color facePressed: dark ? "#4a4948" : "#d8d8d8"
    // A push button's corners, not a capsule's.
    readonly property int pushRadius: 6
    readonly property color track: dark ? "#464443" : "#e3e3e3"
    readonly property color accentBlue: Theme.accentName === "blue" ? (dark ? "#127eff" : "#0078fa") : Theme.accent.bg
    readonly property color sidebarSelected: Theme.accentName === "blue" ? (dark ? "#007aff" : "#0170f5") : Theme.accent.bg
    readonly property color switchOff: dark ? "#454342" : "#e1e1e1"
    // On, under a sheet (the window drawn inactive): gray, not the accent;
    // dark measured through the sheet's dim, light a guess.
    readonly property color switchInactive: dark ? "#565555" : "#cbcbcb"
    readonly property color knob: "#ffffff"
    readonly property color connected: dark ? "#6ad667" : Theme.color.palette.green // Wi-Fi's dot
    readonly property color notConnected: dark ? "#f45754" : Theme.color.palette.red // Network's
    readonly property color connecting: Theme.color.palette.yellow
    // Displays: seamless window ground across the top band with a delicate 0.5 pt
    // divider rule matching macOS 27.3 Golden Gate Displays.
    readonly property color bandTop: dark ? "#242322" : "#fefefe"
    readonly property color bandBottom: dark ? "#31302e" : "#f5f5f5"
    readonly property color band: bandTop
    readonly property color bandRule: Theme.increaseContrast ? (dark ? "#82807e" : "#969696") : (dark ? "#3f3e3c" : "#e9e9e9")
    // Wallpaper: crisp rounded 8 pt tiles with clean selection ring.
    readonly property color tileRing: dark ? "#78ffffff" : "#c8c8c8"
    readonly property int tileRadius: 8
    // A sheet: its fill, the dark line round it, the lighter rim inside
    // that, and the rule over its buttons. Dark measured on the Mac's
    // Bluetooth sheet; light, not yet captured, is white like the window.
    // A sheet taller than the window allows (Wi-Fi's Advanced…) runs from
    // the toolbar's foot to this far above the window's, its page scrolling.
    readonly property int sheetBelow: 41
    readonly property color sheet: dark ? "#262423" : "#ffffff"
    readonly property color sheetOutline: dark ? "#080808" : "#18000000"
    readonly property color sheetRim: Theme.increaseContrast ? (dark ? "#848281" : "#8c8c8c") : (dark ? "#3c3a39" : "#ffffff")
    readonly property color sheetRule: Theme.increaseContrast ? (dark ? "#7a7775" : "#9c9c9c") : (dark ? "#34312f" : "#f5f5f5")
    readonly property color focusRing: Theme.accentName === "blue"
        ? (dark ? "#296c99" : "#97b7fb")
        : Qt.rgba(Theme.accent.bg.r, Theme.accent.bg.g, Theme.accent.bg.b, dark ? 0.50 : 0.42)
    readonly property color tileWindow: dark ? "#201f1f" : "#ffffff"
    readonly property color helpFace: dark ? "#383737" : "#efefef"
    readonly property color menu: dark ? "#312d29" : "#f5f5f5"
    readonly property color menuRim: Theme.increaseContrast ? (dark ? "#8c8a88" : "#8c8c8c") : (dark ? "#4a4846" : "#d8d8d8")
    readonly property color menuRule: Theme.increaseContrast ? (dark ? "#7c7a79" : "#9c9c9c") : (dark ? "#3f3d3c" : "#e0e0e0")
    // A table across the foot of a box (Sound's devices): its fill, the rule
    // under its header, a row chosen while the table hasn't the focus.
    readonly property color tableFill: dark ? "#3a3938" : "#f1f1f1"
    readonly property color tableRule: Theme.increaseContrast ? (dark ? "#82807f" : "#969696") : (dark ? "#3e3d3c" : "#e5e5e5")
    readonly property color tableChosen: dark ? "#686767" : "#e3e3e3"

    // The pane icons' colors: each a rounded square lit from above, as
    // macOS 27.3 Golden Gate System Settings paints them (true sRGB top, bottom).
    readonly property var tints: ({
        blue: ["#0291ff", "#0085f9"],
        green: ["#41cf62", "#34c357"],
        gray: ["#9b9ba1", "#8b8b91"],
        black: ["#080808", "#000000"],
        cyan: ["#32c5f4", "#12aae2"],
        red: ["#ff3d41", "#f9353c"],
        orange: ["#ffa126", "#f58200"],
        pink: ["#ff426b", "#f42553"],
        indigo: ["#6a5eff", "#5f54f0"],
        purple: ["#bf47e5", "#9d25d1"],
        teal: ["#1ec8f1", "#03bbe3"],
        mint: ["#1fd6bf", "#06c8b4"],
        white: ["#f8f8f8", "#ececec"],
    })
}
