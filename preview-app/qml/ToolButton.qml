import QtQuick
import Ambrosia
import Preview

// A button in a toolbar capsule: a glyph, lit under the pointer's press;
// gray in a window that isn't in front, grayer when it can do nothing.
Item {
    id: button

    required property var window
    property string glyph
    property string label: ""
    property real glyphSize: 19
    property bool usable: true
    property bool activeTint: false
    readonly property bool pressed: area.pressed && usable
    signal clicked()

    width: Look.control
    height: Look.control
    activeFocusOnTab: usable
    Accessible.role: Accessible.Button
    Accessible.name: label !== "" ? label : glyph
    Keys.onSpacePressed: if (usable) button.clicked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (usable) button.clicked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (usable) button.clicked(); }

    Rectangle {
        visible: button.activeFocus
        anchors.centerIn: parent
        width: parent.width - 4
        height: 30
        radius: height / 2
        color: "transparent"
        border.width: 2.5
        border.color: Qt.alpha(Theme.accent.bg, 0.65)
    }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 6
        height: 28
        radius: height / 2
        color: Look.pressed
        visible: button.pressed
    }
    Glyph {
        anchors.centerIn: parent
        name: button.glyph
        size: button.glyphSize
        color: button.activeTint ? "#ffffff" : (!button.usable ? Look.glyphOff : button.window.looksActive ? Look.glyph : Look.glyphInactive)
    }
    // Not a TapHandler: a tap would reach what lies under a menu too.
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: button.usable
        onClicked: button.clicked()
    }
}
