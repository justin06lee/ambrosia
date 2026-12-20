import QtQuick
import Ambrosia

// macOS 27.3 Notes Empty List Placeholder — pixel-matched to ICMNoteListController-view-480x258 (480x258pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string message: "No Notes"

    width: 480
    height: 258
    implicitWidth: 480
    implicitHeight: 258
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        anchors.centerIn: parent
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 24
        color: root.dark ? "#868585" : "#8c8c8c"
    }
}
