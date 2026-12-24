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
        title: "Messages"
        Platform.MenuItem {
            text: "About Messages"
            onTriggered: About.show("Messages", "org.ambrosia.messages")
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

    Menu {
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
        Platform.MenuItem {
            text: "Send File…"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: App.chooseAttachment(bar.win)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Export Transcript…"
            shortcut: "Ctrl+Shift+S"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.exportTranscript()
        }
        Platform.MenuItem {
            text: "Print…"
            shortcut: "Ctrl+P"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.printConversation()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Close Window"
            shortcut: "Ctrl+W"
            onTriggered: bar.win.close()
        }
    }

    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: "Undo"
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo)
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.canUndo) f.undo(); }
        }
        Platform.MenuItem {
            text: "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo)
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.canRedo) f.redo(); }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Cut"
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); }
        }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0
            onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); }
        }
        Platform.MenuItem {
            text: "Paste"
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste)
            onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); }
        }
        Platform.MenuItem {
            text: "Select All"
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null
            onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); }
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: "Substitutions"
            Platform.MenuItem { text: "Smart Quotes"; checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
            Platform.MenuItem { text: "Smart Dashes"; checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
            Platform.MenuItem { text: "Text Replacement"; checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
        }
        Platform.Menu {
            title: "Speech"
            Platform.MenuItem {
                text: "Start Speaking"
                enabled: bar.win.speechText() !== ""
                onTriggered: App.speak(bar.win.speechText())
            }
            Platform.MenuItem {
                text: "Stop Speaking"
                enabled: App.speaking
                onTriggered: App.stopSpeaking()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Find…"
            shortcut: "Ctrl+F"
            onTriggered: bar.win.focusSearch()
        }
        Platform.MenuItem {
            text: "Find in Conversation…"
            shortcut: "Ctrl+Shift+F"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.openThreadFind()
        }
    }

    Menu {
        title: "View"
        Platform.MenuItem {
            text: "All Messages"
            shortcut: "Ctrl+1"
            checkable: true
            checked: bar.win.chatFilter === "all"
            onTriggered: bar.win.chatFilter = "all"
        }
        Platform.MenuItem {
            text: "Known Senders"
            shortcut: "Ctrl+2"
            checkable: true
            checked: bar.win.chatFilter === "known"
            onTriggered: bar.win.chatFilter = "known"
        }
        Platform.MenuItem {
            text: "Unknown Senders"
            shortcut: "Ctrl+3"
            checkable: true
            checked: bar.win.chatFilter === "unknown"
            onTriggered: bar.win.chatFilter = "unknown"
        }
        Platform.MenuItem {
            text: "Unread Messages"
            shortcut: "Ctrl+4"
            checkable: true
            checked: bar.win.chatFilter === "unread"
            onTriggered: bar.win.chatFilter = "unread"
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.sidebarShown ? "Hide Sidebar" : "Show Sidebar"
            shortcut: "Ctrl+Alt+S"
            onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"
            shortcut: "Meta+Ctrl+F"
            onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen()
        }
    }

    Menu {
        title: "Conversation"
        Platform.MenuItem {
            text: bar.win.detailsOpen ? "Hide Details" : "Show Details"
            shortcut: "Ctrl+I"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.toggleDetails()
        }
        Platform.MenuItem {
            text: "Send Later…"
            shortcut: "Ctrl+Shift+L"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: bar.win.openSendLater()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: (MessagesClient.pinnedGuids, MessagesClient.isPinned(MessagesClient.activeChatGuid)) ? "Unpin" : "Pin"
            shortcut: "Ctrl+Shift+P"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.togglePin(MessagesClient.activeChatGuid)
        }
        Platform.MenuItem {
            text: "Mark as Unread / Read"
            shortcut: "Ctrl+Shift+U"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.toggleUnread(MessagesClient.activeChatGuid)
        }
        Platform.MenuItem {
            text: (MessagesClient.mutedGuids, MessagesClient.isMuted(MessagesClient.activeChatGuid)) ? "Show Alerts" : "Hide Alerts"
            shortcut: "Ctrl+Alt+M"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.toggleMute(MessagesClient.activeChatGuid)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Go to Next Conversation"
            shortcut: "Ctrl+Tab"
            enabled: MessagesClient.chats.length > 1
            onTriggered: bar.win.stepChat(1)
        }
        Platform.MenuItem {
            text: "Go to Previous Conversation"
            shortcut: "Ctrl+Shift+Tab"
            enabled: MessagesClient.chats.length > 1
            onTriggered: bar.win.stepChat(-1)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: "Delete Conversation…"
            enabled: MessagesClient.activeChatGuid !== ""
            onTriggered: MessagesClient.deleteChat(MessagesClient.activeChatGuid)
        }
    }

    Menu {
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
