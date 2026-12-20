// ICloudKeychainPasswordOptInBanner.qml — macOS 27.3 CoreCDP iCloud Keychain password migration banner
// Nib: Setup Assistant / iCDPMultipleiCSCsOptInView.nib (773x73)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 773
    implicitHeight: 73
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Your password will now be used for iCloud keychain instead of your\niCloud security code."

    color: dark ? "#242222" : "#ffffff"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -5
        y: 5.5
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        color: root.dark ? "#e5e5e5" : "#2c2c2c"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }
}
