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
    color: primary ? (tap.pressed ? "#0064d6" : "#007aff")
                   : alert ? (tap.pressed ? (Theme.dark ? "#5d5c5c" : "#cecece") : (Theme.dark ? "#52514f" : "#dfdfdf"))
                           : (tap.pressed ? (Theme.dark ? "#4c4744" : "#dcdcdc") : (Theme.dark ? "#413c39" : "#efefef"))
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.Button
    Accessible.name: text

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        font.weight: button.primary ? 600 : (button.alert ? 500 : 400)
        color: button.primary ? Theme.accent.fg : button.alert ? (Theme.dark ? "#e7e7e7" : "#242424") : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
