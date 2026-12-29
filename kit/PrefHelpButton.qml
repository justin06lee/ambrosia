import QtQuick
import QtQuick.Window
import Ambrosia

// The shared 24×24 circular Help (?) button for app Settings windows
// (PreferencesWindow.qml), using the same vector HelpMark as System Settings.
Rectangle {
    id: button

    property bool dark: Theme.dark
    property color face: dark ? "#383737" : "#efefef"
    property color hoverFace: Qt.lighter(face, dark ? 1.2 : 0.94)
    property color pressedFace: dark ? "#4b4947" : "#dcdcdc"
    property string helpTitle: "Help"
    property string helpBody: ""
    signal clicked()

    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors

    width: 24
    height: 24
    radius: 12
    color: area.pressed ? pressedFace : area.containsMouse ? hoverFace : face
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: Theme.increaseContrast ? (dark ? "#8e8c8a" : "#636366") : (dark ? "#5a5856" : "#b8b8bc")
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: helpTitle

    function activate() {
        button.clicked();
        if (button.helpBody !== "") {
            const win = button.Window.window;
            if (win && typeof win.showHelp === "function")
                win.showHelp(button.helpTitle, button.helpBody);
        }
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
            ? (button.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, button.dark ? 0.55 : 0.42)
    }

    HelpMark {
        anchors.centerIn: parent
        size: 18
        color: button.colors.label.primary
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.activate()
    }
}
