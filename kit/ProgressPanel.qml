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
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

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
