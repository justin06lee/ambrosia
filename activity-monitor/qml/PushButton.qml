import QtQuick
import Ambrosia

// A push button as macOS 26 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// with a vertical Liquid Glass specular meniscus and at least 64 wide.
Rectangle {
    id: button

    property string text
    property bool primary: false
    property bool onAlert: false
    property int textSize: 0
    signal clicked()

    implicitWidth: Math.max(primary ? 64 : 0, label.implicitWidth + 26)
    implicitHeight: 24
    radius: 6
    color: primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                   : (tap.pressed ? (Theme.dark ? "#464544" : "#dcdcdc") : (onAlert ? (Theme.dark ? "#565656" : "#e2e2e2") : (Theme.dark ? "#373737" : "#efefef")))
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.Button
    Accessible.name: text


    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        font.pixelSize: button.textSize > 0 ? button.textSize : style.size
        font.weight: button.onAlert ? 500 : style.weight
        color: button.primary ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
