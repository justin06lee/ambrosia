import QtQuick
import Ambrosia

// A push button as macOS 26 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// and at least 64 wide.
Rectangle {
    id: button

    property string text
    property bool primary: false
    signal clicked()

    implicitWidth: Math.max(primary ? 64 : 0, label.implicitWidth + 26)
    implicitHeight: 24
    radius: 6
    color: !enabled ? (Theme.dark ? "#292828" : "#f5f5f5")
                    : primary ? (tap.pressed ? Qt.darker(Theme.accent.bg, Theme.dark ? 0.8 : 1.08) : Theme.accent.bg)
                              : (tap.pressed ? (Theme.dark ? "#464544" : "#dcdcdc") : (Theme.dark ? "#323130" : "#ececec"))
    clip: true
    Accessible.role: Accessible.Button
    Accessible.name: text

    // macOS 26 vertical Liquid Glass specular meniscus highlight on enabled primary button; subtle top sheen in Dark.
    Rectangle {
        visible: button.enabled && (button.primary || Theme.dark)
        anchors.fill: parent
        anchors.margins: 0.5
        radius: parent.radius - 0.5
        color: "transparent"
        gradient: Gradient {
            GradientStop { position: 0.0; color: button.primary ? Qt.rgba(1, 1, 1, Theme.dark ? 0.24 : 0.30) : Qt.rgba(1, 1, 1, 0.08) }
            GradientStop { position: 0.28; color: "transparent" }
            GradientStop { position: 0.78; color: "transparent" }
            GradientStop { position: 1.0; color: button.primary ? Qt.rgba(1, 1, 1, 0.14) : "transparent" }
        }
    }

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        color: !button.enabled ? (Theme.dark ? "#6c6b6a" : "#b5b5b5")
                               : button.primary ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
