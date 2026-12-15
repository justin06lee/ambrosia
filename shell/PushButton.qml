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
            : (area.pressed ? Theme.color.fill.primary : (Theme.dark ? "#28ffffff" : "#12000000"))
        border.width: button.primary ? 0 : 0.5
        border.color: Theme.dark ? "#22ffffff" : "#14000000"

        // Vertical top/bottom Liquid Glass specular meniscus sheen (matched to macOS 26 NSButton).
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: height / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, button.primary ? 0.26 : (Theme.dark ? 0.16 : 0.45)) }
                GradientStop { position: 0.28; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 0.78; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, button.primary ? 0.14 : (Theme.dark ? 0.08 : 0.0)) }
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
