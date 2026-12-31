import QtQuick
import Ambrosia
import Settings

// A pop-up button as macOS 26's System Settings draws it: the choice in
// plain text, then the up-down chevrons on a small capsule; a click opens
// its menu with the choice over the text.
Item {
    id: button

    property var items: [] // [{text, value}], as PopupMenu takes them
    property var current
    property bool filled: false
    signal chosen(var value)

    readonly property string text: items.find(item => item.value === current)?.text ?? ""

    implicitWidth: (filled ? 11 : 0) + label.implicitWidth + Look.popupTextGap + Look.popupChevronWidth + Look.popupEnd
    implicitHeight: Look.popupHeight
    opacity: enabled ? 1 : (Look.dark ? 0.34 : 0.42)
    activeFocusOnTab: true
    Accessible.role: Accessible.ComboBox
    Accessible.name: text

    function openMenu() {
        menu.openOver(button);
        menu.x = label.x - 25; // the menu's text over the button's
    }

    Keys.onSpacePressed: openMenu()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } openMenu(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } openMenu(); }
    Keys.onDownPressed: openMenu()
    Keys.onUpPressed: openMenu()

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: Look.pushRadius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    Rectangle {
        visible: button.filled || Theme.increaseContrast || Theme.showBorders
        anchors.fill: parent
        radius: Look.pushRadius
        color: button.filled ? Look.face : "transparent"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast ? (Look.dark ? "#8e8c8a" : "#636366") : (Look.dark ? "#5a5856" : "#b8b8bc")
    }
    Label {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: button.filled ? 11 : 0
        anchors.verticalCenter: parent.verticalCenter
        text: button.text
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: Look.popupEnd
        anchors.verticalCenter: parent.verticalCenter
        width: Look.popupChevronWidth
        height: Look.popupChevronHeight
        radius: width / 2
        color: button.filled ? "transparent" : Look.face
        Glyph {
            anchors.centerIn: parent
            name: "chevronUpDown"
            size: 16 // 7 × 10.5, as the Mac draws them
            color: Theme.color.label.primary
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: button.openMenu()
    }
    PopupMenu {
        id: menu
        items: button.items
        current: button.current
        onChosen: (value) => button.chosen(value)
    }
}
