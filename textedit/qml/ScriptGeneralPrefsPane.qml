import QtQuick
import Ambrosia

// Script Editor General Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEGeneralPreferences.nib (433×273 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    implicitWidth: 433
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string defaultEditor: "No Script Editor found"
    property string defaultLanguage: "AppleScript"
    property bool showTellMenu: false
    property bool showInherited: false
    property bool showScriptMenu: false
    property bool showComputerScripts: false
    property bool appScriptsAtTop: false
    property bool appScriptsAtBottom: false

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlBg: dark ? "#403f3f" : "#ebebeb"
    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color checkOnFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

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

    component PrefPopup: Rectangle {
        property string title: ""
        width: 182; height: 24; radius: 7; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: parent.title; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: parent.width - 19.5; y: 6.5; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(8.7, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(8.7, 7.5); ctx.stroke()
            }
        }
    }

    Text { x: 18; y: 24.5; width: 128; height: 16; text: "Default Script Editor:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    PrefPopup { x: 154.5; y: 20; title: root.defaultEditor }

    Text { x: 18; y: 60.5; width: 128; height: 16; text: "Default Language:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    PrefPopup { x: 154.5; y: 56; title: root.defaultLanguage }

    Text { x: 18; y: 96.5; width: 128; height: 16; text: "Default Target:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 154.5; y: 96; checked: root.showTellMenu; onToggled: root.showTellMenu = !root.showTellMenu }
    Text { x: 176.5; y: 96.5; height: 16; text: "Show \u201ctell\u201d application menu"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 132.5; width: 128; height: 16; text: "Dictionary Viewer:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 154.5; y: 132; checked: root.showInherited; onToggled: root.showInherited = !root.showInherited }
    Text { x: 176.5; y: 132.5; height: 16; text: "Show inherited items"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 18; y: 168.5; width: 128; height: 16; text: "Script Menu:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    CheckBox { x: 154.5; y: 168; checked: root.showScriptMenu; onToggled: root.showScriptMenu = !root.showScriptMenu }
    Text { x: 176.5; y: 168.5; height: 16; text: "Show Script menu in menu bar"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    CheckBox { x: 174.5; y: 192; checked: root.showComputerScripts; onToggled: root.showComputerScripts = !root.showComputerScripts }
    Text { x: 196.5; y: 192.5; height: 16; text: "Show Computer scripts"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }

    Text { x: 174.5; y: 216.5; height: 16; text: "Show application scripts:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    RadioBtn { x: 332; y: 216; checked: root.appScriptsAtTop; onChosen: { root.appScriptsAtTop = true; root.appScriptsAtBottom = false } }
    Text { x: 354; y: 216.5; height: 16; text: "at top"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    RadioBtn { x: 332; y: 237; checked: root.appScriptsAtBottom; onChosen: { root.appScriptsAtTop = false; root.appScriptsAtBottom = true } }
    Text { x: 354; y: 237.5; height: 16; text: "at bottom"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
}
