// macOS 26 Grapher Frame Limits empty-editor placeholder bar — pixel-matched to
// Grapher FrameLimits-view-385x37 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 385
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string message: "No Editor"

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.centerIn: parent
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: "#929292"
        renderType: Text.QtRendering
    }
}
