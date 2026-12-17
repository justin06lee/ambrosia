import QtQuick
import Ambrosia

// Finder Edit ▸ Show Clipboard window content view, pixel-matched to
// macOS 26 Finder's ClipWindow.nib (488×333 pt).
Rectangle {
    id: root

    implicitWidth: 488
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string clipText: ""
    property string statusText: ""

    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    // Clipboard preview area (0..height - 20.5)
    Flickable {
        x: 0; y: 0
        width: root.width
        height: root.height - 20.5
        contentWidth: width
        contentHeight: Math.max(height, clipBody.implicitHeight + 24)
        clip: true

        Text {
            id: clipBody
            x: 12; y: 12; width: parent.width - 24
            visible: root.clipText.length > 0
            text: root.clipText
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            wrapMode: Text.Wrap
        }
    }

    // Horizontal NSBox separator (y=312.5 at 333 pt, 1 pt)
    Rectangle {
        x: 0; y: root.height - 20.5; width: root.width; height: 1
        color: root.sepColor
    }

    // 20 pt footer status line (y=316, h=14)
    Text {
        x: 2; y: root.height - 17; width: root.width - 4; height: 14
        visible: root.statusText.length > 0
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
