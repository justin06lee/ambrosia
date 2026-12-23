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
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.ComboBox
    Accessible.name: text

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
        x: button.filled ? 11 : 0
        anchors.verticalCenter: parent.verticalCenter
        text: button.text
    }
    Rectangle {
        x: parent.width - Look.popupEnd - width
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
        onClicked: {
            menu.openOver(button);
            menu.x = label.x - 25; // the menu's text over the button's
        }
    }
    PopupMenu {
        id: menu
        items: button.items
        current: button.current
        onChosen: (value) => button.chosen(value)
    }
}
