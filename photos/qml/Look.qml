pragma Singleton
import QtQuick
import Ambrosia

// Photos' sizes and colors. A Mac's Photos window was not measured (what
// it shows is its owner's): the frame is the one measured for Calendar
// and Reminders on macOS 27 (the bar 52, the lights, the capsules and
// circles, a sidebar's rows 32), and the rest is ours in a Mac's manner:
// the pictures run to the window's top under the bar, a hair apart;
// what a card or a title lies on is a tone, not a line. The colors are
// ours, warm as the other apps'.
QtObject {
    readonly property bool dark: Theme.dark

    readonly property int windowRadius: 26
    readonly property int width: 1100
    readonly property int height: 720
    readonly property int minWidth: 720
    readonly property int minHeight: 460

    // The bar, as Calendar's: 52 tall; the lights 14 across from 19, 19
    // down; a capsule 36 from 8 down, a circle 38 from 7 down. After the
    // lights the sidebar's button (it moves with the sidebar's edge, as a
    // Mac's), then Back while a picture is open, then the slider; in the
    // middle the three views on a capsule, the chosen on a pill inset 2;
    // at the right Info, Favorite and Rotate on one capsule, and Search, a
    // circle ending 7 from the edge.
    readonly property int toolbar: 52
    readonly property int control: 36
    readonly property int controlY: 8
    readonly property int lightsX: 19
    readonly property int lightsY: 19
    readonly property int lightSize: 14
    readonly property int lightPitch: 23
    readonly property real listButtonX: 92
    readonly property int circle: 36
    readonly property int circleY: 8
    readonly property int listButtonEnd: 8
    readonly property int barGap: 8
    readonly property int slider: 132
    readonly property int sliderTrack: 64
    readonly property int sliderKnob: 18
    readonly property int sliderKnobHeight: 12
    readonly property int segment: 84
    readonly property int searchEnd: 8
    readonly property int searchWidth: 210

    // The sidebar: 220 wide; rows 32 from under the bar; a section's name
    // 11 semibold from 15 on a row 28; a row's glyph 16 from 17.5 in the
    // accent, its name from 41; the chosen row a rounded fill inset 10. A
    // folder inside another starts 14 further in.
    readonly property int sidebarWidth: 220
    readonly property int listRow: 32
    readonly property int listHead: 28
    readonly property int listHeadX: 15
    readonly property real listGlyphX: 17.5
    readonly property int listGlyph: 16
    readonly property int listTextX: 41
    readonly property int listInset: 10
    readonly property int listIndent: 14

    // The pictures: 2 apart and 2 from the edges; over their top a title,
    // 22 bold from 16 across, 60 down, on the ground thinned out
    // downwards: at their start the pictures begin 46 under the bar, clear
    // of it. The years' and months' cards: 12
    // apart, 16 from the edges, corners of 14, their names 20 bold from
    // 14 across and 12 down.
    readonly property int gap: 2
    readonly property int titleX: 16
    readonly property int titleY: 60
    readonly property int titleSize: 22
    readonly property int titleRoom: 46
    readonly property int scrim: 112
    readonly property int cardGap: 12
    readonly property int cardEdge: 16
    readonly property int cardRadius: 14
    readonly property int cardWant: 330
    readonly property int ring: 3
    readonly property int foot: 56

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tile: dark ? "#2b2a29" : "#ededec"
    readonly property color sidebarFill: dark ? "#302b28" : "#f0efee"
    readonly property color sidebarRim: Theme.increaseContrast ? (dark ? "#8c8784" : "#8c8b8a") : (dark ? "#4e4946" : "#dad9d8")
    readonly property color sidebarChosen: dark ? "#4f4c4a" : "#dddcdb"
    readonly property color sidebarChosenInactive: dark ? "#3a3634" : "#e7e7e7"
    readonly property color sidebarHead: dark ? "#959190" : "#909090"
    readonly property color rim: Theme.increaseContrast ? (dark ? "#66ffffff" : "#55000000") : (dark ? "#28ffffff" : "#20000000")

    readonly property color capsule: dark ? "#4f4d4c" : "#fdfdfd"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#a4a3a1" : "#66000000") : (dark ? "#6e6d6b" : "#18000000")
    readonly property color pill: dark ? "#646362" : "#ececec"
    readonly property color pressed: dark ? "#22ffffff" : "#12000000"
    readonly property color glyph: dark ? "#f0f0ef" : "#1d1d1d"
    readonly property color glyphInactive: dark ? "#7b7776" : "#bcbcbc"
    readonly property color glyphOff: dark ? "#656463" : "#cdcdcd"
    readonly property color segmentInk: dark ? "#d8d7d6" : "#1d1d1d"
    readonly property color segmentInkInactive: dark ? "#7a7978" : "#b4b4b4"
    readonly property color segmentChosenInactive: dark ? "#8e8d8c" : "#9a9a9a"
    readonly property color track: dark ? "#595857" : "#d8d8d8"
    readonly property color trackFilled: dark ? "#727271" : "#bcbcbc"
    readonly property color trackFilledActive: Theme.accent.bg
    readonly property color knob: "#ffffff"

    readonly property color title: dark ? "#f0f0f0" : "#1d1d1d"
    readonly property color text: dark ? "#e1e1e1" : "#2b2b2b"
    readonly property color textInactive: dark ? "#9f9e9c" : "#757575"
    readonly property color second: dark ? "#a2a2a2" : "#898989"
    readonly property color faint: dark ? "#797979" : "#aaaaaa"
    readonly property color selection: Theme.textHighlight
    readonly property color red: dark ? "#ff4245" : "#ff3b30"
    // The rectangle a drag over the pictures draws.
    readonly property color band: dark ? "#30ffffff" : "#24000000"
    readonly property color bandRim: dark ? "#8cffffff" : "#66000000"

    // The Info window: a card's ground, a well in it, its lines.
    readonly property color cardFill: dark ? "#2c2823" : "#ffffff"
    readonly property color infoRim: Theme.increaseContrast ? (dark ? "#7e7a75" : "#9c9c9c") : (dark ? "#3c3833" : "#e8e8e8")
    readonly property color well: dark ? "#343231" : "#f4f4f4"
    readonly property color wellLine: Theme.increaseContrast ? (dark ? "#82807f" : "#9c9c9c") : (dark ? "#464443" : "#e5e5e5")
    readonly property color field: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#7c7b7b" : "#8c8c8c") : (dark ? "#313030" : "#eeeeee")
}
