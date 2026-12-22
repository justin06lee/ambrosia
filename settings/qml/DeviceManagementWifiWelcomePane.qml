import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework CloudConfigWelcomeController2.nib (450x286).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string organizationName: "<DNL> Organzation Name (New)"
    property string descriptionText: "Device management is required and will allow this organization to set up email and network accounts, install and configure apps, and manage the settings of this Mac."
    property string learnMoreText: "Learn more about device management\u2026"
    property string wifiButtonText: "Select Wi-Fi network"
    property string statusText: "<DNL> Our status field"

    signal learnMoreClicked()
    signal selectWifiClicked()

    implicitWidth: 450
    implicitHeight: 286

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color linkInk: dark ? "#d2d2d2" : "#3f3f3f"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 0; y: 0; width: 450; height: 16
        text: root.organizationName
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0; y: 36; width: 450
        text: root.descriptionText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
    }

    Text {
        x: 2; y: 104; width: 320; height: 16
        text: root.learnMoreText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.linkInk
        verticalAlignment: Text.AlignVCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.learnMoreClicked() }
    }

    Text {
        x: 2; y: 179; width: 240; height: 16
        text: root.wifiButtonText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.linkInk
        verticalAlignment: Text.AlignVCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectWifiClicked() }
    }

    Text {
        x: 40; y: 262; width: 220; height: 16
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }
}
