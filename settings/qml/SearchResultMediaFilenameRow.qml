// macOS 26 Search results media container filename row (SearchResultsMediaContainerItemView-view-372x31).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 372
    implicitHeight: 31

    property bool isDark: Theme.dark
    property string fileName: "Matching File Name"
    signal activated()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 6
        y: 6
        width: root.width - 12
        elide: Text.ElideRight
        text: root.fileName
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
