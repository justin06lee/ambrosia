import QtQuick
import Ambrosia

// Script Editor History Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEHistoryPreferences.nib (330×141 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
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
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text { x: 18; y: 20.5; width: 75.5; height: 16; text: "Log History:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle { x: 101.5; y: 20; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.enableHistory = !root.enableHistory } }
    Text { x: 123.5; y: 20.5; height: 16; text: "Enable Log History"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Rectangle { x: 121.5; y: 44; width: 16; height: 16; radius: 8; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: { root.unlimitedEntries = true; root.maximumEntries = false } } }
    Text { x: 143.5; y: 44.5; height: 16; text: "Unlimited Entries"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Rectangle { x: 121.5; y: 66; width: 16; height: 16; radius: 8; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: { root.unlimitedEntries = false; root.maximumEntries = true } } }
    Text { x: 143.5; y: 66.5; height: 16; text: "Maximum Entries:"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 258.5; y: 61; width: 52; height: 26; radius: 7; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: maxInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    }

    Text { x: 18; y: 105.5; width: 75.5; height: 16; text: "Logging:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle { x: 101.5; y: 105; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.logOnlyVisible = !root.logOnlyVisible } }
    Text { x: 123.5; y: 105.5; height: 16; text: "Log only when visible"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.letterSpacing: -0.15; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
