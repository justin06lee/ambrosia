import QtQuick
import Ambrosia

// Notes Sidebar Folder Table Cell Row (ICMFolderListFolderTableCellView.nib, 283x147).
// Pixel-matched against macOS 27.3 Golden Gate Notes.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 283
    implicitHeight: 147
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string folderName: "Do not localize"
    property string countText: "Do not localize"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#828282" : "#8c8c8c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 5
        y: 63.5
        width: 154.5
        height: 19
        text: root.folderName
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.variableAxes: ({ opsz: 15 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 173.5
        y: 66
        width: 91.5
        height: 16
        text: root.countText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textMuted
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
