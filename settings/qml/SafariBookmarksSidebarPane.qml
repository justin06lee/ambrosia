// SafariBookmarksSidebarPane — macOS 27.3 BookmarksSidebar-view-349x589
// Safari Bookmarks sidebar shell with bottom divider hairline and Edit footer button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 349
    implicitHeight: 589
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool canEdit: false
    signal editRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0; y: 541.5; width: parent.width; height: 1
        color: root.dark ? "#474646" : "#eaeaea"
    }

    Rectangle {
        x: 12; y: 552; width: 47.5; height: 24; radius: 6
        color: root.canEdit
            ? (root.dark ? "#3b3a3a" : "#efefef")
            : (root.dark ? "#302f2f" : "#f7f7f7")
        Text {
            anchors.centerIn: parent
            text: "Edit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canEdit
                ? (root.dark ? "#e5e5e5" : "#303030")
                : (root.dark ? "#6d6d6d" : "#c3c3c3")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canEdit
            onClicked: root.editRequested()
        }
    }
}
