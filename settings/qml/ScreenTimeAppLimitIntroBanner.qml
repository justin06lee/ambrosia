import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: ScreenTimePreferencesExtension.appex
// AppLimits.storyboardc:NSTabViewController-D5s-mI-2RA (500x86).
// Intro header explaining how new iCloud Screen Time app limits apply across devices.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Create a new app limit:"
    property string bodyText: matchNib
        ? "App limits apply to all devices that are using iCloud for screen time. A notification will\nappear five minutes before the limit expires. By selecting a category, all future apps in\nthat category installed from the App Store will be included in the limit."
        : "App limits apply to all devices that are using iCloud for screen time. A notification will appear five minutes before the limit expires. By selecting a category, all future apps in that category installed from the App Store will be included in the limit."

    implicitWidth: 500
    implicitHeight: 86

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 20
        width: root.width - 40
        height: 16
        text: root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20
        y: 44
        width: root.width - 40
        height: 42
        text: root.bodyText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }
}
