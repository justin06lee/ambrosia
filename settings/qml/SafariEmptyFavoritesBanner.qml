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
    readonly property color headingColor: dark ? "#828282" : "#8c8c8c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
