import QtQuick
import Ambrosia

// macOS 26 expanded NSSavePanel header: "Save" titlebar strip + hairline,
// centered "Save As:" field (selected up to its extension) and "Tags:" field
// directly underneath with 3 pt outer focus rings.
Item {
    id: row

    required property var finder // the FinderWindow, a Save panel

    height: Finder.panelName
    function focusField() {
        input.forceActiveFocus();
        const dot = input.text.lastIndexOf(".");
        input.select(0, dot > 0 ? dot : input.text.length);
    }

    // Subtle macOS 26 "Save" titlebar strip above the Save As / Tags form
    Label {
        x: 16
        y: 8
        text: row.finder.panel?.title && row.finder.panel.title !== "" ? row.finder.panel.title : "Save"
        font.weight: Font.Bold
        color: Theme.dark ? "#9e9d9c" : "#4c4c4c"
    }
    Rectangle {
        y: 30
        width: parent.width
        height: 0.5
        color: Theme.dark ? "#343231" : "#e5e5e5"
    }

    readonly property real fieldW: Math.min(250, parent.width - 140)
    readonly property real fieldX: Math.round((parent.width - fieldW + 58) / 2)

    Label {
        anchors.right: field.left
        anchors.rightMargin: 8
        anchors.verticalCenter: field.verticalCenter
        text: "Save As:"
        color: Theme.color.label.secondary
    }
    Rectangle {
        id: field
        x: row.fieldX
        y: 40
        width: row.fieldW
        height: 24
        radius: 6
        color: Theme.dark ? "#191818" : "#ffffff"
        border.width: 1
        border.color: input.activeFocus ? "transparent" : (Theme.dark ? "#353331" : "#dedede")

        Rectangle {
            visible: input.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Theme.dark ? "#2f6490" : "#90aef5"
        }
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: row.finder.panelName
            onTextEdited: row.finder.panelName = text
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            font.letterSpacing: Theme.text.body.tracking
            color: Theme.color.label.primary
            selectionColor: Theme.accent.highlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            renderType: Text.NativeRendering
            Accessible.role: Accessible.EditableText
            Accessible.name: "Save As"
            KeyNavigation.tab: tagsInput

            Keys.onReturnPressed: row.finder.panelChoose()
            Keys.onEnterPressed: row.finder.panelChoose()
        }
    }

    Label {
        anchors.right: tagsField.left
        anchors.rightMargin: 8
        anchors.verticalCenter: tagsField.verticalCenter
        text: "Tags:"
        color: Theme.color.label.secondary
    }
    Rectangle {
        id: tagsField
        x: row.fieldX
        y: 72
        width: row.fieldW
        height: 24
        radius: 6
        color: Theme.dark ? "#191818" : "#ffffff"
        border.width: 1
        border.color: tagsInput.activeFocus ? "transparent" : (Theme.dark ? "#353331" : "#dedede")

        Rectangle {
            visible: tagsInput.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Theme.dark ? "#2f6490" : "#90aef5"
        }
        TextInput {
            id: tagsInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: row.finder.panelTags
            onTextEdited: row.finder.panelTags = text
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            font.letterSpacing: Theme.text.body.tracking
            color: Theme.color.label.primary
            selectionColor: Theme.accent.highlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            renderType: Text.NativeRendering
            Accessible.role: Accessible.EditableText
            Accessible.name: "Tags"
            KeyNavigation.backtab: input

            Keys.onReturnPressed: row.finder.panelChoose()
            Keys.onEnterPressed: row.finder.panelChoose()
        }
    }
}
