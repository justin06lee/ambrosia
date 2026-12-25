// macOS 27.3 Search results media container filename row (Preview.app/SearchResultsMediaContainerItemView, 372x31).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 372
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string fileName: "Matching File Name"
    signal activated()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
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
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
