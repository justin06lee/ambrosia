pragma Singleton
import QtQuick
import Ambrosia
import Music

// Visual metrics matched to macOS 27.3 Golden Gate (build 26C62):
// - 980x600 window, 26 pt continuous corners, pure #ffffff Light / #1e1e1e Dark canvas
// - Flush edge-to-edge full-bleed sidebar: w=215, #2f2b28/#f0efee, 0.5 pt hairline #4e4946/#dad9d8
// - Selected sidebar pill: radius=10, #dedede / #464646, Apple Music crimson #f21a32 icon & text
// - Floating bottom Liquid Glass player pill: h=56, radius=28, inset 16 pt from bottom edge
QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 980
    readonly property int windowHeight: 600
    readonly property int windowRadius: 16

    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property int sidebarInset: 0
    readonly property int sidebarWidth: 208
    readonly property int sidebarRadius: 16

    readonly property int toolbarHeight: 52
    readonly property int playerHeight: 54
    readonly property int playerRadius: 27

    readonly property color accent: "#f21a32"
    readonly property color accentSoft: dark ? "#33f21a32" : "#1af21a32"

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color toolbarFill: dark ? "#2e2d2c" : "#ffffff"
    readonly property color sidebarFill: dark ? "#2d2b29" : "#f5f4f4"
    readonly property color sidebarRim: Theme.increaseContrast ? (dark ? "#8c8784" : "#8c8b8a") : (dark ? "#444240" : "#e2e2e2")
    readonly property color selectedRow: dark ? "#464646" : "#dedede"
    readonly property color hoverRow: dark ? "#333333" : "#e5e5e5"
    readonly property color cardFill: dark ? "#282828" : "#f4f4f5"
    readonly property color pillFill: dark ? "#434241" : "#f2f2f2"
    readonly property color pillRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#9c9c9c" : "#66000000") : (dark ? "#585755" : "#d8d8d8")
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#828282" : "#9c9c9c") : (dark ? "#424242" : "#e8e8e8")

    readonly property color playerFill: Theme.reduceTransparency ? (dark ? "#2e2e2e" : "#f4f4f4") : (dark ? "#eb3d3c3a" : "#f4f1f1f1")
    readonly property color playerRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#78ffffff" : "#66000000") : (dark ? "#575654" : "#d4d4d4")
    readonly property color playerInnerRim: dark ? "#1cffffff" : "#90ffffff"

    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color tertiary: dark ? "#6c6c70" : "#8e8e93"
}
