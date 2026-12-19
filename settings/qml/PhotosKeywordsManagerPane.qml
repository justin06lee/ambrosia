// macOS 26 Photos Keyword Manager pane — pixel-matched to
// Photos IPXKeywordsManager-view-500x292 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 292
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark

    signal editKeywordsClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Edit Keywords pill button
    Rectangle {
        x: 15
        y: 257
        width: 110
        height: 24
        radius: 6
        color: editMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Edit Keywords"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: editMa
            anchors.fill: parent
            onClicked: root.editKeywordsClicked()
        }
    }
}
