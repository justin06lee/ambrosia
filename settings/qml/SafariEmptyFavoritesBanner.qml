import QtQuick
import Ambrosia

// Safari Start Page Empty Tab Group Favorites banner (StartPageEmptyTabGroupFavoritesItem-view-696x103, 696x103pt).
// Measured against macOS 27.3 Safari StartPageEmptyTabGroupFavoritesItem in Dark and Light modes.
Item {
    id: root
    implicitWidth: 696
    implicitHeight: 103
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal openBookmarksRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#909090" : "#9e9e9e"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4c4b4b" : "#dedede"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 19
        width: root.width
        height: 21
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Drag to add favorites from your bookmarks."
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        color: root.headingColor
    }

    Rectangle {
        x: 287.5
        y: 60
        width: 121
        height: 24
        radius: 6
        color: bmMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Open Bookmarks"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: bmMa
            anchors.fill: parent
            onClicked: root.openBookmarksRequested()
        }
    }
}
