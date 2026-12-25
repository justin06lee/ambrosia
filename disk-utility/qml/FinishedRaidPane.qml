import QtQuick
import Ambrosia

// Disk Utility RAID Assistant completion pane, pixel-matched to macOS 27.3's
// SUFinishedRAIDController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string message: matchNib ? "Success / Failure Message <DNL>" : "RAID Set Created"
    property string detail: ""

    width: 485
    height: 321
    color: dark ? "#272727" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 17
        y: 170
        width: 449
        horizontalAlignment: Text.AlignHCenter
        text: root.message
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 18 })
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
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
}
