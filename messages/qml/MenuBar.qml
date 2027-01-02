import Qt.labs.platform as Platform
import QtQuick
import Messages

Platform.MenuBar {
    id: bar
    required property var win

    component Menu: Platform.Menu {
        onAboutToShow: bar.win.menusOpen += 1
        onAboutToHide: bar.win.menusOpen = Math.max(0, bar.win.menusOpen - 1)
    }

    Platform.Menu {
        onAboutToShow: bar.win.shellOpen = true
        onAboutToHide: bar.win.shellOpen = false
        title: qsTr("Messages")
        Platform.MenuItem {
            text: qsTr("About Messages")
            onTriggered: About.show("Messages", "org.ambrosia.messages")
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Settings…")
            shortcut: "Ctrl+,"
            onTriggered: Preferences.show("Messages", "SettingsWindow")
        }
        Platform.MenuItem {
            text: qsTr("Connect BlueBubbles Server…")
            onTriggered: bar.win.openConnect()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Quit Messages")
            shortcut: "Ctrl+Q"
            onTriggered: Qt.quit()
        }
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem {
            text: qsTr("New Message")
            shortcut: "Ctrl+N"
            onTriggered: bar.win.openNewChat()
        }
        Platform.MenuItem {
            text: qsTr("Refresh Conversations")
            shortcut: "Ctrl+R"
            onTriggered: MessagesClient.refreshChats()
        }
        Platform.MenuItem {
            text: qsTr("Send File…")
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: App.chooseAttachment(bar.win)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Export Transcript…")
            shortcut: "Ctrl+Shift+S"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.exportTranscript()
        }
        Platform.MenuItem {
            text: qsTr("Print…")
            shortcut: "Ctrl+P"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.printConversation()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Close Window")
            shortcut: "Ctrl+W"
            onTriggered: bar.win.close()
        }
    }

    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo)
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.canUndo) f.undo(); }
        }
        Platform.MenuItem {
            text: qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo)
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.canRedo) f.redo(); }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); }
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); }
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste)
            onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); }
        }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null
            onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); }
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Substitutions")
            Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
            Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
            Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
        }
        Platform.Menu {
            title: qsTr("Speech")
            Platform.MenuItem {
                text: qsTr("Start Speaking")
                enabled: bar.win.speechText() !== ""
                onTriggered: App.speak(bar.win.speechText())
            }
            Platform.MenuItem {
                text: qsTr("Stop Speaking")
                enabled: App.speaking
                onTriggered: App.stopSpeaking()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Find…")
            shortcut: "Ctrl+F"
            onTriggered: bar.win.focusSearch()
        }
        Platform.MenuItem {
            text: qsTr("Find in Conversation…")
            shortcut: "Ctrl+Shift+F"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.openThreadFind()
        }
    }

    Menu {
        title: qsTr("View")
        Platform.MenuItem {
            text: qsTr("All Messages")
            shortcut: "Ctrl+1"
            checkable: true
            checked: bar.win.chatFilter === "all"
            onTriggered: bar.win.chatFilter = "all"
        }
        Platform.MenuItem {
            text: qsTr("Known Senders")
            shortcut: "Ctrl+2"
            checkable: true
            checked: bar.win.chatFilter === "known"
            onTriggered: bar.win.chatFilter = "known"
        }
        Platform.MenuItem {
            text: qsTr("Unknown Senders")
            shortcut: "Ctrl+3"
            checkable: true
            checked: bar.win.chatFilter === "unknown"
            onTriggered: bar.win.chatFilter = "unknown"
        }
        Platform.MenuItem {
            text: qsTr("Unread Messages")
            shortcut: "Ctrl+4"
            checkable: true
            checked: bar.win.chatFilter === "unread"
            onTriggered: bar.win.chatFilter = "unread"
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar")
            shortcut: "Ctrl+Alt+S"
            onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen")
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen()
        }
    }

    Menu {
        title: qsTr("Conversation")
        Platform.MenuItem {
            text: bar.win.detailsOpen ? qsTr("Hide Details") : qsTr("Show Details")
            shortcut: "Ctrl+I"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.toggleDetails()
        }
        Platform.MenuItem {
            text: qsTr("Send Later…")
            shortcut: "Ctrl+Shift+L"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.openSendLater()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (MessagesClient.pinnedGuids, MessagesClient.isPinned(MessagesClient.activeChatGuid)) ? qsTr("Unpin") : qsTr("Pin")
            shortcut: "Ctrl+Shift+P"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.togglePin(MessagesClient.activeChatGuid)
        }
        Platform.MenuItem {
            text: qsTr("Mark as Unread / Read")
            shortcut: "Ctrl+Shift+U"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.toggleUnread(MessagesClient.activeChatGuid)
        }
        Platform.MenuItem {
            text: (MessagesClient.mutedGuids, MessagesClient.isMuted(MessagesClient.activeChatGuid)) ? qsTr("Show Alerts") : qsTr("Hide Alerts")
            shortcut: "Ctrl+Alt+M"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.toggleMute(MessagesClient.activeChatGuid)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Go to Next Conversation")
            shortcut: "Ctrl+Tab"
            enabled: MessagesClient.chats.length > 1
            onTriggered: bar.win.stepChat(1)
        }
        Platform.MenuItem {
            text: qsTr("Go to Previous Conversation")
            shortcut: "Ctrl+Shift+Tab"
            enabled: MessagesClient.chats.length > 1
            onTriggered: bar.win.stepChat(-1)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Delete Conversation…")
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.deleteChat(MessagesClient.activeChatGuid)
        }
    }

    Menu {
        title: qsTr("Window")
        Platform.MenuItem {
            text: qsTr("Minimize")
            shortcut: "Ctrl+M"
            onTriggered: bar.win.showMinimized()
        }
        Platform.MenuItem {
            text: qsTr("Zoom")
            onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized()
        }
    }
}
