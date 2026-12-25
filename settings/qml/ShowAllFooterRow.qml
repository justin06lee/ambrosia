import QtQuick
import Ambrosia

// macOS 27.3 Show All Footer Row — pixel-matched to GameCenterUI.framework/GKShowMoreView (320x55pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Show All"
    signal showAll()

    width: 320
    height: 55
    implicitWidth: 320
    implicitHeight: 55
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 2
        y: 19.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#d2d2d2" : "#3f3f3f"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showAll()
    }
}
