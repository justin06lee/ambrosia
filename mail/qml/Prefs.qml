pragma Singleton
import QtCore
import QtQuick

// Mail's preferences, persisted in ~/.config/ambrosia/mail.conf.
QtObject {
    id: prefs

    // General
    property string checkInterval: "auto"
    property string newMailSound: "new-mail"
    property string dockBadge: "inbox"
    property string downloadsFolder: "~/Downloads"
    property bool followUpSuggestions: true
    // Focus Filter: OFF by default ("") — Mail never hides mail during Focus
    // until the user explicitly chooses a Focus mode and filter scope in Settings.
    property string focusFilterFocusMode: ""
    property string focusFilterScope: "vip"

    // Fonts & Colors
    property string listFont: "Inter 13"
    property string messageFont: "Inter 13"
    property string fixedFont: "JetBrains Mono 12"
    property bool fixedWidthPlain: false
    property bool colorQuoted: false
    property string quoteColor1: "magenta"
    property string quoteColor2: "purple"
    property string quoteColor3: "magenta"

    // Viewing
    property string listPreview: "2"
    property string discardTarget: "trash"
    property bool autoViewNext: false
    property string headerDetail: "default"
    property string customHeadersJson: "[]"
    property bool boldUnread: false
    property bool smartAddresses: true
    property bool darkMessageBackgrounds: true
    property bool highlightUngrouped: false
    property string highlightColor: "#1537ff"
    property bool includeRelated: true
    property bool mostRecentTop: false
    property string markAsRead: "default"

    // Composing
    property string messageFormat: "rich"
    property string checkSpelling: "type"
    property bool autoCopySelf: false
    property string autoCopyKind: "cc"
    property bool showGroupMembers: true
    property bool markExternalDomains: false
    property string internalDomains: ""
    property string sendFromAccount: "auto"
    property bool personalizeSmartReplies: true
    property bool sameFormatAsOriginal: true
    property bool quoteOriginal: true
    property bool increaseQuoteLevel: true
    property string quoteScope: "selected" // "all" | "selected"
    property int undoSendDelay: 10 // 0 (Off) | 10 | 20 | 30 seconds (macOS Mail default: 10)
    property string scheduledEmailsJson: "[]"
    function persistScheduled(jsonText) {
        const prev = scheduledEmailsJson;
        scheduledEmailsJson = jsonText;
        store.setValue("scheduledEmailsJson", jsonText);
        store.sync();
        if (!App.verifyConfKey(store.location, store.category, "scheduledEmailsJson", jsonText)) {
            scheduledEmailsJson = prev;
            return false;
        }
        return true;
    }
    property string smartMailboxesJson: "[]"
    property string customMailboxesJson: "[]"
    property string extraFavoritesJson: "[]"
    property string removedRecipientsJson: "[]"
    property bool oofEnabled: false
    property string oofScheduleMode: "Until disabled"
    property string oofInternalReply: ""
    property string oofExternalReply: ""
    property bool smartQuotes: true
    property bool smartDashes: true
    property bool textReplacement: true

    property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/mail.conf"
        category: "preferences"
        property alias checkInterval: prefs.checkInterval
        property alias newMailSound: prefs.newMailSound
        property alias dockBadge: prefs.dockBadge
        property alias downloadsFolder: prefs.downloadsFolder
        property alias followUpSuggestions: prefs.followUpSuggestions
        property alias focusFilterFocusMode: prefs.focusFilterFocusMode
        property alias focusFilterScope: prefs.focusFilterScope
        property alias listFont: prefs.listFont
        property alias messageFont: prefs.messageFont
        property alias fixedFont: prefs.fixedFont
        property alias fixedWidthPlain: prefs.fixedWidthPlain
        property alias colorQuoted: prefs.colorQuoted
        property alias quoteColor1: prefs.quoteColor1
        property alias quoteColor2: prefs.quoteColor2
        property alias quoteColor3: prefs.quoteColor3
        property alias listPreview: prefs.listPreview
        property alias discardTarget: prefs.discardTarget
        property alias autoViewNext: prefs.autoViewNext
        property alias headerDetail: prefs.headerDetail
        property alias customHeadersJson: prefs.customHeadersJson
        property alias boldUnread: prefs.boldUnread
        property alias smartAddresses: prefs.smartAddresses
        property alias darkMessageBackgrounds: prefs.darkMessageBackgrounds
        property alias highlightUngrouped: prefs.highlightUngrouped
        property alias highlightColor: prefs.highlightColor
        property alias includeRelated: prefs.includeRelated
        property alias mostRecentTop: prefs.mostRecentTop
        property alias markAsRead: prefs.markAsRead
        property alias messageFormat: prefs.messageFormat
        property alias checkSpelling: prefs.checkSpelling
        property alias autoCopySelf: prefs.autoCopySelf
        property alias autoCopyKind: prefs.autoCopyKind
        property alias showGroupMembers: prefs.showGroupMembers
        property alias markExternalDomains: prefs.markExternalDomains
        property alias internalDomains: prefs.internalDomains
        property alias sendFromAccount: prefs.sendFromAccount
        property alias personalizeSmartReplies: prefs.personalizeSmartReplies
        property alias sameFormatAsOriginal: prefs.sameFormatAsOriginal
        property alias quoteOriginal: prefs.quoteOriginal
        property alias increaseQuoteLevel: prefs.increaseQuoteLevel
        property alias quoteScope: prefs.quoteScope
        property alias undoSendDelay: prefs.undoSendDelay
        property alias scheduledEmailsJson: prefs.scheduledEmailsJson
        property alias smartMailboxesJson: prefs.smartMailboxesJson
        property alias customMailboxesJson: prefs.customMailboxesJson
        property alias extraFavoritesJson: prefs.extraFavoritesJson
        property alias removedRecipientsJson: prefs.removedRecipientsJson
        property alias oofEnabled: prefs.oofEnabled
        property alias oofScheduleMode: prefs.oofScheduleMode
        property alias oofInternalReply: prefs.oofInternalReply
        property alias oofExternalReply: prefs.oofExternalReply
        property alias smartQuotes: prefs.smartQuotes
        property alias smartDashes: prefs.smartDashes
        property alias textReplacement: prefs.textReplacement
    }
}
