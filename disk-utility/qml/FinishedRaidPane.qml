import QtQuick
import Ambrosia

// Disk Utility RAID Assistant completion pane, pixel-matched to macOS 26's
// SUFinishedRAIDController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string message: "Success / Failure Message <DNL>"
    property string detail: ""

    width: 485
    height: 321
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"

    Text {
        x: 18
        y: 171
        width: 449
        horizontalAlignment: Text.AlignHCenter
        text: root.message
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.detail.length > 0
        x: 18
        y: 200
        width: 449
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.detail
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
