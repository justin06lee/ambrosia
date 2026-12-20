// PreviewSearchResultPageRow.qml — macOS 27.3 Preview / Books search result page snippet row
// Nib: SearchResultsPageItemView-view-372x79 (372x79)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 372
    implicitHeight: 79
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string sectionTitle: "Section Title or Page #"
    property string matchCountText: "00 matches"
    property string snippetText: "3 lines of\nresults\nin context"
    signal clicked()

    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 50
        y: 6
        width: 245
        elide: Text.ElideRight
        text: root.sectionTitle
        color: "#63686e"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: 6
        text: root.matchCountText
        color: "#818b94"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Light
    }

    Text {
        x: 50
        y: 25
        width: 316
        text: root.snippetText
        color: "#63686e"
        font.family: Theme.uiFont
        font.pixelSize: 13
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
