// PhotosMetadataFilenameRow.qml — macOS 26 Photos Inspector filename metadata editor row
// Nib: Photos / IPXMetadataEditorFilenameViewController-view-280x19 (280x21)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 280
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias filename: filenameInput.text
    signal filenameEdited(string value)

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    TextInput {
        id: filenameInput
        x: 11.5
        y: 3.5
        width: parent.width - 23
        height: 16
        text: "Filename"
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 12
        selectByMouse: true
        clip: true
        onEditingFinished: root.filenameEdited(text)
    }
}
