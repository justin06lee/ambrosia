import QtQuick
import Qt.labs.platform as Platform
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
    onListNameChanged: if (nameInput.text !== listName) nameInput.text = listName

    signal cancelClicked()
    signal renameClicked(string newName)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8e8c8a" : "#707070") : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Text {
        x: 20; y: 20.5; width: 208; height: 15
        text: root.promptText
        textFormat: Text.PlainText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 19; y: 42; width: 210; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Rectangle {
            visible: nameInput.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: 10
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }

        TextInput {
            id: nameInput
            x: 8; y: 0; width: parent.width - 16; height: 26
            text: root.listName
            onTextChanged: root.listName = text
            Accessible.role: Accessible.EditableText
            Accessible.name: "Color list name"
            color: root.ctrlInk
            selectionColor: Theme.textHighlight
            selectedTextColor: root.ctrlInk
            selectByMouse: true
            clip: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            Keys.onReturnPressed: event => { root.renameClicked(root.listName); event.accepted = true; }
            Keys.onEnterPressed: event => { root.renameClicked(root.listName); event.accepted = true; }
            Keys.onEscapePressed: event => { root.cancelClicked(); event.accepted = true; }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; nameInput.forceActiveFocus(); renameCtxMenu.open(); }
            }
            Platform.Menu {
                id: renameCtxMenu
                Platform.MenuItem { text: "Cut"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                Platform.MenuItem { text: "Copy"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                Platform.MenuItem { text: "Paste"; enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: "Select All"; enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
            }
        }
    }

    Rectangle {
        id: cancelBtn
        x: 76; y: 83; width: 72; height: 20; radius: 6
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Cancel"
        Keys.onSpacePressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.cancelClicked(); event.accepted = true; }
        Rectangle {
            visible: cancelBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: cancelBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        id: renameBtn
        x: 156; y: 83; width: 72; height: 20; radius: 6
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Rename"
        Keys.onSpacePressed: event => { root.renameClicked(root.listName); event.accepted = true; }
        Keys.onReturnPressed: event => { root.renameClicked(root.listName); event.accepted = true; }
        Keys.onEnterPressed: event => { root.renameClicked(root.listName); event.accepted = true; }
        Rectangle {
            visible: renameBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: renameBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Rename"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renameClicked(root.listName) }
    }
}
