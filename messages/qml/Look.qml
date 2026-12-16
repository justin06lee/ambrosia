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

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sidebarFill: dark ? "#302b28" : "#f0efee"
    readonly property color sidebarRim: dark ? "#4e4a48" : "#dbdad9"
    readonly property color selectedRow: Theme.accent.bg
    readonly property color hoverRow: dark ? "#16ffffff" : "#0b000000"
    readonly property color pillFill: dark ? "#4f4d4c" : "#fdfdfd"
    readonly property color pillRim: dark ? "#6e6d6b" : "#18000000"
    readonly property color glassPillFill: dark ? "#ec3b3938" : "#f2fafafa"
    readonly property color hairline: dark ? "#454343" : "#e8e8e8"
    readonly property color ink: dark ? "#f0f0ef" : "#1d1d1d"
    readonly property color secondary: dark ? "#a8a8ad" : "#6e6e73"
    readonly property color tertiary: dark ? "#76767a" : "#98989d"

    readonly property color imessageBlue: Theme.accent.bg
    readonly property color smsGreen: dark ? "#30d158" : "#34c759"
    readonly property color incomingBubble: dark ? "#302f2e" : "#e9e9eb"

    // macOS 26 modal form sheets (Connect Relay, New Chat)
    readonly property color sheetScrim: dark ? "#20000000" : "#2d000000"
    readonly property color sheetFill: dark ? "#2a241f" : "#ffffff"
    readonly property color sheetRim: dark ? "#3c3833" : "#e8e8e8"
    readonly property color fieldFill: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: dark ? "#313030" : "#eeeeee"
    readonly property color focusRing: dark ? "#296c99" : "#97b7fb"
    readonly property color formPush: dark ? "#3d3834" : "#efefef"
}
