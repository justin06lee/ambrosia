pragma Singleton
import QtQuick
import Ambrosia

// Finder's measurements, taken from this Mac's Finder (macOS 26) at 2x and
// given in points, and the window colors Files paints, measured the same
// way. Text, accent and window-control colors come from the theme.
// The colors are sRGB: read off pictures of the Mac's screen, which hold
// its display's own values, and taken from those (CONTEXT.md, "Colors
// read off a Mac").
QtObject {
    readonly property bool dark: Theme.dark
    readonly property bool hiContrast: Theme.increaseContrast
    readonly property bool borders: Theme.increaseContrast || Theme.showBorders

    // The window (measured live at 2x Retina on macOS 27.2.1)
    readonly property int windowRadius: 16
    readonly property int minWidth: 520
    readonly property int minHeight: 300

    // The sidebar: flush 175 pt (sidebarInset 8 + sidebarWidth 167) matching macOS 27.3 Finder.
    readonly property int sidebarInset: 8
    readonly property int sidebarWidth: 167
    readonly property int sidebarRadius: windowRadius - sidebarInset
    readonly property int sidebarFirstRow: 44   // top of the first row, from the sidebar's top
    readonly property int sidebarRow: 32
    readonly property int sidebarHeader: 20    // a section title's row
    readonly property int sidebarGap: 12       // between a section and the next title
    readonly property int sidebarIconX: 29     // the glyph's center, from the sidebar's left
    readonly property int sidebarLabelX: 46
    readonly property real sidebarGlyph: 21.5

    // Traffic lights
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    // The toolbar: glass capsules 36 tall, 8 from the top
    readonly property int toolbarTop: 8
    readonly property int control: 36
    readonly property int toolbarGap: 8           // sidebar to the back/forward capsule
    readonly property real navWidth: 73.5
    readonly property real titleGap: 11.5
    readonly property int segment: 36
    readonly property real viewSegment: 39
    readonly property int segmentPillWidth: 35
    readonly property int segmentPill: 28
    readonly property real capsuleGap: 7.5
    readonly property real searchGap: 7.5
    readonly property real groupWidth: 47.5
    readonly property int toolbarGlyph: 20

    // The list (measured live at 2x Retina on macOS 26 Finder, Round 199)
    readonly property int headerTop: 50
    readonly property int headerHeight: 30
    readonly property int rowsTop: 85
    readonly property int row: 20
    readonly property real rowInsetLeft: 10
    readonly property real rowInsetRight: 10
    readonly property int nameText: 47        // from the list's left edge
    readonly property real nameHeaderText: 55.0
    readonly property real disclosureX: 18.5
    readonly property int indent: 15          // each level of an open folder
    readonly property int rowRadius: 8
    readonly property int listIcon: 16
    readonly property int dateColumn: 181
    readonly property int sizeColumn: 97
    readonly property int kindColumn: 121

    // The icon view
    readonly property int iconSize: 64
    readonly property int iconCell: 114
    readonly property int iconTop: 55
    readonly property int iconLeft: 10

    // The column view (measured live at 2x Retina on macOS 27.3 Finder)
    readonly property int columnWidth: 245
    readonly property int columnMin: 120
    readonly property int columnTop: 52      // the dividers' top, under the toolbar
    readonly property int columnRowsTop: 58
    readonly property int columnRow: 22
    readonly property real columnInset: 13   // a selection's left/right inset (pill w=208pt)
    readonly property int columnIcon: 16
    readonly property int columnIconX: 19
    readonly property real columnText: 40.0
    readonly property int columnChevron: 27  // chevron right from column right (inside pill)
    readonly property int previewIcon: 128

    // The gallery view: the item selected, large, over the filmstrip
    readonly property int galleryTop: 52       // the large item's space, under the toolbar
    readonly property real galleryScale: 0.8   // an icon's share of that space
    readonly property int galleryStrip: 64     // the filmstrip, along the bottom
    readonly property int galleryCell: 59
    readonly property int galleryThumb: 48
    readonly property int gallerySelection: 54 // the rounded square behind the one selected
    readonly property int gallerySelectionRadius: 8
    readonly property real galleryStripLeft: 2.5

    // The preview pane, on the right of the gallery view (measured live on macOS 26: 250 pt)
    readonly property int previewPane: 250
    readonly property int previewPaneFoot: 70    // its lower part, on the window's color
    readonly property int previewPaneMinContent: 240 // narrower than this beside it, the pane hides
    readonly property int previewPaneIcon: 50
    readonly property int previewPaneIconX: 9
    readonly property int previewPaneIconY: 71
    readonly property real previewPaneNameX: 68.5
    readonly property int previewPaneNameBase: 93   // baselines, from the window's top
    readonly property int previewPaneKindBase: 113
    readonly property int previewPaneTextX: 10
    readonly property int previewPaneInfoBase: 153
    readonly property int previewPaneRowBase: 175
    readonly property int previewPaneRow: 23
    readonly property int previewPaneValueRight: 10 // the values' right, from the window's right
    // The preview's Information (the gallery's pane and the columns' last),
    // from the Information heading's baseline: the first row's baseline,
    // each row's height (its rule 7 below its baseline), the Tags heading's
    // baseline below the last row's, and the Tags field below that.
    readonly property int previewRowFirst: 22
    readonly property int previewTagsGap: 33
    readonly property real previewFieldTop: 9
    readonly property int previewField: 33
    // The columns' preview: a slot for the picture or page, from the window's
    // top, 3/5 of the height left above the quick actions but no taller than
    // a page; the name's baseline 42 below it, the kind's 20 below that and
    // Information's 24 lower. Narrowed to fit the window, as Finder's.
    readonly property real previewSlotTop: 62.5
    readonly property real previewSlotShare: 0.662
    readonly property real previewSlotAspect: 1.32
    readonly property real previewNameGap: 40.5
    readonly property int previewKindGap: 20
    readonly property real previewInfoGap: 24.0
    readonly property int previewColumnWidth: 243
    readonly property int previewColumnMin: 200
    // The quick actions under a preview, in its last 70 points: buttons 76
    // apart, centred, each a glyph and its name.
    readonly property int quickActionPitch: 76
    readonly property real quickActionGlyph: 24.0 // its middle, from the foot's top
    readonly property real quickActionBase: 51.5

    readonly property int pathBar: 28
    // The status bar under it (View ▸ Show Status Bar): measured 28 pt exact on macOS 26.
    readonly property int statusBar: 28
    // Another app's Open or Save panel: measured from live macOS 27.3 NSOpenPanel & expanded NSSavePanel.
    readonly property int panelSidebarWidth: 159
    readonly property int panelBar: 65
    readonly property int panelName: 103

    // Search: the toolbar's field (Finder's search button opened), its
    // suggestions, the token a suggestion makes, and the scope bar's two
    // rows under the toolbar ("Search: This Mac “Folder”", "Kind is Any")
    readonly property int searchField: 240
    readonly property int searchRing: 3
    readonly property int searchGlyphX: 16    // the magnifier's center, from the field's left
    readonly property int searchTextX: 32
    readonly property int searchClearX: 20    // the clear button's center, from the field's right
    readonly property int searchClear: 14
    readonly property int suggestHeight: 117
    readonly property int tokenHeight: 14
    readonly property int scopeTop: 52        // under the toolbar
    // The tab bar (TabBar.qml): a strip under the toolbar, its capsule's
    // fill, the tab in front, the rim and the hairlines between tabs.
    readonly property int tabTop: 52
    readonly property int tabStrip: 36
    readonly property int scopeRow: 32
    readonly property int scopeX: 7           // criteria row, from the content's left
    readonly property real scopeLabelX: 10.5  // "Search:" row, from the content's left
    readonly property int scopePill: 20
    readonly property int popupButton: 20
    readonly property int menuRow: 24
    // The shortcut menu: its least width, and the row of tag colors (dots,
    // the gap between them, the row with the line under it that says what a
    // click does).
    readonly property int contextMenuWidth: 220
    // Spring-loaded folders: how long a drag rests on a folder before it
    // blinks (a Mac's default), and each half of a blink.
    readonly property int springDelay: 500
    readonly property int springBlink: 75
    readonly property int contextTagDot: 17
    readonly property int contextTagGap: 9
    readonly property int contextTagRow: 46

    // Quick Look's panel and the Info window (macOS 27.3 Quick Look 22pt outer / 16pt inner)
    readonly property int lookRadius: 22
    readonly property int lookInnerRadius: 16
    readonly property int infoRadius: 16
    readonly property int infoWidth: 265

    // The progress window: unified frameless card, a row per copy/move (macOS 27.3 true sRGB, 404×88 pt for 1 job).
    readonly property int progressWidth: 404
    readonly property int progressTitleBar: 24
    readonly property int progressRow: 64
    readonly property int progressMargin: 62
    readonly property int progressBar: 8
    readonly property int progressStop: 11

    // Tags: the dots by a name (10 points, each further tag 5 to the left),
    // their fill and rim the same in light and dark; Get Info's tokens.
    readonly property int tagDot: 10
    readonly property int tagStep: 5
    readonly property var tagFill: ({ red: "#f77874", orange: "#f9b16b", yellow: "#fbd857", green: "#8ada88",
                                      blue: "#64acff", purple: "#d86bf0", gray: "#bababe" })
    readonly property var tagRim: ({ red: "#ef5651", orange: "#f39e41", yellow: "#f5ca1b", green: "#68d166",
                                     blue: "#3a94fa", purple: "#cb45e7", gray: "#a2a2a7" })
    function sidebarTagColor(name) {
        if (!name) return "transparent";
        if (name === "red") return dark ? "#ff6e62" : "#f72113";
        if (name === "orange") return dark ? "#ffc600" : "#f68e00";
        if (name === "yellow") return dark ? "#fff700" : "#f4c300";
        return Theme.color.palette[name] ?? name;
    }
    // A token is its tag's color, darker in dark and lighter in light; a tag
    // without a color is grey.
    function tagToken(name) {
        const rim = tagRim[name];
        if (!rim)
            return dark ? "#54544f" : "#e4e4e4";
        const c = Qt.color(rim);
        return dark ? Qt.rgba(c.r * 0.9, c.g * 0.9, c.b * 0.9, 1)
                    : Qt.rgba(c.r + 0.35 * (1 - c.r), c.g + 0.35 * (1 - c.g), c.b + 0.35 * (1 - c.b), 1);
    }
    function tagTokenText(name) {
        return !tagRim[name] ? Theme.color.label.primary : dark ? "#ffffff" : "#1c1c1c";
    }

    // Window colors, light and dark (true sRGB measured live at 2x Retina on
    // active macOS 27.3 Golden Gate Finder; Dark surfaces follow wallpaper tinting).
    readonly property color content: dark ? Theme.tintGround("#242323", 0.02, true) : "#ffffff"
    readonly property color sidebar: dark ? Theme.tintGround("#2c2a29", 0.035, true) : "#f0efee"
    readonly property color sidebarAccent: Theme.accentName === "blue" ? (dark ? "#009bff" : "#0077f8") : Theme.accent.bg
    // The sidebar as glass (the window in front, where the compositor has
    // our effect): its color over what shows through.
    readonly property color sidebarGlass: Theme.reduceTransparency ? sidebar : Qt.rgba(sidebar.r, sidebar.g, sidebar.b, dark ? 0.78 : 0.88)
    readonly property color sidebarRim: hiContrast ? (dark ? "#8a8684" : "#8c8b8b") : (dark ? "#4e4a49" : "#dad9d9")
    readonly property color listGround: dark ? Theme.tintGround("#242323", 0.02, true) : "#ffffff"
    readonly property color listHeaderFill: dark ? Theme.tintGround("#2d2d2c", 0.025, true) : "#ffffff"
    readonly property color listHeaderRule: hiContrast ? (dark ? "#858482" : "#969696") : (dark ? "#4c4b49" : "#e5e5e5")
    readonly property color listHeaderRuleLip: dark ? "#383837" : "#e8e8e8"
    readonly property color listHeaderDivider: hiContrast ? (dark ? "#8b8987" : "#9c9c9c") : (dark ? "#555352" : "#e5e5e5")
    readonly property color listHeaderSortedInk: dark ? "#ffffff" : "#575757"
    readonly property color listHeaderInk: dark ? "#a6a4a3" : "#808080"
    readonly property color listSelection: Theme.accentName === "blue" ? (dark ? "#0059d1" : "#0064e1") : Theme.accent.bg
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#2c6f9d" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color listPrimaryInk: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color listSecondaryInk: dark ? "#a6a5a4" : "#8b8b8b"
    readonly property color stripe: dark ? "#32312f" : "#f4f5f5"
    readonly property color separator: hiContrast ? (dark ? "#a5a3a2" : "#8c8c8c") : (dark ? "#7f7d7c" : "#cfcfcf")
    readonly property color capsule: dark ? "#494845" : "#fcfcfb"
    readonly property color capsuleRim: borders ? (dark ? "#9c9b99" : "#8c8c8c") : (dark ? "#686765" : "#e2e2e2")
    readonly property color toolbarTitleInk: dark ? "#ececec" : "#575757"
    readonly property color segmentSelected: dark ? "#5e5c5b" : "#e8e8e8"
    readonly property color lightInactive: dark ? "#54544f" : "#e0e0e0"
    readonly property color selectionInactive: dark ? "#464646" : "#dcdcdc"
    readonly property color iconSelected: dark ? "#403f3d" : "#e9e9e9"
    readonly property color gallerySelected: dark ? "#646362" : "#c5c5c5"
    readonly property color galleryTopRule: dark ? "#393837" : "#e8e8e8"
    readonly property color previewPaneFill: dark ? Theme.tintGround("#2c2a29", 0.035, true) : "#f0efee"
    readonly property color previewPaneFootFill: dark ? Theme.tintGround("#242323", 0.02, true) : "#ffffff"
    readonly property color previewPaneBorder: hiContrast ? (dark ? "#888380" : "#8f8e8d") : (dark ? "#4e4945" : "#dbdad9")
    readonly property color previewDetailsRule: dark ? "#514d4b" : "#dcdbd9"
    readonly property color previewLink: Theme.accentName === "blue" ? (dark ? "#429cff" : "#0068da") : Theme.accent.bg // Show More
    readonly property color previewPrimaryInk: dark ? "#ececec" : "#454342"
    readonly property color previewSecondaryInk: dark ? "#847e7c" : "#939190"
    readonly property color previewKindInk: dark ? "#6c6866" : "#a8a7a6"
    readonly property color previewTagPlaceholder: dark ? "#646362" : "#bdbdbc"
    readonly property color previewPaneRule: hiContrast ? (dark ? "#807e7d" : "#9c9c9c") : (dark ? "#464443" : "#e8e8e8")
    // Quick Look panel colors: measured live at 2x Retina on active macOS 27.3 Golden Gate.
    readonly property color lookFill: dark ? "#3f3f3f" : "#f9fafb"
    readonly property color lookRim: dark ? "#656565" : "#ffffff"
    readonly property color lookControl: dark ? "#b4b4b3" : "#777878"
    readonly property color lookTitle: dark ? "#efefef" : "#545455"
    readonly property color lookButton: dark ? "#595959" : "#e7e7e8"
    readonly property color lookButtonText: dark ? "#efefef" : "#4d4d4f"
    readonly property color lookPage: dark ? "#1c1c1c" : "#ffffff"
    readonly property color infoTitleBar: dark ? "#312e2d" : "#ffffff"
    readonly property color infoBarHairline: dark ? "#3a3837" : "#e8e8e8"
    readonly property color infoRule: hiContrast ? (dark ? "#82817e" : "#9c9c9c") : (dark ? "#464443" : "#e8e8e8")
    readonly property color infoPage: dark ? "#292623" : "#ffffff"
    readonly property color progressGround: dark ? Theme.tintGround("#222121", 0.03, true) : "#ffffff"
    readonly property color progressTitleFill: progressGround
    readonly property color progressTitleRule: "transparent"
    readonly property color progressBorder: dark ? "#413e3c" : "transparent"
    readonly property color progressTitleInk: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color progressDetailInk: dark ? "#a6a4a4" : "#8b8b8b"
    readonly property color progressTrack: dark ? "#3d3937" : "#f2f2f2"
    readonly property color progressTrackRim: dark ? "#464240" : "#e3e3e3"
    readonly property color progressFill: dark ? "#007afe" : "#4f94fd"
    readonly property color progressStopFill: dark ? "#a6a5a4" : "#8b8b8b"
    readonly property color searchFill: dark ? "#141414" : "#ffffff"
    readonly property color suggestFill: dark ? "#616060" : "#e6e6e5"
    readonly property color suggestRule: dark ? "#717171" : "#d1d1d0"
    readonly property color tokenMode: dark ? "#797979" : "#c1c1c1"
    readonly property color tokenText: dark ? "#555555" : "#e2e2e2"
    readonly property color clearFill: dark ? "#a5a5a5" : "#afafaf"
    readonly property color scopePillFill: dark ? "#474644" : "#e2e3e3"
    readonly property color scopeRule: dark ? "#545250" : "#dddddd"
    readonly property color popupFill: dark ? "#4f4c4b" : "#ececec"
    readonly property color menu: dark ? "#312d29" : "#f7f7f7"
    readonly property color menuRim: hiContrast ? (dark ? "#8c8a88" : "#8c8c8c") : (dark ? "#4a4846" : "#d8d8d8")
    readonly property color menuRule: hiContrast ? (dark ? "#787675" : "#a0a0a0") : (dark ? "#3f3d3c" : "#e0e0e0")
    // Tab bar, column ground/gutter/grip/scroll thumb: measured live at 2x
    // Retina on active macOS 27.3 Golden Gate Finder (Dark + Light).
    readonly property color columnGround: dark ? Theme.tintGround("#242323", 0.02, true) : "#ffffff"
    readonly property color columnGutter: dark ? "#32312f" : "#f5f5f5"
    readonly property color columnGrip: dark ? "#6c6b6a" : "#bebebe"
    readonly property color columnScrollThumb: dark ? "#aaa9a9" : "#858585"
    // Path bar: calibrated against true-sRGB macOS 27.3 Finder.
    readonly property color pathBarFill: dark ? "#272423" : "#ffffff"
    readonly property color pathBarRule: hiContrast ? (dark ? "#858382" : "#969696") : (dark ? "#4b4948" : "#e1e1e1")
    readonly property color pathBarInk: dark ? "#b0afae" : "#8a8a8a"
    // Status bar & Icon-Size Slider: calibrated against true-sRGB macOS 26 Finder (Round 186).
    readonly property color statusBarFill: dark ? "#242323" : "#ffffff"
    readonly property color statusBarBevel: dark ? "#383737" : "#e8e8e8"
    readonly property color statusBarRule: dark ? "#000000" : "#d9d9d9"
    readonly property color statusSliderFill: dark ? "#127dfd" : "#0078f9"
    readonly property color statusSliderTrack: dark ? "#3f3e3e" : "#e9e9e9"
    readonly property color tabBarGround: dark ? "#272623" : "#ffffff"
    readonly property color tabTrough: dark ? "#454341" : "#ebebeb"
    readonly property color tabFront: dark ? "#4a4847" : "#fdfdfd"
    readonly property color tabFrontRim: dark ? "#827e7c" : "#ffffff"
    readonly property color tabRim: dark ? "#565552" : "#e0e0e0"
    readonly property color tabRule: dark ? "#5d5c58" : "#d5d5d5"
    readonly property color tabPlusFill: dark ? "#4d4946" : "#fafafa"
    readonly property color tabPlusRim: dark ? "#7e7a77" : "#e6e6e6"
    readonly property color tabFrontInk: dark ? "#efeeee" : "#555555"
    readonly property color tabInactiveInk: dark ? "#939290" : "#8d8d8d"
}
