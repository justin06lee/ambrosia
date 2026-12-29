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
    color: !enabled ? (Theme.dark ? "#302e2d" : "#f6f6f6")
                    : primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                              : (tap.pressed ? (Theme.dark ? "#464443" : "#dcdcdc") : (onAlert ? (Theme.dark ? "#565656" : "#e2e2e2") : (Theme.dark ? "#393837" : "#efefef")))
    border.width: button.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
    border.color: button.activeFocus ? Theme.accent.bg : (primary ? (Theme.dark ? "#ffffff" : "#1c1c1e") : (Theme.dark ? "#9a9a9a" : "#444444"))
    clip: true
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: text
    Keys.onSpacePressed: if (enabled) button.clicked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) button.clicked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) button.clicked(); }

    Label {
        id: label
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 0.5
        text: button.text
        font.weight: button.primary && button.enabled ? 600 : 400
        color: !button.enabled ? (Theme.dark ? "#6a6968" : "#bebebe")
                               : button.primary ? Theme.accent.fg : (Theme.dark ? "#e4e3e3" : "#282828")
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
