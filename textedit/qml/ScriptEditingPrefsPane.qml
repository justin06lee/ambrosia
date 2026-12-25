import QtQuick
import Ambrosia

// Script Editor Editing Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEEditingPreferences.nib (451×201 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 451
    implicitHeight: 201
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool suggestCompletions: false
    property alias tabWidth: tabInput.text
    property bool wrapLines: false
    property bool indentWrapped: false
    property alias indentSpaces: indentInput.text
    property bool escapeInStrings: false

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text { x: 18; y: 20.5; width: 109; height: 16; text: "Code completion:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle { x: 135; y: 20; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.suggestCompletions = !root.suggestCompletions } }
    Text { x: 157; y: 20.5; height: 16; text: "Suggest completions while typing"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 59.5; width: 109; height: 16; text: "Tab width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 134; y: 54; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: tabInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }
    Text { x: 193; y: 59.5; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 98.5; width: 109; height: 16; text: "Line wrapping:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle { x: 135; y: 98; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.wrapLines = !root.wrapLines } }
    Text { x: 157; y: 98.5; height: 16; text: "Wrap lines to editor width"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Rectangle { x: 155; y: 126; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.indentWrapped = !root.indentWrapped } }
    Text { x: 177; y: 126.5; height: 16; text: "Indent wrapped lines by"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 329; y: 121; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: indentInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }
    Text { x: 388; y: 126.5; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 165.5; width: 109; height: 16; text: "Formatting:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle { x: 135; y: 165; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.escapeInStrings = !root.escapeInStrings } }
    Text { x: 157; y: 165.5; height: 16; text: "Escape tabs and line breaks in strings"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
