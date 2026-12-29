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
    signal clicked()

    implicitWidth: Math.max(primary ? 64 : 0, label.implicitWidth + 26)
    implicitHeight: 24
    radius: 6
    color: !enabled ? (Theme.dark ? "#383737" : "#e5e5e5")
                   : primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                   : (tap.pressed ? (Theme.dark ? "#464544" : "#dcdcdc") : (onAlert ? (Theme.dark ? "#565656" : "#e2e2e2") : (Theme.dark ? "#383737" : "#efefef")))
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: primary ? (Theme.dark ? "#ffffff" : "#1c1c1e") : (Theme.dark ? "#9a9a9a" : "#444444")
    opacity: enabled ? 1 : 0.6
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: text
    Keys.onSpacePressed: if (enabled) button.clicked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) button.clicked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) button.clicked(); }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: button.radius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Qt.alpha(Theme.accent.bg, 0.65)
    }


    Label {
        id: label
        anchors.centerIn: parent
        text: button.text
        font.weight: button.onAlert ? 500 : style.weight
        color: !button.enabled ? Theme.color.label.primary : (button.primary ? Theme.accent.fg : Theme.color.label.primary)
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
