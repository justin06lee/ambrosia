// PreviewSearchResultPageRow.qml — macOS 26 Preview / Books search result page snippet row
// Nib: SearchResultsPageItemView-view-372x79 (372x79)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 372
    implicitHeight: 79
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string sectionTitle: "Section Title or Page #"
    property string matchCountText: "00 matches"
    property string snippetText: "3 lines of\nresults\nin context"
    signal clicked()

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 50
        y: 6.5
        width: 245
        elide: Text.ElideRight
        text: root.sectionTitle
        color: "#63686e"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 7
        y: 6.5
        text: root.matchCountText
        color: "#818b94"
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Text {
        x: 50
        y: 26
        width: 312
        text: root.snippetText
        color: "#63686e"
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        maximumLineCount: 3
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
