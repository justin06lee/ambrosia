import QtQuick
import Qt.labs.platform as Platform
import Mail

Platform.MenuBar {
    id: bar
    required property var win

    Platform.Menu {
        title: "Mail"
        Platform.MenuItem { text: "About Mail"; onTriggered: About.open("org.ambrosia.mail", "Mail", App.version, "Read, organize, and send email.") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Settings…"; shortcut: "Ctrl+,"; onTriggered: Preferences.show("Mail", "SettingsWindow") }
        Platform.MenuItem { text: "Add Account…"; onTriggered: bar.win.openAddAccount() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Quit Mail"; shortcut: "Ctrl+Q"; onTriggered: Qt.quit() }
    }
    Platform.Menu {
        title: "File"
        Platform.MenuItem { text: "New Message"; shortcut: "Ctrl+N"; onTriggered: bar.win.openCompose("", "", "", "") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close Window"; shortcut: "Ctrl+W"; onTriggered: bar.win.close() }
    }
    Platform.Menu {
        title: "Edit"
        Platform.MenuItem { text: "Add Link…"; shortcut: "Ctrl+K"; enabled: bar.win.composing; onTriggered: bar.win.openAddLink() }
    }
    Platform.Menu {
        title: "Mailbox"
        Platform.MenuItem { text: "New Mailbox…"; onTriggered: bar.win.openNewMailbox() }
        Platform.MenuItem { text: "New Smart Mailbox…"; onTriggered: bar.win.openNewSmartMailbox() }
        Platform.MenuItem { text: "Add Favorite…"; onTriggered: bar.win.openNewFavorite() }
        Platform.MenuItem { text: "Out of Office…"; onTriggered: bar.win.openOutOfOffice() }
        Platform.MenuItem { text: "Quota Limits…"; onTriggered: bar.win.openQuotaLimits() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Get All New Mail"; shortcut: "Ctrl+Shift+N"; onTriggered: MailStore.syncAll() }
    }
    Platform.Menu {
        title: "Message"
        Platform.MenuItem { text: "Reply"; shortcut: "Ctrl+R"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.replySelected(false) }
        Platform.MenuItem { text: "Forward"; shortcut: "Ctrl+Shift+F"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.forwardSelected() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Flag"; shortcut: "Ctrl+Shift+L"; enabled: bar.win.selectedId !== ""; onTriggered: MailStore.toggleFlag(bar.win.selectedId) }
        Platform.MenuItem { text: "Move to Trash"; shortcut: "Backspace"; enabled: bar.win.selectedId !== ""; onTriggered: bar.win.deleteSelected() }
    }
    Platform.Menu {
        title: "Window"
        Platform.MenuItem { text: "Connection Doctor"; onTriggered: bar.win.openConnectionDoctor() }
        Platform.MenuItem { text: "Previous Recipients"; onTriggered: bar.win.openPreviousRecipients() }
        Platform.MenuItem { text: "Mail Privacy Protection…"; onTriggered: bar.win.openTrackingProtection() }
    }
}
