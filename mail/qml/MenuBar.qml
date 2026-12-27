import QtQuick
import Qt.labs.platform as Platform
import Mail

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
        title: "Mail"
        Platform.MenuItem { text: "About Mail"; onTriggered: About.show("Mail", "org.ambrosia.mail") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: Preferences.show("Mail", "SettingsWindow") }
        Platform.MenuItem { text: "Add Account…"; onTriggered: bar.win.openAddAccount() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Quit Mail"; shortcut: "Ctrl+Q"; onTriggered: Qt.quit() }
    }
    Menu {
        title: "File"
        Platform.MenuItem { text: "New Message"; shortcut: "Ctrl+N"; onTriggered: bar.win.openCompose("", "", "", "") }
        Platform.MenuItem { text: "Attach Files…"; shortcut: "Ctrl+Shift+A"; enabled: bar.win.composing; onTriggered: App.chooseAttachments(bar.win) }
        Platform.MenuItem { text: "Import Mailboxes…"; onTriggered: bar.win.importMailboxes() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Save As…"; shortcut: "Ctrl+Shift+S"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.saveSelectedAs() }
        Platform.MenuItem {
            text: "Save Attachments…"
            enabled: Array.isArray(bar.win.currentMsg.attachments) && bar.win.currentMsg.attachments.length > 0
            onTriggered: App.saveAllAttachments(bar.win, bar.win.currentMsg.attachments, Prefs.downloadsFolder)
        }
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.printSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close Window"; shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.undoActionLabel !== "" ? ("Undo " + bar.win.undoActionLabel) : "Undo"
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.win.canUndoAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.win.undoAction();
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.redoActionLabel !== "" ? ("Redo " + bar.win.redoActionLabel) : "Redo"
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.win.canRedoAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.win.redoAction();
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Cut"; shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); } }
        Platform.MenuItem { text: "Copy"; shortcut: "Ctrl+C"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); } }
        Platform.MenuItem { text: "Paste"; shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); } }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Add Link…"; shortcut: "Ctrl+K"; enabled: bar.win.composing; onTriggered: bar.win.openAddLink() }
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
        Platform.MenuItem { text: "Find…"; shortcut: "Ctrl+F"; onTriggered: bar.win.focusSearch() }
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: bar.win.sidebarShown ? "Hide Sidebar" : "Show Sidebar"; shortcut: "Ctrl+Alt+S"; onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown }
        Platform.MenuItem { text: bar.win.filterEnabled ? "Disable Message Filter" : "Enable Message Filter"; shortcut: "Ctrl+L"; onTriggered: bar.win.toggleFilterBar() }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: "Message"
            Platform.MenuItem { text: "All Headers"; shortcut: "Ctrl+Shift+H"; checkable: true; checked: bar.win.showAllHeaders; onTriggered: bar.win.showAllHeaders = !bar.win.showAllHeaders }
            Platform.MenuItem { text: "Raw Source"; shortcut: "Ctrl+Alt+U"; checkable: true; checked: bar.win.showRawSource; onTriggered: bar.win.showRawSource = !bar.win.showRawSource }
        }
        Platform.MenuItem { text: "Make Text Bigger"; shortcut: "Ctrl++"; onTriggered: bar.win.zoomBody(2) }
        Platform.MenuItem { text: "Make Text Smaller"; shortcut: "Ctrl+-"; onTriggered: bar.win.zoomBody(-2) }
        Platform.MenuItem { text: "Actual Size"; shortcut: "Ctrl+0"; onTriggered: bar.win.zoomBody(0) }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: "Sort By"
            Platform.MenuItem { text: "Newest First"; checkable: true; checked: bar.win.sortOrder === "newest"; onTriggered: bar.win.sortOrder = "newest" }
            Platform.MenuItem { text: "Oldest First"; checkable: true; checked: bar.win.sortOrder === "oldest"; onTriggered: bar.win.sortOrder = "oldest" }
            Platform.MenuItem { text: "From"; checkable: true; checked: bar.win.sortOrder === "sender"; onTriggered: bar.win.sortOrder = "sender" }
            Platform.MenuItem { text: "Subject"; checkable: true; checked: bar.win.sortOrder === "subject"; onTriggered: bar.win.sortOrder = "subject" }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen() }
    }
    Menu {
        title: "Mailbox"
        Platform.Menu {
            title: "Go to Favorite Mailbox"
            Platform.MenuItem { text: "Inbox"; shortcut: "Ctrl+1"; checkable: true; checked: bar.win.mailbox === "inbox"; onTriggered: bar.win.selectMailbox("inbox") }
            Platform.MenuItem { text: "Sent"; shortcut: "Ctrl+2"; checkable: true; checked: bar.win.mailbox === "sent"; onTriggered: bar.win.selectMailbox("sent") }
            Platform.MenuItem { text: "Drafts"; shortcut: "Ctrl+3"; checkable: true; checked: bar.win.mailbox === "drafts"; onTriggered: bar.win.selectMailbox("drafts") }
            Platform.MenuItem { text: "Junk"; shortcut: "Ctrl+4"; checkable: true; checked: bar.win.mailbox === "junk"; onTriggered: bar.win.selectMailbox("junk") }
            Platform.MenuItem { text: "Trash"; shortcut: "Ctrl+5"; checkable: true; checked: bar.win.mailbox === "trash"; onTriggered: bar.win.selectMailbox("trash") }
            Platform.MenuItem { text: "Archive"; shortcut: "Ctrl+6"; checkable: true; checked: bar.win.mailbox === "archive"; onTriggered: bar.win.selectMailbox("archive") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Go to Mailbox…"; shortcut: "Alt+Ctrl+J"; onTriggered: bar.win.openMailboxQuickly() }
        Platform.MenuItem { text: "New Mailbox…"; onTriggered: bar.win.openNewMailbox() }
        Platform.MenuItem { text: "New Smart Mailbox…"; onTriggered: bar.win.openNewSmartMailbox() }
        Platform.MenuItem { text: "Export Mailbox…"; enabled: bar.win.listed.length > 0; onTriggered: bar.win.exportCurrentMailbox() }
        Platform.MenuItem { text: "Add Favorite…"; onTriggered: bar.win.openNewFavorite() }
        Platform.MenuItem { text: "Out of Office…"; enabled: false; onTriggered: {} } // Unavailable: server-side Out of Office (Sieve/EWS) is not implemented
        Platform.MenuItem { text: "Quota Limits…"; onTriggered: bar.win.openQuotaLimits() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Get All New Mail"; shortcut: "Ctrl+Shift+N"; onTriggered: MailStore.syncAll() }
        Platform.MenuItem { text: "Mark All Messages as Read"; enabled: MailStore.countFor(bar.win.mailbox, true) > 0; onTriggered: MailStore.markAllRead(bar.win.mailbox) }
        Platform.MenuItem { text: "Erase Deleted Items"; enabled: MailStore.countFor("trash", false) > 0; onTriggered: MailStore.emptyTrash() }
    }
    Menu {
        title: "Message"
        Platform.MenuItem { text: "Reply"; shortcut: "Ctrl+R"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.replySelected(false) }
        Platform.MenuItem { text: "Reply All"; shortcut: "Ctrl+Shift+R"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.replySelected(true) }
        Platform.MenuItem { text: "Forward"; shortcut: "Ctrl+Shift+F"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.forwardSelected() }
        Platform.MenuItem { text: "Redirect"; shortcut: "Ctrl+Shift+E"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.redirectSelected() }
        Platform.MenuItem { text: "Send Again"; shortcut: "Ctrl+Shift+D"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.sendAgainSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.currentMsg.read ? "Mark as Unread" : "Mark as Read"
            shortcut: "Ctrl+Shift+U"
            enabled: bar.win.selectedId !== ""
            onTriggered: bar.win.toggleReadSelected()
        }
        Platform.MenuItem { text: bar.win.currentMsg.flagged ? "Clear Flag" : "Flag"; shortcut: "Ctrl+Shift+L"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.toggleFlagSelected() }
        Platform.MenuItem {
            text: bar.win.currentSenderIsVip ? "Remove Sender from VIPs" : "Add Sender to VIPs"
            enabled: bar.win.selectedId !== ""
            onTriggered: bar.win.toggleVipSelected()
        }
        Platform.Menu {
            title: "Remind Me"
            enabled: bar.win.selectedId !== ""
            Platform.MenuItem { text: "Remind Me in 1 Hour"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("1h") }
            Platform.MenuItem { text: "Remind Me Tonight"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("tonight") }
            Platform.MenuItem { text: "Remind Me Tomorrow"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("tomorrow") }
            Platform.MenuItem { text: "Remind Me Next Week"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("nextWeek") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Archive"; shortcut: "Meta+Ctrl+A"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.archiveSelected() }
        Platform.MenuItem { text: "Move to Junk"; shortcut: "Ctrl+Shift+J"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.junkSelected() }
        Platform.MenuItem { text: bar.win.mailbox === "trash" ? "Delete" : "Move to Trash"; shortcut: editMenu.field === null && !bar.win.composing ? "Backspace" : ""; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.deleteSelected() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.win.showMinimized() }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Connection Doctor"; onTriggered: bar.win.openConnectionDoctor() }
        Platform.MenuItem { text: "Previous Recipients"; onTriggered: bar.win.openPreviousRecipients() }
        Platform.MenuItem { text: "Mail Privacy Protection…"; onTriggered: bar.win.openTrackingProtection() }
    }
}
