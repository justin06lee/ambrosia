pragma Singleton
import QtQuick
import Ambrosia
import Mail

// Visual metrics matched to macOS 27.3 Golden Gate (build 26C62):
// - 1152x720 window, 26 pt corners, pure #ffffff Light / #1e1e1e Dark canvas
// - Pane 1: flush edge-to-edge full-bleed sidebar (w=220, #2f2b28/#f0efee, 0.5 pt hairline #4e4946/#dad9d8)
// - Pane 2: 392 pt message list with Primary/Transactions/Updates/Promotions pills + blue unread dots
// - Pane 3: floating 36 pt Liquid Glass toolbar capsules + reading pane
QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 1152
    readonly property int windowHeight: 720
    readonly property int windowRadius: 16

    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property int sidebarInset: 0
    readonly property int sidebarWidth: 220
    readonly property int sidebarRadius: 26
    readonly property int listWidth: 392

    readonly property color accent: Theme.accent.bg
    readonly property color accentSoft: dark ? "#330a84ff" : "#1a007aff"

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sidebarFill: dark ? "#2f2b28" : "#f0efee"
    readonly property color sidebarRim: Theme.increaseContrast ? (dark ? "#8c8784" : "#8c8b8a") : (dark ? "#4e4946" : "#dad9d8")
    readonly property color selectedSidebar: dark ? "#464646" : "#dedede"
    readonly property color hoverRow: dark ? "#333333" : "#e5e5e5"
    readonly property color selectedMsg: dark ? "#1e3a5f" : "#dceaff"
    readonly property color selectedMsgInactive: dark ? "#3a3938" : "#e5e5e5"
    readonly property color pillFill: dark ? "#363636" : "#efefef"
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#828282" : "#9c9c9c") : (dark ? "#424242" : "#e8e8e8")

    readonly property color capsuleFill: dark ? "#4b4a48" : "#fcfcfc"
    readonly property color capsuleRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#9c9c9c" : "#66000000") : (dark ? "#686765" : "#18000000")

    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color tertiary: dark ? "#6c6c70" : "#8e8e93"

    // macOS 27.3 Golden Gate modal form sheets (Add Account, Compose) — true sRGB
    readonly property color sheetScrim: dark ? "#20000000" : "#2d000000"
    readonly property color sheetFill: dark ? "#2c2823" : "#ffffff"
    readonly property color sheetRim: Theme.increaseContrast ? (dark ? "#808080" : "#8e8e8e") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color fieldFill: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#828282" : "#8c8c8c") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color formPush: dark ? "#3f3b36" : "#efefef"
}
