import QtQuick
import Ambrosia

// Shared macOS Color List Rename sheet, pixel-matched to macOS 27.3
// AppKit.framework NSColorPickerPageableNameListRenameSheet.nib (248×123 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 248
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "Rename color list:"
    property string listName: ""

    signal cancelClicked()
    signal renameClicked(string newName)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 20; y: 20; width: 208; height: 15
        text: root.promptText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        renderType: Text.NativeRendering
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
            selectionColor: Theme.textHighlight
            selectedTextColor: root.ctrlInk
            selectByMouse: true
            clip: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Rectangle {
        x: 76; y: 83; width: 72; height: 20; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 156; y: 83; width: 72; height: 20; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Rename"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renameClicked(root.listName) }
    }
}
