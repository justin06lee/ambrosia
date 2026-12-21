import QtQuick
import Ambrosia

// VoiceOver AirPlay Output confirmation sheet (SCRUIAirPlayConfirmation, 498x136).
// Pixel-matched against macOS 27.3 ScreenReaderUIServer (SCRUIAirPlayConfirmation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 498
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal revertClicked()
    signal continueClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 101; y: 20; width: 350
        text: "VoiceOver is configured to output over AirPlay. Would you like to continue or revert to the default audio output?"
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 302; y: 93; width: 78.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Revert"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.revertClicked() }
    }

    Rectangle {
        x: 392.5; y: 93; width: 78.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Continue"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
