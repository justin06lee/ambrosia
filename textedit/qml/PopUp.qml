import QtQuick
import Ambrosia
import TextEditor

// A pop-up button of the format bar: what is chosen (as words or a glyph)
// and its chevrons on a rounded face; a press drops its menu.
Rectangle {
    id: button

    property string text
    property string glyph
    // "chevronUpDown" for a choice among many, "chevronDown" for a menu.
    property string chevron: "chevronUpDown"
    property var items: []
    property var current
    property real menuWidth: 0
    property real menuHeight: 420
    property color face: Look.controlFill
    property bool alignLeft: false
    signal chosen(var value)

    height: Look.control
    radius: Look.controlRadius
    color: area.pressed || menu.visible ? Look.controlPressed : face
    border.width: button.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
    border.color: button.activeFocus ? Theme.accent.bg : (Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
    activeFocusOnTab: true
    Accessible.role: Accessible.ComboBox
    Accessible.name: button.text || button.glyph
    Keys.onSpacePressed: (event) => { menu.visible ? menu.close() : menu.openUnder(button); event.accepted = true; }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.visible ? menu.close() : menu.openUnder(button); event.accepted = true; }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } menu.visible ? menu.close() : menu.openUnder(button); event.accepted = true; }
    Keys.onDownPressed: (event) => { if (!menu.visible) menu.openUnder(button); event.accepted = true; }

    Glyph {
        visible: button.glyph !== ""
        anchors.left: parent.left
        anchors.leftMargin: 4.5
        anchors.verticalCenter: parent.verticalCenter
        name: button.glyph
        size: 15
        color: Look.glyph
    }
    Label {
        visible: button.glyph === ""
        anchors.left: parent.left
        anchors.leftMargin: button.alignLeft ? 10 : 1.5
        anchors.right: parent.right
        anchors.rightMargin: button.alignLeft ? 14 : 21.5
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        horizontalAlignment: button.alignLeft ? Text.AlignLeft : Text.AlignHCenter
        elide: Text.ElideRight
        text: button.text
        font.pixelSize: 11
        font.weight: Look.dark ? 500 : 400
        color: button.alignLeft ? Theme.color.label.primary : Look.controlText
    }
    Glyph {
        anchors.right: parent.right
        anchors.rightMargin: button.chevron === "chevronDown" ? 6.5 : 6
        anchors.verticalCenter: parent.verticalCenter
        name: button.chevron
        size: button.chevron === "chevronDown" ? 10 : 11
        color: button.alignLeft ? Theme.color.label.primary : Look.glyph
    }
    MouseArea {
        id: area
        anchors.fill: parent
        onPressed: menu.visible ? menu.close() : menu.openUnder(button)
    }
    PopupMenu {
        id: menu
        items: button.items
        current: button.current
        minimumWidth: Math.max(button.width, button.menuWidth)
        maximumHeight: button.menuHeight
        onChosen: (value) => button.chosen(value)
    }
}
