import QtQuick
import Ambrosia

// Script Editor General Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEGeneralPreferences.nib (433×273 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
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
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"

    component PrefPopup: Rectangle {
        property string title: ""
        width: 182; height: 24; radius: 7; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: parent.title; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text { x: 18; y: 24; width: 128.5; height: 16; text: "Default Script Editor:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PrefPopup { x: 154.5; y: 20; title: root.defaultEditor }

    Text { x: 18; y: 60; width: 128.5; height: 16; text: "Default Language:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PrefPopup { x: 154.5; y: 56; title: root.defaultLanguage }

    Text { x: 18; y: 96; width: 128.5; height: 16; text: "Default Target:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 154.5; y: 96; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.showTellMenu = !root.showTellMenu } }
    Text { x: 176.5; y: 96; height: 16; text: "Show \u201ctell\u201d application menu"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 132; width: 128.5; height: 16; text: "Dictionary Viewer:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 154.5; y: 132; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.showInherited = !root.showInherited } }
    Text { x: 176.5; y: 132; height: 16; text: "Show inherited items"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 168; width: 128.5; height: 16; text: "Script Menu:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 154.5; y: 168; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.showScriptMenu = !root.showScriptMenu } }
    Text { x: 176.5; y: 168; height: 16; text: "Show Script menu in menu bar"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 174.5; y: 192; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.showComputerScripts = !root.showComputerScripts } }
    Text { x: 196.5; y: 192; height: 16; text: "Show Computer scripts"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 174.5; y: 216; height: 16; text: "Show application scripts:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 332; y: 216; width: 16; height: 16; radius: 8; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: { root.appScriptsAtTop = true; root.appScriptsAtBottom = false } } }
    Text { x: 354; y: 216; height: 16; text: "at top"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 332; y: 237; width: 16; height: 16; radius: 8; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: { root.appScriptsAtTop = false; root.appScriptsAtBottom = true } } }
    Text { x: 354; y: 237; height: 16; text: "at bottom"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
}
