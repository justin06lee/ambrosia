import QtQuick
import Ambrosia

// Shared macOS Color List Rename sheet, pixel-matched to macOS 26
// AppKit.framework NSColorPickerPageableNameListRenameSheet.nib (248×123 pt).
Rectangle {
    id: root

    implicitWidth: 248
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string promptText: "Rename color list:"
    property string listName: ""

    signal cancelClicked()
    signal renameClicked(string newName)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 208; height: 15
        text: root.promptText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 19; y: 42; width: 210; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 26
            text: root.listName
            onTextChanged: root.listName = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Rectangle {
        x: 76; y: 83; width: 72; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 156; y: 83; width: 72; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Rename"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renameClicked(root.listName) }
    }
}
