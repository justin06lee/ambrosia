import QtQuick
import Quickshell
import "../parts"
import "../../../out/build/qmlshot/shell"

// The Help menu with a search query typed: macOS 26 opaque Search capsule,
// blue text caret, clear circle, "Menu Items" heading and miniature menu-card
// icons beside each matched command.
Desk {
    then: () => {
        Popups.openMenu(Quickshell.screens[0], "Help", {
            search: true,
            build: () => bar.helpMenu([{ text: "Kate Help" }])
        }, 390, 1);
        after.start();
    }
    Timer {
        id: after
        interval: 200
        onTriggered: Popups.query = "save"
    }
}
