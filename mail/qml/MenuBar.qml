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
        title: qsTr("Mail")
        Platform.MenuItem { text: qsTr("About Mail"); onTriggered: About.show("Mail", "org.ambrosia.mail") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: Preferences.show("Mail", "SettingsWindow") }
        Platform.MenuItem { text: qsTr("Add Account…"); onTriggered: bar.win.openAddAccount() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Quit Mail"); shortcut: "Ctrl+Q"; onTriggered: Qt.quit() }
    }
    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New Message"); shortcut: "Ctrl+N"; onTriggered: bar.win.openCompose("", "", "", "") }
        Platform.MenuItem { text: qsTr("Attach Files…"); shortcut: "Ctrl+Shift+A"; enabled: bar.win.composing; onTriggered: App.chooseAttachments(bar.win) }
        Platform.MenuItem { text: qsTr("Import Mailboxes…"); onTriggered: bar.win.importMailboxes() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Save As…"); shortcut: "Ctrl+Shift+S"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.saveSelectedAs() }
        Platform.MenuItem {
            text: qsTr("Save Attachments…")
            enabled: Array.isArray(bar.win.currentMsg.attachments) && bar.win.currentMsg.attachments.length > 0
            onTriggered: App.saveAllAttachments(bar.win, bar.win.currentMsg.attachments, Prefs.downloadsFolder)
        }
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.printSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close Window"); shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.win.activeFocusItem, bar.win.activeTextField())
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.undoActionLabel !== "" ? qsTr("Undo %1").arg(bar.win.undoActionLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : bar.win.canUndoAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canUndo) f.undo(); }
                else bar.win.undoAction();
            }
        }
        Platform.MenuItem {
            text: editMenu.field === null && bar.win.redoActionLabel !== "" ? qsTr("Redo %1").arg(bar.win.redoActionLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : bar.win.canRedoAction
            onTriggered: {
                const f = bar.win.activeTextField();
                if (f) { if (f.canRedo) f.redo(); }
                else bar.win.redoAction();
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0 && !editMenu.field.readOnly; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit && !f.readOnly) f.cut(); } }
        Platform.MenuItem { text: qsTr("Copy"); shortcut: "Ctrl+C"; enabled: editMenu.field !== null && !editMenu.secret && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.win.activeTextField(); if (f && f.echoMode !== TextInput.Password && f.echoMode !== TextInput.PasswordEchoOnEdit) f.copy(); } }
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.win.activeTextField(); if (f) f.paste(); } }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.win.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Add Link…"); shortcut: "Ctrl+K"; enabled: bar.win.composing; onTriggered: bar.win.openAddLink() }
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
        Platform.MenuItem { text: qsTr("Find…"); shortcut: "Ctrl+F"; onTriggered: bar.win.focusSearch() }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: bar.win.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); shortcut: "Ctrl+Alt+S"; onTriggered: bar.win.sidebarShown = !bar.win.sidebarShown }
        Platform.MenuItem { text: bar.win.filterEnabled ? qsTr("Disable Message Filter") : qsTr("Enable Message Filter"); shortcut: "Ctrl+L"; onTriggered: bar.win.toggleFilterBar() }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Message")
            Platform.MenuItem { text: qsTr("All Headers"); shortcut: "Ctrl+Shift+H"; checkable: true; checked: bar.win.showAllHeaders; onTriggered: bar.win.showAllHeaders = !bar.win.showAllHeaders }
            Platform.MenuItem { text: qsTr("Raw Source"); shortcut: "Ctrl+Alt+U"; checkable: true; checked: bar.win.showRawSource; onTriggered: bar.win.showRawSource = !bar.win.showRawSource }
        }
        Platform.MenuItem { text: qsTr("Make Text Bigger"); shortcut: "Ctrl++"; onTriggered: bar.win.zoomBody(2) }
        Platform.MenuItem { text: qsTr("Make Text Smaller"); shortcut: "Ctrl+-"; onTriggered: bar.win.zoomBody(-2) }
        Platform.MenuItem { text: qsTr("Actual Size"); shortcut: "Ctrl+0"; onTriggered: bar.win.zoomBody(0) }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Sort By")
            Platform.MenuItem { text: qsTr("Newest First"); checkable: true; checked: bar.win.sortOrder === "newest"; onTriggered: bar.win.sortOrder = "newest" }
            Platform.MenuItem { text: qsTr("Oldest First"); checkable: true; checked: bar.win.sortOrder === "oldest"; onTriggered: bar.win.sortOrder = "oldest" }
            Platform.MenuItem { text: qsTr("From"); checkable: true; checked: bar.win.sortOrder === "sender"; onTriggered: bar.win.sortOrder = "sender" }
            Platform.MenuItem { text: qsTr("Subject"); checkable: true; checked: bar.win.sortOrder === "subject"; onTriggered: bar.win.sortOrder = "subject" }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.win.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.win.visibility === Window.FullScreen ? bar.win.showNormal() : bar.win.showFullScreen() }
    }
    Menu {
        title: qsTr("Mailbox")
        Platform.Menu {
            title: qsTr("Go to Favorite Mailbox")
            Platform.MenuItem { text: qsTr("Inbox"); shortcut: "Ctrl+1"; checkable: true; checked: bar.win.mailbox === "inbox"; onTriggered: bar.win.selectMailbox("inbox") }
            Platform.MenuItem { text: qsTr("Sent"); shortcut: "Ctrl+2"; checkable: true; checked: bar.win.mailbox === "sent"; onTriggered: bar.win.selectMailbox("sent") }
            Platform.MenuItem { text: qsTr("Drafts"); shortcut: "Ctrl+3"; checkable: true; checked: bar.win.mailbox === "drafts"; onTriggered: bar.win.selectMailbox("drafts") }
            Platform.MenuItem { text: qsTr("Junk"); shortcut: "Ctrl+4"; checkable: true; checked: bar.win.mailbox === "junk"; onTriggered: bar.win.selectMailbox("junk") }
            Platform.MenuItem { text: qsTr("Trash"); shortcut: "Ctrl+5"; checkable: true; checked: bar.win.mailbox === "trash"; onTriggered: bar.win.selectMailbox("trash") }
            Platform.MenuItem { text: qsTr("Archive"); shortcut: "Ctrl+6"; checkable: true; checked: bar.win.mailbox === "archive"; onTriggered: bar.win.selectMailbox("archive") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Go to Mailbox…"); shortcut: "Alt+Ctrl+J"; onTriggered: bar.win.openMailboxQuickly() }
        Platform.MenuItem { text: qsTr("New Mailbox…"); onTriggered: bar.win.openNewMailbox() }
        Platform.MenuItem { text: qsTr("New Smart Mailbox…"); onTriggered: bar.win.openNewSmartMailbox() }
        Platform.MenuItem { text: qsTr("Export Mailbox…"); enabled: bar.win.listed.length > 0; onTriggered: bar.win.exportCurrentMailbox() }
        Platform.MenuItem { text: qsTr("Add Favorite…"); onTriggered: bar.win.openNewFavorite() }
        Platform.MenuItem { text: qsTr("Out of Office…"); enabled: false; onTriggered: {} } // Unavailable: server-side Out of Office (Sieve/EWS) is not implemented
        Platform.MenuItem { text: qsTr("Quota Limits…"); onTriggered: bar.win.openQuotaLimits() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Get All New Mail"); shortcut: "Ctrl+Shift+N"; onTriggered: MailStore.syncAll() }
        Platform.MenuItem { text: qsTr("Mark All Messages as Read"); enabled: MailStore.countFor(bar.win.mailbox, true) > 0; onTriggered: MailStore.markAllRead(bar.win.mailbox) }
        Platform.MenuItem { text: qsTr("Erase Deleted Items"); enabled: MailStore.countFor("trash", false) > 0; onTriggered: MailStore.emptyTrash() }
    }
    Menu {
        title: qsTr("Message")
        Platform.MenuItem { text: qsTr("Reply"); shortcut: "Ctrl+R"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.replySelected(false) }
        Platform.MenuItem { text: qsTr("Reply All"); shortcut: "Ctrl+Shift+R"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.replySelected(true) }
        Platform.MenuItem { text: qsTr("Forward"); shortcut: "Ctrl+Shift+F"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.forwardSelected() }
        Platform.MenuItem { text: qsTr("Redirect"); shortcut: "Ctrl+Shift+E"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.redirectSelected() }
        Platform.MenuItem { text: qsTr("Send Again"); shortcut: "Ctrl+Shift+D"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.sendAgainSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.win.currentMsg.read ? qsTr("Mark as Unread") : qsTr("Mark as Read")
            shortcut: "Ctrl+Shift+U"
            enabled: bar.win.selectedId !== ""
            onTriggered: bar.win.toggleReadSelected()
        }
        Platform.MenuItem { text: bar.win.currentMsg.flagged ? qsTr("Clear Flag") : qsTr("Flag"); shortcut: "Ctrl+Shift+L"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.toggleFlagSelected() }
        Platform.MenuItem {
            text: bar.win.currentSenderIsVip ? qsTr("Remove Sender from VIPs") : qsTr("Add Sender to VIPs")
            enabled: bar.win.selectedId !== ""
            onTriggered: bar.win.toggleVipSelected()
        }
        Platform.Menu {
            title: qsTr("Remind Me")
            enabled: bar.win.selectedId !== ""
            Platform.MenuItem { text: qsTr("Remind Me in 1 Hour"); enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("1h") }
            Platform.MenuItem { text: qsTr("Remind Me Tonight"); enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("tonight") }
            Platform.MenuItem { text: qsTr("Remind Me Tomorrow"); enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("tomorrow") }
            Platform.MenuItem { text: qsTr("Remind Me Next Week"); enabled: bar.win.selectedId !== ""; onTriggered: bar.win.remindSelected("nextWeek") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Archive"); shortcut: "Meta+Ctrl+A"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.archiveSelected() }
        Platform.MenuItem { text: qsTr("Move to Junk"); shortcut: "Ctrl+Shift+J"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.junkSelected() }
        Platform.MenuItem { text: bar.win.mailbox === "trash" ? qsTr("Delete") : qsTr("Move to Trash"); shortcut: editMenu.field === null && !bar.win.composing ? "Backspace" : ""; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.deleteSelected() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.win.showMinimized() }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.win.visibility === Window.Maximized ? bar.win.showNormal() : bar.win.showMaximized() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Connection Doctor"); onTriggered: bar.win.openConnectionDoctor() }
        Platform.MenuItem { text: qsTr("Previous Recipients"); onTriggered: bar.win.openPreviousRecipients() }
        Platform.MenuItem { text: qsTr("Mail Privacy Protection…"); onTriggered: bar.win.openTrackingProtection() }
    }
}
