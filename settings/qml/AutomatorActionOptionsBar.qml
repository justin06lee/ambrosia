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
    property bool optionsEnabled: true
    property bool ignoreInput: false
    property bool showWhenRun: false
    property bool showSelectedOnly: false

    readonly property color checkFill: optionsEnabled ? (dark ? "#393838" : "#e6e6e6") : (dark ? "#2f2d2d" : "#f2f2f2")
    readonly property color checkActiveFill: optionsEnabled ? (dark ? "#434141" : "#dbdbdb") : (dark ? "#343232" : "#ececec")
    readonly property color checkGlyph: optionsEnabled ? (dark ? "#e3e2e2" : "#212121") : (dark ? "#888787" : "#a8a8a8")
    readonly property color checkText: optionsEnabled ? (dark ? "#dedddd" : "#272727") : (dark ? "#5a5959" : "#bdbdbd")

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
