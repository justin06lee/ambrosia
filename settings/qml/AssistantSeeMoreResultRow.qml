// macOS 27.3 Golden Gate Assistant external app see-more result row (MBSeeMoreResult-view-300x36).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 36

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string label: "Open in Twitter"
    signal activated()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 8; y: 9.5; width: parent.width - 16
        elide: Text.ElideRight
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
