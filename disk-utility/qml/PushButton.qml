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
    color: primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                   : alert ? (tap.pressed ? (Theme.dark ? "#5b5959" : "#cecece") : (Theme.dark ? "#504f4f" : "#e0e0e0"))
                           : (tap.pressed ? (Theme.dark ? "#4e4744" : "#dcdcdc") : (Theme.dark ? "#3e3b3a" : "#efefef"))
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: primary ? (Theme.dark ? "#ffffff" : "#1c1c1e") : (Theme.dark ? "#9a9a9a" : "#444444")
    opacity: enabled ? 1 : 0.45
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
        anchors.verticalCenterOffset: 0.5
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
