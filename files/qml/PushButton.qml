import QtQuick
import Ambrosia

// A push button as macOS 26 draws one (design/tokens.ts, controls.push):
// its title on a rounded face 24 tall; the default one in the accent color
// and at least 64 wide.
Rectangle {
    id: button

    property string text
    property bool primary: false
    property bool onAlert: false
    signal clicked()

    implicitWidth: Math.max(primary ? 64 : 0, label.implicitWidth + 26)
    implicitHeight: 24
    radius: 6
    color: !enabled ? (Theme.dark ? "#2d2b2b" : "#f5f5f5")
                    : primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                              : (tap.pressed ? (Theme.dark ? "#444343" : "#dcdcdc") : (onAlert ? (Theme.dark ? "#565656" : "#e2e2e2") : (Theme.dark ? "#353333" : "#ebebeb")))
    border.width: button.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
    border.color: button.activeFocus ? Theme.accent.bg : (primary ? (Theme.dark ? "#ffffff" : "#1c1c1e") : (Theme.dark ? "#9a9a9a" : "#444444"))
    clip: true
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: text
    Keys.onSpacePressed: if (enabled) button.clicked()
    Keys.onReturnPressed: if (enabled) button.clicked()
    Keys.onEnterPressed: if (enabled) button.clicked()

    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        font.weight: button.onAlert ? 500 : (style ? style.weight : 400)
        color: !button.enabled ? (Theme.dark ? "#6d6d6d" : "#b8b8b8")
                               : button.primary ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
