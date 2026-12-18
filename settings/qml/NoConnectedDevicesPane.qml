// macOS 26 Connected iOS Devices empty state well (AudioMIDI / CoreAudio iDAM).
// Pixel-matched against macOS 26 iDamViewController-view-525x143 (525×143 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 525
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property string emptyMessage: "No Connected iOS Devices..."

    readonly property bool dark: Theme.dark
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color labelColor: dark ? "#808080" : "#919191"

    Rectangle {
        anchors.fill: parent
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Text {
            x: 0
            y: 58
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.emptyMessage
            color: root.labelColor
            font.family: Theme.uiFont
            font.pixelSize: 23
        }
    }
}
