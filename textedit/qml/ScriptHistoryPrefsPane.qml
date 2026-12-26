import QtQuick
import Ambrosia

// Script Editor History Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEHistoryPreferences.nib (330×141 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    implicitWidth: 330
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool enableHistory: false
    property bool unlimitedEntries: false
    property bool maximumEntries: false
    property alias maxEntriesText: maxInput.text
    property bool logOnlyVisible: false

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

    component RadioBtn: Rectangle {
        property bool checked: false
        signal chosen()
        width: 16; height: 16; radius: 8
        color: checked ? root.checkOnFill : root.ctrlBg
        Rectangle { visible: parent.checked; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.checkGlyph }
        MouseArea { anchors.fill: parent; onClicked: parent.chosen() }
    }

    Text { x: 18; y: 20.5; width: 75; height: 16; text: "Log History:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 101.5; y: 20; checked: root.enableHistory; onToggled: root.enableHistory = !root.enableHistory }
    Text { x: 123.5; y: 20.5; height: 16; text: "Enable Log History"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    RadioBtn { x: 121.5; y: 44; checked: root.unlimitedEntries; onChosen: { root.unlimitedEntries = true; root.maximumEntries = false } }
    Text { x: 143.5; y: 44.5; height: 16; text: "Unlimited Entries"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    RadioBtn { x: 121.5; y: 66; checked: root.maximumEntries; onChosen: { root.unlimitedEntries = false; root.maximumEntries = true } }
    Text { x: 143.5; y: 66.5; height: 16; text: "Maximum Entries:"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 258.5; y: 61; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: maxInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }

    Text { x: 18; y: 105.5; width: 75; height: 16; text: "Logging:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 101.5; y: 105; checked: root.logOnlyVisible; onToggled: root.logOnlyVisible = !root.logOnlyVisible }
    Text { x: 123.5; y: 105.5; height: 16; text: "Log only when visible"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
