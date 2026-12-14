pragma Singleton
import QtQuick
import Ambrosia
import Music

// Visual metrics measured directly from live 2x Retina macOS 26.6.2 Music (/tmp/air-music.png):
// - 980x600 window, 18 pt continuous corners, pure #ffffff Light / #1e1e1e Dark canvas
// - Floating rounded Liquid Glass sidebar card: x=8, y=8, w=199, radius=18, #f8f7f7 / #282726
// - Selected sidebar pill: radius=10, #eeeded / #383736, Apple Music crimson #f21a32 icon & text
// - Floating bottom Liquid Glass player pill: h=56, radius=28, inset 18 pt from bottom edge
QtObject {
    readonly property bool dark: App.dark

    readonly property int windowWidth: 980
    readonly property int windowHeight: 600
    readonly property int windowRadius: 18

    readonly property int lightSize: 14
    readonly property int lightPitch: 23

    readonly property int sidebarInset: 8
    readonly property int sidebarWidth: 199
    readonly property int sidebarRadius: 18

    readonly property int playerHeight: 56
    readonly property int playerRadius: 28

    readonly property color accent: "#f21a32"
    readonly property color accentSoft: dark ? "#33f21a32" : "#1af21a32"

    readonly property color canvas: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sidebarFill: dark ? "#282726" : "#f8f7f7"
    readonly property color sidebarRim: dark ? "#1fffffff" : "#12000000"
    readonly property color selectedRow: dark ? "#383736" : "#eeeded"
    readonly property color hoverRow: dark ? "#2f2e2d" : "#f1f0f0"
    readonly property color cardFill: dark ? "#2a2928" : "#f4f4f5"
    readonly property color hairline: dark ? "#2e2d2c" : "#e8e8e9"

    readonly property color playerFill: dark ? "#e82c2b2a" : "#e8e7e7e9"
    readonly property color playerRim: dark ? "#30ffffff" : "#24000000"
    readonly property color playerInnerRim: dark ? "#22ffffff" : "#a0ffffff"

    readonly property color ink: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color tertiary: dark ? "#6c6c70" : "#8e8e93"
}
