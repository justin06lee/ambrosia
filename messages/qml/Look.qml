pragma Singleton
import QtQuick
import Ambrosia
import Messages

QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 960
    readonly property int windowHeight: 640
    readonly property int windowRadius: 16
    readonly property int sidebarInset: 0
    readonly property int sidebarWidth: 305
    readonly property int sidebarRadius: 16
    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sidebarFill: dark ? "#2d2d2d" : "#f4f4f4"
    readonly property color sidebarRim: Theme.increaseContrast ? (dark ? "#8c8784" : "#8c8b8a") : (dark ? "#424242" : "#e2e2e2")
    readonly property color selectedRow: Theme.accent.bg
    readonly property color selectedRowInactive: dark ? "#464646" : "#dedede"
    readonly property color hoverRow: dark ? "#16ffffff" : "#0b000000"
    readonly property color pillFill: dark ? "#434343" : "#fcfcfc"
    readonly property color pillFillInactive: dark ? "#434343" : "#eeeeee"
    readonly property color pillRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#9c9c9c" : "#66000000") : (dark ? "#545454" : "#18000000")
    readonly property color pillGlyph: dark ? "#ececec" : "#1d1d1d"
    readonly property color pillGlyphInactive: dark ? "#8c8c8c" : "#a8a8a8"
    readonly property color glassPillFill: Theme.reduceTransparency ? (dark ? "#2e2e2e" : "#f4f4f4") : (dark ? "#eb2e2e2e" : "#f4fafafa")
    readonly property color hairline: Theme.increaseContrast ? (dark ? "#828282" : "#9c9c9c") : (dark ? "#424242" : "#e8e8e8")
    readonly property color ink: dark ? "#f0f0ef" : "#1d1d1d"
    readonly property color secondary: dark ? "#a8a8ad" : "#6e6e73"
    readonly property color tertiary: dark ? "#76767a" : "#98989d"

    readonly property color imessageBlue: Theme.accent.bg
    readonly property color smsGreen: dark ? "#30d158" : "#34c759"
    readonly property color incomingBubble: dark ? "#262628" : "#e9e9eb"

    // macOS 27.3 Golden Gate modal form sheets (Connect Relay, New Chat) — true sRGB
    readonly property color sheetScrim: dark ? "#20000000" : "#2d000000"
    readonly property color sheetFill: dark ? "#2c2823" : "#ffffff"
    readonly property color sheetRim: Theme.increaseContrast ? (dark ? "#808080" : "#8e8e8e") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color fieldFill: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#828282" : "#8c8c8c") : (dark ? "#3a3a3a" : "#e0e0e0")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color formPush: dark ? "#3f3b36" : "#efefef"
}
