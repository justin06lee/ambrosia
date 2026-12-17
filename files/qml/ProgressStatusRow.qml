import QtQuick
import Ambrosia

// Finder file operation progress status row, pixel-matched to macOS 26
// Finder's ProgressStatusView.nib (404×60 pt).
Rectangle {
    id: root

    implicitWidth: 404
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string title: ""
    property string subtitle: ""
    property real progress: 0.0

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color subInk: Theme.dark ? "#9c9c9c" : "#6c6c6c"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        visible: root.title.length > 0
        x: 60; y: 6; width: 313; height: 14
        text: root.title
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 62; y: 24; width: 309; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, root.progress * parent.width)
            height: parent.height
            radius: 4
            color: "#aaaaaa"
        }
    }

    Text {
        visible: root.subtitle.length > 0
        x: 60; y: 37; width: 313; height: 14
        text: root.subtitle
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
