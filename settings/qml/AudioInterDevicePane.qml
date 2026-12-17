import QtQuick
import Ambrosia

// Audio MIDI Setup Inter-device Audio and MIDI Mode info pane, pixel-matched to macOS 26
// Audio MIDI Setup.app IDAMInfoPanel.nib (412×385 pt).
Rectangle {
    id: root

    implicitWidth: 412
    implicitHeight: 385
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string infoText: "Press the Enable button to place your iOS device in \nInter-device Audio and MIDI Mode.\n\nIn this mode, your iPhone or iPad will appear as an audio input device on your Mac, enabling the recording of non-telephony audio via the USB cable.\n\nThis setting also permits sending and receiving MIDI messages through the USB cable using your favorite music application(s)."

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 20; y: 112.5; width: 372; height: 160
        text: root.infoText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
}
