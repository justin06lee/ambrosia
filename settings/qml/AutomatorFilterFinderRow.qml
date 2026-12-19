// macOS 26 Automator Filter Finder Items header row — pixel-matched to
// FilterFinderItems2 main-view-500x44 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string heading: "Find files where:"

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10.5
        y: 10.5
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
