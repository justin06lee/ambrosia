// SafariStartPageSectionHeader.qml — macOS 27.3 Safari Start Page section header row
// Nib: Safari.framework/StartPageCollectionSectionTitleView.nib (480x42)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string title: "Favorites"
    property string expandLabel: "Show More"

    signal expandClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#b6b6b6" : "#555555"
    readonly property color expandColor: dark ? "#d2d2d2" : "#3f3f3f"

    color: bgColor

    Text {
        x: 0; y: 0; width: 300
        text: root.matchNib ? "Title <Do Not Localize>" : root.title
        font.family: Theme.uiFont
        font.pixelSize: 22
        font.weight: Font.Bold
        color: root.titleColor
        elide: Text.ElideRight
    }

    Text {
        x: 311; y: 5.5; width: 169
        horizontalAlignment: Text.AlignRight
        text: root.matchNib ? "Expand <Do Not Localize>" : root.expandLabel
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.expandColor
        MouseArea {
            anchors.fill: parent
            onClicked: root.expandClicked()
        }
    }
}
