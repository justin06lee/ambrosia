// macOS 26 Notes sample content information sheet (ICMRandomNoteWindowController-view-502x151).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 502
    implicitHeight: 151

    property bool isDark: Theme.dark
    property string heading: "Sample Content"
    property string bodyText: "Content is loaded from a local sample directory.\nIf you need some content, there is some located in ~notes/SampleContent\nCurrently we only support images."
    property string actionLabel: "Open Local Sample Contents Folder"
    signal openFolderClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 45.5
        width: 462
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 115.5
        text: root.actionLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#565656" : "#b6b6b6"
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openFolderClicked()
        }
    }
}
