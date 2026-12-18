// SafariBookmarksSidebarPane — macOS 26 BookmarksSidebar-view-349x589
// Safari Bookmarks sidebar shell with bottom divider hairline and Edit footer button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 349
    implicitHeight: 589
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property bool canEdit: false
    signal editRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 0; y: 541.5; width: parent.width; height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }

    Rectangle {
        x: 12; y: 552; width: 47.5; height: 24; radius: 6
        color: root.canEdit
            ? (root.isDark ? "#303030" : "#e3e3e3")
            : (root.isDark ? "#262626" : "#ececec")
        Text {
            anchors.centerIn: parent
            text: "Edit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canEdit
                ? (root.isDark ? "#dfdfdf" : "#232323")
                : (root.isDark ? "#5c5c5c" : "#afafaf")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canEdit
            onClicked: root.editRequested()
        }
    }
}
