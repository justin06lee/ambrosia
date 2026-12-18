import QtQuick
import Ambrosia

// macOS 26 Show All Footer Row — pixel-matched to GKShowMoreView-view-320x55 (320x55pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Show All"
    signal showAll()

    width: 320
    height: 55
    implicitWidth: 320
    implicitHeight: 55
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 2
        y: 19.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#d1d1d1" : "#3d3d3d"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showAll()
    }
}
