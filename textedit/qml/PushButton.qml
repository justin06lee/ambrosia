import QtQuick
import Ambrosia

// A push button as macOS 27.3 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// and at least 64 wide. `small`: a small control, 20 tall with its title
// at 11 (a sheet of AppKit's own, LinkSheet.qml).
Rectangle {
    id: button

    property bool dark: Theme.dark
    property string text
    property bool primary: false
    property bool onAlert: false
    property bool small: false
    // The face when not the default button.
    property color face: dark ? "#353333" : "#ebebeb"
    signal clicked()

    implicitWidth: Math.max(primary && !small ? 64 : 0, label.implicitWidth + (small ? 20 : 26))
    implicitHeight: small ? 20 : 24
    radius: small ? 5 : 6
    color: !enabled ? (dark ? "#2f2d2d" : "#f2f2f2")
         : primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                   : (tap.pressed ? (dark ? "#454343" : "#dcdcdc") : (onAlert ? (dark ? "#565656" : "#e2e2e2") : face))
    Accessible.role: Accessible.Button
    Accessible.name: text

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        style: button.small ? Theme.text.caption : Theme.text.body
        font.weight: button.onAlert ? 500 : style.weight
        color: !button.enabled ? (button.dark ? "#6d6d6d" : "#c3c3c3")
             : button.primary ? Theme.accent.fg : (button.dark ? "#e0e0e0" : "#242424")
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
