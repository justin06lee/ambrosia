// macOS 27.3 Notes sample content information sheet (ICMRandomNoteWindowController-view-502x151).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 502
    implicitHeight: 151

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Sample Content"
    property string bodyText: "Content is loaded from a local sample directory.\nIf you need some content, there is some located in ~notes/SampleContent\nCurrently we only support images."
    property string actionLabel: "Open Local Sample Contents Folder"
    signal openFolderClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 15 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 45.5
        width: 462
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 115.5
        text: root.actionLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#686767" : "#b8b8b8"
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openFolderClicked()
        }
    }
}
