// ICloudSecurityCodeEnrollHeader.qml — macOS 26 CoreCDP iCloud Security Code 2FA enrollment header
// Nib: CoreCDPUI / iCDPEnrollmentiCSCEntryView-view-675x146 (675x146)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 675
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string heading: "Enter your iCloud Security code to finish setting up\ntwo-factor authentication."

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5.5
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }
}
