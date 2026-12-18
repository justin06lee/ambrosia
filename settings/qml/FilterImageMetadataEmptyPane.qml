// macOS 26 Image Metadata Filter empty state panel (FilterImageMetadataPanel-win-597x378).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 597
    implicitHeight: 378
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string statusText: "No image selected"

    Text {
        x: 25
        y: 3.5
        text: root.statusText
        font.family: Theme.monoFont
        font.pixelSize: 11
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }
}
