import QtQuick
import Ambrosia

// Automator Action Run Options bar (AMShowWhenRun, 440x56).
// Pixel-matched against macOS 26 Automator.framework (AMShowWhenRun.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 440
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool optionsEnabled: false
    property bool ignoreInput: false
    property bool showWhenRun: false
    property bool showSelectedOnly: false

    readonly property color checkFill: optionsEnabled ? (dark ? "#343434" : "#dedede") : (dark ? "#292929" : "#e9e9e9")
    readonly property color checkActiveFill: optionsEnabled ? (dark ? "#3e3e3e" : "#d4d4d4") : (dark ? "#2e2e2e" : "#e4e4e4")
    readonly property color checkGlyph: optionsEnabled ? (dark ? "#e1e1e1" : "#202020") : (dark ? "#626262" : "#a9a9a9")
    readonly property color checkText: optionsEnabled ? (dark ? "#dfdfdf" : "#232323") : (dark ? "#565656" : "#b6b6b6")

    Item {
        x: 10
        y: 10
        width: 152
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.ignoreInput ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.ignoreInput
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
            text: "Ignore this action's input"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.ignoreInput = !root.ignoreInput }
    }

    Item {
        x: 10
        y: 32
        width: 235
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.showWhenRun ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.showWhenRun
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
            text: "Show this action when the workflow runs"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.showWhenRun = !root.showWhenRun }
    }

    Item {
        x: 254.5
        y: 32
        width: 175
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.showSelectedOnly ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.showSelectedOnly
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
            text: "Show only the selected items"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.showSelectedOnly = !root.showSelectedOnly }
    }
}
