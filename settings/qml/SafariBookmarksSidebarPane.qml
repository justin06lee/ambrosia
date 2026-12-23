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
    property string searchText: ""
    signal editRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Top SidebarSearchField pill (11, 2, 327x26, r: 13)
    Rectangle {
        x: 11; y: 2; width: 327; height: 26; radius: 13
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: searchGlyph
            x: 8; y: 6; width: 14; height: 14
            property color ink: root.dark ? "#adadad" : "#8a8a8a"
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.0, 6.0, 4.2, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.1, 9.1)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
        }

        Text {
            visible: root.searchText.length === 0
            x: 25; anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#adadad" : "#8a8a8a"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchText
            onTextEdited: root.searchText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            clip: true
        }
    }

    Rectangle {
        x: 0; y: 541.5; width: parent.width; height: 1
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    Rectangle {
        x: 12; y: 552; width: 47.5; height: 24; radius: 6
        color: root.canEdit
            ? (root.dark ? "#353333" : "#ebebeb")
            : (root.dark ? "#2d2b2b" : "#f5f5f5")
        Text {
            anchors.centerIn: parent
            text: "Edit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canEdit
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#6d6d6d" : "#c3c3c3")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canEdit
            onClicked: root.editRequested()
        }
    }
}
