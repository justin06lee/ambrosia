pragma Singleton
import QtQuick
import Ambrosia
import Mail

// Exact visual metrics measured from live 2x Retina macOS 26.6.2 Mail (/tmp/air-mail.png):
// - 1152x720 window, 18 pt corners, pure #ffffff Light / #1e1e1e Dark canvas
// - Pane 1: floating rounded Liquid Glass sidebar card x=8, y=8, w=204, radius=18
// - Pane 2: 392 pt message list with Primary/Transactions/Updates/Promotions pills + blue unread dots
// - Pane 3: floating 36 pt Liquid Glass toolbar capsules + reading pane
QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 1152
    readonly property int windowHeight: 720
    readonly property int windowRadius: 18

    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property int sidebarInset: 8
    readonly property int sidebarWidth: 204
    readonly property int sidebarRadius: 18
    readonly property int listWidth: 392

    readonly property color accent: Theme.accent.bg
    readonly property color accentSoft: dark ? "#330a84ff" : "#1a007aff"

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sidebarFill: dark ? "#302b28" : "#f0efee"
    readonly property color sidebarRim: dark ? "#22ffffff" : "#14000000"
    readonly property color selectedSidebar: dark ? "#4f4c4a" : "#dddcdb"
    readonly property color hoverRow: dark ? "#333130" : "#e5e5e5"
    readonly property color selectedMsg: dark ? "#1e3a5f" : "#dceaff"
    readonly property color pillFill: dark ? "#383737" : "#efefef"
    readonly property color hairline: dark ? "#454343" : "#e8e8e8"

    readonly property color capsuleFill: dark ? "#4f4d4c" : "#fdfdfd"
    readonly property color capsuleRim: dark ? "#6e6d6b" : "#18000000"

    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color tertiary: dark ? "#6c6c70" : "#8e8e93"

    // macOS 26 modal form sheets (Add Account, Compose)
    readonly property color sheetScrim: dark ? "#20000000" : "#2d000000"
    readonly property color sheetFill: dark ? "#2a241f" : "#ffffff"
    readonly property color sheetRim: dark ? "#3c3833" : "#e8e8e8"
    readonly property color fieldFill: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#313030" : "#eeeeee"
    readonly property color focusRing: dark ? "#296c99" : "#97b7fb"
    readonly property color formPush: dark ? "#3d3834" : "#efefef"
}
