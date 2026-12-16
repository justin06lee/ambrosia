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

    readonly property color canvas: dark ? "#1c1c1c" : "#ffffff"
    readonly property color sidebarFill: dark ? "#292625" : "#eeedec"
    readonly property color sidebarRim: dark ? "#22ffffff" : "#14000000"
    readonly property color selectedSidebar: dark ? "#454341" : "#dcdcdc"
    readonly property color hoverRow: dark ? "#333130" : "#e5e5e5"
    readonly property color selectedMsg: dark ? "#1e3a5f" : "#dceaff"
    readonly property color pillFill: dark ? "#383736" : "#ececed"
    readonly property color hairline: dark ? "#343332" : "#e5e5e5"

    readonly property color capsuleFill: dark ? "#444342" : "#fafafa"
    readonly property color capsuleRim: dark ? "#6d6c6b" : "#18000000"

    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color tertiary: dark ? "#6c6c70" : "#8e8e93"

    // macOS 26 modal form sheets (Add Account, Compose)
    readonly property color sheetScrim: "#33000000"
    readonly property color sheetFill: dark ? "#2c2927" : "#ffffff"
    readonly property color sheetRim: dark ? "#43403e" : "#14000000"
    readonly property color fieldFill: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#353331" : "#ebebeb"
    readonly property color focusRing: dark ? "#2f6490" : "#90aef5"
    readonly property color formPush: dark ? "#383736" : "#eaeaea"
}
