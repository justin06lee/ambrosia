// AutomatorActionOptionsPane.qml — Automator action input and run-time options pane
// Nib: Automator.framework/AMShowWhenRun-view-440x52 (440x56)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 440
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool optionsEnabled: false
    property bool ignoreInput: false
    property bool showWhenRun: false
    property bool showSelectedOnly: false

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cbOffBg: dark ? "#343434" : "#dedede"
    readonly property color cbOnBg: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbDisBg: dark ? "#292929" : "#e9e9e9"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color disText: dark ? "#565656" : "#b6b6b6"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Item {
        x: 10; y: 10; width: 165; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.optionsEnabled ? (root.ignoreInput ? root.cbOnBg : root.cbOffBg) : root.cbDisBg
        }
        Text {
            x: 19; y: 0
            text: "Ignore this action's input"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.optionsEnabled ? root.labelText : root.disText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.ignoreInput = !root.ignoreInput }
    }

    Item {
        x: 10; y: 32; width: 235; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.optionsEnabled ? (root.showWhenRun ? root.cbOnBg : root.cbOffBg) : root.cbDisBg
        }
        Text {
            x: 19; y: 0
            text: "Show this action when the workflow runs"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.optionsEnabled ? root.labelText : root.disText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.showWhenRun = !root.showWhenRun }
    }

    Item {
        x: 254.5; y: 32; width: 175; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.optionsEnabled ? (root.showSelectedOnly ? root.cbOnBg : root.cbOffBg) : root.cbDisBg
        }
        Text {
            x: 19; y: 0
            text: "Show only the selected items"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.optionsEnabled ? root.labelText : root.disText
        }
        MouseArea { anchors.fill: parent; enabled: root.optionsEnabled; onClicked: root.showSelectedOnly = !root.showSelectedOnly }
    }
}
