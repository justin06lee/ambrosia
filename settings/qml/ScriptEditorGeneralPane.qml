import QtQuick
import Ambrosia

// Script Editor General Preferences pane (SEGeneralPreferences-view-431x273, 433x273).
// Pixel-matched against macOS 27.3 Script Editor.app (SEGeneralPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 433
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int editorIndex: 0
    property int languageIndex: 0
    property bool showTellMenu: false
    property bool showInherited: false
    property bool showScriptMenu: false
    property bool showComputerScripts: false
    property int appScriptsPosition: -1 // -1 none, 0 top, 1 bottom

    readonly property var editorOptions: ["No Script Editor found", "Select..."]
    readonly property var languageOptions: ["AppleScript", "JavaScript"]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    component PopUp: Rectangle {
        id: pop
        property string text: ""
        signal cycled()
        height: 24; radius: 6; color: root.popFill
        Text {
            x: 12; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: pop.text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: pop.cycled() }
    }

    component CheckRow: Item {
        id: chk
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16; width: 240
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

    component RadioRow: Item {
        id: rad
        property bool selected: false
        property string label: ""
        signal chosen()
        height: 16; width: 85
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: rad.selected ? root.chkOnFill : root.chkOffFill
            Rectangle {
                visible: rad.selected
                anchors.centerIn: parent; width: 6; height: 6; radius: 3
                color: root.chkGlyph
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: rad.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: rad.chosen() }
    }

    Text { x: 18; y: 24; width: 128.5; horizontalAlignment: Text.AlignRight; text: "Default Script Editor:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 154.5; y: 20; width: 182; text: root.editorOptions[root.editorIndex]; onCycled: root.editorIndex = (root.editorIndex + 1) % root.editorOptions.length }

    Text { x: 18; y: 60; width: 128.5; horizontalAlignment: Text.AlignRight; text: "Default Language:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 154.5; y: 56; width: 182; text: root.languageOptions[root.languageIndex]; onCycled: root.languageIndex = (root.languageIndex + 1) % root.languageOptions.length }

    Text { x: 18; y: 96; width: 128.5; horizontalAlignment: Text.AlignRight; text: "Default Target:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 154.5; y: 96; label: "Show \u201ctell\u201d application menu"; checked: root.showTellMenu; onToggled: root.showTellMenu = !root.showTellMenu }

    Text { x: 18; y: 132; width: 128.5; horizontalAlignment: Text.AlignRight; text: "Dictionary Viewer:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 154.5; y: 132; label: "Show inherited items"; checked: root.showInherited; onToggled: root.showInherited = !root.showInherited }

    Text { x: 18; y: 168; width: 128.5; horizontalAlignment: Text.AlignRight; text: "Script Menu:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    CheckRow { x: 154.5; y: 168; label: "Show Script menu in menu bar"; checked: root.showScriptMenu; onToggled: root.showScriptMenu = !root.showScriptMenu }
    CheckRow { x: 174.5; y: 192; label: "Show Computer scripts"; checked: root.showComputerScripts; onToggled: root.showComputerScripts = !root.showComputerScripts }

    Text { x: 174.5; y: 216; text: "Show application scripts:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    RadioRow { x: 332; y: 216; label: "at top"; selected: root.appScriptsPosition === 0; onChosen: root.appScriptsPosition = 0 }
    RadioRow { x: 332; y: 237; label: "at bottom"; selected: root.appScriptsPosition === 1; onChosen: root.appScriptsPosition = 1 }
}
