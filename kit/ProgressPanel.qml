import QtQuick
import Ambrosia

// Shared macOS Progress Panel, pixel-matched to macOS 27.3
// AppKit.framework NSProgressPanel.nib (332×88 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 332
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string statusText: ""
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: Theme.dark ? "#454444" : "#e5e5e5"

    Text {
        x: 20; y: 20; width: 292; height: 16
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 52; width: 218; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: 8; radius: 4
            color: root.progress > 0 ? Theme.accent : "#aaaaaa"
        }
    }

    Rectangle {
        x: 246; y: 44; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
