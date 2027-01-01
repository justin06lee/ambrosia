import QtQuick
import QtQuick.Window
import Ambrosia
import Settings

// The help button at a page's foot: a 24 point circle with a question mark,
// at the right, 20 below the last box.
Rectangle {
    id: button

    property string topic: ""
    signal clicked()

    width: Look.help
    height: Look.help
    radius: width / 2
    color: area.pressed ? Theme.color.fill.primary : Look.helpFace
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: Theme.increaseContrast ? (Look.dark ? "#8e8c8a" : "#636366") : (Look.dark ? "#5a5856" : "#b8b8bc")
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Help")

    function activate() {
        button.clicked();
        const win = button.Window.window;
        if (win && typeof win.showHelp === "function")
            win.showHelp(button.topic);
    }
    Keys.onSpacePressed: activate()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } activate(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } activate(); }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: height / 2
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    HelpMark {
        anchors.centerIn: parent
        size: 18
        color: Theme.color.label.primary
    }
    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: button.activate()
    }
}
