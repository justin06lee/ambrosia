import QtQuick
import Ambrosia

// A push button as macOS 26 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// with a vertical Liquid Glass specular meniscus and at least 64 wide.
Rectangle {
    id: button

    property string text
    property bool primary: false
    property bool alert: false
    signal clicked()

    implicitWidth: Math.max(primary ? 64 : 0, label.implicitWidth + 26)
    implicitHeight: 24
    radius: 6
    color: primary ? (tap.pressed ? Qt.darker(Theme.accent.bg, Theme.dark ? 0.8 : 1.08) : Theme.accent.bg)
                   : alert ? (tap.pressed ? (Theme.dark ? "#545353" : "#cecece") : (Theme.dark ? "#464545" : "#dbdbdb"))
                           : (tap.pressed ? (Theme.dark ? "#494542" : "#dcdcdc") : (Theme.dark ? "#3a3633" : "#ececec"))
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.Button
    Accessible.name: text

    Rectangle {
        visible: button.primary
        anchors.fill: parent
        radius: button.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#28ffffff" }
            GradientStop { position: 0.22; color: "transparent" }
            GradientStop { position: 0.80; color: "transparent" }
            GradientStop { position: 1.0; color: "#14ffffff" }
        }
    }

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        color: button.primary ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
