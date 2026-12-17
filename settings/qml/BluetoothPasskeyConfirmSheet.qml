import QtQuick
import Ambrosia

// Bluetooth numeric comparison pairing confirmation sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework PasskeyPanel.nib (442×264 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 264
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string passkeyCode: "482916"

    signal noClicked()
    signal yesClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 20; y: 24; width: 402; height: 96
        text: "To pair with the device, make sure the number below matches the number on that device.  If the number matches, click Yes to complete the pairing process.  If the number doesn't match click No."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; wrapMode: Text.WordWrap
    }

    Text {
        x: 60; y: 128; width: 322; height: 43
        text: root.passkeyCode
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 36
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 234; y: 220; width: 90; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "No"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.noClicked() }
    }

    Rectangle {
        x: 336; y: 220; width: 86; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Yes"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.yesClicked() }
    }
}
