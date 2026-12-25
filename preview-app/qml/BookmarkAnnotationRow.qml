import QtQuick
import Ambrosia

// Preview sidebar Bookmark / Highlight annotation row, pixel-matched to
// macOS 27.3's BookmarkAnnotationCellView.nib (330×45 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string pageLabel: "Page"
    property string contentText: "Highlight Content"

    signal clicked()

    width: 330
    height: 45
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0
        y: 6.5
        width: root.width
        elide: Text.ElideRight
        text: root.pageLabel
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 23.5
        width: root.width
        elide: Text.ElideRight
        text: root.contentText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
