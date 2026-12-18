// ICloudKeychainPasswordOptInBanner.qml — macOS 26 CoreCDP iCloud Keychain password migration banner
// Nib: CoreCDPUI / iCDPMultipleiCSCsOptInView-view-773x73 (773x73)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 773
    implicitHeight: 73
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string heading: "Your password will now be used for iCloud keychain instead of your\niCloud security code."

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -5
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
