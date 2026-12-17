import QtQuick
import Ambrosia

// Script Editor Editing Preferences pane, pixel-matched to macOS 26
// Script Editor.app SEEditingPreferences.nib (451×201 pt).
Rectangle {
    id: root

    implicitWidth: 451
    implicitHeight: 201
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool suggestCompletions: false
    property alias tabWidth: tabInput.text
    property bool wrapLines: false
    property bool indentWrapped: false
    property alias indentSpaces: indentInput.text
    property bool escapeInStrings: false

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text { x: 18; y: 20; width: 109; height: 16; text: "Code completion:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 135; y: 20; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.suggestCompletions = !root.suggestCompletions } }
    Text { x: 157; y: 20; height: 16; text: "Suggest completions while typing"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 59; width: 109; height: 16; text: "Tab width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 134; y: 54; width: 52; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: tabInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }
    Text { x: 193; y: 59; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 98; width: 109; height: 16; text: "Line wrapping:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 135; y: 98; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.wrapLines = !root.wrapLines } }
    Text { x: 157; y: 98; height: 16; text: "Wrap lines to editor width"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 155; y: 126; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.indentWrapped = !root.indentWrapped } }
    Text { x: 177; y: 126; height: 16; text: "Indent wrapped lines by"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 329; y: 121; width: 52; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: indentInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }
    Text { x: 388; y: 126; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 165; width: 109; height: 16; text: "Formatting:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 135; y: 165; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.escapeInStrings = !root.escapeInStrings } }
    Text { x: 157; y: 165; height: 16; text: "Escape tabs and line breaks in strings"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
}
