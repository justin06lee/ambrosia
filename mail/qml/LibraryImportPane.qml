import QtQuick
import Ambrosia

// Mail Library Import status pane, pixel-matched to macOS 26's
// LibraryImport.nib (414×338 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "The import failed."
    property string detail: "An error occurred during the import. Make sure you have available space in your home folder and try again."

    width: 414
    height: 338
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"

    Text {
        x: 0
        y: 0
        width: root.width
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 24
        width: root.width
        wrapMode: Text.WordWrap
        text: root.detail
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 17
        renderType: Text.NativeRendering
    }
}
