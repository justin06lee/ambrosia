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
    property color face: dark ? "#45413d" : "#efefef"
    signal clicked()

    implicitWidth: Math.max(primary && !small ? 64 : 0, label.implicitWidth + (small ? 20 : 26))
    implicitHeight: small ? 20 : 24
    radius: small ? 5 : 6
    color: !enabled ? (dark ? "#33312f" : "#f2f2f2")
         : primary ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                   : (tap.pressed ? (dark ? "#4a4746" : "#dcdcdc") : (onAlert ? (dark ? "#4c4b4b" : "#e0e0e0") : face))
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: primary ? (dark ? "#ffffff" : "#1c1c1e") : (dark ? "#9a9a9a" : "#444444")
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
        style: button.small ? Theme.text.caption : Theme.text.body
        font.weight: button.primary ? 600 : (button.onAlert ? 500 : 400)
        color: !button.enabled ? (button.dark ? "#6d6d6d" : "#c3c3c3")
             : button.primary ? Theme.accent.fg : (button.dark ? "#e4e4e4" : "#242424")
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
