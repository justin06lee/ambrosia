import QtQuick
import Ambrosia

// Workflow Dictation Command header bar, pixel-matched to macOS 26
// Automator.framework AMDictationCommandWorkflowHeaderView.nib (469×48 pt).
Rectangle {
    id: root

    implicitWidth: 469
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string commandText: ""
    property bool commandEnabled: false

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color chkOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: Theme.dark ? "#e5e5e5" : "#222222"

    Text {
        x: 2; y: 6; width: 112; height: 14
        text: "Dictation Command:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 119; y: 1; width: 349; height: 24; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 5; y: 0; width: parent.width - 10; height: parent.height
            text: root.commandText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.commandText = text
        }
    }

    Item {
        x: 120; y: 32; width: 125; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.commandEnabled ? root.chkOn : root.chkOff
            Canvas {
                visible: root.commandEnabled; anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Command Enabled"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.commandEnabled = !root.commandEnabled }
    }
}
