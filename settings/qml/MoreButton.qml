import QtQuick
import Ambrosia
import Settings

// A pull-down's button, as Network's foot has it: ⋯ and a small chevron on a
// push button's face, 61.5 wide.
Rectangle {
    id: button

    signal clicked()

    implicitWidth: 61.5
    implicitHeight: Look.popupHeight
    radius: Look.pushRadius
    color: tap.pressed ? Look.facePressed : Look.face
    activeFocusOnTab: true
    Accessible.role: Accessible.ButtonMenu
    Accessible.name: qsTr("More")
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } clicked(); e.accepted = true; }
    Keys.onEnterPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } clicked(); e.accepted = true; }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -2
        radius: button.radius + 2
        color: "transparent"
        border.width: 2
        border.color: Look.focusRing
    }

    Label {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "⋯"
    }
    Glyph {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        name: "chevronDown"
        size: 10
        color: Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
