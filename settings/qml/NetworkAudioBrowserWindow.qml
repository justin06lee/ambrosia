import QtQuick
import Ambrosia

// Network Audio / AVB Device Browser window, pixel-matched to macOS 26
// CoreAudioKit.framework NetworkBrowser.nib (579×305 pt).
Rectangle {
    id: root

    implicitWidth: 579
    implicitHeight: 305
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string emptyMessage: "No AVB devices detected on your network"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: Theme.dark ? "#808080" : "#8b8b8b"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"

    // Full-width top AVB table (0,0 579×243)
    Rectangle {
        x: 0; y: 0; width: 579; height: 243
        color: root.tableBg

        Rectangle {
            x: 0; y: 1; width: 579; height: 27; color: root.tableBg
            Text { x: 10; y: 0; height: 27; text: "Device"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 169; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 175; y: 0; height: 27; text: "Configuration"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 323.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 330; y: 0; height: 27; text: "Manufacturer"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 406.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 412.5; y: 0; height: 27; text: "Model"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 469.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Rectangle { x: 538.5; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 0; y: 28; width: 579; height: 1; color: root.headerLine }
        Rectangle { x: 0; y: 29; width: 579; height: 0.5; color: Theme.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    // Bottom divider (0,243 579×1)
    Rectangle { x: 0; y: 243; width: 579; height: 1; color: root.tableBorder }

    // Empty status message (149.5,262 280×18)
    Text {
        x: 130; y: 262; width: 319; height: 18
        text: root.emptyMessage; color: root.mutedInk
        font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }
}
