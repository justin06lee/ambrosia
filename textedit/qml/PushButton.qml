import QtQuick
import Ambrosia

// A push button as macOS 26 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// and at least 64 wide. `small`: a small control, 20 tall with its title
// at 11 (a sheet of AppKit's own, LinkSheet.qml).
Rectangle {
    id: button

    property string text
    property bool primary: false
    property bool small: false
    // The face when not the default button.
    property color face: Theme.dark ? "#383736" : "#eaeaea"
    signal clicked()

    implicitWidth: Math.max(primary && !small ? 64 : 0, label.implicitWidth + (small ? 20 : 26))
    implicitHeight: small ? 20 : 24
    radius: small ? 5 : 6
    color: primary ? (tap.pressed ? Qt.darker(Theme.accent.bg, Theme.dark ? 0.8 : 1.08) : Theme.accent.bg)
                   : (tap.pressed ? (Theme.dark ? "#464544" : "#dcdcdc") : face)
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
        style: button.small ? Theme.text.caption : Theme.text.body
        color: button.primary ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
