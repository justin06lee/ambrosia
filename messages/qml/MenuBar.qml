import Qt.labs.platform as Platform
import QtQuick
import Messages

Platform.MenuBar {
    id: bar
    required property var win

    Platform.Menu {
        title: "Messages"
        Platform.MenuItem {
            text: "About Messages"
            onTriggered: About.open("Messages", App.version, "iMessage and SMS via your Mac (BlueBubbles).")
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Settings…"
            shortcut: "Ctrl+,"
            onTriggered: Preferences.show("Messages", "SettingsWindow")
        }
        Platform.MenuItem {
            text: "Connect Mac Relay…"
            onTriggered: bar.win.openConnect()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Quit Messages"
            shortcut: "Ctrl+Q"
            onTriggered: Qt.quit()
        }
    }

    Platform.Menu {
        title: "File"
        Platform.MenuItem {
            text: "New Message"
            shortcut: "Ctrl+N"
            onTriggered: bar.win.openNewChat()
        }
        Platform.MenuItem {
            text: "Refresh Conversations"
            shortcut: "Ctrl+R"
            onTriggered: MessagesClient.refreshChats()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Close Window"
            shortcut: "Ctrl+W"
            onTriggered: bar.win.close()
        }
    }

    Platform.Menu {
        title: "Window"
        Platform.MenuItem {
            text: "Minimize"
            shortcut: "Ctrl+M"
            onTriggered: bar.win.showMinimized()
        }
        Platform.MenuItem {
            text: "Zoom"
            onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized()
        }
    }
}
