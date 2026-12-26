import QtQuick
import Ambrosia

// Script Editor Editing Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEEditingPreferences.nib (451×201 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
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
    readonly property color ctrlBg: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    component CheckBox: Rectangle {
        property bool checked: false
        signal toggled()
        width: 16; height: 16; radius: 4.5
        color: checked ? root.checkOnFill : root.ctrlBg
        Canvas {
            visible: parent.checked
            anchors.fill: parent
            property color ink: root.checkGlyph
            onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.reset()
                c.strokeStyle = ink; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round"
                c.beginPath(); c.moveTo(4.0, 8.2); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.6); c.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    Text { x: 18; y: 20.5; width: 109; height: 16; text: "Code completion:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 135; y: 20; checked: root.suggestCompletions; onToggled: root.suggestCompletions = !root.suggestCompletions }
    Text { x: 157; y: 20.5; height: 16; text: "Suggest completions while typing"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 59.5; width: 109; height: 16; text: "Tab width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 134; y: 54; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: tabInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }
    Text { x: 193; y: 59.5; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 98.5; width: 109; height: 16; text: "Line wrapping:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 135; y: 98; checked: root.wrapLines; onToggled: root.wrapLines = !root.wrapLines }
    Text { x: 157; y: 98.5; height: 16; text: "Wrap lines to editor width"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    CheckBox { x: 155; y: 126; checked: root.indentWrapped; onToggled: root.indentWrapped = !root.indentWrapped }
    Text { x: 177; y: 126.5; height: 16; text: "Indent wrapped lines by"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 329; y: 121; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: indentInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }
    Text { x: 388; y: 126.5; height: 16; text: "spaces"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 165.5; width: 109; height: 16; text: "Formatting:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 135; y: 165; checked: root.escapeInStrings; onToggled: root.escapeInStrings = !root.escapeInStrings }
    Text { x: 157; y: 165.5; height: 16; text: "Escape tabs and line breaks in strings"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
