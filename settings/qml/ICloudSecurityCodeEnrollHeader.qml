// ICloudSecurityCodeEnrollHeader.qml — macOS 27.3 CoreCDP iCloud Security Code 2FA enrollment header
// Nib: Setup Assistant / iCDPEnrollmentiCSCEntryView.nib (675x146)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 675
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Enter your iCloud Security code to finish setting up\ntwo-factor authentication."
    property string errorText: "Incorrect security code"

    color: dark ? "#242222" : "#ffffff"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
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

    Text {
        x: 534.5
        y: 110
        width: 140.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        visible: root.errorText.length > 0
        text: root.errorText
        color: "#ff2600"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
