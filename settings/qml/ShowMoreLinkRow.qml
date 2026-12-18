import QtQuick
import Ambrosia

// macOS 26 Show More Link Row — pixel-matched to GKDashboardShowMoreTextCell_OSX-view-320x42 (320x42pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Show More..."
    signal showMore()

    width: 320
    height: 42
    implicitWidth: 320
    implicitHeight: 42
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 13
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: "#4277f4"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showMore()
    }
}
