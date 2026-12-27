pragma Singleton
import QtCore
import QtQuick

// Messages' preferences, persisted in ~/.config/ambrosia/messages.conf.
QtObject {
    id: prefs

    property string firstName: ""
    property string lastName: ""
    property bool shareNamePhoto: true
    property string shareAutomatically: "contacts" // "contacts" | "ask"
    property string keepMessages: "forever" // "30days" | "1year" | "forever"
    property bool screenUnknown: true
    property bool filterSpam: true
    property bool summarizeMessages: true
    property bool notifyUnknown: true
    property bool notifyMentions: true
    property bool conversationBackgrounds: true
    property string chatBackgroundsJson: "{}"
    function backgroundFor(guid) {
        if (!guid) return "none";
        try {
            const map = JSON.parse(chatBackgroundsJson || "{}");
            return typeof map[guid] === "string" ? map[guid] : "none";
        } catch (e) {
            return "none";
        }
    }
    function setBackgroundFor(guid, key) {
        if (!guid) return;
        let map = {};
        try { map = JSON.parse(chatBackgroundsJson || "{}") || {}; } catch (e) { map = {}; }
        if (!key || key === "none") delete map[guid];
        else map[guid] = key;
        chatBackgroundsJson = JSON.stringify(map);
    }
    property bool autoPlayEffects: true
    property bool playSoundEffects: false
    property string receivedSound: "note"
    property int textSize: 3 // 0..6 (3 = default 13pt)

    // iMessage tab
    property bool enableMessagesInICloud: true
    property bool sendReadReceipts: true

    // Shared with You tab
    property bool automaticSharing: true
    property bool sharePhotos: true
    property bool shareSafari: true
    property bool shareMusic: true
    property bool sharePodcasts: true
    property bool shareTv: true
    property bool shareNews: true
    property string scheduledMessagesJson: "[]"
    function persistScheduled(jsonText) {
        const prev = scheduledMessagesJson;
        scheduledMessagesJson = jsonText;
        store.setValue("scheduledMessagesJson", jsonText);
        store.sync();
        if (!App.verifyConfKey(store.location, store.category, "scheduledMessagesJson", jsonText)) {
            scheduledMessagesJson = prev;
            return false;
        }
        return true;
    }
    property bool smartQuotes: true
    property bool smartDashes: true
    property bool textReplacement: true

    property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/messages.conf"
        category: "preferences"
        property alias firstName: prefs.firstName
        property alias lastName: prefs.lastName
        property alias shareNamePhoto: prefs.shareNamePhoto
        property alias shareAutomatically: prefs.shareAutomatically
        property alias keepMessages: prefs.keepMessages
        property alias screenUnknown: prefs.screenUnknown
        property alias filterSpam: prefs.filterSpam
        property alias summarizeMessages: prefs.summarizeMessages
        property alias notifyUnknown: prefs.notifyUnknown
        property alias notifyMentions: prefs.notifyMentions
        property alias conversationBackgrounds: prefs.conversationBackgrounds
        property alias chatBackgroundsJson: prefs.chatBackgroundsJson
        property alias autoPlayEffects: prefs.autoPlayEffects
        property alias playSoundEffects: prefs.playSoundEffects
        property alias receivedSound: prefs.receivedSound
        property alias textSize: prefs.textSize
        property alias enableMessagesInICloud: prefs.enableMessagesInICloud
        property alias sendReadReceipts: prefs.sendReadReceipts
        property alias automaticSharing: prefs.automaticSharing
        property alias sharePhotos: prefs.sharePhotos
        property alias shareSafari: prefs.shareSafari
        property alias shareMusic: prefs.shareMusic
        property alias sharePodcasts: prefs.sharePodcasts
        property alias shareTv: prefs.shareTv
        property alias shareNews: prefs.shareNews
        property alias scheduledMessagesJson: prefs.scheduledMessagesJson
        property alias smartQuotes: prefs.smartQuotes
        property alias smartDashes: prefs.smartDashes
        property alias textReplacement: prefs.textReplacement
    }
}
