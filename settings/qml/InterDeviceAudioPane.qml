import QtQuick
import Ambrosia

// Audio MIDI Setup Inter-device Audio and MIDI info pane, pixel-matched to macOS 27.3 Golden Gate
// Audio MIDI Setup.app IDAMInfoPanel.nib (412×385 pt).
Rectangle {
    id: root

    implicitWidth: 412
    implicitHeight: 385
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#e5e5e5" : "#242424"

    Text {
        x: 18; y: 112.5; width: 376; height: 160
        text: "Press the Enable button to place your iOS device in \nInter-device Audio and MIDI Mode.\n\nIn this mode, your iPhone or iPad will appear as an audio input device on your Mac, enabling the recording of non-telephony audio via the USB cable.\n\nThis setting also permits sending and receiving MIDI messages through the USB cable using your favorite music application(s)."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
}
