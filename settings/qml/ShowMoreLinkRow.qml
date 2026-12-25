import QtQuick
import Ambrosia

// macOS 27.3 Show More Link Row — pixel-matched to GameCenterUI.framework/GKDashboardShowMoreTextCell_OSX (320x42pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Show More..."
    signal showMore()

    width: 320
    height: 42
    implicitWidth: 320
    implicitHeight: 42
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 13
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#4076f3" : "#4177f4"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showMore()
    }
}
