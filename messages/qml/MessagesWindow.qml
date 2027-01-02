import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Messages
import "mathnotes.mjs" as MathNotes

// Native macOS 26 Liquid Glass Ambrosia Messages window backed by BlueBubbles.
Window {
    id: win

    property string searchQuery: ""
    property string chatFilter: "all" // "all" | "known" | "unknown" | "unread"
    readonly property bool unreadOnly: chatFilter === "unread"
    property bool sidebarShown: true
    property bool detailsOpen: false
    property bool threadFindOpen: false
    property string threadFindQuery: ""
    property int threadFindCursor: 0
    property string tapbackTargetGuid: ""
    property bool emojiTrayOpen: false
    property bool sendLaterOpen: false
    property real sendLaterAt: 0
    readonly property var scheduledList: {
        try {
            const parsed = JSON.parse(Prefs.scheduledMessagesJson || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    readonly property var activeScheduled: scheduledList.filter(item => item.chatGuid === MessagesClient.activeChatGuid)
    function openSendLater() {
        if (MessagesClient.activeChatGuid === "") return;
        emojiTrayOpen = false;
        sendLaterOpen = !sendLaterOpen;
    }
    function formatScheduleTime(ms) {
        if (!ms || ms <= 0) return "";
        const d = new Date(ms);
        const now = new Date();
        const sameDay = d.getFullYear() === now.getFullYear() && d.getMonth() === now.getMonth() && d.getDate() === now.getDate();
        const loc = Qt.locale();
        const name = String(loc.name || "");
        const isKo = /^ko(?:$|[_-])/i.test(name);
        const isAr = /^ar(?:$|[_-])/i.test(name);
        const tm = loc.toString(d, App.hour24 ? "HH:mm" : (isKo ? "AP h:mm" : "h:mm\u202FAP"));
        if (sameDay) return tm;
        if (isKo) return loc.toString(d, "M월 d일") + " " + tm;
        if (isAr) return loc.toString(d, "d MMM") + "، " + tm;
        return loc.toString(d, "MMM d") + ", " + tm;
    }
    function schedulePreset(kind) {
        const now = new Date();
        if (kind === "5m") sendLaterAt = now.getTime() + 5 * 60000;
        else if (kind === "15m") sendLaterAt = now.getTime() + 15 * 60000;
        else if (kind === "1h") sendLaterAt = now.getTime() + 60 * 60000;
        else if (kind === "tonight") {
            const t = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 20, 0, 0, 0);
            if (t.getTime() <= now.getTime() + 60000) t.setDate(t.getDate() + 1);
            sendLaterAt = t.getTime();
        } else if (kind === "tomorrow") {
            const t = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 9, 0, 0, 0);
            sendLaterAt = t.getTime();
        }
        sendLaterOpen = false;
        composeInput.forceActiveFocus();
    }
    property string scheduleErrorText: ""
    property var inFlightScheduled: ({})
    property var diskBlockedScheduled: ({})
    function clearDiskBlockedScheduled(id) {
        if (!id || !diskBlockedScheduled || !diskBlockedScheduled[id])
            return;
        const next = Object.assign({}, diskBlockedScheduled);
        delete next[id];
        diskBlockedScheduled = next;
    }
    function saveScheduled(list) {
        const raw = String(Prefs.scheduledMessagesJson || "").trim();
        if (raw !== "") {
            try {
                const cur = JSON.parse(raw);
                if (!Array.isArray(cur)) {
                    scheduleErrorText = qsTr("Couldn’t save scheduled messages: stored schedule is corrupt and was left unchanged.");
                    return false;
                }
            } catch (e) {
                scheduleErrorText = qsTr("Couldn’t save scheduled messages: stored schedule is corrupt and was left unchanged.");
                return false;
            }
        }
        const serialized = JSON.stringify(list);
        if (!Prefs.persistScheduled(serialized)) {
            scheduleErrorText = qsTr("Couldn’t save scheduled messages to disk. Check permissions and disk space.");
            return false;
        }
        return true;
    }
    function setScheduledInFlight(id, active) {
        const next = Object.assign({}, inFlightScheduled || {});
        if (active) next[id] = true;
        else delete next[id];
        inFlightScheduled = next;
    }
    function dispatchComposer() {
        const txt = composeInput.text.trim();
        if (txt === "" || MessagesClient.activeChatGuid === "") return;
        scheduleErrorText = "";
        if (sendLaterAt > 0) {
            if (sendLaterAt <= Date.now()) {
                sendLaterAt = 0;
                scheduleErrorText = qsTr("Scheduled time has already passed. Pick a future time or press Return to send now.");
                return;
            }
            const next = scheduledList.concat([{
                id: "sched-" + Date.now() + "-" + Math.floor(Math.random() * 10000),
                chatGuid: MessagesClient.activeChatGuid,
                text: txt,
                sendAt: sendLaterAt,
                attempted: false,
                failed: false,
                timedOut: false,
                errorText: ""
            }]);
            if (!saveScheduled(next))
                return;
            sendLaterAt = 0;
            composeInput.text = "";
            Qt.callLater(() => msgList.positionViewAtEnd());
            return;
        }
        sendLaterAt = 0;
        MessagesClient.sendText(txt);
        if (!MessagesClient.connected && Prefs.playSoundEffects) App.playSendSound();
        composeInput.text = "";
    }
    function sendScheduledNow(id) {
        const item = scheduledList.find(x => x.id === id);
        if (!item) return false;
        if (inFlightScheduled && inFlightScheduled[id])
            return false;
        if (!MessagesClient.connected) {
            scheduleErrorText = qsTr("Connect to BlueBubbles before sending scheduled messages.");
            return false;
        }
        clearDiskBlockedScheduled(id);
        scheduleErrorText = "";
        // Persist attempted: true to disk BEFORE firing the POST so a quit/crash mid-request
        // is treated as a timeout on next launch and never auto-resends! If persisting fails,
        // abort without firing the POST.
        if (!saveScheduled(scheduledList.map(x => x.id === id
            ? Object.assign({}, x, { attempted: true, failed: false, timedOut: false, errorText: "" })
            : x))) {
            return false;
        }
        setScheduledInFlight(id, true);
        MessagesClient.sendTextTo(item.chatGuid, item.text, id);
        return true;
    }
    function recoverInterruptedScheduled() {
        const list = scheduledList;
        let changed = false;
        const next = list.map(x => {
            if (x && x.attempted && !(inFlightScheduled && inFlightScheduled[x.id])) {
                changed = true;
                return Object.assign({}, x, {
                    attempted: false,
                    failed: true,
                    timedOut: true,
                    errorText: qsTr("Send was interrupted before confirmation — check if it arrived before retrying.")
                });
            }
            return x;
        });
        if (changed) {
            saveScheduled(next);
            scheduleErrorText = qsTr("A scheduled send was interrupted — check if it arrived before retrying.");
        }
    }
    function cancelScheduled(id) {
        setScheduledInFlight(id, false);
        clearDiskBlockedScheduled(id);
        saveScheduled(scheduledList.filter(x => x.id !== id));
    }
    function flushDueScheduled() {
        if (!MessagesClient.connected) return 0;
        const now = Date.now();
        // Never auto-resend an item that is already in flight, previously attempted
        // (e.g. interrupted by quit/crash), failed, timed out, or blocked by a disk error!
        const due = win.scheduledList.filter(x =>
            x.sendAt <= now
            && !x.attempted
            && !x.failed
            && !x.timedOut
            && !(win.inFlightScheduled && win.inFlightScheduled[x.id])
            && !(win.diskBlockedScheduled && win.diskBlockedScheduled[x.id])
        );
        if (due.length === 0) return 0;
        const dueIds = {};
        for (let i = 0; i < due.length; i++)
            dueIds[due[i].id] = true;
        // Persist attempted: true to disk BEFORE firing any POST so a quit/crash never
        // duplicates. If persisting fails, remember the failure in memory so the 1-second
        // timer does not retry every second until the user explicitly retries or cancels.
        if (!saveScheduled(win.scheduledList.map(x => dueIds[x.id]
            ? Object.assign({}, x, { attempted: true })
            : x))) {
            const blocked = Object.assign({}, win.diskBlockedScheduled || {});
            for (let i = 0; i < due.length; i++)
                blocked[due[i].id] = true;
            win.diskBlockedScheduled = blocked;
            return 0;
        }
        for (let i = 0; i < due.length; i++) {
            setScheduledInFlight(due[i].id, true);
            MessagesClient.sendTextTo(due[i].chatGuid, due[i].text, due[i].id);
        }
        return due.length;
    }
    Connections {
        target: MessagesClient
        function onSendFinished(chatGuid, tempGuid, scheduleId, ok, timedOut, error) {
            if (scheduleId !== "")
                win.setScheduledInFlight(scheduleId, false);
            if (ok) {
                if (scheduleId !== "")
                    win.saveScheduled(win.scheduledList.filter(x => x.id !== scheduleId));
                win.scheduleErrorText = "";
                if (Prefs.playSoundEffects) App.playSendSound();
                return;
            }
            const errMsg = String(error || (timedOut ? qsTr("Request timed out — message may have been sent.") : qsTr("Not Delivered")));
            if (scheduleId !== "") {
                win.saveScheduled(win.scheduledList.map(x => x.id === scheduleId
                    ? Object.assign({}, x, { attempted: false, failed: true, timedOut: Boolean(timedOut), errorText: errMsg })
                    : x));
                win.scheduleErrorText = timedOut
                    ? qsTr("Scheduled send timed out — check if it arrived before retrying.")
                    : qsTr("Scheduled send failed: %1").arg(errMsg);
            } else {
                win.scheduleErrorText = timedOut
                    ? qsTr("Send timed out — check if it arrived before retrying.")
                    : qsTr("Not Delivered: %1").arg(errMsg);
            }
        }
    }
    Timer {
        id: scheduledSendTimer
        objectName: "messagesScheduledSendTimer"
        interval: 1000
        repeat: true
        running: win.scheduledList.some(x =>
            x && !x.failed && !x.attempted && !x.timedOut
            && !(win.inFlightScheduled && win.inFlightScheduled[x.id])
            && !(win.diskBlockedScheduled && win.diskBlockedScheduled[x.id])
        )
        onTriggered: win.flushDueScheduled()
    }
    Shortcut {
        sequences: ["Ctrl+Shift+L", "Meta+Shift+L"]
        enabled: MessagesClient.activeChatGuid !== ""
        onActivated: win.openSendLater()
    }
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius

    Binding {
        target: Theme
        property: "dark"
        value: App.dark
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: Theme
        property: "accentName"
        when: App.accent.valid
        restoreMode: Binding.RestoreNone
        value: {
            const want = App.accent;
            let best = "blue", distance = 1e9;
            for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                const c = Theme.lightColors.accents[name].bg;
                const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                if (d < distance) { distance = d; best = name; }
            }
            return best;
        }
    }
    Binding {
        target: Theme
        property: "highlightName"
        restoreMode: Binding.RestoreNone
        value: App.highlightColor
    }
    Binding {
        target: Theme
        property: "differentiateWithoutColor"
        restoreMode: Binding.RestoreNone
        value: App.differentiateWithoutColor
    }
    Binding {
        target: Theme
        property: "reduceMotion"
        restoreMode: Binding.RestoreNone
        value: App.reduceMotion
    }
    Binding {
        target: Theme
        property: "increaseContrast"
        restoreMode: Binding.RestoreNone
        value: App.increaseContrast
    }
    Binding {
        target: Theme
        property: "showBorders"
        restoreMode: Binding.RestoreNone
        value: App.showBorders
    }
    Binding {
        target: Theme
        property: "reduceTransparency"
        restoreMode: Binding.RestoreNone
        value: App.reduceTransparency
    }

    function isKnownSender(c) {
        if (!c) return true;
        const name = String(c.name || "").trim();
        if (name === "") return false;
        const handle = String(c.handle || c.address || "").trim();
        if (handle !== "" && name.toLowerCase() === handle.toLowerCase())
            return false;
        // Bare phone numbers or email addresses with no resolved contact name are unknown senders.
        if (/^[\+\d\(\)\-\s\.]{5,}$/.test(name)) return false;
        if (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(name)) return false;
        return true;
    }
    function isLikelySpam(c) {
        if (!Prefs.filterSpam || isKnownSender(c)) return false;
        const preview = String(c.lastText || c.preview || "").toLowerCase();
        return /\b(verify your account|urgent action|click here to claim|won a prize|account suspended)\b/i.test(preview);
    }

    readonly property var visibleChats: {
        const list = MessagesClient.filteredChats(win.searchQuery) || [];
        if (win.chatFilter === "unread")
            return list.filter(c => c.unread === true);
        if (win.chatFilter === "known")
            return list.filter(c => win.isKnownSender(c));
        if (win.chatFilter === "unknown")
            return list.filter(c => !win.isKnownSender(c));
        if (Prefs.filterSpam)
            return list.filter(c => !win.isLikelySpam(c));
        return list;
    }
    readonly property var sharedLinks: {
        const msgs = MessagesClient.activeMessages || [];
        const seen = new Set();
        const links = [];
        const re = /https?:\/\/[^\s<>()]+/gi;
        for (let i = msgs.length - 1; i >= 0 && links.length < 6; --i) {
            const text = String(msgs[i].text || "");
            const matches = text.match(re);
            if (!matches) continue;
            for (const raw of matches) {
                const clean = raw.replace(/[.,!?;:]+$/, "");
                if (!seen.has(clean)) {
                    seen.add(clean);
                    links.push(clean);
                    if (links.length >= 6) break;
                }
            }
        }
        return links;
    }

    readonly property var threadFindMatches: {
        const q = threadFindQuery.trim().toLowerCase();
        if (!threadFindOpen || q === "") return [];
        const msgs = MessagesClient.activeMessages || [];
        const hits = [];
        for (let i = 0; i < msgs.length; ++i) {
            if (String(msgs[i].text || "").toLowerCase().includes(q))
                hits.push(i);
        }
        return hits;
    }

    function openConnect() { connectSheet.openSheet(); }
    function openNewChat() { newChatSheet.openSheet("", ""); }
    function openMessageUrl(url) {
        const parsed = App.parseMessageUrl(url);
        newChatSheet.openSheet(parsed.to ?? "", parsed.body ?? "");
    }
    function printConversation() {
        if (MessagesClient.activeChatGuid === "") return;
        const chat = MessagesClient.activeChat();
        const title = (chat && chat.name) ? chat.name : qsTr("Messages Conversation");
        const msgs = (MessagesClient.activeMessages || []).slice();
        Printing.show({
            title: title,
            make: (file, size) => App.makePrintPdf(title, msgs, file, size)
        }, win);
    }
    property string pendingTranscript: ""
    function formatTranscript(title, msgs) {
        const lines = [qsTr("Conversation: %1").arg(title), ""];
        for (const m of (msgs || [])) {
            const text = String(m.text || "").trim();
            if (!text) continue;
            const who = m.isFromMe ? qsTr("Me") : (m.senderName || m.sender || title);
            const when = m.dateLabel ? (" [" + m.dateLabel + "]") : "";
            lines.push(who + when + ": " + text);
        }
        return lines.join("\n") + "\n";
    }
    function exportTranscript() {
        if (MessagesClient.activeChatGuid === "") return;
        const chat = MessagesClient.activeChat();
        const title = (chat && chat.name) ? chat.name : qsTr("Messages Conversation");
        pendingTranscript = formatTranscript(title, (MessagesClient.activeMessages || []).slice());
        const safe = String(title).replace(/[\/\\:]/g, "-").slice(0, 80);
        transcriptDialog.currentFile = StandardPaths.writableLocation(StandardPaths.DocumentsLocation) + "/" + safe + ".txt";
        transcriptDialog.open();
    }
    function toggleDetails() { if (MessagesClient.activeChatGuid !== "") detailsOpen = !detailsOpen; }
    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function speechText() {
        const f = activeTextField();
        if (f && String(f.selectedText || "").trim() !== "")
            return String(f.selectedText).trim();
        const msgs = MessagesClient.activeMessages || [];
        for (let i = msgs.length - 1; i >= 0; --i) {
            const t = String(msgs[i].text || "").trim();
            if (t !== "") return t;
        }
        return "";
    }
    function focusSearch() { searchInput.forceActiveFocus(); searchInput.selectAll(); }
    function openThreadFind() {
        threadFindOpen = true;
        Qt.callLater(() => { threadFindInput.forceActiveFocus(); threadFindInput.selectAll(); });
    }
    function stepThreadFind(delta) {
        const hits = threadFindMatches;
        if (hits.length === 0) return;
        threadFindCursor = (threadFindCursor + delta + hits.length) % hits.length;
        msgList.positionViewAtIndex(hits[threadFindCursor], ListView.Center);
    }
    function stepChat(delta) {
        const list = MessagesClient.chats;
        if (!list || list.length === 0) return;
        const idx = list.findIndex(c => c.guid === MessagesClient.activeChatGuid);
        const next = idx < 0 ? 0 : (idx + delta + list.length) % list.length;
        MessagesClient.selectChat(list[next].guid);
    }

    title: qsTr("Messages")
    width: Look.windowWidth
    height: Look.windowHeight
    minimumWidth: 720
    minimumHeight: 460
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"

    property bool decorated: false
    function ensureShown() {
        if (visible && !decorated) {
            decorated = true;
            App.decorate(win, Look.windowRadius);
            App.shown(win);
            const initialUrl = App.takeInitialUrl();
            if (initialUrl !== "")
                Qt.callLater(() => win.openMessageUrl(initialUrl));
            else if (App.takeNewMessage())
                Qt.callLater(() => win.openNewChat());
        }
    }
    property url sessionLocation: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/messages.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property string activeChatGuid: ""
        property string draftsJson: "{}"
    }
    property bool sessionReady: false
    property var draftByChat: ({})
    property bool syncingDraft: false
    function parseDraftsJson(raw) {
        try {
            const parsed = JSON.parse(String(raw || "{}"));
            if (!parsed || typeof parsed !== "object" || Array.isArray(parsed))
                return {};
            const clean = {};
            const keys = Object.keys(parsed);
            for (let i = 0; i < keys.length; ++i) {
                const k = keys[i];
                if (typeof parsed[k] === "string" && parsed[k] !== "")
                    clean[k] = parsed[k];
            }
            return clean;
        } catch (e) {
            return {};
        }
    }
    function saveDraftForChat(guid, text) {
        if (!guid) return;
        const next = Object.assign({}, draftByChat);
        const str = String(text || "");
        if (str === "")
            delete next[guid];
        else
            next[guid] = str;
        draftByChat = next;
        kept.draftsJson = JSON.stringify(next);
    }
    function applyDraftForActiveChat() {
        const guid = String(MessagesClient.activeChatGuid || "");
        syncingDraft = true;
        composeInput.text = guid !== "" ? String(draftByChat[guid] || "") : "";
        syncingDraft = false;
    }
    function restoreSession() {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 560) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 400) && h <= 2160)
            height = Math.round(h);
        sidebarShown = Boolean(kept.sidebar);
        draftByChat = parseDraftsJson(kept.draftsJson);
        if (kept.activeChatGuid && (MessagesClient.chats || []).some(c => c && c.guid === kept.activeChatGuid))
            MessagesClient.selectChat(kept.activeChatGuid);
        applyDraftForActiveChat();
        sessionReady = true;
    }
    onWidthChanged: if (sessionReady && !maximized && width >= minimumWidth) kept.winWidth = Math.round(width)
    onHeightChanged: if (sessionReady && !maximized && height >= minimumHeight) kept.winHeight = Math.round(height)
    onSidebarShownChanged: if (sessionReady) kept.sidebar = sidebarShown
    Connections {
        target: MessagesClient
        function onActiveChatGuidChanged() {
            if (win.sessionReady) {
                kept.activeChatGuid = String(MessagesClient.activeChatGuid || "");
                win.applyDraftForActiveChat();
            }
        }
    }
    Component.onDestruction: if (sessionReady) kept.sync()
    onVisibleChanged: ensureShown()
    Component.onCompleted: {
        restoreSession();
        recoverInterruptedScheduled();
        ensureShown();
    }

    MenuBar { win: win }

    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: Preferences.show("Messages", "SettingsWindow"); onActivatedAmbiguously: Preferences.show("Messages", "SettingsWindow") }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: Qt.quit(); onActivatedAmbiguously: Qt.quit() }
    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; onActivated: win.openNewChat(); onActivatedAmbiguously: win.openNewChat() }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: win.printConversation(); onActivatedAmbiguously: win.printConversation() }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: win.exportTranscript(); onActivatedAmbiguously: win.exportTranscript() }
    Platform.FileDialog {
        id: transcriptDialog
        title: qsTr("Export Transcript")
        fileMode: Platform.FileDialog.SaveFile
        nameFilters: ["Plain Text (*.txt)", "All Files (*)"]
        onAccepted: App.saveTextFile(file, win.pendingTranscript)
    }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: MessagesClient.refreshChats(); onActivatedAmbiguously: MessagesClient.refreshChats() }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.close(); onActivatedAmbiguously: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized(); onActivatedAmbiguously: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; onActivated: win.focusSearch(); onActivatedAmbiguously: win.focusSearch() }
    Shortcut { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: win.openThreadFind(); onActivatedAmbiguously: win.openThreadFind() }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.chatFilter = "all"; onActivatedAmbiguously: win.chatFilter = "all" }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.chatFilter = "known"; onActivatedAmbiguously: win.chatFilter = "known" }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.chatFilter = "unknown"; onActivatedAmbiguously: win.chatFilter = "unknown" }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.chatFilter = "unread"; onActivatedAmbiguously: win.chatFilter = "unread" }
    Shortcut { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; onActivated: win.sidebarShown = !win.sidebarShown; onActivatedAmbiguously: win.sidebarShown = !win.sidebarShown }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: win.toggleDetails(); onActivatedAmbiguously: win.toggleDetails() }
    Shortcut { sequences: ["Ctrl+Shift+P", "Meta+Shift+P"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: MessagesClient.togglePin(MessagesClient.activeChatGuid); onActivatedAmbiguously: MessagesClient.togglePin(MessagesClient.activeChatGuid) }
    Shortcut { sequences: ["Ctrl+Shift+U", "Meta+Shift+U"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: MessagesClient.toggleUnread(MessagesClient.activeChatGuid); onActivatedAmbiguously: MessagesClient.toggleUnread(MessagesClient.activeChatGuid) }
    Shortcut { sequences: ["Ctrl+Alt+M", "Meta+Alt+M"]; enabled: MessagesClient.activeChatGuid !== ""; onActivated: MessagesClient.toggleMute(MessagesClient.activeChatGuid); onActivatedAmbiguously: MessagesClient.toggleMute(MessagesClient.activeChatGuid) }
    Shortcut { sequences: ["Ctrl+Tab"]; enabled: MessagesClient.chats.length > 1; onActivated: win.stepChat(1); onActivatedAmbiguously: win.stepChat(1) }
    Shortcut { sequences: ["Ctrl+Shift+Tab", "Ctrl+Backtab"]; enabled: MessagesClient.chats.length > 1; onActivated: win.stepChat(-1); onActivatedAmbiguously: win.stepChat(-1) }
    Shortcut { sequences: ["Ctrl+.", "Meta+."]; onActivated: { if (win.threadFindOpen) { win.threadFindOpen = false; win.threadFindQuery = ""; } else if (win.detailsOpen) win.detailsOpen = false; } }

    property string saveErrorText: ""
    function reportSaveError(msg) {
        saveErrorText = String(msg || qsTr("Couldn’t save Messages settings."));
        msgSaveErrorTimer.restart();
    }
    Timer {
        id: msgSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    Connections {
        target: MessagesClient
        function onSaveError(message) { win.reportSaveError(message); }
    }

    Connections {
        target: App
        function onRaiseRequested() { App.activate(win); }
        function onNewMessageRequested() { win.openNewChat(); }
        function onOpenUrlRequested(url) { win.openMessageUrl(url); }
        function onAttachmentsChosen(paths) {
            if (!Array.isArray(paths) || MessagesClient.activeChatGuid === "") return;
            let sentAny = false;
            for (let i = 0; i < paths.length; ++i) {
                if (MessagesClient.sendAttachment(paths[i])) sentAny = true;
            }
            if (sentAny && Prefs.playSoundEffects) App.playSendSound();
        }
    }

    Rectangle {
        id: windowMask
        anchors.fill: parent
        radius: win.corner
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.corner
        color: Look.canvas
        clip: true
        layer.enabled: win.corner > 0 && !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: windowMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: if (MessagesClient.chats.length > 1) win.stepChat(-1) }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: if (MessagesClient.chats.length > 1) win.stepChat(1) }

        // Left flush edge-to-edge macOS 27.3 conversation sidebar
        Item {
            id: sidebarWrap
            visible: win.sidebarShown
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: win.width >= 860 ? Look.sidebarWidth : Math.min(Look.sidebarWidth, Math.max(220, Math.round(win.width * 0.32)))
            clip: true

            // Flush left-rounded backdrop matching the window's top-left & bottom-left corners
            Rectangle {
                x: frame.LayoutMirroring.enabled ? -Look.windowRadius : 0
                y: 0
                width: parent.width + Look.windowRadius
                height: parent.height
                radius: win.corner
                color: Look.sidebarFill
            }

            // Crisp macOS 27.3 0.5 pt vertical hairline separating sidebar from thread pane
            Rectangle {
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                width: 0.5
                color: Look.sidebarRim
                z: 10
            }

            Item {
                id: sidebarCard
                anchors.fill: parent
                clip: true

                // Top drag zone: Traffic lights (19, 19) + macOS 27.3 36x36 circular Filter button
                Item {
                    id: sideHeader
                    width: parent.width; height: 52
                    DragHandler { onActiveChanged: if (active) win.startSystemMove() }
                    TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

                    TrafficLights { anchors.left: parent.left; anchors.leftMargin: 19; y: 19; window: win }

                    Rectangle {
                        id: filterBtn
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        width: 36; height: 36; radius: 18
                        color: filterMouse.pressed ? (Look.dark ? "#545454" : "#e2e2e2")
                            : (filterMouse.containsMouse ? (Look.dark ? "#4b4b4b" : "#f2f2f2")
                                : (win.looksActive ? Look.pillFill : Look.pillFillInactive))
                        border.width: filterBtn.activeFocus ? 2 : 0.5
                        border.color: filterBtn.activeFocus ? Theme.accent.bg : Look.pillRim
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Filter Messages")
                        Keys.onSpacePressed: (event) => { filterMenu.open(); event.accepted = true; }
                        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } filterMenu.open(); event.accepted = true; }
                        Glyph {
                            anchors.centerIn: parent
                            name: "filter"
                            width: 19; height: 19
                            color: win.chatFilter !== "all" ? Look.imessageBlue
                                : (win.looksActive ? Look.pillGlyph : Look.pillGlyphInactive)
                        }
                        MouseArea {
                            id: filterMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) win.openConnect();
                                else filterMenu.open();
                            }
                        }
                        Platform.Menu {
                            id: filterMenu
                            onAboutToShow: win.menusOpen += 1
                            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("All Messages"); checkable: true; checked: win.chatFilter === "all"; onTriggered: win.chatFilter = "all" }
                            Platform.MenuItem { text: qsTr("Known Senders"); checkable: true; checked: win.chatFilter === "known"; onTriggered: win.chatFilter = "known" }
                            Platform.MenuItem { text: qsTr("Unknown Senders"); checkable: true; checked: win.chatFilter === "unknown"; onTriggered: win.chatFilter = "unknown" }
                            Platform.MenuItem { text: qsTr("Unread Messages"); checkable: true; checked: win.chatFilter === "unread"; onTriggered: win.chatFilter = "unread" }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Connection Settings…"); onTriggered: win.openConnect() }
                        }
                    }
                }

                // Search pill + Unread filter toggle
                Item {
                    id: searchBox
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.right: parent.right; anchors.rightMargin: 10
                    y: sideHeader.height
                    height: 30

                    Rectangle {
                        anchors { left: parent.left; right: unreadFilterBtn.left; rightMargin: 6; top: parent.top; bottom: parent.bottom }
                        radius: 15
                        color: Look.dark ? "#1f1e1d" : "#e3e2e1"
                        border.width: 1
                        border.color: searchInput.activeFocus ? "transparent"
                            : ((Theme.increaseContrast || Theme.showBorders)
                                ? (Look.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
                                : Look.hairline)

                        Rectangle {
                            visible: searchInput.activeFocus
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: parent.radius + 3
                            color: "transparent"
                            border.width: 3
                            border.color: Look.focusRing
                        }

                        Row {
                            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                            spacing: 6
                            Glyph { name: "search"; width: 14; height: 14; color: Look.tertiary; anchors.verticalCenter: parent.verticalCenter }
                            TextInput {
                                id: searchInput
                                width: parent.width - 20
                                height: parent.height
                                verticalAlignment: TextInput.AlignVCenter
                                horizontalAlignment: TextInput.AlignLeft
                                font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; clip: true
                                selectByMouse: true
                                selectionColor: Theme.textHighlight
                                Accessible.role: Accessible.EditableText
                                Accessible.name: qsTr("Search Messages")
                                onTextChanged: win.searchQuery = text
                                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } text = ""; focus = false; }
                                Keys.onPressed: (event) => {
                                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                        text = "";
                                        focus = false;
                                        event.accepted = true;
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.RightButton
                                    onPressed: (mouse) => { mouse.accepted = true; msgSearchMenu.open(); }
                                }
                                Platform.Menu {
                                    id: msgSearchMenu
                                    onAboutToShow: win.menusOpen += 1
                                    onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                                    Platform.MenuItem { text: qsTr("Cut"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.cut() }
                                    Platform.MenuItem { text: qsTr("Copy"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.copy() }
                                    Platform.MenuItem { text: qsTr("Paste"); enabled: searchInput.canPaste; onTriggered: searchInput.paste() }
                                    Platform.MenuSeparator {}
                                    Platform.MenuItem { text: qsTr("Select All"); enabled: searchInput.text.length > 0; onTriggered: searchInput.selectAll() }
                                    Platform.MenuItem { text: qsTr("Clear"); enabled: searchInput.text.length > 0; onTriggered: searchInput.text = "" }
                                }
                                Text {
                                    visible: searchInput.text === ""
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    horizontalAlignment: Text.AlignLeft
                                    text: qsTr("Search")
                                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.tertiary
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: unreadFilterBtn
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 30; height: 30; radius: 15
                        color: win.unreadOnly ? Look.imessageBlue : (ufMouse.containsMouse ? Look.pillFill : (Look.dark ? "#1f1e1d" : "#e3e2e1"))
                        border.width: unreadFilterBtn.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
                        border.color: unreadFilterBtn.activeFocus ? Theme.accent.bg
                            : (win.unreadOnly ? Look.imessageBlue
                                : ((Theme.increaseContrast || Theme.showBorders)
                                    ? (Look.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
                                    : Look.hairline))
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Filter Unread Messages")
                        Accessible.checked: win.unreadOnly
                        Keys.onSpacePressed: (event) => { win.chatFilter = (win.chatFilter === "unread" ? "all" : "unread"); event.accepted = true; }
                        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.chatFilter = (win.chatFilter === "unread" ? "all" : "unread"); event.accepted = true; }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 8; height: 8; radius: 4
                            color: win.unreadOnly ? "#ffffff" : Look.imessageBlue
                        }
                        MouseArea {
                            id: ufMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.chatFilter = (win.chatFilter === "unread" ? "all" : "unread")
                        }
                    }
                }

                // Pinned Conversations avatar grid (up to 9 pins, macOS Messages style)
                Grid {
                    id: pinnedGrid
                    readonly property var pinned: (MessagesClient.chats, MessagesClient.pinnedGuids, win.searchQuery === "" ? MessagesClient.pinnedChats() : [])
                    visible: pinned.length > 0
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: searchBox.y + searchBox.height + 10
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8

                    Repeater {
                        model: pinnedGrid.pinned
                        Item {
                            id: pinItem
                            required property var modelData
                            readonly property bool sel: modelData.guid === MessagesClient.activeChatGuid
                            width: Math.floor((pinnedGrid.width - 16) / 3)
                            height: 76

                            Rectangle {
                                id: pinAvatar
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 2
                                width: 52
                                height: 52
                                radius: 26
                                color: pinItem.modelData.tint || Look.imessageBlue
                                border.width: pinItem.sel ? 2.5 : 0
                                border.color: win.looksActive ? Look.imessageBlue : Look.selectedRowInactive

                                Text {
                                    anchors.centerIn: parent
                                    text: pinItem.modelData.initials || "?"
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont
                                    font.pixelSize: 19
                                    font.weight: Font.DemiBold
                                    color: "#ffffff"
                                    renderType: Text.NativeRendering
                                }
                                Rectangle {
                                    visible: pinItem.modelData.unread === true
                                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: 1; bottomMargin: 1 }
                                    width: 11; height: 11; radius: 5.5
                                    color: Look.imessageBlue
                                    border.width: 2; border.color: Look.sidebarFill
                                }
                            }
                            Text {
                                anchors { horizontalCenter: parent.horizontalCenter; top: pinAvatar.bottom; topMargin: 4 }
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: pinItem.modelData.name || ""
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: pinItem.sel ? Font.DemiBold : Font.Normal
                                color: pinItem.sel ? (win.looksActive ? Look.imessageBlue : Look.ink) : Look.secondary
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPressed: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        chatContextMenu.chat = pinItem.modelData;
                                        chatContextMenu.open();
                                    }
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        MessagesClient.selectChat(pinItem.modelData.guid);
                                }
                            }
                        }
                    }
                }

                // Conversation list
                ListView {
                    id: chatList
                    anchors {
                        left: parent.left; right: parent.right
                        top: pinnedGrid.visible ? pinnedGrid.bottom : searchBox.bottom
                        topMargin: 8; bottom: relayFooter.top
                    }
                    clip: true
                    spacing: 2
                    model: win.visibleChats
                    ScrollKeeper {
                        scopeKey: win.searchQuery + "|" + win.chatFilter
                        keyRole: "guid"
                    }

                    delegate: Item {
                        id: chatRow
                        required property var modelData
                        readonly property bool selected: modelData.guid === MessagesClient.activeChatGuid
                        readonly property bool activeSelected: selected && win.looksActive
                        width: chatList.width
                        height: 66

                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 8
                            anchors.right: parent.right; anchors.rightMargin: 8
                            y: 1
                            height: parent.height - 2
                            radius: 12
                            color: chatRow.selected
                                ? (win.looksActive ? Look.selectedRow : Look.selectedRowInactive)
                                : (rMouse.containsMouse ? Look.hoverRow : "transparent")
                        }

                        // Unread blue dot
                        Rectangle {
                            visible: modelData.unread === true && !chatRow.selected
                            anchors { left: parent.left; leftMargin: 13; verticalCenter: parent.verticalCenter }
                            width: 8; height: 8; radius: 4
                            color: Look.imessageBlue
                        }

                        // Circular avatar
                        Rectangle {
                            id: av
                            anchors { left: parent.left; leftMargin: 24; verticalCenter: parent.verticalCenter }
                            width: 42; height: 42; radius: 21
                            color: modelData.tint || Look.imessageBlue
                            border.width: chatRow.activeSelected ? 1.5 : 0
                            border.color: "#bbffffff"
                            Text {
                                anchors.centerIn: parent
                                text: modelData.initials || "?"
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.DemiBold
                                color: "#ffffff"
                                renderType: Text.NativeRendering
                            }
                        }

                        Column {
                            anchors { left: av.right; leftMargin: 10; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                            spacing: 2

                            Item {
                                width: parent.width; height: 18
                                Text {
                                    anchors { left: parent.left; right: timeLbl.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    horizontalAlignment: Text.AlignLeft
                                    text: modelData.name || qsTr("Unknown")
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                                    color: chatRow.activeSelected ? "#ffffff" : Look.ink
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    id: timeLbl
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    text: modelData.timeLabel || ""
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: chatRow.activeSelected ? "#d9ffffff" : Look.tertiary
                                    renderType: Text.NativeRendering
                                }
                            }
                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignLeft
                                text: modelData.preview || ""
                                textFormat: Text.PlainText
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: chatRow.activeSelected ? "#e6ffffff" : Look.secondary
                                renderType: Text.NativeRendering
                            }
                        }

                        MouseArea {
                            id: rMouse
                            anchors.fill: parent; hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onPressed: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    chatContextMenu.chat = modelData;
                                    chatContextMenu.open();
                                }
                            }
                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton)
                                    MessagesClient.selectChat(modelData.guid);
                            }
                        }
                    }
                }

                Platform.Menu {
                    id: chatContextMenu
                    property var chat: ({})
                    readonly property string guid: String(chat.guid || "")
                    readonly property bool pinned: guid !== "" && (MessagesClient.pinnedGuids, MessagesClient.isPinned(guid))
                    readonly property bool muted: guid !== "" && (MessagesClient.mutedGuids, MessagesClient.isMuted(guid))
                    onAboutToShow: win.menusOpen += 1
                    onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

                    Platform.MenuItem {
                        text: chatContextMenu.pinned ? qsTr("Unpin") : qsTr("Pin")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: MessagesClient.togglePin(chatContextMenu.guid)
                    }
                    Platform.MenuItem {
                        text: chatContextMenu.muted ? qsTr("Show Alerts") : qsTr("Hide Alerts")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: MessagesClient.toggleMute(chatContextMenu.guid)
                    }
                    Platform.MenuItem {
                        text: chatContextMenu.chat.unread === true ? qsTr("Mark as Read") : qsTr("Mark as Unread")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: MessagesClient.toggleUnread(chatContextMenu.guid)
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Show Details")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: {
                            MessagesClient.selectChat(chatContextMenu.guid);
                            win.detailsOpen = true;
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Copy Contact")
                        enabled: chatContextMenu.guid !== "" && String(chatContextMenu.chat.address || chatContextMenu.chat.name || "") !== ""
                        onTriggered: App.copyText(String(chatContextMenu.chat.address || chatContextMenu.chat.name || ""))
                    }
                    Platform.MenuItem {
                        text: qsTr("Export Transcript…")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: {
                            MessagesClient.selectChat(chatContextMenu.guid);
                            win.exportTranscript();
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Print…")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: {
                            MessagesClient.selectChat(chatContextMenu.guid);
                            win.printConversation();
                        }
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Delete…")
                        enabled: chatContextMenu.guid !== ""
                        onTriggered: MessagesClient.deleteChat(chatContextMenu.guid)
                    }
                }

                Platform.Menu {
                    id: bubbleContextMenu
                    property var msg: ({})
                    readonly property string guid: String(msg.guid || "")
                    readonly property string bodyText: String(msg.text || "")
                    onAboutToShow: win.menusOpen += 1
                    onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)

                    Platform.Menu {
                        title: qsTr("Tapback")
                        enabled: bubbleContextMenu.guid !== ""
                        Platform.MenuItem { text: qsTr("Love ❤️"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "❤️") }
                        Platform.MenuItem { text: qsTr("Like 👍"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "👍") }
                        Platform.MenuItem { text: qsTr("Dislike 👎"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "👎") }
                        Platform.MenuItem { text: qsTr("Laugh 😂"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "😂") }
                        Platform.MenuItem { text: qsTr("Emphasize ‼️"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "‼️") }
                        Platform.MenuItem { text: qsTr("Question ❓"); onTriggered: MessagesClient.sendTapback(bubbleContextMenu.guid, "❓") }
                    }
                    Platform.MenuItem {
                        text: qsTr("Reply")
                        enabled: bubbleContextMenu.bodyText !== ""
                        onTriggered: {
                            const snippet = bubbleContextMenu.bodyText.length > 60
                                ? bubbleContextMenu.bodyText.slice(0, 60) + "…"
                                : bubbleContextMenu.bodyText;
                            composeInput.text = "“" + snippet + "” — " + composeInput.text;
                            composeInput.forceActiveFocus();
                            composeInput.cursorPosition = composeInput.text.length;
                        }
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        readonly property string cleanBody: bubbleContextMenu.bodyText.trim()
                        visible: cleanBody !== ""
                        text: qsTr("Look Up “%1”").arg((cleanBody.length > 22 ? (cleanBody.slice(0, 22) + "…") : cleanBody).replace(/&/g, "&&"))
                        onTriggered: if (cleanBody !== "") App.openUrl("https://en.wiktionary.org/wiki/" + encodeURIComponent(cleanBody.split(/\s+/)[0]))
                    }
                    Platform.MenuItem {
                        readonly property string cleanBody: bubbleContextMenu.bodyText.trim()
                        visible: cleanBody !== ""
                        text: qsTr("Search with DuckDuckGo")
                        onTriggered: if (cleanBody !== "") App.openUrl("https://duckduckgo.com/?q=" + encodeURIComponent(cleanBody))
                    }
                    Platform.MenuSeparator { visible: bubbleContextMenu.bodyText.trim() !== "" }
                    Platform.MenuItem {
                        text: qsTr("Copy")
                        enabled: bubbleContextMenu.bodyText !== ""
                        onTriggered: App.copyText(bubbleContextMenu.bodyText)
                    }
                    Platform.MenuItem {
                        text: qsTr("Start Speaking")
                        enabled: bubbleContextMenu.bodyText !== ""
                        onTriggered: App.speak(bubbleContextMenu.bodyText)
                    }
                    Platform.MenuItem {
                        text: qsTr("Stop Speaking")
                        visible: App.speaking
                        onTriggered: App.stopSpeaking()
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Delete")
                        enabled: bubbleContextMenu.guid !== ""
                        onTriggered: MessagesClient.deleteMessage(bubbleContextMenu.guid)
                    }
                }

                // Bottom relay status bar
                Item {
                    id: relayFooter
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 36
                    Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top } height: 1; color: Look.hairline }
                    Row {
                        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                        spacing: 7
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: MessagesClient.connected ? Look.smsGreen : "#ff9f0a"
                        }
                        Text {
                            objectName: "relayFooterStatusLabel"
                            text: (MessagesClient.connected || MessagesClient.busy
                                   || String(MessagesClient.statusText || "").indexOf("failed") >= 0
                                   || String(MessagesClient.statusText || "").indexOf("Couldn’t") >= 0)
                                ? MessagesClient.statusText
                                : qsTr("Connect BlueBubbles Server…")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                            color: Look.secondary
                            elide: Text.ElideRight
                            width: relayFooter.width - 36
                            renderType: Text.NativeRendering
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: win.openConnect() }
                }
            }
        }

        // Right Conversation Pane
        Item {
            id: detailPane
            anchors { left: sidebarWrap.visible ? sidebarWrap.right : parent.left; right: parent.right; top: parent.top; bottom: parent.bottom }

            readonly property var curChat: MessagesClient.activeChat()
            readonly property bool isImessage: (curChat.service || "iMessage") === "iMessage"
            readonly property string bgKey: (Prefs.conversationBackgrounds && Prefs.chatBackgroundsJson !== "")
                ? Prefs.backgroundFor(MessagesClient.activeChatGuid) : "none"
            readonly property var bgPresets: [
                { key: "none", label: qsTr("None"), topDark: "transparent", botDark: "transparent", topLight: "transparent", botLight: "transparent", swatch: Look.dark ? "#3a3938" : "#e5e5ea" },
                { key: "sky", label: qsTr("Sky"), topDark: "#14263f", botDark: "#1b1d2a", topLight: "#d8ecff", botLight: "#eef6ff", swatch: "#5ac8fa" },
                { key: "aurora", label: qsTr("Aurora"), topDark: "#1b1a3a", botDark: "#13292d", topLight: "#e4dcff", botLight: "#d8f5ec", swatch: "#bf5af2" },
                { key: "sunset", label: qsTr("Sunset"), topDark: "#381c22", botDark: "#271b2e", topLight: "#ffe3d6", botLight: "#f5dcff", swatch: "#ff9f0a" },
                { key: "water", label: qsTr("Water"), topDark: "#112b33", botDark: "#17202b", topLight: "#d4f3f7", botLight: "#e6f2ff", swatch: "#32ade6" },
                { key: "meadow", label: qsTr("Meadow"), topDark: "#162d20", botDark: "#1a231c", topLight: "#dcf5e1", botLight: "#eef9e8", swatch: "#30d158" },
            ]
            readonly property var activeBg: {
                for (let i = 0; i < bgPresets.length; i++)
                    if (bgPresets[i].key === bgKey) return bgPresets[i];
                return bgPresets[0];
            }

            // Optional macOS 27 Conversation Background gradient (transparent at default "none").
            Rectangle {
                visible: detailPane.bgKey !== "none"
                anchors.fill: parent
                z: -1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Look.dark ? detailPane.activeBg.topDark : detailPane.activeBg.topLight }
                    GradientStop { position: 1.0; color: Look.dark ? detailPane.activeBg.botDark : detailPane.activeBg.botLight }
                }
            }

            DropArea {
                id: chatDropArea
                objectName: "messagesDropArea"
                anchors.fill: parent
                enabled: MessagesClient.activeChatGuid !== ""
                keys: ["text/uri-list", "application/x-ambrosia-uri-list"]
                function dropFileUrls(ev) {
                    const out = [];
                    const raw = ev.urls;
                    if (raw && raw.length > 0) {
                        for (let i = 0; i < raw.length; ++i) out.push(String(raw[i] || ""));
                    }
                    if (out.length === 0 && typeof ev.getDataAsString === "function") {
                        const rawList = String(ev.getDataAsString("text/uri-list") || ev.getDataAsString("application/x-ambrosia-uri-list") || "");
                        const lines = rawList.split(/\r?\n/);
                        for (let i = 0; i < lines.length; ++i) {
                            const s = lines[i].trim();
                            if (s !== "" && !s.startsWith("#")) out.push(s);
                        }
                    }
                    return out;
                }
                onEntered: drag => {
                    const fmts = drag.formats || [];
                    const hasUri = drag.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                    if (!hasUri || MessagesClient.activeChatGuid === "") { drag.accepted = false; return; }
                    const urls = Array.from(drag.urls || []);
                    drag.accepted = urls.length === 0 || urls.some(u => String(u).startsWith("file://"));
                }
                onDropped: drop => {
                    const fmts = drop.formats || [];
                    const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                    if (!hasUri || MessagesClient.activeChatGuid === "") return;
                    let sentAny = false;
                    const urls = dropFileUrls(drop);
                    for (let i = 0; i < urls.length; ++i) {
                        const s = urls[i];
                        if (s.startsWith("file://") && MessagesClient.sendAttachment(s))
                            sentAny = true;
                    }
                    if (sentAny) {
                        if (Prefs.playSoundEffects) App.playSendSound();
                        drop.acceptProposedAction();
                    }
                }
            }
            Rectangle {
                objectName: "messagesDropRing"
                visible: chatDropArea.containsDrag
                anchors.fill: parent
                anchors.margins: 4
                radius: 10
                color: Qt.alpha(Theme.accent.bg, 0.06)
                border.width: 2
                border.color: Theme.accent.bg
                z: 40
            }

            // Floating macOS 27.3 compose circle + contact header capsule
            Item {
                id: chatHeader
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: 60
                z: 10
                DragHandler { onActiveChanged: if (active) win.startSystemMove() }
                TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

                // macOS 27.3 36x36 circular Compose button at top-left of conversation pane (x=8 after sidebar divider)
                Rectangle {
                    id: newChatBtn
                    anchors.left: parent.left
                    anchors.leftMargin: win.sidebarShown ? 8 : 90
                    y: 8
                    width: 36; height: 36; radius: 18
                    color: newMouse.pressed ? (Look.dark ? "#545454" : "#e2e2e2")
                        : (newMouse.containsMouse ? (Look.dark ? "#4b4b4b" : "#f2f2f2")
                            : (win.looksActive ? Look.pillFill : Look.pillFillInactive))
                    border.width: newChatBtn.activeFocus ? 2 : 0.5
                    border.color: newChatBtn.activeFocus ? Theme.accent.bg : Look.pillRim
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("New Message")
                    Keys.onSpacePressed: (event) => { win.openNewChat(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.openNewChat(); event.accepted = true; }
                    Glyph {
                        anchors.centerIn: parent
                        name: "compose"
                        width: 19; height: 19
                        color: win.looksActive ? Look.pillGlyph : Look.pillGlyphInactive
                    }
                    MouseArea { id: newMouse; anchors.fill: parent; hoverEnabled: true; onClicked: win.openNewChat() }
                }

                // Soft drop shadow beneath floating contact header capsule
                Rectangle {
                    anchors.centerIn: contactCapsule
                    anchors.verticalCenterOffset: 2
                    width: contactCapsule.width + 2
                    height: contactCapsule.height + 2
                    radius: contactCapsule.radius + 1
                    color: Look.dark ? "#38000000" : "#12000000"
                }

                Rectangle {
                    id: contactCapsule
                    readonly property real maxCapWidth: Math.max(120, parent.width - (win.sidebarShown ? 184 : 268))
                    anchors.centerIn: parent
                    width: Math.min(maxCapWidth, Math.max(120, headTitleText.implicitWidth + 60, headSubText.implicitWidth + 60))
                    height: 38
                    radius: 19
                    color: Look.glassPillFill
                    border.width: 0.5
                    border.color: Look.pillRim
                    clip: true

                    // Vertical top/bottom Liquid Glass specular meniscus highlight
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.5
                        radius: parent.radius - 0.5
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Look.dark ? "#1effffff" : "#80ffffff" }
                            GradientStop { position: 0.14; color: "transparent" }
                            GradientStop { position: 0.86; color: "transparent" }
                            GradientStop { position: 1.0; color: Look.dark ? "#22ffffff" : "#22ffffff" }
                        }
                    }

                    Row {
                        id: headRow
                        anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        spacing: 8
                        Rectangle {
                            width: 24; height: 24; radius: 12
                            anchors.verticalCenter: parent.verticalCenter
                            color: detailPane.curChat.tint || Look.imessageBlue
                            Text {
                                anchors.centerIn: parent
                                text: detailPane.curChat.initials || "?"
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold
                                color: "#ffffff"
                                renderType: Text.NativeRendering
                            }
                        }
                        Column {
                            width: Math.max(0, headRow.width - 32)
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                id: headTitleText
                                width: parent.width
                                elide: Text.ElideRight
                                text: detailPane.curChat.name || "Messages"
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                                color: Look.ink
                                renderType: Text.NativeRendering
                            }
                            Text {
                                id: headSubText
                                width: parent.width
                                elide: Text.ElideRight
                                text: (detailPane.curChat.service || "iMessage")
                                    + ((MessagesClient.mutedGuids, MessagesClient.isMuted(MessagesClient.activeChatGuid)) ? " · Alerts Hidden" : "")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 10
                                color: detailPane.isImessage ? Look.imessageBlue : Look.smsGreen
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: MessagesClient.activeChatGuid !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: win.toggleDetails()
                    }
                }

                // Refresh & Hide Alerts buttons on top-right
                Row {
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Rectangle {
                        readonly property bool muted: (MessagesClient.mutedGuids, MessagesClient.isMuted(MessagesClient.activeChatGuid))
                        width: 32; height: 32; radius: 16
                        color: muted ? Look.imessageBlue : (muteMouse.containsMouse ? Look.pillFill : Look.glassPillFill)
                        border.width: 0.5; border.color: muted ? Look.imessageBlue : Look.pillRim
                        Text {
                            anchors.centerIn: parent
                            text: parent.muted ? "🔕" : "🔔"
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: muteMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: MessagesClient.activeChatGuid !== ""
                            onClicked: MessagesClient.toggleMute(MessagesClient.activeChatGuid)
                        }
                    }
                    Rectangle {
                        width: 32; height: 32; radius: 16
                        color: refMouse.containsMouse ? Look.pillFill : Look.glassPillFill
                        border.width: 0.5; border.color: Look.pillRim
                        Glyph { anchors.centerIn: parent; name: "refresh"; width: 15; height: 15; color: Look.ink }
                        MouseArea { id: refMouse; anchors.fill: parent; hoverEnabled: true; onClicked: MessagesClient.refreshChats() }
                    }
                }
            }

            // Floating Conversation Details Popover (⌘I or click contact header capsule)
            Rectangle {
                id: detailsPopover
                visible: win.detailsOpen && MessagesClient.activeChatGuid !== ""
                z: 18
                anchors { horizontalCenter: parent.horizontalCenter; top: chatHeader.bottom; topMargin: 4 }
                width: 280
                height: detailsCol.implicitHeight + 28
                radius: 16
                color: Look.dark ? "#f02c2b2a" : "#f5ffffff"
                border.width: 0.5
                border.color: Look.pillRim

                Column {
                    id: detailsCol
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                    spacing: 10

                    Row {
                        width: parent.width
                        spacing: 10
                        Rectangle {
                            width: 40; height: 40; radius: 20
                            color: detailPane.curChat.tint || Look.imessageBlue
                            Text {
                                anchors.centerIn: parent
                                text: detailPane.curChat.initials || "?"
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                                color: "#ffffff"
                                renderType: Text.NativeRendering
                            }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 74
                            spacing: 2
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: detailPane.curChat.name || ""
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.DemiBold
                                color: Look.ink; renderType: Text.NativeRendering
                            }
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: (detailPane.curChat.address || detailPane.curChat.service || "iMessage")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: Look.secondary; renderType: Text.NativeRendering
                            }
                        }
                        Text {
                            text: qsTr("×")
                            font.pixelSize: 16; color: Look.secondary
                            MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: win.detailsOpen = false }
                        }
                    }

                    Rectangle { width: parent.width; height: 0.5; color: Look.hairline }

                    Row {
                        width: parent.width
                        spacing: 8
                        Rectangle {
                            readonly property bool pinned: (MessagesClient.pinnedGuids, MessagesClient.isPinned(MessagesClient.activeChatGuid))
                            width: (parent.width - 8) / 2; height: 30; radius: 8
                            color: pinned ? Look.imessageBlue : Look.pillFill
                            Text {
                                anchors.centerIn: parent
                                text: parent.pinned ? qsTr("Unpin") : qsTr("Pin")
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: parent.pinned ? "#ffffff" : Look.ink
                                renderType: Text.NativeRendering
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MessagesClient.togglePin(MessagesClient.activeChatGuid) }
                        }
                        Rectangle {
                            readonly property bool muted: (MessagesClient.mutedGuids, MessagesClient.isMuted(MessagesClient.activeChatGuid))
                            width: (parent.width - 8) / 2; height: 30; radius: 8
                            color: muted ? Look.imessageBlue : Look.pillFill
                            Text {
                                anchors.centerIn: parent
                                text: parent.muted ? qsTr("Show Alerts") : qsTr("Hide Alerts")
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: parent.muted ? "#ffffff" : Look.ink
                                renderType: Text.NativeRendering
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MessagesClient.toggleMute(MessagesClient.activeChatGuid) }
                        }
                    }

                    Column {
                        visible: Prefs.conversationBackgrounds
                        width: parent.width
                        spacing: 6
                        Text {
                            text: qsTr("Background")
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                            color: Look.secondary; renderType: Text.NativeRendering
                        }
                        Row {
                            spacing: 8
                            Repeater {
                                model: detailPane.bgPresets
                                Rectangle {
                                    required property var modelData
                                    readonly property bool picked: detailPane.bgKey === modelData.key
                                    width: 24; height: 24; radius: 12
                                    color: modelData.swatch
                                    border.width: picked ? 2 : 0.5
                                    border.color: picked ? Look.imessageBlue : Look.pillRim
                                    Text {
                                        visible: modelData.key === "none"
                                        anchors.centerIn: parent
                                        text: "⊘"
                                        font.pixelSize: 12
                                        color: Look.secondary
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Prefs.setBackgroundFor(MessagesClient.activeChatGuid, modelData.key)
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        visible: win.sharedLinks.length > 0
                        width: parent.width
                        spacing: 4
                        Text {
                            text: qsTr("Shared Links")
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                            color: Look.secondary; renderType: Text.NativeRendering
                        }
                        Repeater {
                            model: win.sharedLinks
                            Rectangle {
                                required property string modelData
                                width: detailsCol.width; height: 24; radius: 6
                                color: linkMa.containsMouse ? Look.pillFill : "transparent"
                                Text {
                                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 6; rightMargin: 6 }
                                    text: modelData
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: Look.imessageBlue; renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    id: linkMa
                                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: App.openUrl(modelData)
                                }
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 0.5; color: Look.hairline }

                    Row {
                        width: parent.width
                        spacing: 8
                        Rectangle {
                            width: (parent.width - 8) / 2; height: 28; radius: 8
                            color: Look.pillFill
                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Mark Unread")
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.ink; renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { MessagesClient.toggleUnread(MessagesClient.activeChatGuid); win.detailsOpen = false; }
                            }
                        }
                        Rectangle {
                            width: (parent.width - 8) / 2; height: 28; radius: 8
                            color: Look.pillFill
                            Text {
                                anchors.centerIn: parent
                                text: qsTr("Delete")
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: "#ff453a"; renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { MessagesClient.deleteChat(MessagesClient.activeChatGuid); win.detailsOpen = false; }
                            }
                        }
                    }
                }
            }

            // Floating In-Thread Find Bar (⇧⌘F)
            Rectangle {
                visible: win.threadFindOpen
                z: 15
                anchors { right: parent.right; rightMargin: 16; top: chatHeader.bottom; topMargin: 2 }
                width: 280
                height: 32
                radius: 16
                color: Look.glassPillFill
                border.width: 0.5
                border.color: Look.pillRim

                Row {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 8 }
                    spacing: 6
                    TextInput {
                        id: threadFindInput
                        width: parent.width - 102
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: Theme.uiFont; font.pixelSize: 12; color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                        onTextChanged: {
                            win.threadFindQuery = text;
                            win.threadFindCursor = 0;
                            if (win.threadFindMatches.length > 0)
                                msgList.positionViewAtIndex(win.threadFindMatches[0], ListView.Center);
                        }
                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.stepThreadFind(1); }
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.threadFindOpen = false; win.threadFindQuery = ""; }
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                win.threadFindOpen = false;
                                win.threadFindQuery = "";
                                event.accepted = true;
                            }
                        }
                        Text {
                            visible: threadFindInput.text === ""
                            text: qsTr("Find in conversation…")
                            font.family: Theme.uiFont; font.pixelSize: 12; color: Look.tertiary
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.threadFindQuery.trim() === "" ? "" : (win.threadFindMatches.length > 0 ? ((win.threadFindCursor + 1) + "/" + win.threadFindMatches.length) : "0/0")
                        font.family: Theme.uiFont; font.pixelSize: 11; color: Look.secondary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: frame.LayoutMirroring.enabled ? "›" : "‹"
                        font.pixelSize: 15; color: Look.ink
                        MouseArea { anchors.fill: parent; anchors.margins: -3; cursorShape: Qt.PointingHandCursor; onClicked: win.stepThreadFind(-1) }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: frame.LayoutMirroring.enabled ? "‹" : "›"
                        font.pixelSize: 15; color: Look.ink
                        MouseArea { anchors.fill: parent; anchors.margins: -3; cursorShape: Qt.PointingHandCursor; onClicked: win.stepThreadFind(1) }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("×")
                        font.pixelSize: 14; color: Look.secondary
                        MouseArea { anchors.fill: parent; anchors.margins: -3; cursorShape: Qt.PointingHandCursor; onClicked: { win.threadFindOpen = false; win.threadFindQuery = ""; } }
                    }
                }
            }

            // Scrollable iMessage transcript
            ListView {
                id: msgList
                property string lastChatGuid: ""
                property int lastCount: 0
                anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom }
                topMargin: 68
                bottomMargin: 76
                spacing: 0
                clip: true
                readonly property var visibleMessages: {
                    const all = MessagesClient.activeMessages || [];
                    const keep = Prefs.keepMessages;
                    if (keep !== "30days" && keep !== "1year")
                        return all;
                    const cutoff = Date.now() - (keep === "30days" ? 30 : 365) * 86400000;
                    return all.filter(m => {
                        const ts = Number(m?.timestamp ?? 0);
                        return !Number.isFinite(ts) || ts <= 0 || ts >= cutoff;
                    });
                }
                model: visibleMessages
                ScrollKeeper {
                    scopeKey: MessagesClient.activeChatGuid
                    keyRole: "guid"
                    stickToBottom: true
                }
                footer: Column {
                    width: msgList.width
                    visible: win.activeScheduled.length > 0
                    topPadding: 12
                    spacing: 8
                    Repeater {
                        model: win.activeScheduled
                        Item {
                            required property var modelData
                            width: msgList.width
                            height: schedCard.height + 18

                            Text {
                                anchors { right: parent.right; rightMargin: 22; top: parent.top }
                                text: modelData.failed === true
                                    ? (modelData.timedOut === true ? "Timed Out · May Have Been Sent" : "Not Delivered")
                                    : (win.inFlightScheduled && win.inFlightScheduled[modelData.id] ? "Sending…" : ("Send Later · " + win.formatScheduleTime(modelData.sendAt)))
                                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.DemiBold
                                color: modelData.failed === true ? "#ff453a" : Look.imessageBlue; renderType: Text.NativeRendering
                            }
                            Rectangle {
                                id: schedCard
                                anchors { right: parent.right; rightMargin: 18; top: parent.top; topMargin: 15 }
                                width: Math.min(msgList.width * 0.66, Math.max(180, schedCol.implicitWidth + 24))
                                height: schedCol.implicitHeight + 16
                                radius: 16
                                color: modelData.failed === true ? (Look.dark ? "#26ff453a" : "#18ff3b30") : (Look.dark ? "#1a0a84ff" : "#12007aff")
                                border.width: 1
                                border.color: modelData.failed === true ? "#ff453a" : Look.imessageBlue

                                Column {
                                    id: schedCol
                                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12; topMargin: 8; bottomMargin: 8 }
                                    spacing: 6
                                    Text {
                                        width: parent.width
                                        text: modelData.text || ""
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        font.family: Theme.uiFont; font.pixelSize: 13
                                        color: Look.ink; renderType: Text.NativeRendering
                                    }
                                    Text {
                                        visible: modelData.failed === true && String(modelData.errorText || "") !== ""
                                        width: parent.width
                                        text: String(modelData.errorText || "")
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        font.family: Theme.uiFont; font.pixelSize: 11
                                        color: "#ff453a"; renderType: Text.NativeRendering
                                    }
                                    Row {
                                        anchors.right: parent.right
                                        spacing: 8
                                        Text {
                                            text: modelData.failed === true ? qsTr("Retry") : qsTr("Send Now")
                                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                                            color: modelData.failed === true ? "#ff453a" : Look.imessageBlue; renderType: Text.NativeRendering
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: win.sendScheduledNow(modelData.id)
                                            }
                                        }
                                        Text {
                                            text: qsTr("Cancel")
                                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                                            color: Look.secondary; renderType: Text.NativeRendering
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: win.cancelScheduled(modelData.id)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                onCountChanged: {
                    const guid = MessagesClient.activeChatGuid;
                    if (guid !== "" && guid === lastChatGuid && count > lastCount && Prefs.playSoundEffects) {
                        const newest = msgList.visibleMessages[count - 1];
                        if (newest && newest.isFromMe !== true) {
                            const known = win.isKnownSender(MessagesClient.activeChat());
                            const first = String(Prefs.firstName || "").trim();
                            const last = String(Prefs.lastName || "").trim();
                            const full = (first + " " + last).trim();
                            const bodyLower = String(newest.text || "").toLowerCase();
                            const mentioned = Prefs.notifyMentions && (
                                (first !== "" && bodyLower.indexOf(first.toLowerCase()) >= 0) ||
                                (full !== "" && bodyLower.indexOf(full.toLowerCase()) >= 0)
                            );
                            if (known || !Prefs.screenUnknown || Prefs.notifyUnknown || mentioned)
                                App.playReceivedSound(Prefs.receivedSound);
                        }
                    }
                    lastChatGuid = guid;
                    lastCount = count;
                    Qt.callLater(() => msgList.positionViewAtEnd());
                }

                delegate: Item {
                    id: msgRow
                    required property var modelData
                    required property int index
                    readonly property bool fromMe: modelData.isFromMe === true
                    readonly property bool blue: (modelData.service || "iMessage") === "iMessage"
                    readonly property var reactions: modelData.reactions || []
                    readonly property var attachments: Array.isArray(modelData.attachments) ? modelData.attachments : []
                    readonly property bool isLast: index === msgList.count - 1
                    readonly property bool isGroupHead: index === 0
                        || ((msgList.visibleMessages[index - 1]?.isFromMe === true) !== fromMe)
                    readonly property bool isGroupTail: isLast
                        || ((msgList.visibleMessages[index + 1]?.isFromMe === true) !== fromMe)
                    readonly property color bubbleFill: fromMe
                        ? (blue ? Look.imessageBlue : Look.smsGreen)
                        : Look.incomingBubble
                    readonly property real topPad: isGroupHead ? (index === 0 ? 0 : 10) : 3

                    width: msgList.width
                    height: topPad + bubble.height
                        + (msgRow.attachments.length > 0 ? attCol.height + 6 : 0)
                        + ((fromMe && (modelData.failed === true || modelData.sending === true || (isLast && modelData.delivered === true))) ? 20 : 0)
                        + (reactions.length > 0 ? 22 : 0)

                    // Iconic macOS 26 iMessage curved corner tail on the last bubble of a sender run
                    Shape {
                        visible: msgRow.isGroupTail
                        x: msgRow.fromMe ? (bubble.x + bubble.width - 11) : (bubble.x - 5)
                        y: bubble.y + bubble.height - 16
                        width: 16
                        height: 16
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: "transparent"
                            fillColor: msgRow.bubbleFill
                            PathSvg {
                                path: msgRow.fromMe
                                    ? "M0 0 L11 0 L11 8 C11 12.2 13.4 14.8 16 15.6 C11.4 16.0 7.4 14.5 5.2 12.0 L0 12.0 Z"
                                    : "M16 0 L5 0 L5 8 C5 12.2 2.6 14.8 0 15.6 C4.6 16.0 8.6 14.5 10.8 12.0 L16 12.0 Z"
                            }
                        }
                    }

                    Rectangle {
                        id: bubble
                        x: msgRow.fromMe ? (parent.width - width - 22) : 22
                        y: msgRow.topPad + (msgRow.reactions.length > 0 ? 20 : 0)
                        width: Math.min(parent.width * 0.66, msgTxt.implicitWidth + 28)
                        height: msgTxt.implicitHeight + 16
                        radius: 18
                        color: msgRow.bubbleFill

                        Text {
                            id: msgTxt
                            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 14; rightMargin: 14 }
                            text: modelData.text || ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            font.family: Theme.uiFont
                            font.pixelSize: [11, 12, 13, 14, 16, 18, 20][Math.max(0, Math.min(6, Prefs.textSize))]
                            color: msgRow.fromMe ? "#ffffff" : Look.ink
                            renderType: Text.NativeRendering
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: win.tapbackTargetGuid = (win.tapbackTargetGuid === modelData.guid ? "" : modelData.guid)
                        }
                    }

                    // Clickable attachment chips (0 px when message has no attachments)
                    Column {
                        id: attCol
                        visible: msgRow.attachments.length > 0
                        x: msgRow.fromMe ? (parent.width - width - 22) : 22
                        y: bubble.y + bubble.height + 4
                        spacing: 4
                        Repeater {
                            model: msgRow.attachments
                            Rectangle {
                                required property var modelData
                                readonly property string aGuid: String(modelData?.guid ?? "")
                                readonly property string aName: String(modelData?.name ?? "Attachment")
                                readonly property string aPath: String(modelData?.path ?? "")
                                height: 26
                                width: Math.min(msgRow.width * 0.66, aLbl.implicitWidth + 24)
                                radius: 13
                                color: aMa.containsMouse ? Look.pillFill : Look.fieldFill
                                border.width: 0.75
                                border.color: Look.pillRim
                                Accessible.role: Accessible.Button
                                Accessible.name: aName
                                Text {
                                    id: aLbl
                                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
                                    text: "📎 " + aName
                                    textFormat: Text.PlainText
                                    elide: Text.ElideMiddle
                                    maximumLineCount: 1
                                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                                    color: Look.ink
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    id: aMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: function(mouse) {
                                        if (mouse.button === Qt.RightButton) {
                                            msgAttMenu.attGuid = aGuid;
                                            msgAttMenu.attName = aName;
                                            msgAttMenu.attPath = aPath;
                                            msgAttMenu.open();
                                        } else {
                                            MessagesClient.openAttachment(aGuid, aName, aPath);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Platform.Menu {
                        id: msgAttMenu
                        property string attGuid: ""
                        property string attName: ""
                        property string attPath: ""
                        onAboutToShow: win.menusOpen += 1
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Platform.MenuItem {
                            text: qsTr("Open Attachment")
                            enabled: msgAttMenu.attGuid !== "" || msgAttMenu.attPath !== ""
                            onTriggered: MessagesClient.openAttachment(msgAttMenu.attGuid, msgAttMenu.attName, msgAttMenu.attPath)
                        }
                        Platform.MenuItem {
                            text: qsTr("Save Attachment…")
                            enabled: msgAttMenu.attGuid !== "" || msgAttMenu.attPath !== ""
                            onTriggered: MessagesClient.saveAttachment(win, msgAttMenu.attGuid, msgAttMenu.attName, msgAttMenu.attPath)
                        }
                        Platform.MenuSeparator {}
                        Platform.MenuItem {
                            text: qsTr("Reveal in Files")
                            enabled: msgAttMenu.attGuid !== "" || msgAttMenu.attPath !== ""
                            onTriggered: MessagesClient.revealAttachment(msgAttMenu.attGuid, msgAttMenu.attName, msgAttMenu.attPath)
                        }
                    }

                    // macOS 27.3 Tapback speech-bubble pins floating cleanly above the bubble corner without overlapping text
                    Row {
                        visible: msgRow.reactions.length > 0
                        x: msgRow.fromMe ? bubble.x - 14 : bubble.x + bubble.width - width + 14
                        y: bubble.y - 22
                        spacing: 4
                        Repeater {
                            model: msgRow.reactions
                            Item {
                                required property string modelData
                                width: 28; height: 28
                                readonly property color pinBg: Look.dark ? "#3a3a3c" : "#ffffff"
                                // Tiny trailing speech-bubble pin dots tucked cleanly at the bubble corner
                                Rectangle {
                                    x: msgRow.fromMe ? 17 : 4
                                    y: 20
                                    width: 6; height: 6; radius: 3
                                    color: parent.pinBg
                                    border.width: 0.5; border.color: Look.pillRim
                                }
                                Rectangle {
                                    x: msgRow.fromMe ? 21 : 1
                                    y: 24
                                    width: 3.5; height: 3.5; radius: 1.75
                                    color: parent.pinBg
                                }
                                // Soft drop shadow
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter; y: 2; width: 26; height: 26; radius: 13
                                    color: Look.dark ? "#40000000" : "#18000000"
                                }
                                // Main circular tapback disc
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter; y: 0; width: 26; height: 26; radius: 13
                                    color: parent.pinBg
                                    border.width: 0.5; border.color: Look.pillRim
                                    Text { anchors.centerIn: parent; text: modelData; textFormat: Text.PlainText; font.pixelSize: 13 }
                                }
                            }
                        }
                    }

                    // Right-click Tapback picker, Copy & More… pill
                    Rectangle {
                        visible: win.tapbackTargetGuid === modelData.guid
                        x: Math.max(16, Math.min(parent.width - width - 16, bubble.x))
                        y: bubble.y - 38
                        width: 274; height: 34; radius: 17
                        color: Look.dark ? "#323234" : "#ffffff"
                        border.width: 0.5; border.color: Look.pillRim
                        z: 20
                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Repeater {
                                model: ["❤️", "👍", "👎", "😂", "‼️", "❓"]
                                Rectangle {
                                    required property string modelData
                                    width: 26; height: 26; radius: 13
                                    color: tma.containsMouse ? Look.pillFill : "transparent"
                                    Text { anchors.centerIn: parent; text: modelData; font.pixelSize: 14 }
                                    MouseArea {
                                        id: tma
                                        anchors.fill: parent; hoverEnabled: true
                                        onClicked: {
                                            MessagesClient.sendTapback(msgRow.modelData.guid, modelData);
                                            win.tapbackTargetGuid = "";
                                        }
                                    }
                                }
                            }
                            Rectangle { width: 1; height: 16; anchors.verticalCenter: parent.verticalCenter; color: Look.hairline }
                            Rectangle {
                                width: 38; height: 24; radius: 12
                                anchors.verticalCenter: parent.verticalCenter
                                color: copyMa.containsMouse ? Look.pillFill : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: qsTr("Copy")
                                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                                    color: Look.ink; renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    id: copyMa
                                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        App.copyText(msgRow.modelData.text || "");
                                        win.tapbackTargetGuid = "";
                                    }
                                }
                            }
                            Rectangle {
                                width: 24; height: 24; radius: 12
                                anchors.verticalCenter: parent.verticalCenter
                                color: moreMa.containsMouse ? Look.pillFill : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: "⋯"
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                                    color: Look.ink; renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    id: moreMa
                                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        win.tapbackTargetGuid = "";
                                        bubbleContextMenu.msg = msgRow.modelData;
                                        bubbleContextMenu.open();
                                    }
                                }
                            }
                        }
                    }

                    // Delivery / failure / retry receipt under sent bubbles
                    Row {
                        visible: msgRow.fromMe && (modelData.failed === true || modelData.sending === true || (msgRow.isLast && modelData.delivered === true))
                        anchors { right: bubble.right; rightMargin: 6; top: bubble.bottom; topMargin: 3 }
                        spacing: 8
                        Text {
                            text: modelData.failed === true
                                ? (modelData.timedOut === true ? qsTr("Timed Out — May Have Been Sent") : qsTr("Not Delivered"))
                                : (modelData.sending === true ? qsTr("Sending…") : (modelData.read === true ? qsTr("Read") : qsTr("Delivered")))
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
                            color: modelData.failed === true ? "#ff453a" : Look.tertiary
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData.failed === true
                            text: qsTr("Retry")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.DemiBold
                            color: "#ff453a"
                            renderType: Text.NativeRendering
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -3
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MessagesClient.retryMessage(modelData.guid)
                            }
                        }
                    }
                }
            }

            // Quick emoji insert strip above composer when smile icon is toggled
            Rectangle {
                visible: win.emojiTrayOpen
                anchors { right: composeBar.right; bottom: composeBar.top; bottomMargin: 8 }
                width: 220; height: 36; radius: 18
                color: Look.dark ? "#323234" : "#ffffff"
                border.width: 0.5; border.color: Look.pillRim
                z: 14
                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: ["😀", "😂", "❤️", "👍", "🔥", "🎉", "🙏"]
                        Rectangle {
                            required property string modelData
                            width: 26; height: 26; radius: 13
                            color: eMa.containsMouse ? Look.pillFill : "transparent"
                            Text { anchors.centerIn: parent; text: modelData; font.pixelSize: 15 }
                            MouseArea {
                                id: eMa
                                anchors.fill: parent; hoverEnabled: true
                                onClicked: {
                                    composeInput.text = composeInput.text + modelData;
                                    win.emojiTrayOpen = false;
                                    composeInput.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }

            // macOS 26/27 Send Later schedule preset popover above composer (0 px when closed)
            Rectangle {
                visible: win.sendLaterOpen
                anchors { left: plusBtn.left; bottom: composeBar.top; bottomMargin: 8 }
                width: schedPickerRow.implicitWidth + 20
                height: 36
                radius: 18
                color: Look.dark ? "#323234" : "#ffffff"
                border.width: 0.5
                border.color: Look.pillRim
                z: 15
                Row {
                    id: schedPickerRow
                    anchors.centerIn: parent
                    spacing: 6
                    Rectangle {
                        width: attBtnLbl.implicitWidth + 14
                        height: 24
                        radius: 12
                        color: attBtnMa.containsMouse ? Look.imessageBlue : Look.pillFill
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Send File")
                        Text {
                            id: attBtnLbl
                            anchors.centerIn: parent
                            text: qsTr("Attach File…")
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                            color: attBtnMa.containsMouse ? "#ffffff" : Look.ink
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: attBtnMa
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                win.sendLaterOpen = false;
                                App.chooseAttachment(win);
                            }
                        }
                    }
                    Rectangle { width: 1; height: 14; anchors.verticalCenter: parent.verticalCenter; color: Look.pillRim }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Send Later:")
                        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                        color: Look.secondary; renderType: Text.NativeRendering
                    }
                    Repeater {
                        model: [
                            { key: "5m", label: "+5m" },
                            { key: "15m", label: "+15m" },
                            { key: "1h", label: "+1h" },
                            { key: "tonight", label: qsTr("8 PM") },
                            { key: "tomorrow", label: qsTr("Tomorrow 9 AM") }
                        ]
                        Rectangle {
                            required property var modelData
                            width: spLbl.implicitWidth + 12
                            height: 24
                            radius: 12
                            color: spMa.containsMouse ? Look.imessageBlue : Look.pillFill
                            Text {
                                id: spLbl
                                anchors.centerIn: parent
                                text: parent.modelData.label
                                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                                color: spMa.containsMouse ? "#ffffff" : Look.ink
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: spMa
                                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: win.schedulePreset(parent.modelData.key)
                            }
                        }
                    }
                }
            }

            // Visible schedule & send error banner directly above composer (0 px when idle)
            Rectangle {
                id: scheduleErrorBanner
                objectName: "scheduleErrorBanner"
                visible: win.scheduleErrorText !== ""
                anchors { left: composeBar.left; right: composeBar.right; bottom: composeBar.top; bottomMargin: win.sendLaterAt > 0 && !win.sendLaterOpen ? 34 : 6 }
                height: Math.max(26, schedErrLabel.implicitHeight + 10)
                radius: 12
                color: Look.dark ? "#e83a1d1c" : "#f8ffeceb"
                border.width: 0.5
                border.color: Look.dark ? "#a0ff453a" : "#80ff3b30"
                z: 14
                Text {
                    id: schedErrLabel
                    objectName: "scheduleErrorLabel"
                    anchors { left: parent.left; leftMargin: 12; right: schedErrClose.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: win.scheduleErrorText
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                    color: Look.dark ? "#ff6961" : "#c92a2a"
                    renderType: Text.NativeRendering
                }
                Text {
                    id: schedErrClose
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: qsTr("×")
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                    color: Look.secondary; renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
                        onClicked: win.scheduleErrorText = ""
                    }
                }
            }

            // Armed Send Later indicator badge above composer (0 px when idle)
            Rectangle {
                visible: win.sendLaterAt > 0 && !win.sendLaterOpen
                anchors { left: composeBar.left; bottom: composeBar.top; bottomMargin: 6 }
                width: armedRow.implicitWidth + 18
                height: 24
                radius: 12
                color: Look.dark ? "#e01a3250" : "#f2e6f2ff"
                border.width: 0.5
                border.color: Look.imessageBlue
                z: 14
                Row {
                    id: armedRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Send Later · %1").arg(win.formatScheduleTime(win.sendLaterAt))
                        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                        color: Look.imessageBlue; renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("×")
                        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                        color: Look.secondary; renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent; anchors.margins: -3; cursorShape: Qt.PointingHandCursor
                            onClicked: win.sendLaterAt = 0
                        }
                    }
                }
            }

            // Soft drop shadow + circular macOS 26 Liquid Glass "+" attachment button
            Rectangle {
                anchors.fill: plusBtn
                anchors.topMargin: 2; anchors.bottomMargin: -2
                radius: 20
                color: Look.dark ? "#38000000" : "#12000000"
                z: 9
            }
            Rectangle {
                id: plusBtn
                anchors { left: parent.left; bottom: parent.bottom; leftMargin: 18; bottomMargin: 16 }
                width: 38; height: 38; radius: 19
                color: plusMouse.containsMouse ? Look.pillFill : Look.glassPillFill
                border.width: 0.5; border.color: Look.pillRim
                clip: true
                z: 10
                Rectangle {
                    anchors.fill: parent; anchors.margins: 0.5; radius: 18.5
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Look.dark ? "#1effffff" : "#80ffffff" }
                        GradientStop { position: 0.14; color: "transparent" }
                        GradientStop { position: 0.86; color: "transparent" }
                        GradientStop { position: 1.0; color: Look.dark ? "#22ffffff" : "#22ffffff" }
                    }
                }
                Glyph { anchors.centerIn: parent; name: "plus"; width: 16; height: 16; color: Look.secondary }
                MouseArea {
                    id: plusMouse
                    anchors.fill: parent; hoverEnabled: true
                    onClicked: {
                        if (win.sendLaterOpen) win.sendLaterOpen = false;
                        else win.openSendLater();
                    }
                }
            }

            // macOS 26/27 Messages inline Math Results pill above composer (0 px when idle)
            Rectangle {
                id: composeMathPill
                readonly property string answer: {
                    const txt = String(composeInput.text || "");
                    if (!/=\s*$/.test(txt)) return "";
                    const solved = MathNotes.evaluateMathNotes(txt, { places: 8, grouped: true });
                    const last = solved.lines.length > 0 ? solved.lines[solved.lines.length - 1] : null;
                    return (last && last.kind === "eval" && last.formatted !== "") ? last.formatted : "";
                }
                function accept() {
                    if (answer === "") return false;
                    const suffix = composeInput.text.endsWith(" ") ? answer : (" " + answer);
                    composeInput.text += suffix;
                    composeInput.cursorPosition = composeInput.text.length;
                    return true;
                }
                visible: answer !== ""
                anchors { right: composeBar.right; bottom: composeBar.top; bottomMargin: 6 }
                width: cmpMathRow.implicitWidth + 18
                height: 24
                radius: 12
                color: Look.dark ? "#e8342b1c" : "#f5fff6e5"
                border.width: 0.5
                border.color: Look.dark ? "#80ff9f0a" : "#80d98200"
                z: 14

                Row {
                    id: cmpMathRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "= " + composeMathPill.answer
                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                        color: Look.dark ? "#ff9f0a" : "#b86b00"
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("⇥ Insert")
                        font.family: Theme.uiFont; font.pixelSize: 10
                        color: Look.secondary
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: composeMathPill.accept()
                }
            }

            // Soft drop shadow beneath floating compose bar pill
            Rectangle {
                anchors.fill: composeBar
                anchors.topMargin: 2
                anchors.bottomMargin: -2
                radius: composeBar.radius + 1
                color: Look.dark ? "#38000000" : "#12000000"
                z: 9
            }

            // Signature macOS 26 floating bottom Liquid Glass pill compose bar
            Rectangle {
                visible: composeInput.activeFocus
                anchors.fill: composeBar
                anchors.margins: -3
                radius: composeBar.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
                z: 11
            }
            Rectangle {
                id: composeBar
                anchors { left: plusBtn.right; right: parent.right; bottom: parent.bottom; leftMargin: 10; rightMargin: 18; bottomMargin: 16 }
                height: 38
                radius: 19
                color: Look.glassPillFill
                border.width: 0.5
                border.color: composeInput.activeFocus ? "transparent" : Look.pillRim
                clip: true
                z: 10

                // Vertical top/bottom Liquid Glass specular meniscus highlight
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.5
                    radius: parent.radius - 0.5
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Look.dark ? "#1effffff" : "#80ffffff" }
                        GradientStop { position: 0.14; color: "transparent" }
                        GradientStop { position: 0.86; color: "transparent" }
                        GradientStop { position: 1.0; color: Look.dark ? "#22ffffff" : "#22ffffff" }
                    }
                }

                TextInput {
                    id: composeInput
                    objectName: "messagesComposeInput"
                    anchors { left: parent.left; leftMargin: 16; right: emojiBtn.left; rightMargin: 6; top: parent.top; bottom: parent.bottom }
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignLeft
                    font.family: Theme.uiFont; font.pixelSize: 14; color: Look.ink; clip: true
                    selectByMouse: true
                    selectionColor: Theme.textHighlight
                    onTextChanged: if (win.sessionReady && !win.syncingDraft && MessagesClient.activeChatGuid !== "") win.saveDraftForChat(MessagesClient.activeChatGuid, text)
                    Typing { id: msgTyping }
                    function transformSel(kind) {
                        const s = selectionStart, e = selectionEnd;
                        if (e <= s) return;
                        const raw = selectedText;
                        const next = kind === "upper" ? raw.toUpperCase()
                            : kind === "lower" ? raw.toLowerCase()
                            : raw.replace(/\b\w/g, c => c.toUpperCase());
                        remove(s, e);
                        insert(s, next);
                        select(s, s + next.length);
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onClicked: msgComposeMenu.open()
                    }
                    Platform.Menu {
                        id: msgComposeMenu
                        onAboutToShow: win.menusOpen += 1
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Platform.MenuItem {
                            readonly property string sel: (composeInput.selectedText || "").trim()
                            visible: sel !== ""
                            text: qsTr("Look Up “%1”").arg((sel.length > 22 ? (sel.slice(0, 22) + "…") : sel).replace(/&/g, "&&"))
                            onTriggered: if (sel !== "") App.openUrl("https://en.wiktionary.org/wiki/" + encodeURIComponent(sel.split(/\s+/)[0]))
                        }
                        Platform.MenuItem {
                            readonly property string sel: (composeInput.selectedText || "").trim()
                            visible: sel !== ""
                            text: qsTr("Search with DuckDuckGo")
                            onTriggered: if (sel !== "") App.openUrl("https://duckduckgo.com/?q=" + encodeURIComponent(sel))
                        }
                        Platform.MenuSeparator { visible: (composeInput.selectedText || "").trim() !== "" }
                        Platform.MenuItem { text: qsTr("Undo"); enabled: composeInput.canUndo; onTriggered: composeInput.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: composeInput.canRedo; onTriggered: composeInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: composeInput.selectedText.length > 0; onTriggered: composeInput.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: composeInput.selectedText.length > 0; onTriggered: composeInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: composeInput.canPaste; onTriggered: composeInput.paste() }
                        Platform.MenuItem { text: qsTr("Select All"); enabled: composeInput.text.length > 0; onTriggered: composeInput.selectAll() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Send Later…"); enabled: MessagesClient.activeChatGuid !== ""; onTriggered: win.openSendLater() }
                        Platform.Menu {
                            title: qsTr("Substitutions")
                            Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
                            Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
                            Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
                        }
                        Platform.Menu {
                            title: qsTr("Transformations")
                            enabled: composeInput.selectedText.length > 0
                            Platform.MenuItem { text: qsTr("Make Upper Case"); onTriggered: composeInput.transformSel("upper") }
                            Platform.MenuItem { text: qsTr("Make Lower Case"); onTriggered: composeInput.transformSel("lower") }
                            Platform.MenuItem { text: qsTr("Capitalize"); onTriggered: composeInput.transformSel("capitalize") }
                        }
                        Platform.Menu {
                            title: qsTr("Speech")
                            Platform.MenuItem {
                                text: qsTr("Start Speaking")
                                enabled: (composeInput.selectedText.trim() || composeInput.text.trim()) !== ""
                                onTriggered: App.speak(composeInput.selectedText.trim() || composeInput.text.trim())
                            }
                            Platform.MenuItem {
                                text: qsTr("Stop Speaking")
                                enabled: App.speaking
                                onTriggered: App.stopSpeaking()
                            }
                        }
                    }
                    Keys.onPressed: event => {
                        if (inputMethodComposing) {
                            event.accepted = false;
                            return;
                        }
                        if (event.key === Qt.Key_Tab && composeMathPill.answer !== "") {
                            if (composeMathPill.accept()) {
                                event.accepted = true;
                                return;
                            }
                        }
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier)) === 0
                            && msgTyping.typed(composeInput, event.text, Prefs.smartQuotes, Prefs.smartDashes, Prefs.textReplacement)) {
                            event.accepted = true;
                        }
                    }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } win.dispatchComposer(); }
                    Text {
                        visible: composeInput.text === ""
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                        horizontalAlignment: Text.AlignLeft
                        text: detailPane.isImessage ? qsTr("iMessage") : qsTr("Text Message · SMS")
                        font.family: Theme.uiFont; font.pixelSize: 14; color: Look.tertiary
                    }
                }

                // Inline emoji picker trigger inside the right of the composer pill
                Item {
                    id: emojiBtn
                    anchors { right: sendBtn.left; rightMargin: 4; verticalCenter: parent.verticalCenter }
                    width: 28; height: 28
                    Rectangle {
                        anchors.fill: parent; radius: 14
                        color: emojiMouse.containsMouse || win.emojiTrayOpen ? Look.pillFill : "transparent"
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: "smile"
                        width: 17; height: 17
                        color: win.emojiTrayOpen ? Look.imessageBlue : Look.secondary
                    }
                    MouseArea {
                        id: emojiMouse
                        anchors.fill: parent; hoverEnabled: true
                        onClicked: win.emojiTrayOpen = !win.emojiTrayOpen
                    }
                }

                // Blue upward send circle
                Rectangle {
                    id: sendBtn
                    anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                    width: 28; height: 28; radius: 14
                    color: composeInput.text.trim() !== ""
                        ? (detailPane.isImessage ? Look.imessageBlue : Look.smsGreen)
                        : Look.pillFill
                    Glyph {
                        anchors.centerIn: parent
                        name: "send"
                        width: 14; height: 14
                        color: composeInput.text.trim() !== "" ? "#ffffff" : Look.tertiary
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: win.dispatchComposer()
                    }
                }
            }
        }

        ConnectSheet { id: connectSheet; visible: false }
        NewChatSheet { id: newChatSheet; visible: false }

        Rectangle {
            id: messagesSaveErrorBanner
            objectName: "messagesSaveErrorBanner"
            visible: win.saveErrorText !== ""
            z: 95
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            width: Math.min(parent.width - 32, msgSaveErrorRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#542222" : "#fdecec"
            border.width: 0.75
            border.color: Look.dark ? "#a84444" : "#d98282"
            Row {
                id: msgSaveErrorRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "messagesSaveErrorLabel"
                    width: Math.min(implicitWidth, Math.max(80, messagesSaveErrorBanner.parent.width - 120))
                    elide: Text.ElideMiddle
                    text: win.saveErrorText
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Look.dark ? "#ffdede" : "#8a1c1c"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    text: qsTr("Dismiss")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#ffb4b4" : "#a82424"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.saveErrorText = ""
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: win.corner
        color: "transparent"
        border.width: win.maximized ? 0 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#28ffffff" : "#18000000")
        z: 999
    }
}
