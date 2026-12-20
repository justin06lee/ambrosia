import QtQuick
import Ambrosia

// Bluetooth numeric comparison pairing confirmation sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PasskeyPanel.nib (442×260 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 260
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passkeyCode: "482916"

    signal noClicked()
    signal yesClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 20; width: 402; height: 96
        text: "To pair with the device, make sure the number below matches the number on that device.  If the number matches, click Yes to complete the pairing process.  If the number doesn't match click No."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; wrapMode: Text.WordWrap
    }

    Text {
        x: 60; y: 124; width: 322; height: 43
        text: root.passkeyCode
        color: root.dark ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 36
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 234; y: 216; width: 90; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "No"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.noClicked() }
    }

    Rectangle {
        x: 336; y: 216; width: 86; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Yes"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.yesClicked() }
    }
}
