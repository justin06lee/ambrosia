// macOS 26 Document Export Progress sheet (CRLProgressPanel-win-344x81).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 344
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0

    Text {
        visible: root.statusText.length > 0
        x: 89
        y: 22
        width: 205
        elide: Text.ElideRight
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Horizontal progress bar: x=89..294 (w=205), y=46..52 (h=6), r=3
    Rectangle {
        id: track
        x: 89
        y: 46
        width: 205
        height: 6
        radius: 3
        color: root.dark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: root.dark ? "#383838" : "#d8d8d8"
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(3, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 3
            color: "#aaaaaa"
        }
    }
}
