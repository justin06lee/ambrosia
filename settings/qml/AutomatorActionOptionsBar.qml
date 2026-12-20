import QtQuick
import Ambrosia

// Automator Action Run Options bar (AMShowWhenRun, 440x56).
// Pixel-matched against macOS 27 Automator.framework (AMShowWhenRun.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 440
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool optionsEnabled: false
    property bool ignoreInput: false
    property bool showWhenRun: false
    property bool showSelectedOnly: false

    readonly property color checkFill: optionsEnabled ? (dark ? "#403f3f" : "#ebebeb") : (dark ? "#343232" : "#f5f5f5")
    readonly property color checkActiveFill: optionsEnabled ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#3a3939" : "#f0f0f0")
    readonly property color checkGlyph: optionsEnabled ? "#ffffff" : (dark ? "#706f6f" : "#c0c0c0")
    readonly property color checkText: optionsEnabled ? (dark ? "#e5e5e5" : "#232323") : (dark ? "#6f6e6e" : "#b6b6b6")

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
