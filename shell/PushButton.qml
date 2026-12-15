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
        color: button.primary
            ? (area.pressed ? Theme.accent.pressed : Theme.accent.bg)
            : (area.pressed ? (Theme.dark ? "#545353" : "#cccccc") : (Theme.dark ? "#464545" : "#d9d9d9"))
        border.width: 0

        // Subtle satin top sheen matching macOS 26 NSButton capsules.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: height / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, button.primary ? 0.10 : (Theme.dark ? 0.05 : 0.14)) }
                GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }
    }

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        style: Theme.text.body
        font.weight: button.primary ? Font.Medium : Font.Normal
        color: button.primary ? Theme.accent.fg : Theme.color.label.primary
    }

    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
