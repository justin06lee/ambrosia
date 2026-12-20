// macOS 27.3 Golden Gate Photos Keyword Manager pane — pixel-matched to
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

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal editKeywordsClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Edit Keywords pill button
    Rectangle {
        x: 15
        y: 257
        width: 110
        height: 24
        radius: 6
        color: editMa.pressed
            ? (root.dark ? "#4b4a4a" : "#d8d8d8")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Edit Keywords"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: editMa
            anchors.fill: parent
            onClicked: root.editKeywordsClicked()
        }
    }
}
