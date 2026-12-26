import QtQuick
import Ambrosia

// Mail Library Import status pane, pixel-matched to macOS 27.3's
// LibraryImport.nib (414×338 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "The import failed."
    property string detail: "An error occurred during the import. Make sure you have available space in your home folder and try again."

    implicitWidth: 414
    implicitHeight: 338
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#dadada" : "#515151"

    Text {
        x: 0
        y: 0.5
        width: root.width
        text: root.heading
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 23
        width: root.width
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 22
        text: root.detail
        textFormat: Text.PlainText
        color: root.inkSecondary
        font.family: Theme.uiFont
        font.pixelSize: 17
        font.variableAxes: ({ opsz: 17 })
        renderType: Text.NativeRendering
    }
}
