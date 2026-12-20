import QtQuick
import Ambrosia

// Bluetooth Passkey Type-on-Device confirmation sheet, pixel-matched to macOS 27.3
// IOBluetoothUI.framework PasskeyPanel.nib (442×250 pt).
Rectangle {
    id: root

    implicitWidth: 442
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string passkey: "482916"

    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20; y: 20; width: 402; height: 96
        text: "To continue pairing, type the number below followed by the Return key on the device you're pairing and then click Continue to complete the pairing process.  Otherwise, click Cancel to reject the pairing."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        x: 120; y: 128; width: 202.5; height: 43
        text: root.passkey
        color: root.dark ? "#fbfbfb" : "#050505"; font.family: Theme.uiFont; font.pixelSize: 36
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 234; y: 215; width: 90; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 336; y: 215; width: 86; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
