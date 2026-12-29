import QtQuick
import Ambrosia

// A macOS 27 Liquid Glass full-pill push button (28 pt tall, radius height/2):
// the default one wears the accent with a subtle top specular meniscus sheen.
Item {
    id: button

    property string text
    property bool primary
    signal clicked

    implicitWidth: Math.max(label.implicitWidth + 2 * Theme.space.s4, 72)
    implicitHeight: 28
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: button.text
    Keys.onSpacePressed: (event) => { if (button.enabled) { button.clicked(); event.accepted = true; } }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.enabled) { button.clicked(); event.accepted = true; } }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.enabled) { button.clicked(); event.accepted = true; } }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -2
        radius: height / 2
        color: "transparent"
        border.width: 2
        border.color: Theme.accent.bg
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: !button.enabled
            ? (Theme.dark ? "#343332" : "#e9e9e9")
            : button.primary
                ? (area.pressed ? Theme.accent.pressed : (Theme.accentName === "blue" ? "#007aff" : Theme.accent.bg))
                : (area.pressed ? (Theme.dark ? "#646261" : "#d0d0d0") : (Theme.dark ? "#565656" : "#e2e2e2"))
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
            : "transparent"
    }

    Label {
        id: label
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 0.5
        text: button.text
        style: Theme.text.body
        font.weight: button.primary ? Font.DemiBold : Font.Medium
        font.variableAxes: Theme.axesFor(13)
        color: !button.enabled
            ? (Theme.dark ? "#767574" : "#a8a8a8")
            : (button.primary ? Theme.accent.fg : (Theme.dark ? "#e4e4e4" : "#272727"))
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: button.enabled
        onClicked: button.clicked()
    }
}
