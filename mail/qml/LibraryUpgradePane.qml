import QtQuick
import Ambrosia

// Mail Library Upgrade Welcome pane, pixel-matched to macOS 27.3's
// LibraryUpgradeAssistant.nib (414×338 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "Welcome to Mail"
    property string body: "To use the new features in Mail, your Mail messages need to be downloaded to this computer.\n\nClick Continue to download your messages now, or click Quit to download later."

    implicitWidth: 414
    implicitHeight: 338
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0
        y: 0
        width: 332
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 17
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 29
        width: 332
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 22
        text: root.body
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 17
        renderType: Text.NativeRendering
    }
}
