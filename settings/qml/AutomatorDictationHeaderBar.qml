import QtQuick
import Ambrosia

// Automator Dictation Command Workflow header bar (AMDictationCommandWorkflowHeaderView, 469x48).
// Pixel-matched against macOS 26 Automator.framework (AMDictationCommandWorkflowHeaderView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 469
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string commandPhrase: ""
    property bool commandEnabled: false

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color checkText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 0
        y: 6
        width: 114
        text: "Dictation Command:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    // Small NSTextField bezel draws 1pt outside AppKit frame (120, 2, 347x22)
    Rectangle {
        x: 119
        y: 1
        width: 349
        height: 24
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandPhrase
            onTextEdited: root.commandPhrase = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
            clip: true
        }
    }

    Item {
        x: 120
        y: 32
        width: 120
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.commandEnabled ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.commandEnabled
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 10
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 20
            y: 0
            text: "Command Enabled"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.commandEnabled = !root.commandEnabled }
    }
}
