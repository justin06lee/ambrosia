pragma Singleton
import QtQuick
import Ambrosia
import Messages

QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 960
    readonly property int windowHeight: 640
    readonly property int windowRadius: 16
    readonly property int sidebarInset: 8
    readonly property int sidebarWidth: 276
    readonly property int sidebarRadius: 18

    readonly property color canvas: dark ? "#1d1d1f" : "#ffffff"
    readonly property color sidebarFill: dark ? "#282726" : "#f7f7f8"
    readonly property color sidebarRim: dark ? "#26ffffff" : "#18000000"
    readonly property color selectedRow: dark ? "#0a84ff" : "#007aff"
    readonly property color hoverRow: dark ? "#14ffffff" : "#0a000000"
    readonly property color pillFill: dark ? "#20ffffff" : "#eef0f3"
    readonly property color pillRim: dark ? "#38ffffff" : "#1c000000"
    readonly property color hairline: dark ? "#1fffffff" : "#14000000"
    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#a1a1a6" : "#6e6e73"
    readonly property color tertiary: dark ? "#6e6e73" : "#98989d"

    readonly property color imessageBlue: dark ? "#0a84ff" : "#007aff"
    readonly property color smsGreen: dark ? "#30d158" : "#34c759"
    readonly property color incomingBubble: dark ? "#2c2c2e" : "#e9e9eb"
}
