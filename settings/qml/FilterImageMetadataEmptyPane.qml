// macOS 27.3 Image Metadata Filter empty state panel (FilterImageMetadataPanel.nib, 597×378).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 597
    implicitHeight: 378
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string statusText: "No image selected"

    Text {
        x: 25
        y: 4
        text: root.statusText
        font.family: Theme.monoFont
        font.pixelSize: 11
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }
}
