import QtQuick
import Ambrosia

// A macOS 26 Liquid Glass full-pill push button (28 pt tall, radius height/2):
// the default one wears the accent with a subtle top specular meniscus sheen.
Item {
    id: button

    property string text
    property bool primary
    signal clicked

    implicitWidth: Math.max(label.implicitWidth + 2 * Theme.space.s4, 72)
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: !button.enabled
            ? (Theme.dark ? "#343332" : "#e9e9e9")
            : button.primary
                ? (area.pressed ? "#0064d6" : "#007aff")
                : (area.pressed ? (Theme.dark ? "#5c5a59" : "#cccccc") : (Theme.dark ? "#4e4c4b" : "#d9d9d9"))
        border.width: 0
    }

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        style: Theme.text.body
        font.weight: button.primary ? Font.Medium : Font.Normal
        color: !button.enabled
            ? (Theme.dark ? "#767574" : "#a8a8a8")
            : (button.primary ? Theme.accent.fg : Theme.color.label.primary)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: button.enabled
        onClicked: button.clicked()
    }
}
