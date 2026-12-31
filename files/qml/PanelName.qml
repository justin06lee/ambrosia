import QtQuick
import Ambrosia

// macOS 26 expanded NSSavePanel header: "Save" titlebar strip + hairline,
// centered "Save As:" field (selected up to its extension) and "Tags:" field
// directly underneath with 3 pt outer focus rings.
Item {
    id: row

    required property var finder // the FinderWindow, a Save panel
    property bool forceFocus: false

    height: Finder.panelName
    function focusField() {
        input.forceActiveFocus();
        const dot = input.text.lastIndexOf(".");
        input.select(0, dot > 0 ? dot : input.text.length);
    }

    // Subtle macOS 27.3 "Save" titlebar strip (32 pt) above the Save As / Tags form
    Label {
        anchors { left: parent.left; leftMargin: 16 }
        y: 8
        text: row.finder.panel?.title && row.finder.panel.title !== "" ? row.finder.panel.title : qsTr("Save")
        font.weight: Font.Bold
        color: Theme.dark ? "#9e9d9c" : "#4c4c4c"
    }
    Rectangle {
        y: 32
        width: parent.width
        height: 0.5
        color: Theme.dark ? "#383634" : "#e8e8e8"
    }

    readonly property real fieldW: Math.min(229, row.width - 140)
    readonly property real fieldX: Math.round((row.width - fieldW) / 2)

    Label {
        anchors.right: field.left
        anchors.rightMargin: 8
        anchors.verticalCenter: field.verticalCenter
        text: qsTr("Save As:")
        color: Theme.color.label.secondary
    }
    Rectangle {
        id: field
        x: row.fieldX
        y: 42
        width: row.fieldW
        height: 24
        radius: 6
        color: Theme.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: (input.activeFocus || row.forceFocus) ? "transparent" : (Theme.dark ? "#313030" : "#eeeeee")

        Rectangle {
            visible: input.activeFocus || row.forceFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Finder.focusRing
        }
        Rectangle {
            visible: row.forceFocus && !input.activeFocus && input.text.length > 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(parent.width - 12, nameMetrics.width + 2)
            height: 17
            color: Theme.accentName === "blue" ? (Theme.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
        }
        TextMetrics {
            id: nameMetrics
            font: input.font
            text: {
                const dot = input.text.lastIndexOf(".");
                return dot > 0 ? input.text.slice(0, dot) : input.text;
            }
        }
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: row.finder.panelName
            onTextEdited: row.finder.panelName = text
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            font.letterSpacing: Theme.trackingFor(13, displayText)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            color: Theme.color.label.primary
            selectionColor: Theme.accentName === "blue" ? (Theme.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            renderType: Text.NativeRendering
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Save As")
            KeyNavigation.tab: tagsInput

            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } row.finder.panelChoose(); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } row.finder.panelChoose(); }
        }
    }

    Label {
        anchors.right: tagsField.left
        anchors.rightMargin: 8
        anchors.verticalCenter: tagsField.verticalCenter
        text: qsTr("Tags:")
        color: Theme.color.label.secondary
    }
    Rectangle {
        id: tagsField
        x: row.fieldX
        y: 77
        width: row.fieldW
        height: 26
        radius: 6.5
        color: Theme.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: tagsInput.activeFocus ? "transparent" : (Theme.dark ? "#31302e" : "#eeeeee")

        Rectangle {
            visible: tagsInput.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Finder.focusRing
        }
        TextInput {
            id: tagsInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: row.finder.panelTags
            onTextEdited: row.finder.panelTags = text
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            font.letterSpacing: Theme.trackingFor(13, displayText)
            color: Theme.color.label.primary
            selectionColor: Theme.textHighlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            renderType: Text.NativeRendering
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Tags")
            KeyNavigation.backtab: input

            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } row.finder.panelChoose(); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } row.finder.panelChoose(); }
        }
    }
}
