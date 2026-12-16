pragma Singleton
import QtQuick
import Ambrosia
import Messages

QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 960
    readonly property int windowHeight: 640
    readonly property int windowRadius: 22
    readonly property int sidebarInset: 8
    readonly property int sidebarWidth: 276
    readonly property int sidebarRadius: 16
    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property color canvas: dark ? "#1c1c1c" : "#ffffff"
    readonly property color sidebarFill: dark ? "#292625" : "#eeedec"
    readonly property color sidebarRim: dark ? "#3f3d3b" : "#18000000"
    readonly property color selectedRow: Theme.accent.bg
    readonly property color hoverRow: dark ? "#16ffffff" : "#0b000000"
    readonly property color pillFill: dark ? "#444342" : "#fafafa"
    readonly property color pillRim: dark ? "#6d6c6b" : "#18000000"
    readonly property color glassPillFill: dark ? "#ec3b3938" : "#f2fafafa"
    readonly property color hairline: dark ? "#343332" : "#e5e5e5"
    readonly property color ink: dark ? "#f0f0ef" : "#1d1d1d"
    readonly property color secondary: dark ? "#a8a8ad" : "#6e6e73"
    readonly property color tertiary: dark ? "#76767a" : "#98989d"

    readonly property color imessageBlue: Theme.accent.bg
    readonly property color smsGreen: dark ? "#30d158" : "#34c759"
    readonly property color incomingBubble: dark ? "#302f2e" : "#e9e9eb"

    // macOS 26 modal form sheets (Connect Relay, New Chat)
    readonly property color sheetScrim: "#33000000"
    readonly property color sheetFill: dark ? "#2c2927" : "#ffffff"
    readonly property color sheetRim: dark ? "#43403e" : "#14000000"
    readonly property color fieldFill: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#353331" : "#ebebeb"
    readonly property color focusRing: dark ? "#2c6f9d" : "#97b7fb"
    readonly property color formPush: dark ? "#383736" : "#eaeaea"
}
