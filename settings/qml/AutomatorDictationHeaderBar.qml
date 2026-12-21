import QtQuick
import Ambrosia

// Automator Dictation Command Workflow header bar (AMDictationCommandWorkflowHeaderView, 469x48).
// Pixel-matched against macOS 27 Automator.framework (AMDictationCommandWorkflowHeaderView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 469
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string commandPhrase: ""
    property bool commandEnabled: false

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color checkText: dark ? "#dedddd" : "#272727"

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
