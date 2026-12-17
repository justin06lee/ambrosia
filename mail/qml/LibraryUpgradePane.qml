import QtQuick
import Ambrosia

// Mail Library Upgrade Welcome pane, pixel-matched to macOS 26's
// LibraryUpgradeAssistant.nib (332×155 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "Welcome to Mail"
    property string body: "To use the new features in Mail, your Mail messages need to be downloaded to this computer.\n\nClick Continue to download your messages now, or click Quit to download later."

    width: 332
    height: 154.5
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
        lineHeightMode: Text.FixedHeight
        lineHeight: 22
        text: root.body
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 17
        renderType: Text.NativeRendering
    }
}
