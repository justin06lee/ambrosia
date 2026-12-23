import QtQuick
import Ambrosia

// Script Editor Editing Preferences pane (SEEditingPreferences-view-447x193, 451x201).
// Pixel-matched against macOS 27.3 Script Editor.app (SEEditingPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 451
    implicitHeight: 201
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool suggestCompletions: false
    property string tabWidth: ""
    property bool wrapLines: false
    property bool indentWrapped: false
    property string indentSpaces: ""
    property bool escapeInStrings: false

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component CheckRow: Item {
        id: chk
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16; width: 260
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: chkCv
                anchors.fill: parent; visible: chk.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: chk.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: chk.toggled() }
    }

    Text { x: 18; y: 20; width: 109; horizontalAlignment: Text.AlignRight; text: "Code completion:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 135; y: 20; label: "Suggest completions while typing"; checked: root.suggestCompletions; onToggled: root.suggestCompletions = !root.suggestCompletions }

    Text { x: 18; y: 59; width: 109; horizontalAlignment: Text.AlignRight; text: "Tab width:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 134; y: 54; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: root.tabWidth; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.tabWidth = text
        }
    }
    Text { x: 193; y: 59; text: "spaces"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Text { x: 18; y: 98; width: 109; horizontalAlignment: Text.AlignRight; text: "Line wrapping:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 135; y: 98; label: "Wrap lines to editor width"; checked: root.wrapLines; onToggled: root.wrapLines = !root.wrapLines }
    CheckRow { x: 155; y: 126; width: 168; label: "Indent wrapped lines by"; checked: root.indentWrapped; onToggled: root.indentWrapped = !root.indentWrapped }
    Rectangle {
        x: 329; y: 121; width: 52; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: root.indentSpaces; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.indentSpaces = text
        }
    }
    Text { x: 388; y: 126; text: "spaces"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Text { x: 18; y: 165; width: 109; horizontalAlignment: Text.AlignRight; text: "Formatting:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 135; y: 165; label: "Escape tabs and line breaks in strings"; checked: root.escapeInStrings; onToggled: root.escapeInStrings = !root.escapeInStrings }
}
