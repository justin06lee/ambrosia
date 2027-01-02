import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Mail
import "scheduled.mjs" as Scheduled
import "undo.mjs" as Undo

// Native Ambrosia Mail 3-pane window pixel-matched to macOS 26.6.2 Mail (/tmp/air-mail.png).
Window {
    id: win

    property string mailbox: "inbox"
    property string category: "primary"   // "primary" | "transactions" | "updates" | "promotions"
    property bool filterEnabled: false
    property bool unreadOnly: false
    property bool flaggedOnly: false
    property bool attachmentsOnly: false
    property string sortOrder: "newest"   // "newest" | "oldest" | "sender" | "subject"
    property string searchQuery: ""
    property bool searchOpen: false
    property string selectedId: ""
    property bool showAllHeaders: false
    property bool showRawSource: false
    property bool sidebarShown: true
    property int bodyFontOffset: 0
    readonly property var parsedMessageFont: parsePrefFont(Prefs.fixedWidthPlain ? Prefs.fixedFont : Prefs.messageFont, Prefs.fixedWidthPlain ? Theme.monoFont : Theme.uiFont, 14)
    readonly property var parsedListFont: parsePrefFont(Prefs.listFont, Theme.uiFont, 13)
    readonly property int previewLines: Math.max(0, Math.min(5, parseInt(Prefs.listPreview, 10) || 0))
    readonly property bool lightPaperBody: Look.dark && !Prefs.darkMessageBackgrounds
    readonly property int bodyFontSize: Math.max(10, Math.min(28, parsedMessageFont.size + bodyFontOffset))
    function parsePrefFont(spec, fallbackFamily, fallbackSize) {
        const raw = String(spec || "").trim();
        const m = raw.match(/^(.*?)\s+(\d+)$/);
        if (!m) return { family: fallbackFamily, size: fallbackSize };
        const fam = m[1].trim();
        const sz = parseInt(m[2], 10);
        const mapped = (fam === "Inter" || fam === "SF Pro" || fam === "Helvetica" || fam === "Helvetica Neue") ? Theme.uiFont
            : (fam === "JetBrains Mono" || fam === "Menlo" || fam === "SF Mono") ? Theme.monoFont
            : fam;
        return { family: mapped || fallbackFamily, size: Number.isFinite(sz) ? Math.max(10, Math.min(28, sz)) : fallbackSize };
    }
    property int rev: 0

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

    function toggleFilterBar() {
        filterEnabled = !filterEnabled;
        if (!filterEnabled) {
            unreadOnly = false;
            flaggedOnly = false;
            attachmentsOnly = false;
        } else if (!unreadOnly && !flaggedOnly && !attachmentsOnly) {
            unreadOnly = true;
        }
    }

    readonly property var smartMailboxes: {
        try {
            const parsed = JSON.parse(Prefs.smartMailboxesJson || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    function saveSmartMailboxes(list) {
        Prefs.smartMailboxesJson = JSON.stringify(list);
        rev += 1;
    }
    function createSmartMailbox(name, matchMode, rules, includeTrash, includeSent) {
        const id = "smb-" + Date.now() + "-" + Math.floor(Math.random() * 10000);
        const next = smartMailboxes.concat([{
            id: id,
            name: String(name || qsTr("Smart Mailbox")).trim(),
            matchMode: matchMode === "all" ? "all" : "any",
            rules: Array.isArray(rules) ? rules : [],
            includeTrash: Boolean(includeTrash),
            includeSent: Boolean(includeSent)
        }]);
        saveSmartMailboxes(next);
        mailbox = "smart:" + id;
        selectedId = "";
    }
    function updateSmartMailbox(id, name, matchMode, rules, includeTrash, includeSent) {
        const next = smartMailboxes.map(s => s.id === id ? ({
            id: id,
            name: String(name || qsTr("Smart Mailbox")).trim(),
            matchMode: matchMode === "all" ? "all" : "any",
            rules: Array.isArray(rules) ? rules : [],
            includeTrash: Boolean(includeTrash),
            includeSent: Boolean(includeSent)
        }) : s);
        saveSmartMailboxes(next);
    }
    function editSmartMailbox(id) {
        const smb = smartMailboxes.find(s => s.id === id);
        if (smb)
            smartMailboxSheet.openEdit(smb);
    }
    function deleteSmartMailbox(id) {
        saveSmartMailboxes(smartMailboxes.filter(s => s.id !== id));
        if (mailbox === ("smart:" + id)) {
            mailbox = "inbox";
            selectedId = "";
        }
    }
    readonly property var customMailboxes: {
        try {
            const parsed = JSON.parse(Prefs.customMailboxesJson || "[]");
            return Array.isArray(parsed)
                ? parsed.map(m => (m && m.location === "On My Mac") ? Object.assign({}, m, { location: "On My Computer" }) : m)
                : [];
        } catch (e) {
            return [];
        }
    }
    function saveCustomMailboxes(list) {
        Prefs.customMailboxesJson = JSON.stringify(list);
        rev += 1;
    }
    function normalizeLocalMailboxKey(key) {
        return key === "account:On My Mac" ? "account:On My Computer" : key;
    }
    function normalizeLocalLocation(loc) {
        const s = String(loc || "").trim();
        return (!s || s === "On My Mac") ? "On My Computer" : s;
    }
    function createCustomMailbox(location, name) {
        const trimmed = String(name || "").trim();
        if (trimmed === "") return;
        const id = "mb-" + Date.now() + "-" + Math.floor(Math.random() * 10000);
        saveCustomMailboxes(customMailboxes.concat([{ id: id, name: trimmed, location: normalizeLocalLocation(location) }]));
        mailbox = "custom:" + id;
        selectedId = "";
    }
    function deleteCustomMailbox(id) {
        const key = "custom:" + id;
        const msgs = MailStore.filtered(key, "all", "", false);
        for (let i = 0; i < msgs.length; ++i)
            MailStore.moveMessage(msgs[i].id, "trash");
        if (MailStore.filtered(key, "all", "", false).length > 0) {
            reportSaveError(qsTr("Couldn’t move all messages to Trash; custom mailbox was kept."));
            return false;
        }
        saveCustomMailboxes(customMailboxes.filter(m => m.id !== id));
        if (mailbox === key) {
            mailbox = "inbox";
            selectedId = "";
        }
        return true;
    }
    readonly property var extraFavorites: {
        try {
            const parsed = JSON.parse(Prefs.extraFavoritesJson || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    function addFavoriteByName(name) {
        const n = String(name || "").trim();
        if (n === "") return;
        const map = {
            "All Inboxes": { key: "inbox", icon: "inbox", label: qsTr("All Inboxes") },
            "All Sent": { key: "sent", icon: "sent", label: qsTr("All Sent") },
            "All Drafts": { key: "drafts", icon: "drafts", label: qsTr("All Drafts") },
            "Flagged": { key: "flagged", icon: "flag", label: qsTr("Flagged") },
            "Unread": { key: "unread", icon: "inbox", label: qsTr("Unread") },
            "VIP": { key: "vip", icon: "flag", label: qsTr("VIPs") },
            "Today": { key: "inbox", icon: "inbox", label: qsTr("Today") },
            "Trash": { key: "trash", icon: "trash", label: qsTr("Trash") },
            "Archive": { key: "archive", icon: "archive", label: qsTr("Archive") },
            "Junk": { key: "junk", icon: "junk", label: qsTr("Junk") },
        };
        let entry = map[n];
        if (!entry) {
            const cmb = customMailboxes.find(m => m.name === n);
            if (cmb) entry = { key: "custom:" + cmb.id, icon: "folder", label: cmb.name };
            else entry = { key: "account:" + n, icon: "folder", label: MailStore.displayAccountName(n) };
        }
        const builtin = ["inbox", "vip", "drafts", "sent", "flagged", "archive", "junk", "trash"];
        if (builtin.indexOf(entry.key) >= 0 && entry.label !== "Today") {
            selectMailbox(entry.key);
            return;
        }
        if (!extraFavorites.some(f => f.key === entry.key && f.label === entry.label))
            Prefs.extraFavoritesJson = JSON.stringify(extraFavorites.concat([entry]));
        selectMailbox(entry.key);
    }
    function removeExtraFavorite(key) {
        Prefs.extraFavoritesJson = JSON.stringify(extraFavorites.filter(f => f.key !== key));
    }
    function matchesSmartRule(m, r) {
        const val = String(r.value || "").trim().toLowerCase();
        if (val === "") return true;
        const field = String(r.field || "From");
        let hay = "";
        if (field === "From") hay = String(m.from || m.sender || "");
        else if (field === "To") hay = String(m.to || "") + " " + String(m.cc || "");
        else if (field === "Subject") hay = String(m.subject || "");
        else if (field === "Date Received") hay = String(m.dateLabel || m.date || "");
        else hay = [m.from || m.sender || "", m.to || "", m.cc || "", m.subject || "", m.body || ""].join(" ");
        const h = hay.toLowerCase();
        const op = String(r.op || "contains");
        if (op === "does not contain") return h.indexOf(val) < 0;
        if (op === "begins with") return h.startsWith(val);
        if (op === "ends with") return h.endsWith(val);
        if (op === "is equal to") return h.trim() === val;
        return h.indexOf(val) >= 0;
    }
    function matchesSmartMailbox(m, smb) {
        if (!m || !smb) return false;
        const mb = String(m.mailbox || "inbox");
        if (mb === "trash" && !smb.includeTrash) return false;
        if (mb === "sent" && !smb.includeSent) return false;
        const rules = Array.isArray(smb.rules) ? smb.rules : [];
        if (rules.length === 0) return true;
        if (smb.matchMode === "all")
            return rules.every(r => matchesSmartRule(m, r));
        return rules.some(r => matchesSmartRule(m, r));
    }
    function smartMailboxCount(smb) {
        if (!smb) return 0;
        const all = MailStore.messages || [];
        let n = 0;
        for (let i = 0; i < all.length; ++i)
            if (matchesSmartMailbox(all[i], smb)) n += 1;
        return n;
    }

    function localizeFocusMode(mode) {
        const m = String(mode || "");
        switch (m) {
        case "Do Not Disturb": return qsTr("Do Not Disturb");
        case "Work": return qsTr("Work");
        case "Personal": return qsTr("Personal");
        case "Sleep": return qsTr("Sleep");
        case "Reduce Interruptions": return qsTr("Reduce Interruptions");
        default: return m;
        }
    }
    property bool focusFilterOverrideOff: false
    // Focus Filter is OFF by default until the user configures Prefs.focusFilterFocusMode
    // in Mail Settings. Never silently hides messages during Do Not Disturb or unconfigured Focuses.
    readonly property bool focusFilterConfigured: Boolean(App.focusMode && App.focusMode !== "")
        && Boolean(Prefs.focusFilterFocusMode && Prefs.focusFilterFocusMode !== "")
        && App.focusMode === Prefs.focusFilterFocusMode
    readonly property bool focusFilterActive: focusFilterConfigured && !focusFilterOverrideOff
    // Reset any temporary "Turn Off" override whenever Focus changes or ends.
    Connections {
        target: App
        function onFocusModeChanged() {
            win.focusFilterOverrideOff = false;
        }
    }
    property var dismissedUnsubscribeIds: ({})
    readonly property bool showUnsubscribeBanner: {
        const id = currentMsg && currentMsg.id ? String(currentMsg.id) : "";
        const target = currentMsg && currentMsg.listUnsubscribe ? String(currentMsg.listUnsubscribe).trim() : "";
        return id !== "" && target !== "" && !dismissedUnsubscribeIds[id];
    }
    function dismissUnsubscribeFor(id) {
        if (!id) return;
        const copy = Object.assign({}, dismissedUnsubscribeIds);
        copy[String(id)] = true;
        dismissedUnsubscribeIds = copy;
    }
    function unsubscribeCurrent() {
        const id = currentMsg && currentMsg.id ? String(currentMsg.id) : "";
        const target = currentMsg && currentMsg.listUnsubscribe ? String(currentMsg.listUnsubscribe).trim() : "";
        if (!id || !target) return;
        const lower = target.toLowerCase();
        // Opening a compose draft or browser page does not complete unsubscribing;
        // keep the banner visible until the user explicitly chooses Ignore.
        if (lower.startsWith("mailto:")) {
            openMailto(target);
            showToast(qsTr("Unsubscribe draft opened"));
        } else if (lower.startsWith("https://") || lower.startsWith("http://")) {
            if (App.openExternalUrl(target))
                showToast(qsTr("Opened unsubscribe page"));
        }
    }

    readonly property var listed: {
        rev;
        let arr;
        if (mailbox.startsWith("smart:")) {
            const sid = mailbox.slice(6);
            const smb = smartMailboxes.find(s => s.id === sid);
            const q = searchQuery.trim().toLowerCase();
            arr = (MailStore.messages || []).filter(m => {
                if (!matchesSmartMailbox(m, smb)) return false;
                if (filterEnabled && unreadOnly && m.read) return false;
                if (q !== "") {
                    const hay = [m.sender || "", m.from || "", m.subject || "", m.body || ""].join(" ").toLowerCase();
                    if (hay.indexOf(q) < 0) return false;
                }
                return true;
            });
        } else {
            arr = MailStore.filtered(mailbox, category, searchQuery, filterEnabled && unreadOnly).slice();
        }
        if (focusFilterActive && mailbox === "inbox") {
            const scope = String(Prefs.focusFilterScope || "vip");
            if (scope.startsWith("account:")) {
                const wantId = scope.slice(8);
                const accObj = (MailStore.accounts || []).find(a => a && String(a.id || "") === wantId);
                const wantName = accObj ? String(accObj.name || "") : "";
                arr = arr.filter(m => {
                    const mid = String(m.accountId || "");
                    if (mid !== "")
                        return mid === wantId;
                    // Legacy saved messages without accountId fall back to matching account name.
                    const mname = String(m.account || "");
                    return wantName !== "" ? (mname === wantName) : (mname === wantId);
                });
            } else {
                arr = arr.filter(m => Boolean(m.flagged) || MailStore.isVip(m.from || m.sender || ""));
            }
        }
        if (filterEnabled) {
            if (flaggedOnly)
                arr = arr.filter(m => Boolean(m.flagged));
            if (attachmentsOnly)
                arr = arr.filter(m => Boolean(m.hasAttachment) || (Array.isArray(m.attachments) && m.attachments.length > 0));
        }
        if (sortOrder === "oldest")
            arr.sort((a, b) => Number(a.timestamp || 0) - Number(b.timestamp || 0));
        else if (sortOrder === "newest") {
            let sortedDesc = true;
            for (let i = 1; i < arr.length; ++i) {
                if (Number(arr[i - 1].timestamp || 0) < Number(arr[i].timestamp || 0)) {
                    sortedDesc = false;
                    break;
                }
            }
            if (!sortedDesc)
                arr.sort((a, b) => Number(b.timestamp || 0) - Number(a.timestamp || 0));
        }
        else if (sortOrder === "sender")
            arr.sort((a, b) => String(a.sender || "").localeCompare(String(b.sender || "")));
        else if (sortOrder === "subject")
            arr.sort((a, b) => String(a.subject || "").localeCompare(String(b.subject || "")));
        return arr;
    }
    function baseSubject(raw) {
        return String(raw || "").trim().replace(/^(?:(?:re|fwd|fw)\s*:\s*)+/i, "").trim().toLowerCase();
    }
    readonly property var currentMsg: (rev, selectedId !== "" ? MailStore.messageById(selectedId) : ({}))
    readonly property int inboxUnreadCount: (rev, MailStore.countFor("inbox", true))
    property int lastInboxUnreadCount: -1
    onInboxUnreadCountChanged: {
        if (lastInboxUnreadCount >= 0 && inboxUnreadCount > lastInboxUnreadCount)
            App.playNewMailSound(Prefs.newMailSound);
        lastInboxUnreadCount = inboxUnreadCount;
    }
    readonly property int unreadCount: {
        rev;
        if (mailbox.startsWith("smart:")) {
            let n = 0;
            for (let i = 0; i < listed.length; ++i)
                if (!listed[i].read) n += 1;
            return n;
        }
        return MailStore.countFor(mailbox, true);
    }

    function mailboxTitle() {
        const names = {
            inbox: qsTr("Inbox"), vip: qsTr("VIPs"), drafts: qsTr("All Drafts"), sent: qsTr("Sent"),
            flagged: qsTr("Flagged"), archive: qsTr("Archive"), junk: qsTr("Junk"), trash: qsTr("Trash"),
            unread: qsTr("Unread")
        };
        if (mailbox.startsWith("account:")) return MailStore.displayAccountName(mailbox.slice(8));
        if (mailbox.startsWith("smart:")) {
            const sid = mailbox.slice(6);
            const smb = smartMailboxes.find(s => s.id === sid);
            return smb ? smb.name : qsTr("Smart Mailbox");
        }
        if (mailbox.startsWith("custom:")) {
            const cid = mailbox.slice(7);
            const cmb = customMailboxes.find(m => m.id === cid);
            return cmb ? cmb.name : qsTr("Mailbox");
        }
        return names[mailbox] || qsTr("Mail");
    }
    function categoryTitle() {
        const names = { primary: qsTr("Primary"), transactions: qsTr("Transactions"), updates: qsTr("Updates"), promotions: qsTr("Promotions") };
        return names[category] || qsTr("All");
    }
    readonly property bool composing: composeSheet.visible
    property var pendingSend: null
    property int pendingSendRemaining: 0
    Timer {
        id: undoSendTimer
        interval: 1000
        repeat: true
        onTriggered: {
            if (win.pendingSend === null) {
                stop();
                return;
            }
            win.pendingSendRemaining -= 1;
            if (win.pendingSendRemaining <= 0)
                win.flushPendingSend();
        }
    }
    function queueSend(draftId, to, cc, subject, body, bcc, attachments, scheduledId, accountId) {
        if (pendingSend !== null)
            flushPendingSend();
        pendingSend = {
            draftId: draftId || "",
            to: to,
            cc: cc,
            bcc: bcc || "",
            subject: subject,
            body: body,
            attachments: Array.isArray(attachments) ? attachments.slice() : [],
            scheduledId: scheduledId || "",
            accountId: resolveSendAccountId(accountId)
        };
        pendingSendRemaining = Math.max(1, Prefs.undoSendDelay);
        undoSendTimer.restart();
    }
    function undoPendingSend() {
        undoSendTimer.stop();
        const p = pendingSend;
        pendingSend = null;
        pendingSendRemaining = 0;
        if (p)
            composeSheet.openWith(p.to, p.subject, p.body, p.draftId, p.cc, p.bcc || "", p.attachments || [], "", p.scheduledId || "", p.accountId || "");
    }
    property var failedSend: null
    function openDeliveryFallbackFor(payload, reason) {
        failedSend = payload || null;
        deliveryFallbackSheet.open(reason || "");
    }
    function clearScheduledById(schedId) {
        if (!schedId) return;
        Scheduled.dropScheduled(scheduledEmails, schedId, (next) => saveScheduledEmails(next));
    }
    function flushPendingSend() {
        undoSendTimer.stop();
        const p = pendingSend;
        pendingSend = null;
        pendingSendRemaining = 0;
        if (!p) return;
        const acc = p.accountId || Prefs.sendFromAccount;
        const dId = p.draftId || MailStore.saveDraft("", p.to || "", p.cc || "", p.subject || "", p.body || "", p.bcc || "", p.attachments || [], acc);
        p.draftId = dId;
        const err = MailStore.sendMessage(dId, p.to, p.cc, p.subject, p.body, p.bcc || "", p.attachments || [], acc);
        if (err !== "") {
            openDeliveryFallbackFor(p, err);
        } else {
            clearScheduledById(p.scheduledId);
        }
    }
    property bool quitAfterCompose: false
    property var quitHandler: () => Qt.quit()
    function requestQuit() {
        if (pendingSend !== null)
            flushPendingSend();
        if (composing && composeSheet.hasEdits()) {
            quitAfterCompose = true;
            composeSheet.closeConfirmOpen = true;
            return;
        }
        quitHandler();
    }
    onClosing: (close) => {
        if (sessionReady) {
            if (!maximized) {
                kept.winWidth = Math.round(width);
                kept.winHeight = Math.round(height);
            }
            kept.sync();
        }
        if (pendingSend !== null)
            flushPendingSend();
        if (composing && composeSheet.hasEdits()) {
            close.accepted = false;
            quitAfterCompose = true;
            composeSheet.closeConfirmOpen = true;
        }
    }
    property string remindToastText: ""
    readonly property var scheduledEmails: {
        try {
            const parsed = JSON.parse(Prefs.scheduledEmailsJson || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }
    function saveScheduledEmails(list) {
        const raw = String(Prefs.scheduledEmailsJson || "").trim();
        if (raw !== "") {
            try {
                const cur = JSON.parse(raw);
                if (!Array.isArray(cur)) {
                    reportSaveError(qsTr("Couldn’t save scheduled emails: stored schedule is corrupt and was left unchanged."));
                    return false;
                }
            } catch (e) {
                reportSaveError(qsTr("Couldn’t save scheduled emails: stored schedule is corrupt and was left unchanged."));
                return false;
            }
        }
        const serialized = JSON.stringify(list);
        if (!Prefs.persistScheduled(serialized)) {
            reportSaveError(qsTr("Couldn’t save scheduled emails to disk. Check permissions and disk space."));
            return false;
        }
        return true;
    }
    function reconcileSendFromAccount() {
        const pref = String(Prefs.sendFromAccount || "auto").trim();
        if (pref === "" || pref === "auto")
            return;
        const list = MailStore.accounts || [];
        if (!list.some(a => a && String(a.id || "").trim() === pref))
            Prefs.sendFromAccount = "auto";
    }
    property string saveErrorText: ""
    property string dismissedOlderNoticeText: ""
    property string dismissedSkippedLargeText: ""
    readonly property string olderMailNoticeText: {
        const cur = String(MailStore.olderMailNotice || "");
        return (cur === "" || cur === dismissedOlderNoticeText) ? "" : cur;
    }
    readonly property string skippedLargeNoticeText: {
        const cur = String(MailStore.skippedLargeNotice || "");
        return (cur === "" || cur === dismissedSkippedLargeText) ? "" : cur;
    }
    function reportSaveError(msg) {
        saveErrorText = String(msg || qsTr("Couldn’t save mail changes."));
        mailSaveErrorTimer.restart();
    }
    Timer {
        id: mailSaveErrorTimer
        interval: 8000
        onTriggered: win.saveErrorText = ""
    }
    Connections {
        target: MailStore
        function onAccountsChanged() { win.reconcileSendFromAccount(); }
        function onSaveError(message) { win.reportSaveError(message); }
        function onSyncError(message) { win.reportSaveError(message); }
        function onMessageMigrated(oldId, newId) {
            if (!oldId || !newId || oldId === newId)
                return;
            if (win.selectedId === oldId)
                win.selectedId = newId;
            if (composeSheet.visible && composeSheet.draftId === oldId)
                composeSheet.draftId = newId;
            if (win.pendingSend && win.pendingSend.draftId === oldId)
                win.pendingSend.draftId = newId;
            if (win.failedSend && win.failedSend.draftId === oldId)
                win.failedSend.draftId = newId;
            if (win.scheduledEmails.some(it => it && it.draftId === oldId)) {
                win.saveScheduledEmails(win.scheduledEmails.map(it =>
                    (it && it.draftId === oldId) ? Object.assign({}, it, { draftId: newId }) : it));
            }
            const rekeyStack = (arr) => (arr || []).map(e => (e && e.id === oldId) ? Object.assign({}, e, { id: newId }) : e);
            if ((win.undoState.undo || []).some(e => e && e.id === oldId) || (win.undoState.redo || []).some(e => e && e.id === oldId)) {
                win.undoState = {
                    undo: rekeyStack(win.undoState.undo),
                    redo: rekeyStack(win.undoState.redo),
                    limit: win.undoState.limit,
                };
            }
        }
    }
    function resolveSendAccountId(explicitAccountId) {
        reconcileSendFromAccount();
        const list = MailStore.accounts || [];
        const raw = String(explicitAccountId || "").trim();
        if (raw !== "" && raw !== "auto")
            return raw;
        const pref = String(Prefs.sendFromAccount || "auto").trim();
        if (pref !== "" && pref !== "auto")
            return pref;
        return (list.length > 0 && list[0] && list[0].id) ? String(list[0].id) : "";
    }
    function localeTime(d) {
        const loc = Qt.locale();
        const isKo = /^ko(?:$|[_-])/i.test(String(loc.name || ""));
        return loc.toString(d, App.hour24 ? "HH:mm" : (isKo ? "AP h:mm" : "h:mm\u202FAP"));
    }
    function localeMonthDayTime(d) {
        const loc = Qt.locale();
        const name = String(loc.name || "");
        const tm = localeTime(d);
        if (/^ko(?:$|[_-])/i.test(name))
            return loc.toString(d, "M월 d일") + " " + tm;
        if (/^ar(?:$|[_-])/i.test(name))
            return loc.toString(d, "d MMM") + "، " + tm;
        return qsTr("%1 at %2").arg(loc.toString(d, "MMM d")).arg(tm);
    }
    function sendItemWithStoredAccount(it) {
        const acc = String((it && it.accountId) || "").trim();
        if (acc !== "" && acc !== "auto") {
            const list = MailStore.accounts || [];
            if (!list.some(a => a && String(a.id || "") === acc)) {
                MailStore.saveDraft(it.draftId || "", it.to || "", it.cc || "", it.subject || "", it.body || "", it.bcc || "", it.attachments || [], acc);
                return qsTr("The account used to schedule this message is no longer configured. Message kept in Drafts.");
            }
        }
        return MailStore.sendMessage(it.draftId, it.to, it.cc, it.subject, it.body, it.bcc || "", it.attachments || [], acc || Prefs.sendFromAccount);
    }
    function scheduleEmail(draftId, to, cc, subject, body, sendAtMs, bcc, attachments, scheduledId, accountId) {
        if (!Number.isFinite(sendAtMs) || sendAtMs <= Date.now()) {
            remindToastText = qsTr("Choose a future date and time.");
            remindToastTimer.restart();
            return false;
        }
        const atts = Array.isArray(attachments) ? attachments.slice() : [];
        const lockedAcc = resolveSendAccountId(accountId);
        const ensuredDraft = draftId || MailStore.saveDraft("", to || "", cc || "", subject || "", body || "", bcc || "", atts, lockedAcc);
        const entry = {
            id: (scheduledId && String(scheduledId).trim() !== "")
                ? String(scheduledId)
                : ("mail-sched-" + Date.now() + "-" + Math.floor(Math.random() * 10000)),
            draftId: ensuredDraft,
            accountId: lockedAcc,
            to: to || "",
            cc: cc || "",
            bcc: bcc || "",
            subject: subject || "",
            body: body || "",
            attachments: atts,
            sendAt: sendAtMs
        };
        Scheduled.upsertScheduled(scheduledEmails, entry, (next) => saveScheduledEmails(next));
        const d = new Date(sendAtMs);
        remindToastText = qsTr("Scheduled for %1").arg(localeMonthDayTime(d));
        remindToastTimer.restart();
        return true;
    }
    property var diskBlockedScheduled: ({})
    function clearDiskBlockedScheduled(id) {
        if (!id || !diskBlockedScheduled || !diskBlockedScheduled[id])
            return;
        const next = Object.assign({}, diskBlockedScheduled);
        delete next[id];
        diskBlockedScheduled = next;
    }
    function localizeScheduledErr(err) {
        if (err === "Couldn’t save scheduled send state to disk — message was not sent.")
            return qsTr("Couldn’t save scheduled send state to disk — message was not sent.");
        if (err === "Previous send was interrupted — check Sent before retrying.")
            return qsTr("Previous send was interrupted — check Sent before retrying.");
        if (err === "Send failed")
            return qsTr("Send failed");
        return err;
    }
    function localizeScheduledToast(res) {
        if (!res) return "";
        const err = localizeScheduledErr(res.firstErr || "");
        if (res.failed > 0) {
            if (res.sent > 0)
                return qsTr("%1 scheduled sent; %2 failed: %3").arg(res.sent).arg(res.failed).arg(err);
            return res.failed === 1
                ? qsTr("Scheduled message failed: %1").arg(err)
                : qsTr("%1 scheduled messages failed: %2").arg(res.failed).arg(err);
        }
        if (res.sent > 0)
            return res.sent === 1 ? qsTr("Scheduled message sent") : qsTr("%1 scheduled messages sent").arg(res.sent);
        return "";
    }
    function sendScheduledEmailNow(id) {
        clearDiskBlockedScheduled(id);
        const res = Scheduled.sendScheduledNow(
            scheduledEmails,
            id,
            Date.now(),
            (it) => win.sendItemWithStoredAccount(it),
            (next) => saveScheduledEmails(next),
            (it) => MailStore.saveDraft(it.draftId || "", it.to || "", it.cc || "", it.subject || "", it.body || "", it.bcc || "", it.attachments || [], it.accountId || "")
        );
        if (!res.found) return;
        if (!res.ok) {
            const it = res.item;
            composeSheet.openWith(it.to, it.subject, it.body, it.draftId, it.cc, it.bcc || "", it.attachments || [], "", it.id, it.accountId || "");
            composeSheet.errorText = localizeScheduledErr(res.err);
        } else {
            remindToastText = qsTr("Scheduled message sent");
            remindToastTimer.restart();
        }
    }
    function cancelScheduledEmail(id) {
        clearDiskBlockedScheduled(id);
        saveScheduledEmails(scheduledEmails.filter(x => x.id !== id));
        remindToastText = qsTr("Scheduled send canceled");
        remindToastTimer.restart();
    }
    function updateScheduledEmail(scheduledId, draftId, to, cc, subject, body, bcc, attachments, accountId) {
        if (!scheduledId) return;
        clearDiskBlockedScheduled(scheduledId);
        Scheduled.updateScheduledContent(
            scheduledEmails,
            scheduledId,
            {
                draftId: draftId,
                accountId: accountId || "",
                to: to,
                cc: cc,
                bcc: bcc || "",
                subject: subject,
                body: body,
                attachments: Array.isArray(attachments) ? attachments.slice() : []
            },
            (next) => saveScheduledEmails(next)
        );
    }
    Timer {
        id: scheduledSendTimer
        objectName: "mailScheduledSendTimer"
        interval: 1000
        repeat: true
        running: win.scheduledEmails.some(x => x && !x.failed && !x.attempted && !(win.diskBlockedScheduled && win.diskBlockedScheduled[x.id]))
        onTriggered: {
            const res = Scheduled.processDueScheduled(
                win.scheduledEmails,
                Date.now(),
                (it) => win.sendItemWithStoredAccount(it),
                (next) => win.saveScheduledEmails(next),
                (it) => MailStore.saveDraft(it.draftId || "", it.to || "", it.cc || "", it.subject || "", it.body || "", it.bcc || "", it.attachments || [], it.accountId || ""),
                win.diskBlockedScheduled
            );
            if (res.diskBlockedIds && res.diskBlockedIds.length > 0) {
                const blocked = Object.assign({}, win.diskBlockedScheduled || {});
                for (let i = 0; i < res.diskBlockedIds.length; i++)
                    blocked[res.diskBlockedIds[i]] = true;
                win.diskBlockedScheduled = blocked;
            }
            if (res.failed > 0) {
                const payload = Object.assign({}, res.firstFail, { scheduledId: res.firstFail.id });
                win.openDeliveryFallbackFor(payload, win.localizeScheduledErr(res.firstErr));
                win.remindToastText = win.localizeScheduledToast(res);
                remindToastTimer.restart();
            } else if (res.sent > 0) {
                win.remindToastText = win.localizeScheduledToast(res);
                remindToastTimer.restart();
            }
        }
    }
    Timer {
        id: remindToastTimer
        interval: 3500
        onTriggered: win.remindToastText = ""
    }
    property bool remindMeLaterOpen: false
    function openRemindMeLater() {
        if (selectedId === "") return;
        const now = new Date();
        const def = new Date(now.getTime() + 60 * 60000);
        remindMeLaterSheet.todayYear = now.getFullYear();
        remindMeLaterSheet.todayMonth = now.getMonth() + 1;
        remindMeLaterSheet.todayDay = now.getDate();
        remindMeLaterSheet.year = def.getFullYear();
        remindMeLaterSheet.month = def.getMonth() + 1;
        remindMeLaterSheet.selectedDay = def.getDate();
        const h24 = def.getHours();
        remindMeLaterSheet.isPM = h24 >= 12;
        const h12 = h24 % 12;
        remindMeLaterSheet.hour12 = h12 === 0 ? 12 : h12;
        remindMeLaterSheet.minute = def.getMinutes();
        remindMeLaterOpen = true;
        remindMeLaterSheet.forceActiveFocus();
    }
    function remindSelectedAt(year, month, day, hour12, minute, isPM) {
        if (selectedId === "") {
            remindMeLaterOpen = false;
            return false;
        }
        const m = currentMsg;
        const h24 = (hour12 % 12) + (isPM ? 12 : 0);
        const d = new Date(year, month - 1, day, h24, minute, 0, 0);
        if (!Number.isFinite(d.getTime()) || d.getTime() <= Date.now()) {
            remindMeLaterSheet.validationError = qsTr("Choose a future date and time.");
            remindToastText = qsTr("Choose a future date and time.");
            remindToastTimer.restart();
            return false;
        }
        remindMeLaterOpen = false;
        const pad = (n) => (n < 10 ? "0" : "") + n;
        const dueIso = "" + d.getFullYear() + pad(d.getMonth() + 1) + pad(d.getDate())
            + "T" + pad(d.getHours()) + pad(d.getMinutes()) + "00";
        const label = localeMonthDayTime(d);
        if (App.scheduleReminder(String(m.subject || "(No Subject)"), String(m.sender || ""), dueIso)) {
            remindToastText = qsTr("Reminder set: %1").arg(label);
            remindToastTimer.restart();
            return true;
        }
        remindToastText = qsTr("Couldn’t save reminder.");
        remindToastTimer.restart();
        return false;
    }
    function remindSelected(preset) {
        if (selectedId === "") return;
        const m = currentMsg;
        const d = new Date();
        let label = "";
        if (preset === "1h") {
            d.setHours(d.getHours() + 1, d.getMinutes(), 0, 0);
            label = qsTr("in 1 hour (%1)").arg(localeTime(d));
        } else if (preset === "tonight") {
            if (d.getHours() >= 21) d.setDate(d.getDate() + 1);
            d.setHours(21, 0, 0, 0);
            label = qsTr("Tonight at %1").arg(localeTime(d));
        } else if (preset === "tomorrow") {
            d.setDate(d.getDate() + 1);
            d.setHours(8, 0, 0, 0);
            label = qsTr("Tomorrow at %1").arg(localeTime(d));
        } else {
            const daysUntilMon = ((8 - d.getDay()) % 7) || 7;
            d.setDate(d.getDate() + daysUntilMon);
            d.setHours(8, 0, 0, 0);
            label = qsTr("Next Monday at %1").arg(localeTime(d));
        }
        const pad = (n) => (n < 10 ? "0" : "") + n;
        const dueIso = "" + d.getFullYear() + pad(d.getMonth() + 1) + pad(d.getDate())
            + "T" + pad(d.getHours()) + pad(d.getMinutes()) + "00";
        if (App.scheduleReminder(String(m.subject || "(No Subject)"), String(m.sender || ""), dueIso)) {
            remindToastText = qsTr("Reminder set: %1").arg(label);
            remindToastTimer.restart();
        } else {
            remindToastText = qsTr("Couldn’t save reminder.");
            remindToastTimer.restart();
        }
    }
    function extractEmailAddresses(raw) {
        const s = String(raw || "");
        if (!s.trim()) return [];
        const out = [];
        const parts = s.split(/[,;]+/);
        for (let i = 0; i < parts.length; ++i) {
            const p = parts[i].trim();
            if (!p) continue;
            const angle = p.match(/<\s*([^<>\s,;]+@[^<>\s,;]+)\s*>/);
            if (angle) {
                out.push(angle[1].toLowerCase());
            } else {
                const bare = p.match(/^([^\s<>,;]+@[^\s<>,;]+)$/);
                if (bare) out.push(bare[1].toLowerCase());
            }
        }
        return out;
    }
    function accountIdForMessage(m) {
        if (!m) return "";
        const list = MailStore.accounts || [];
        const rawId = String(m.accountId || "").trim();
        if (rawId !== "" && list.some(a => a && String(a.id || "") === rawId))
            return rawId;
        const rawName = String(m.account || "").trim().toLowerCase();
        if (rawName !== "") {
            const byName = list.find(a => a && String(a.name || "").trim().toLowerCase() === rawName);
            if (byName && byName.id) return String(byName.id);
        }
        const toAddrs = extractEmailAddresses(m.to);
        if (toAddrs.length > 0) {
            const byTo = list.find(a => {
                const em = a && a.email ? String(a.email).trim().toLowerCase() : "";
                return em !== "" && toAddrs.indexOf(em) >= 0;
            });
            if (byTo && byTo.id) return String(byTo.id);
        }
        return "";
    }
    function selfAccountEmail(explicitAccountId) {
        const list = MailStore.accounts || [];
        if (list.length === 0) return "";
        const rawWant = String(explicitAccountId || Prefs.sendFromAccount || "auto").trim();
        const wantLower = rawWant.toLowerCase();
        if (wantLower !== "" && wantLower !== "auto") {
            const hit = list.find(a => a && (String(a.id || "").trim() === rawWant
                || String(a.email || "").trim().toLowerCase() === wantLower
                || String(a.name || "").trim().toLowerCase() === wantLower));
            if (hit && hit.email) return String(hit.email).trim();
        }
        return String(list[0].email || "").trim();
    }
    function openCompose(toAddr, subj, bodyText, dId, ccAddr, bccAddr, attPaths, forceFormat, explicitAccId) {
        const effectiveAccId = (explicitAccId && String(explicitAccId).trim() !== "")
            ? String(explicitAccId).trim()
            : resolveSendAccountId("");
        let cc = ccAddr || "";
        let bcc = bccAddr || "";
        if (Prefs.autoCopySelf) {
            const me = selfAccountEmail(effectiveAccId);
            if (me !== "") {
                if (Prefs.autoCopyKind === "bcc") {
                    const existingBcc = bcc.split(/[,;]+/).map(s => s.trim().toLowerCase()).filter(Boolean);
                    if (!existingBcc.includes(me.toLowerCase()))
                        bcc = bcc ? (bcc + ", " + me) : me;
                } else {
                    const existing = cc.split(/[,;]+/).map(s => s.trim().toLowerCase()).filter(Boolean);
                    if (!existing.includes(me.toLowerCase()))
                        cc = cc ? (cc + ", " + me) : me;
                }
            }
        }
        composeSheet.openWith(toAddr, subj, bodyText, dId, cc, bcc, attPaths || [], forceFormat || "", "", effectiveAccId);
    }
    function openMailto(uri, attPaths) {
        const parsed = App.parseMailto(uri || "");
        openCompose(parsed.to ?? "", parsed.subject ?? "", parsed.body ?? "", "", parsed.cc ?? "", parsed.bcc ?? "", attPaths || []);
    }
    function quoteColorHex(name) {
        const key = String(name || "").trim().toLowerCase();
        if (/^#(?:[0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/.test(key)) return key;
        const map = {
            blue: Look.dark ? "#5ac8fa" : "#0066cc",
            green: Look.dark ? "#30d158" : "#1f8a36",
            red: Look.dark ? "#ff6961" : "#cc2920",
            orange: Look.dark ? "#ff9f0a" : "#c76800",
            purple: Look.dark ? "#bf5af2" : "#7d3ac1",
            magenta: Look.dark ? "#ff375f" : "#b81d6a",
            brown: Look.dark ? "#c89b6e" : "#7c5128",
            gray: Look.dark ? "#98989d" : "#6e6e73",
        };
        return Object.prototype.hasOwnProperty.call(map, key) ? map[key] : map.blue;
    }
    function formatQuotedHtml(raw) {
        const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        const lines = String(raw || "").split(/\r?\n/);
        const colors = [quoteColorHex(Prefs.quoteColor1), quoteColorHex(Prefs.quoteColor2), quoteColorHex(Prefs.quoteColor3)];
        const out = [];
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];
            const m = line.match(/^((?:>\s*)+)(.*)$/);
            if (m) {
                const depth = Math.min(3, (m[1].match(/>/g) || []).length);
                const col = colors[Math.max(0, depth - 1)];
                const pad = depth * 10;
                out.push(`<div style="color:${col}; margin-left:${pad}px;">${esc(m[2] || " ")}</div>`);
            } else {
                out.push(`<div>${esc(line || " ")}</div>`);
            }
        }
        return out.join("");
    }
    readonly property int checkIntervalMs: {
        const v = String(Prefs.checkInterval || "auto").toLowerCase();
        if (v === "manual" || v === "off" || v === "0") return 0;
        if (v === "auto") return 300000;
        const mins = parseInt(v, 10);
        return (!isNaN(mins) && mins > 0) ? (mins * 60000) : 300000;
    }
    Timer {
        interval: Math.max(60000, win.checkIntervalMs)
        repeat: true
        running: win.checkIntervalMs > 0 && MailStore.accounts.length > 0
        onTriggered: MailStore.syncAll()
    }
    function openAddAccount() { accountSheet.visible = true; }
    function openNewMailbox() {
        const locs = ["On My Computer"];
        for (const a of (MailStore.accounts || [])) {
            const n = String(a.name || "").trim();
            if (n !== "" && locs.indexOf(n) < 0) locs.push(n);
        }
        newMailboxSheet.locations = locs;
        newMailboxSheet.location = locs[0];
        newMailboxSheet.open();
    }
    function openNewSmartMailbox() { smartMailboxSheet.open(); }
    function openNewFavorite() { newFavoriteSheet.open(); }
    function openDeliveryFallback(reason) { deliveryFallbackSheet.open(reason); }
    function openOutOfOffice() { outOfOfficeSheet.open(); }
    function formatQuotaBytes(bytes) {
        const b = Math.max(0, Number(bytes) || 0);
        if (b < 1024) return Math.round(b) + " B";
        if (b < 1024 * 1024) return (b / 1024).toFixed(1) + " KB";
        if (b < 1024 * 1024 * 1024) return (b / (1024 * 1024)).toFixed(1) + " MB";
        return (b / (1024 * 1024 * 1024)).toFixed(2) + " GB";
    }
    function openMailboxQuickly() {
        openMailboxOverlay.selectedIndex = 0;
        openMailboxBar.queryText = "";
        openMailboxOverlay.visible = true;
        Qt.callLater(() => openMailboxBar.focusInput());
    }
    function quickMailboxMatches(query) {
        const all = [
            { id: "inbox", name: qsTr("Inbox") },
            { id: "vip", name: qsTr("VIP") },
            { id: "flagged", name: qsTr("Flagged") },
            { id: "sent", name: qsTr("Sent") },
            { id: "drafts", name: qsTr("Drafts") },
            { id: "archive", name: qsTr("Archive") },
            { id: "junk", name: qsTr("Junk") },
            { id: "trash", name: qsTr("Trash") },
            { id: "all", name: qsTr("All Mail") },
        ];
        for (let i = 0; i < customMailboxes.length; ++i)
            all.push({ id: "custom:" + customMailboxes[i].id, name: String(customMailboxes[i].name || "") });
        for (let j = 0; j < smartMailboxes.length; ++j)
            all.push({ id: "smart:" + smartMailboxes[j].id, name: String(smartMailboxes[j].name || "") });
        const q = String(query || "").trim().toLowerCase();
        if (q === "") return all;
        return all.filter(item => item.name.toLowerCase().indexOf(q) >= 0);
    }
    Shortcut {
        sequences: ["Alt+Ctrl+J", "Meta+Alt+J"]
        onActivated: win.openMailboxQuickly()
    }
    function openQuotaLimits() {
        const msgs = MailStore.messages || [];
        const stdOrder = [
            { id: "inbox", name: qsTr("Inbox") },
            { id: "sent", name: qsTr("Sent") },
            { id: "drafts", name: qsTr("Drafts") },
            { id: "archive", name: qsTr("Archive") },
            { id: "junk", name: qsTr("Junk") },
            { id: "trash", name: qsTr("Trash") },
        ];
        const buckets = Object.create(null);
        for (const s of stdOrder)
            buckets[s.id] = { id: s.id, name: s.name, count: 0, bytes: 0 };
        let totalBytes = 0;
        for (const m of msgs) {
            const key = String(m.mailbox || "inbox").toLowerCase();
            if (!buckets[key])
                buckets[key] = { id: key, name: String(m.mailbox || key), count: 0, bytes: 0 };
            const sz = 256
                + String(m.subject || "").length
                + String(m.from || "").length
                + String(m.to || "").length
                + String(m.cc || "").length
                + String(m.body || "").length * 2;
            buckets[key].count += 1;
            buckets[key].bytes += sz;
            totalBytes += sz;
        }
        const rows = [];
        for (const s of stdOrder) {
            const b = buckets[s.id];
            rows.push({ id: b.id, name: b.name, count: b.count, size: formatQuotaBytes(b.bytes) });
        }
        for (const k of Object.keys(buckets)) {
            if (stdOrder.some(s => s.id === k)) continue;
            const b = buckets[k];
            rows.push({ id: b.id, name: b.name, count: b.count, size: formatQuotaBytes(b.bytes) });
        }
        const qOpts = ["Overall"];
        for (const a of (MailStore.accounts || [])) {
            const n = String(a.name || a.email || "").trim();
            if (n !== "" && qOpts.indexOf(n) < 0) qOpts.push(n);
        }
        imapQuotaSheet.quotaOptions = qOpts;
        imapQuotaSheet.selectedQuota = "Overall";
        const usedLabel = msgs.length === 1
            ? qsTr("%1 (1 message)").arg(formatQuotaBytes(totalBytes))
            : qsTr("%1 (%2 messages)").arg(formatQuotaBytes(totalBytes)).arg(msgs.length);
        imapQuotaSheet.open(rows, usedLabel, qsTr("Local Mail Store"));
    }
    function openDynamicError(title, detail, secText, priText, onSec, onPri) { dynamicErrorSheet.open(title, detail, secText, priText, onSec, onPri); }
    function openTrackingProtection() { trackingProtectionSheet.open(); }
    function openConnectionDoctor() { connectionDoctorSheet.open(); }
    function openPreviousRecipients() { previousRecipientsSheet.open(); }
    function printSelected() {
        if (!currentMsg || !currentMsg.id) return;
        const snapshot = Object.assign({}, currentMsg);
        Printing.show({
            title: snapshot.subject || qsTr("Mail Message"),
            make: (file, size) => App.makePrintPdf(snapshot, file, size)
        }, win);
    }
    property var pendingSaveMsg: null
    function plainTextFor(m) {
        if (!m || !m.id) return "";
        const lines = [
            qsTr("Subject:") + " " + (m.subject || qsTr("(No Subject)")),
            qsTr("From:") + " " + (m.sender && m.from && m.sender !== m.from ? (m.sender + " <" + m.from + ">") : (m.from || m.sender || "")),
        ];
        if (m.to) lines.push(qsTr("To:") + " " + m.to);
        if (m.cc) lines.push(qsTr("Cc:") + " " + m.cc);
        if (m.dateLabel) lines.push(qsTr("Date:") + " " + m.dateLabel);
        lines.push("");
        lines.push(m.body || "");
        return lines.join("\n") + "\n";
    }
    function saveSelectedAs() {
        if (!currentMsg || !currentMsg.id) return;
        pendingSaveMsg = Object.assign({}, currentMsg);
        const safe = String(pendingSaveMsg.subject || "Message").replace(/[\/\\:]/g, "-").slice(0, 80);
        saveDialog.currentFile = StandardPaths.writableLocation(StandardPaths.DocumentsLocation) + "/" + safe + ".eml";
        saveDialog.open();
    }
    function importMailboxes() {
        App.chooseImportMail(win);
    }
    function importMailPaths(paths) {
        let lastId = "";
        let importedCount = 0;
        let firstErr = "";
        const target = (mailbox === "inbox" || mailbox === "sent" || mailbox === "drafts" || mailbox === "archive" || mailbox === "junk") ? mailbox : "inbox";
        for (let i = 0; i < paths.length; i++) {
            const p = String(paths[i] || "");
            if (p.toLowerCase().endsWith(".mbox")) {
                const n = MailStore.importMboxFile(p, target);
                importedCount += n;
                if (n === 0 && firstErr === "")
                    firstErr = String(MailStore.lastImportError || qsTr("No valid Mail messages were found."));
            } else {
                const id = MailStore.importEmlFile(p, target);
                if (id !== "") {
                    lastId = id;
                    importedCount += 1;
                } else if (firstErr === "") {
                    firstErr = String(MailStore.lastImportError || qsTr("The message could not be imported."));
                }
            }
        }
        if (importedCount > 0 && mailbox !== target && mailbox !== "all")
            mailbox = target;
        rev += 1;
        if (lastId !== "")
            selectedId = lastId;
        if (firstErr !== "") {
            win.remindToastText = firstErr;
            remindToastTimer.restart();
        }
    }
    function exportCurrentMailbox() {
        const content = MailStore.exportMailboxMbox(mailbox);
        const label = mailbox.charAt(0).toUpperCase() + mailbox.slice(1);
        App.chooseExportMailbox(win, label, content);
    }
    function openAddLink() { if (composeSheet.visible) composeSheet.openAddLink(); }
    function selectMailbox(key) { mailbox = key; selectedId = ""; }
    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function speechText() {
        const f = activeTextField();
        if (f && String(f.selectedText || "").trim() !== "")
            return String(f.selectedText).trim();
        if (!currentMsg || !currentMsg.id) return "";
        const subj = String(currentMsg.subject || "").trim();
        const body = String(currentMsg.body || "").trim();
        return [subj, body].filter(s => s !== "").join(". ");
    }
    function focusSearch() {
        searchOpen = true;
        Qt.callLater(() => { searchInput.forceActiveFocus(); searchInput.selectAll(); });
    }
    function zoomBody(delta) {
        if (delta === 0) bodyFontOffset = 0;
        else bodyFontOffset = Math.max(-4, Math.min(14, bodyFontOffset + delta));
    }
    function rawSourceFor(m) {
        if (!m || !m.id) return "";
        const lines = [
            "From: " + (m.from || m.sender || ""),
            "To: " + (m.to || ""),
        ];
        if (m.cc) lines.push("Cc: " + m.cc);
        lines.push("Subject: " + (m.subject || ""));
        lines.push("Date: " + (m.dateLabel || ""));
        lines.push("Message-ID: <" + m.id + "@ambrosia.local>");
        lines.push("X-Ambrosia-Mailbox: " + (m.mailbox || "inbox"));
        if (m.category) lines.push("X-Ambrosia-Category: " + m.category);
        lines.push("MIME-Version: 1.0");
        lines.push("Content-Type: text/plain; charset=UTF-8");
        lines.push("");
        lines.push(m.body || "");
        return lines.join("\n");
    }
    function selectMessage(id) {
        selectedId = id;
        if (id === "") return;
        const mode = String(Prefs.markAsRead || "default").toLowerCase();
        if (mode === "never" || mode === "manual") return;
        MailStore.markRead(id, true);
        if (mode === "all") {
            const picked = MailStore.messageById(id);
            const threadKey = picked && picked.subject ? baseSubject(picked.subject) : "";
            if (threadKey !== "") {
                const all = MailStore.messages || [];
                for (let i = 0; i < all.length; ++i) {
                    if (!all[i].read && baseSubject(all[i].subject) === threadKey
                            && (Prefs.includeRelated || all[i].mailbox === picked.mailbox))
                        MailStore.markRead(all[i].id, true);
                }
            }
        }
    }
    function replySelected(all) {
        if (!currentMsg.id) return;
        const replyAccId = accountIdForMessage(currentMsg);
        const subj = currentMsg.subject.startsWith("Re:") ? currentMsg.subject : ("Re: " + currentMsg.subject);
        const primaryTo = currentMsg.from || currentMsg.sender;
        let cc = "";
        if (all) {
            const selfEmail = selfAccountEmail(replyAccId).toLowerCase() || "me@ambrosia.local";
            const extras = [currentMsg.to || "", currentMsg.cc || ""].join(",")
                .split(/[,;]+/)
                .map(s => s.trim())
                .filter(s => s !== "" && s.toLowerCase() !== selfEmail && s.toLowerCase() !== String(primaryTo).toLowerCase());
            cc = Array.from(new Set(extras)).join(", ");
        }
        let replyBody = "";
        if (Prefs.quoteOriginal) {
            const selText = (Prefs.quoteScope === "selected" && bodyEdit && bodyEdit.selectedText)
                ? String(bodyEdit.selectedText).trim()
                : "";
            const raw = selText !== "" ? selText : String(currentMsg.body || "");
            const quoted = Prefs.increaseQuoteLevel
                ? raw.split(/\r?\n/).map(l => "> " + l).join("\n")
                : raw;
            replyBody = "\n\nOn " + currentMsg.dateLabel + ", " + currentMsg.sender + " wrote:\n" + quoted;
        }
        const origFmt = Prefs.sameFormatAsOriginal
            ? ((currentMsg.htmlBody && String(currentMsg.htmlBody).trim() !== "") ? "rich" : "plain")
            : "";
        openCompose(primaryTo, subj, replyBody, "", cc, "", [], origFmt, replyAccId);
    }
    function forwardSelected() {
        if (!currentMsg.id) return;
        const fwdAccId = accountIdForMessage(currentMsg);
        const subj = currentMsg.subject.startsWith("Fwd:") ? currentMsg.subject : ("Fwd: " + currentMsg.subject);
        const origFmt = Prefs.sameFormatAsOriginal
            ? ((currentMsg.htmlBody && String(currentMsg.htmlBody).trim() !== "") ? "rich" : "plain")
            : "";
        openCompose("", subj, "\n\n---------- Forwarded message ----------\nFrom: " + currentMsg.sender + "\nSubject: " + currentMsg.subject + "\n\n" + currentMsg.body, "", "", "", currentMsg.attachments || [], origFmt, fwdAccId);
    }
    function redirectSelected() {
        if (!currentMsg.id) return;
        openCompose("", currentMsg.subject || "", currentMsg.body || "", "", "", "", currentMsg.attachments || [], "", accountIdForMessage(currentMsg));
    }
    function sendAgainSelected() {
        if (!currentMsg.id) return;
        const primaryTo = currentMsg.to || currentMsg.recipient || "";
        openCompose(primaryTo, currentMsg.subject || "", currentMsg.body || "", "", currentMsg.cc || "", currentMsg.bcc || "", currentMsg.attachments || [], "", accountIdForMessage(currentMsg));
    }
    function formatAttachmentSize(bytes) {
        const n = Number(bytes);
        if (!Number.isFinite(n) || n <= 0) return "";
        if (n >= 1000000) return (n / 1000000).toFixed(1) + " MB";
        if (n >= 1000) return Math.round(n / 1000) + " KB";
        return n + " B";
    }
    // Undo/Redo stack for message actions (Delete/Trash, Archive, Junk, Move, Read, Flag).
    // Permanent deletion from Trash is not reversible and is never pushed onto undoState.
    property var undoState: Undo.createState(50)
    readonly property bool canUndoAction: Undo.canUndo(undoState)
    readonly property bool canRedoAction: Undo.canRedo(undoState)
    readonly property string undoActionLabel: Undo.undoLabel(undoState)
    readonly property string redoActionLabel: Undo.redoLabel(undoState)

    function pushUndo(entry) {
        undoState = Undo.push(undoState, entry);
    }
    function applyUndoEntry(entry, direction) {
        const reverse = direction === "undo";
        if (!entry || !entry.id) return "gone";
        const msg = MailStore.messageById(entry.id);
        if (!msg || !msg.id) return "gone";
        if (entry.kind === "move") {
            const target = reverse ? entry.from : entry.to;
            MailStore.moveMessage(entry.id, target);
            const after = MailStore.messageById(entry.id);
            if (!after || String(after.mailbox || "") !== target)
                return "refused";
            if (mailbox === target)
                selectMessage(entry.id);
            else if (selectedId === entry.id)
                selectedId = nextAfterRemoving(entry.id);
            return "ok";
        }
        if (entry.kind === "read") {
            const target = reverse ? Boolean(entry.from) : Boolean(entry.to);
            MailStore.markRead(entry.id, target);
            const after = MailStore.messageById(entry.id);
            return (after && Boolean(after.read) === target) ? "ok" : "refused";
        }
        if (entry.kind === "flag") {
            const target = reverse ? Boolean(entry.from) : Boolean(entry.to);
            if (Boolean(msg.flagged) !== target)
                MailStore.toggleFlag(entry.id);
            const after = MailStore.messageById(entry.id);
            return (after && Boolean(after.flagged) === target) ? "ok" : "refused";
        }
        return "gone";
    }
    function undoAction() {
        const res = Undo.undo(undoState, applyUndoEntry);
        undoState = res.state;
        return res.applied;
    }
    function redoAction() {
        const res = Undo.redo(undoState, applyUndoEntry);
        undoState = res.state;
        return res.applied;
    }

    function nextAfterRemoving(id) {
        if (!Prefs.autoViewNext) return "";
        const idx = listed.findIndex(m => m.id === id);
        if (idx < 0 || listed.length <= 1) return "";
        const next = idx + 1 < listed.length ? listed[idx + 1] : listed[idx - 1];
        return next ? next.id : "";
    }
    function moveMessageTo(id, target, label) {
        if (!id || !target) return false;
        const before = MailStore.messageById(id);
        if (!before || !before.id) return false;
        if (target === "flagged") {
            if (Boolean(before.flagged)) return false;
            MailStore.toggleFlag(id);
            const after = MailStore.messageById(id);
            if (!after || !Boolean(after.flagged)) return false;
            pushUndo({ kind: "flag", label: qsTr("Flag"), id: id, from: false, to: true });
            return true;
        }
        const fromBox = before.mailbox ? String(before.mailbox) : mailbox;
        if (fromBox === target) return false;
        const wasSelected = selectedId === id;
        const nextId = wasSelected ? nextAfterRemoving(id) : "";
        if (target === "trash")
            MailStore.deleteMessage(id);
        else
            MailStore.moveMessage(id, target);
        const after = MailStore.messageById(id);
        if (!after || String(after.mailbox || "") !== target)
            return false;
        pushUndo({ kind: "move", label: label || qsTr("Move"), id: id, from: fromBox, to: target });
        if (wasSelected) {
            selectedId = "";
            if (nextId !== "")
                selectMessage(nextId);
        }
        return true;
    }
    function moveSelectedTo(target, label) {
        if (selectedId === "") return;
        moveMessageTo(selectedId, target, label);
    }

    // Drag a message row onto a sidebar mailbox (with drop mark, Escape cancel, and refused targets).
    property string dragMsgId: ""
    property string dragMsgSubject: ""
    property string dragTargetKey: ""
    property real dragGhostX: 0
    property real dragGhostY: 0
    property bool dragAborted: false

    function canDropMessageOn(targetKey, msgId) {
        if (!targetKey || !msgId) return false;
        const msg = MailStore.messageById(msgId);
        if (!msg || !msg.id) return false;
        if (targetKey === "flagged")
            return !Boolean(msg.flagged);
        const writable = targetKey === "inbox"
            || targetKey === "archive"
            || targetKey === "junk"
            || targetKey === "trash"
            || targetKey.startsWith("custom:");
        if (!writable) return false;
        return String(msg.mailbox || "") !== targetKey;
    }
    function updateMessageDrag(fromItem, x, y) {
        if (!fromItem || dragMsgId === "") return;
        const gp = fromItem.mapToItem(frame, x, y);
        dragGhostX = gp.x + 14;
        dragGhostY = gp.y - 16;
        if (!sidebar.visible) {
            dragTargetKey = "";
            return;
        }
        const sp = fromItem.mapToItem(sidebar, x, y);
        const hit = sidebar.mailboxAt(sp.x, sp.y);
        dragTargetKey = canDropMessageOn(hit, dragMsgId) ? hit : "";
    }
    function finishMessageDrag() {
        const id = dragMsgId;
        const target = dragTargetKey;
        const aborted = dragAborted;
        dragMsgId = "";
        dragMsgSubject = "";
        dragTargetKey = "";
        dragAborted = false;
        if (aborted || id === "" || target === "") return false;
        if (!canDropMessageOn(target, id)) return false;
        const label = target === "flagged" ? qsTr("Flag")
            : target === "archive" ? qsTr("Archive")
            : target === "junk" ? qsTr("Move to Junk")
            : target === "trash" ? qsTr("Delete")
            : target === "inbox" ? qsTr("Move to Inbox")
            : qsTr("Move");
        return moveMessageTo(id, target, label);
    }
    function cancelMessageDrag() {
        dragMsgId = "";
        dragMsgSubject = "";
        dragTargetKey = "";
        dragAborted = true;
    }
    function deleteSelected() {
        if (selectedId === "") return;
        const id = selectedId;
        const before = MailStore.messageById(id);
        const fromBox = before && before.mailbox ? String(before.mailbox) : mailbox;
        if (Prefs.discardTarget === "archive" && fromBox !== "trash" && fromBox !== "archive") {
            moveSelectedTo("archive", qsTr("Archive"));
            return;
        }
        if (fromBox !== "trash") {
            const nextId = nextAfterRemoving(id);
            MailStore.deleteMessage(id);
            const after = MailStore.messageById(id);
            if (!after || String(after.mailbox || "") !== "trash")
                return;
            pushUndo({ kind: "move", label: qsTr("Delete"), id: id, from: fromBox, to: "trash" });
            selectedId = "";
            if (nextId !== "")
                selectMessage(nextId);
            return;
        }
        // Permanent deletion from Trash cannot be undone.
        const nextId = nextAfterRemoving(id);
        MailStore.deleteMessage(id);
        const stillThere = MailStore.messageById(id);
        if (stillThere && stillThere.id)
            return;
        selectedId = "";
        if (nextId !== "")
            selectMessage(nextId);
    }
    function archiveSelected() {
        moveSelectedTo("archive", qsTr("Archive"));
    }
    function junkSelected() {
        moveSelectedTo("junk", qsTr("Move to Junk"));
    }
    function toggleReadSelected() {
        if (!currentMsg.id) return;
        const id = currentMsg.id;
        const prevRead = Boolean(currentMsg.read);
        const nextRead = !prevRead;
        MailStore.markRead(id, nextRead);
        const after = MailStore.messageById(id);
        if (!after || Boolean(after.read) !== nextRead)
            return;
        pushUndo({ kind: "read", label: nextRead ? qsTr("Mark as Read") : qsTr("Mark as Unread"), id: id, from: prevRead, to: nextRead });
    }
    function toggleFlagSelected() {
        if (!currentMsg.id) return;
        const id = currentMsg.id;
        const prevFlag = Boolean(currentMsg.flagged);
        const nextFlag = !prevFlag;
        MailStore.toggleFlag(id);
        const after = MailStore.messageById(id);
        if (!after || Boolean(after.flagged) !== nextFlag)
            return;
        pushUndo({ kind: "flag", label: nextFlag ? qsTr("Flag") : qsTr("Clear Flag"), id: id, from: prevFlag, to: nextFlag });
    }
    function toggleVipSelected() {
        if (!currentMsg.id) return;
        const addr = currentMsg.from || currentMsg.sender || "";
        if (addr !== "")
            MailStore.toggleVip(addr);
    }
    readonly property bool currentSenderIsVip: (rev, currentMsg.id ? (MailStore.isVip(currentMsg.from || "") || MailStore.isVip(currentMsg.sender || "")) : false)
    function stepSelection(delta) {
        if (listed.length === 0) return;
        const idx = listed.findIndex(m => m.id === selectedId);
        const next = idx < 0 ? (delta > 0 ? 0 : listed.length - 1)
            : Math.max(0, Math.min(listed.length - 1, idx + delta));
        selectMessage(listed[next].id);
    }

    title: mailboxTitle()
    width: Look.windowWidth
    height: Look.windowHeight
    minimumWidth: 880
    minimumHeight: 520
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"

    property bool decorated: false
    function ensureShown() {
        if (visible && !decorated) {
            decorated = true;
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win);
            if (App.initialAttachments.length > 0) {
                openMailto(App.initialMailto, App.initialAttachments);
            } else if (App.initialMailto !== "") {
                if (App.isMailFileArg(App.initialMailto))
                    importMailPaths([App.mailFilePath(App.initialMailto)]);
                else
                    openMailto(App.initialMailto);
            }
        }
    }
    onVisibleChanged: ensureShown()
    function recoverInterruptedScheduledEmails() {
        const res = Scheduled.recoverInterruptedScheduled(scheduledEmails, (next) => saveScheduledEmails(next));
        if (res.recovered > 0) {
            remindToastText = res.recovered === 1
                ? qsTr("1 scheduled email was interrupted mid-send — check Sent before retrying.")
                : qsTr("%1 scheduled emails were interrupted mid-send — check Sent before retrying.").arg(res.recovered);
            remindToastTimer.restart();
        }
    }
    property url sessionLocation: ((typeof App.configDir === "string" && App.configDir !== "")
        ? ("file://" + App.configDir)
        : (StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia")) + "/mail.conf"
    Settings {
        id: kept
        location: win.sessionLocation
        category: "window"
        property int winWidth: 0
        property int winHeight: 0
        property bool sidebar: true
        property string mailbox: "inbox"
        property string selectedId: ""
    }
    property bool sessionReady: false
    function isValidSavedMailbox(key) {
        if (!key || typeof key !== "string") return false;
        if (["inbox", "vip", "drafts", "sent", "flagged", "archive", "junk", "trash", "unread", "account:On My Computer", "account:On My Mac"].includes(key))
            return true;
        if (key.startsWith("custom:"))
            return customMailboxes.some(c => ("custom:" + c.id) === key);
        if (key.startsWith("smart:"))
            return smartMailboxes.some(s => ("smart:" + s.id) === key);
        if (key.startsWith("account:"))
            return (MailStore.accounts || []).some(a => ("account:" + a.name) === key);
        return false;
    }
    function restoreSession() {
        const w = Number(kept.winWidth);
        const h = Number(kept.winHeight);
        if (Number.isFinite(w) && w >= Math.max(minimumWidth, 640) && w <= 4096)
            width = Math.round(w);
        if (Number.isFinite(h) && h >= Math.max(minimumHeight, 420) && h <= 2160)
            height = Math.round(h);
        sidebarShown = Boolean(kept.sidebar);
        mailbox = isValidSavedMailbox(kept.mailbox) ? normalizeLocalMailboxKey(kept.mailbox) : "inbox";
        if (kept.selectedId && listed.some(m => m.id === kept.selectedId))
            selectedId = kept.selectedId;
        sessionReady = true;
    }
    onWidthChanged: if (sessionReady && !maximized && width >= minimumWidth) kept.winWidth = Math.round(width)
    onHeightChanged: if (sessionReady && !maximized && height >= minimumHeight) kept.winHeight = Math.round(height)
    onSidebarShownChanged: if (sessionReady) kept.sidebar = sidebarShown
    onMailboxChanged: if (sessionReady) kept.mailbox = mailbox
    onSelectedIdChanged: if (sessionReady) kept.selectedId = selectedId
    Component.onDestruction: if (sessionReady) kept.sync()

    Component.onCompleted: {
        restoreSession();
        recoverInterruptedScheduledEmails();
        ensureShown();
    }

    MenuBar { win: win }

    Shortcut { sequences: ["Ctrl+,", "Meta+,"]; onActivated: Preferences.show("Mail", "SettingsWindow"); onActivatedAmbiguously: Preferences.show("Mail", "SettingsWindow") }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.requestQuit(); onActivatedAmbiguously: win.requestQuit() }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.close(); onActivatedAmbiguously: win.close() }
    Shortcut { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; onActivated: MailStore.syncAll(); onActivatedAmbiguously: MailStore.syncAll() }
    Shortcut { sequences: ["Meta+Ctrl+A"]; enabled: win.selectedId !== ""; onActivated: win.archiveSelected(); onActivatedAmbiguously: win.archiveSelected() }
    Shortcut { sequences: ["Ctrl+K", "Meta+K"]; enabled: win.composing; onActivated: win.openAddLink(); onActivatedAmbiguously: win.openAddLink() }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; enabled: win.selectedId !== ""; onActivated: win.printSelected(); onActivatedAmbiguously: win.printSelected() }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; enabled: win.selectedId !== ""; onActivated: win.saveSelectedAs(); onActivatedAmbiguously: win.saveSelectedAs() }
    // Global macOS Mail shortcuts so they work even when the reading pane or search field has focus.
    readonly property bool mainShortcutsReady: !win.composing && !accountSheet.visible
    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; enabled: win.mainShortcutsReady; onActivated: win.openCompose("", "", "", "", ""); onActivatedAmbiguously: win.openCompose("", "", "", "", "") }
    Shortcut { sequences: ["Ctrl+F", "Meta+F"]; enabled: win.mainShortcutsReady; onActivated: win.focusSearch(); onActivatedAmbiguously: win.focusSearch() }
    Shortcut { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; enabled: win.mainShortcutsReady; onActivated: win.sidebarShown = !win.sidebarShown; onActivatedAmbiguously: win.sidebarShown = !win.sidebarShown }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized(); onActivatedAmbiguously: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.replySelected(false); onActivatedAmbiguously: win.replySelected(false) }
    Shortcut { sequences: ["Ctrl+Shift+R", "Meta+Shift+R"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.replySelected(true); onActivatedAmbiguously: win.replySelected(true) }
    Shortcut { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.forwardSelected(); onActivatedAmbiguously: win.forwardSelected() }
    Shortcut { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.redirectSelected(); onActivatedAmbiguously: win.redirectSelected() }
    Shortcut { sequences: ["Ctrl+Shift+D", "Meta+Shift+D"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.sendAgainSelected(); onActivatedAmbiguously: win.sendAgainSelected() }
    Shortcut { sequences: ["Ctrl+Z", "Meta+Z"]; enabled: win.mainShortcutsReady && win.activeTextField() === null && win.canUndoAction; onActivated: win.undoAction(); onActivatedAmbiguously: win.undoAction() }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Meta+Shift+Z"]; enabled: win.mainShortcutsReady && win.activeTextField() === null && win.canRedoAction; onActivated: win.redoAction(); onActivatedAmbiguously: win.redoAction() }
    Shortcut { sequences: ["Ctrl+Shift+U", "Meta+Shift+U"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.toggleReadSelected(); onActivatedAmbiguously: win.toggleReadSelected() }
    Shortcut { sequences: ["Ctrl+Shift+L", "Meta+Shift+L"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.toggleFlagSelected(); onActivatedAmbiguously: win.toggleFlagSelected() }
    Shortcut { sequences: ["Ctrl+Shift+J", "Meta+Shift+J"]; enabled: win.mainShortcutsReady && win.selectedId !== ""; onActivated: win.junkSelected(); onActivatedAmbiguously: win.junkSelected() }
    Shortcut { sequences: ["Ctrl+L", "Meta+L"]; enabled: win.mainShortcutsReady; onActivated: win.toggleFilterBar(); onActivatedAmbiguously: win.toggleFilterBar() }
    Shortcut { sequences: ["Ctrl+Shift+H", "Meta+Shift+H"]; enabled: win.mainShortcutsReady; onActivated: win.showAllHeaders = !win.showAllHeaders; onActivatedAmbiguously: win.showAllHeaders = !win.showAllHeaders }
    Shortcut { sequences: ["Ctrl+Alt+U", "Meta+Alt+U"]; enabled: win.mainShortcutsReady; onActivated: win.showRawSource = !win.showRawSource; onActivatedAmbiguously: win.showRawSource = !win.showRawSource }
    Shortcut { sequences: ["Ctrl++", "Meta++", "Ctrl+=", "Meta+="]; enabled: win.mainShortcutsReady; onActivated: win.zoomBody(2); onActivatedAmbiguously: win.zoomBody(2) }
    Shortcut { sequences: ["Ctrl+-", "Meta+-"]; enabled: win.mainShortcutsReady; onActivated: win.zoomBody(-2); onActivatedAmbiguously: win.zoomBody(-2) }
    Shortcut { sequences: ["Ctrl+0", "Meta+0"]; enabled: win.mainShortcutsReady; onActivated: win.zoomBody(0); onActivatedAmbiguously: win.zoomBody(0) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("inbox"); onActivatedAmbiguously: win.selectMailbox("inbox") }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("sent"); onActivatedAmbiguously: win.selectMailbox("sent") }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("drafts"); onActivatedAmbiguously: win.selectMailbox("drafts") }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("junk"); onActivatedAmbiguously: win.selectMailbox("junk") }
    Shortcut { sequences: ["Ctrl+5", "Meta+5"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("trash"); onActivatedAmbiguously: win.selectMailbox("trash") }
    Shortcut { sequences: ["Ctrl+6", "Meta+6"]; enabled: win.mainShortcutsReady; onActivated: win.selectMailbox("archive"); onActivatedAmbiguously: win.selectMailbox("archive") }
    Platform.FileDialog {
        id: saveDialog
        title: qsTr("Save Message")
        fileMode: Platform.FileDialog.SaveFile
        nameFilters: [qsTr("Email Message (*.eml)"), qsTr("Plain Text (*.txt)"), qsTr("All Files (*)")]
        onAccepted: {
            if (!win.pendingSaveMsg) return;
            const path = String(file).toLowerCase();
            const content = path.endsWith(".txt") ? win.plainTextFor(win.pendingSaveMsg) : (win.rawSourceFor(win.pendingSaveMsg) + "\n");
            App.saveTextFile(file, content);
        }
    }

    Connections {
        target: MailStore
        function onChanged() { win.rev += 1; }
    }
    Connections {
        target: Prefs
        function onDockBadgeChanged() { MailStore.publishDockBadge(Prefs.dockBadge); }
    }
    Connections {
        target: App
        function onRaiseRequested() { App.activate(win); }
        function onComposeMailto(uri) { win.openMailto(uri); }
        function onComposeWithAttachments(uri, paths) { win.openMailto(uri, paths); }
        function onImportFileRequested(path) { win.importMailPaths([path]); }
        function onImportFilesChosen(paths) { win.importMailPaths(paths); }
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

        // Keyboard navigation & macOS Mail shortcuts when no modal sheet or search input is active.
        Item {
            anchors.fill: parent
            focus: !win.composing && !accountSheet.visible && !searchInput.activeFocus
            Keys.onPressed: event => {
                const cmd = event.modifiers & (Qt.ControlModifier | Qt.MetaModifier);
                const shift = event.modifiers & Qt.ShiftModifier;
                const alt = event.modifiers & Qt.AltModifier;
                if (event.key === Qt.Key_Down) { win.stepSelection(1); event.accepted = true; }
                else if (event.key === Qt.Key_Up) { win.stepSelection(-1); event.accepted = true; }
                else if (event.key === Qt.Key_Home) { win.stepSelection(-100000); event.accepted = true; }
                else if (event.key === Qt.Key_End) { win.stepSelection(100000); event.accepted = true; }
                else if ((event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) && !win.activeTextField()) { win.deleteSelected(); event.accepted = true; }
                else if (event.key === Qt.Key_Escape || (cmd && !shift && !alt && event.key === Qt.Key_Period)) {
                    if (win.dragMsgId !== "") { win.cancelMessageDrag(); event.accepted = true; }
                    else if (win.showRawSource) { win.showRawSource = false; event.accepted = true; }
                    else if (win.searchOpen) { win.searchOpen = false; event.accepted = true; }
                }
            }
        }

        Shortcut {
            sequences: ["Escape", "Ctrl+.", "Meta+."]
            enabled: (win.dragMsgId !== "") && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
            onActivated: win.cancelMessageDrag()
        }

        // Pane 1: Flush edge-to-edge macOS 27.3 Sidebar
        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            window: win
            mailbox: win.mailbox
            rev: win.rev
            smartMailboxes: win.smartMailboxes
            smartCountFn: win.smartMailboxCount
            customMailboxes: win.customMailboxes
            extraFavorites: win.extraFavorites
            dragTargetKey: win.dragTargetKey
            onSelectMailbox: key => { win.mailbox = key; win.selectedId = ""; }
            onAddAccountRequested: win.openAddAccount()
            onExportMailboxRequested: win.exportCurrentMailbox()
            onNewMailboxRequested: win.openNewMailbox()
            onDeleteCustomMailboxRequested: id => win.deleteCustomMailbox(id)
            onNewSmartMailboxRequested: win.openNewSmartMailbox()
            onEditSmartMailboxRequested: id => win.editSmartMailbox(id)
            onDeleteSmartMailboxRequested: id => win.deleteSmartMailbox(id)
            onRemoveFavoriteRequested: key => win.removeExtraFavorite(key)
        }

        // Pane 2: Message List (392 pt wide, matching macOS 26.6.2 Mail hairline at x=608 pt!)
        Item {
            id: listPane
            clip: true
            anchors { left: sidebar.visible ? sidebar.right : parent.left; top: parent.top; bottom: parent.bottom }
            width: win.width >= 1060 ? Look.listWidth : Math.min(Look.listWidth, Math.max(240, Math.round((win.width - (win.sidebarShown ? Look.sidebarWidth : 0)) * 0.36)))

            // Header row: Bold Mailbox title + subtitle + [Filter | More] Liquid Glass pill
            Item {
                id: listHeader
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: Theme.isRtl ? 64 : 56

                DragHandler { onActiveChanged: if (active) win.startSystemMove() }
                TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

                TrafficLights {
                    visible: !win.sidebarShown
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    y: 19
                    window: win
                }
                Capsule {
                    visible: !win.sidebarShown
                    anchors.left: parent.left
                    anchors.leftMargin: 92
                    y: 10
                    width: 36; height: 36
                    Item {
                        anchors.fill: parent
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Show Sidebar")
                        Glyph { anchors.centerIn: parent; name: "sidebar"; width: 16; height: 16; color: Look.ink }
                        MouseArea { anchors.fill: parent; onClicked: win.sidebarShown = true }
                    }
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: win.sidebarShown ? 12 : 138
                    anchors.right: parent.right
                    anchors.rightMargin: 92
                    y: Theme.isRtl ? 8 : 12
                    spacing: Theme.isRtl ? 0 : 1
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: qsTr(win.mailboxTitle())
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                        color: Look.ink
                        renderType: Text.NativeRendering
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: (win.mailbox === "inbox" ? (qsTr(win.categoryTitle()) + " · ") : "")
                            + (win.listed.length === 1 ? qsTr("1 message") : qsTr("%1 messages").arg(win.listed.length))
                            + (win.unreadCount > 0 ? (", " + qsTr("%1 unread").arg(win.unreadCount)) : "")
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: Look.secondary
                        renderType: Text.NativeRendering
                    }
                }

                // Floating [Filter | ⋯] capsule top-right of list header
                Capsule {
                    anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 10 }
                    width: 72
                    Row {
                        anchors.centerIn: parent
                        spacing: 10
                        Item {
                            width: 24; height: 24
                            Glyph { anchors.centerIn: parent; name: "filter"; width: 15; height: 15; color: win.filterEnabled ? Look.accent : Look.ink }
                            MouseArea { anchors.fill: parent; onClicked: win.toggleFilterBar() }
                        }
                        Item {
                            width: 24; height: 24
                            Glyph { anchors.centerIn: parent; name: "more"; filled: true; width: 15; height: 15; color: Look.ink }
                            MouseArea { anchors.fill: parent; onClicked: MailStore.syncAll() }
                        }
                    }
                }
            }

            // macOS 26 Category Pills Row (Primary / Transactions / Updates / Promotions)
            Row {
                id: catRow
                objectName: "mailCategoryRow"
                visible: win.mailbox === "inbox"
                anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
                y: Theme.isRtl ? 66 : 58
                spacing: width < 280 ? 6 : 8
                height: 30
                readonly property int pillCount: 4
                readonly property int unselectedWidth: Math.max(30, Math.min(48, Math.floor((width - (pillCount - 1) * spacing) * 0.17)))
                readonly property int selectedWidth: Math.max(64, Math.min(182, width - (pillCount - 1) * unselectedWidth - (pillCount - 1) * spacing))

                Repeater {
                    model: [
                        { key: "primary",      label: qsTr("Primary"),      icon: "person" },
                        { key: "transactions", label: qsTr("Transactions"), icon: "cart" },
                        { key: "updates",      label: qsTr("Updates"),      icon: "bubble" },
                        { key: "promotions",   label: qsTr("Promotions"),   icon: "promo" },
                    ]
                    Rectangle {
                        id: cPill
                        required property var modelData
                        readonly property bool sel: win.category === modelData.key
                        width: sel ? catRow.selectedWidth : catRow.unselectedWidth
                        height: 30
                        radius: 15
                        clip: true
                        color: sel ? Look.accent : Look.pillFill

                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Glyph {
                                name: cPill.modelData.icon
                                width: 15; height: 15
                                color: cPill.sel ? "#ffffff" : Look.ink
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                visible: cPill.sel && cPill.width >= 56
                                width: visible ? Math.min(implicitWidth, Math.max(0, cPill.width - 33)) : 0
                                elide: Text.ElideRight
                                text: cPill.modelData.label
                                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold
                                color: "#ffffff"
                                anchors.verticalCenter: parent.verticalCenter
                                renderType: Text.NativeRendering
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: win.category = cPill.modelData.key }
                    }
                }
            }

            // macOS Mail interactive Filter strip (⌘L / Filter button): Unread, Flagged, Attachments + Clear.
            Flow {
                id: filterChips
                objectName: "mailFilterChips"
                visible: win.filterEnabled
                anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
                y: win.mailbox === "inbox" ? (Theme.isRtl ? 102 : 94) : (Theme.isRtl ? 68 : 60)
                spacing: 6
                height: visible ? Math.max(24, implicitHeight) : 0

                Repeater {
                    model: [
                        { key: "unread", label: qsTr("Unread"), on: win.unreadOnly },
                        { key: "flagged", label: qsTr("Flagged"), on: win.flaggedOnly },
                        { key: "attachments", label: qsTr("Attachments"), on: win.attachmentsOnly },
                    ]
                    Rectangle {
                        required property var modelData
                        width: Math.min(filterChips.width, chipLbl.implicitWidth + 16)
                        height: 22
                        radius: 11
                        color: modelData.on ? Look.accent : Look.pillFill
                        Text {
                            id: chipLbl
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: parent.modelData.on ? 600 : 500
                            color: parent.modelData.on ? "#ffffff" : Look.ink
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (parent.modelData.key === "unread") win.unreadOnly = !win.unreadOnly;
                                else if (parent.modelData.key === "flagged") win.flaggedOnly = !win.flaggedOnly;
                                else if (parent.modelData.key === "attachments") win.attachmentsOnly = !win.attachmentsOnly;
                            }
                        }
                    }
                }
                Item {
                    width: clearChipLbl.implicitWidth + 4
                    height: 22
                    Text {
                        id: clearChipLbl
                        anchors.centerIn: parent
                        text: qsTr("Clear")
                        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 500
                        color: Look.accent
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { win.filterEnabled = false; win.unreadOnly = false; win.flaggedOnly = false; win.attachmentsOnly = false; }
                    }
                }
            }

            FocusFilterBar {
                id: focusFilterBar
                objectName: "mailFocusFilterBar"
                visible: win.focusFilterConfigured
                anchors {
                    left: parent.left; right: parent.right
                    top: win.filterEnabled ? filterChips.bottom : (win.mailbox === "inbox" ? catRow.bottom : listHeader.bottom)
                    topMargin: 6
                }
                width: parent.width
                height: visible ? 44 : 0
                dark: Look.dark
                labelText: win.focusFilterActive
                    ? qsTr("Filtered by Focus: %1").arg(win.localizeFocusMode(App.focusMode))
                    : qsTr("Focus (%1) filter is off").arg(win.localizeFocusMode(App.focusMode))
                buttonLabel: win.focusFilterActive ? qsTr("Turn Off") : qsTr("Turn On")
                onActionClicked: win.focusFilterOverrideOff = !win.focusFilterOverrideOff
            }

            // Scrollable Message List
            ListView {
                id: msgList
                anchors {
                    left: parent.left; right: parent.right
                    top: focusFilterBar.visible ? focusFilterBar.bottom : (win.filterEnabled ? filterChips.bottom : (win.mailbox === "inbox" ? catRow.bottom : listHeader.bottom))
                    topMargin: 10
                    bottom: parent.bottom
                }
                clip: true
                interactive: win.dragMsgId === ""
                model: win.listed
                ScrollKeeper {
                    scopeKey: win.mailbox + "|" + win.category + "|" + win.searchQuery + "|" + win.sortOrder + "|" + (win.filterEnabled ? "f1" : "f0")
                    keyRole: "id"
                }

                Text {
                    visible: win.listed.length === 0
                    anchors.centerIn: parent
                    text: qsTr("No Messages")
                    font.family: Theme.uiFont; font.pixelSize: 15
                    color: Look.tertiary
                    renderType: Text.NativeRendering
                }

                delegate: Item {
                    id: mRow
                    required property var modelData
                    readonly property bool sel: win.selectedId === modelData.id
                    readonly property bool unread: !modelData.read
                    readonly property bool relatedHighlight: !sel && Prefs.highlightUngrouped
                        && Boolean(win.currentMsg && win.currentMsg.subject)
                        && (Prefs.includeRelated || modelData.mailbox === win.currentMsg.mailbox)
                        && win.baseSubject(modelData.subject) !== ""
                        && win.baseSubject(modelData.subject) === win.baseSubject(win.currentMsg.subject)

                    width: msgList.width
                    height: win.previewLines === 0 ? 52 : (50 + win.previewLines * 16)
                    opacity: win.dragMsgId === mRow.modelData.id ? 0.45 : 1.0

                    Rectangle {
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 1; bottomMargin: 1 }
                        radius: 10
                        color: mRow.sel
                            ? (win.looksActive ? Look.selectedMsg : Look.selectedMsgInactive)
                            : mRow.relatedHighlight
                                ? Qt.alpha(Prefs.highlightColor || "#1537ff", Look.dark ? 0.18 : 0.10)
                                : (mHover.containsMouse ? Look.hoverRow : "transparent")
                    }

                    // Blue unread dot (8x8) matching macOS 26 Mail
                    Rectangle {
                        visible: mRow.unread
                        anchors { left: parent.left; leftMargin: 14 }
                        y: 14
                        width: 8; height: 8; radius: 4
                        color: Look.accent
                    }

                    // Sender + Date row (with gold ★ for VIP senders)
                    Text {
                        readonly property bool vip: (win.rev, MailStore.isVip(mRow.modelData.from || "") || MailStore.isVip(mRow.modelData.sender || ""))
                        anchors { left: parent.left; leftMargin: 28; right: rowDateLbl.left; rightMargin: 8 }
                        horizontalAlignment: Text.AlignLeft
                        y: 9
                        elide: Text.ElideRight
                        text: (vip ? "★ " : "") + (mRow.modelData.sender || mRow.modelData.from || qsTr("Unknown Sender"))
                        textFormat: Text.PlainText
                        font.family: win.parsedListFont.family; font.pixelSize: win.parsedListFont.size; font.weight: (mRow.unread && Prefs.boldUnread) ? Font.ExtraBold : Font.Bold
                        color: Look.ink
                        renderType: Text.NativeRendering
                    }
                    Text {
                        id: rowDateLbl
                        anchors { right: parent.right; rightMargin: 16 }
                        y: 10
                        text: mRow.modelData.dateLabel || ""
                        textFormat: Text.PlainText
                        font.family: win.parsedListFont.family; font.pixelSize: Math.max(10, win.parsedListFont.size - 1)
                        color: Look.secondary
                        renderType: Text.NativeRendering
                    }

                    // Subject
                    Text {
                        anchors { left: parent.left; leftMargin: 28; right: parent.right; rightMargin: mRow.modelData.flagged ? 34 : 16 }
                        horizontalAlignment: Text.AlignLeft
                        y: 27
                        elide: Text.ElideRight
                        text: mRow.modelData.subject || qsTr("(No Subject)")
                        textFormat: Text.PlainText
                        font.family: win.parsedListFont.family; font.pixelSize: Math.max(10, win.parsedListFont.size - 1); font.weight: (mRow.unread && Prefs.boldUnread) ? Font.Bold : Font.Medium
                        color: Look.ink
                        renderType: Text.NativeRendering
                    }
                    // Flag indicator
                    Glyph {
                        visible: mRow.modelData.flagged
                        anchors { right: parent.right; rightMargin: 16 }
                        y: 28
                        name: "flag"; filled: true; width: 12; height: 12; color: "#ff9500"
                    }

                    // Configurable 0–5 line preview excerpt (Prefs.listPreview)
                    Text {
                        visible: win.previewLines > 0
                        anchors { left: parent.left; leftMargin: 28; right: parent.right; rightMargin: 16 }
                        horizontalAlignment: Text.AlignLeft
                        y: 44
                        maximumLineCount: Math.max(1, win.previewLines)
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                        text: mRow.modelData.preview || ""
                        textFormat: Text.PlainText
                        font.family: win.parsedListFont.family; font.pixelSize: Math.max(10, win.parsedListFont.size - 1)
                        color: Look.secondary
                        renderType: Text.NativeRendering
                    }

                    Rectangle {
                        anchors { left: parent.left; leftMargin: 28; right: parent.right; rightMargin: 14; bottom: parent.bottom }
                        height: 1
                        color: Look.hairline
                        visible: !mRow.sel
                    }

                    MouseArea {
                        id: mHover
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        preventStealing: win.dragMsgId === mRow.modelData.id
                        property real pressX: 0
                        property real pressY: 0
                        onPressed: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                win.selectMessage(mRow.modelData.id);
                                msgContextMenu.open();
                                return;
                            }
                            pressX = mouse.x;
                            pressY = mouse.y;
                            win.dragAborted = false;
                        }
                        onPositionChanged: mouse => {
                            if (!pressed || !(mouse.buttons & Qt.LeftButton) || win.dragAborted)
                                return;
                            if (win.dragMsgId === "" && Math.abs(mouse.x - pressX) + Math.abs(mouse.y - pressY) > 6) {
                                win.dragMsgId = mRow.modelData.id;
                                win.dragMsgSubject = mRow.modelData.subject || "(No Subject)";
                            }
                            if (win.dragMsgId === mRow.modelData.id)
                                win.updateMessageDrag(mHover, mouse.x, mouse.y);
                        }
                        onReleased: mouse => {
                            if (win.dragMsgId === mRow.modelData.id)
                                win.finishMessageDrag();
                            win.dragAborted = false;
                        }
                        onCanceled: {
                            if (win.dragMsgId === mRow.modelData.id)
                                win.cancelMessageDrag();
                        }
                        onClicked: mouse => {
                            if (mouse.button === Qt.LeftButton && !win.dragAborted)
                                win.selectMessage(mRow.modelData.id);
                        }
                        onDoubleClicked: mouse => {
                            if (mouse.button === Qt.LeftButton && win.mailbox === "drafts")
                                win.openCompose(mRow.modelData.to, mRow.modelData.subject, mRow.modelData.body, mRow.modelData.id, mRow.modelData.cc || "", mRow.modelData.bcc || "", mRow.modelData.attachments || [], "", mRow.modelData.accountId || "");
                        }
                    }
                }
            }

            Platform.Menu {
                id: msgContextMenu
                onAboutToShow: win.menusOpen += 1
                onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Reply"); enabled: win.selectedId !== ""; onTriggered: win.replySelected(false) }
                Platform.MenuItem { text: qsTr("Reply All"); enabled: win.selectedId !== ""; onTriggered: win.replySelected(true) }
                Platform.MenuItem { text: qsTr("Forward"); enabled: win.selectedId !== ""; onTriggered: win.forwardSelected() }
                Platform.MenuItem { text: qsTr("Redirect"); enabled: win.selectedId !== ""; onTriggered: win.redirectSelected() }
                Platform.MenuItem { text: qsTr("Send Again"); enabled: win.selectedId !== ""; onTriggered: win.sendAgainSelected() }
                Platform.MenuSeparator {}
                Platform.MenuItem {
                    text: win.currentMsg.read ? qsTr("Mark as Unread") : qsTr("Mark as Read")
                    enabled: win.selectedId !== ""
                    onTriggered: win.toggleReadSelected()
                }
                Platform.MenuItem {
                    text: win.currentMsg.flagged ? qsTr("Clear Flag") : qsTr("Flag")
                    enabled: win.selectedId !== ""
                    onTriggered: win.toggleFlagSelected()
                }
                Platform.MenuItem {
                    text: win.currentSenderIsVip ? qsTr("Remove Sender from VIPs") : qsTr("Add Sender to VIPs")
                    enabled: win.selectedId !== ""
                    onTriggered: win.toggleVipSelected()
                }
                Platform.Menu {
                    title: qsTr("Remind Me")
                    enabled: win.selectedId !== ""
                    Platform.MenuItem { text: qsTr("In 1 Hour"); onTriggered: win.remindSelected("1h") }
                    Platform.MenuItem { text: qsTr("Tonight"); onTriggered: win.remindSelected("tonight") }
                    Platform.MenuItem { text: qsTr("Tomorrow"); onTriggered: win.remindSelected("tomorrow") }
                    Platform.MenuItem { text: qsTr("Next Week"); onTriggered: win.remindSelected("nextWeek") }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Remind Me Later…"); onTriggered: win.openRemindMeLater() }
                }
                Platform.MenuSeparator {}
                Platform.Menu {
                    id: moveMsgMenu
                    title: qsTr("Move to")
                    enabled: win.selectedId !== ""
                    Platform.MenuItem { text: qsTr("Inbox"); enabled: win.mailbox !== "inbox"; onTriggered: win.moveSelectedTo("inbox", qsTr("Move to Inbox")) }
                    Platform.MenuItem { text: qsTr("Archive"); enabled: win.mailbox !== "archive"; onTriggered: win.archiveSelected() }
                    Platform.MenuItem { text: qsTr("Junk"); enabled: win.mailbox !== "junk"; onTriggered: win.junkSelected() }
                    Platform.MenuItem { text: qsTr("Trash"); enabled: win.mailbox !== "trash"; onTriggered: win.deleteSelected() }
                    Platform.MenuSeparator { visible: win.customMailboxes.length > 0 }
                    Instantiator {
                        model: win.customMailboxes
                        delegate: Platform.MenuItem {
                            required property var modelData
                            readonly property string targetKey: "custom:" + modelData.id
                            text: String(modelData.name || qsTr("Mailbox")).replace(/&/g, "&&")
                            enabled: win.mailbox !== targetKey
                            onTriggered: win.moveSelectedTo(targetKey, qsTr("Move"))
                        }
                        onObjectAdded: (idx, item) => moveMsgMenu.addItem(item)
                        onObjectRemoved: (idx, item) => moveMsgMenu.removeItem(item)
                    }
                }
                Platform.MenuItem { text: qsTr("Archive"); enabled: win.selectedId !== ""; onTriggered: win.archiveSelected() }
                Platform.MenuItem { text: qsTr("Move to Junk"); enabled: win.selectedId !== ""; onTriggered: win.junkSelected() }
                Platform.MenuItem { text: qsTr("Move to Trash"); enabled: win.selectedId !== ""; onTriggered: win.deleteSelected() }
                Platform.MenuSeparator {}
                Platform.MenuItem {
                    text: qsTr("Copy Subject")
                    enabled: win.selectedId !== "" && String(win.currentMsg.subject || "") !== ""
                    onTriggered: App.copyText(String(win.currentMsg.subject || ""))
                }
                Platform.MenuItem {
                    text: qsTr("Copy Sender Address")
                    enabled: win.selectedId !== "" && String(win.currentMsg.from || win.currentMsg.sender || "") !== ""
                    onTriggered: App.copyText(String(win.currentMsg.from || win.currentMsg.sender || ""))
                }
                Platform.MenuItem { text: qsTr("Save As…"); enabled: win.selectedId !== ""; onTriggered: win.saveSelectedAs() }
                Platform.MenuItem { text: qsTr("Print…"); enabled: win.selectedId !== ""; onTriggered: win.printSelected() }
            }
        }

        // Crisp 1 pt vertical hairline between Pane 2 & Pane 3 (at x=608 pt!)
        Rectangle {
            id: paneRule
            anchors { left: listPane.right; top: parent.top; bottom: parent.bottom }
            width: 1
            color: Look.hairline
        }

        // Pane 3: Floating Liquid Glass Toolbar + Reading Pane
        Item {
            id: readingPane
            anchors { left: paneRule.right; right: parent.right; top: parent.top; bottom: parent.bottom }

            // Top floating Liquid Glass toolbar matching /tmp/air-mail.png!
            Item {
                id: topBar
                anchors { left: parent.left; right: parent.right; top: parent.top }
                height: 56
                DragHandler { onActiveChanged: if (active) win.startSystemMove() }
                TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

                component TBtn: Item {
                    id: tb
                    property string glyph: ""
                    property string label: ""
                    property bool on: true
                    property color tint: Look.ink
                    signal act()
                    width: 34; height: 34
                    anchors.verticalCenter: parent.verticalCenter
                    activeFocusOnTab: on
                    Accessible.role: Accessible.Button
                    Accessible.name: label || glyph
                    Keys.onSpacePressed: (event) => { if (tb.on) { tb.act(); event.accepted = true; } }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (tb.on) { tb.act(); event.accepted = true; } }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (tb.on) { tb.act(); event.accepted = true; } }
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 3; radius: 14
                        color: tm.containsMouse && on ? (Look.dark ? "#1effffff" : "#10000000") : "transparent"
                        border.width: tb.activeFocus && tb.on ? 2 : 0
                        border.color: Theme.accent.bg
                    }
                    Glyph {
                        anchors.centerIn: parent; name: glyph; width: 16; height: 16
                        color: on ? tint : Look.tertiary
                    }
                    MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; enabled: on; onClicked: act() }
                }

                // [Compose] floating circle capsule
                Capsule {
                    anchors.left: parent.left; anchors.leftMargin: 12; y: 10; width: 36
                    TBtn { anchors.centerIn: parent; glyph: "compose"; label: qsTr("New Message"); onAct: win.openCompose("", "", "", "") }
                }

                // Center action capsules: [Reply | Reply All | Forward], [Archive | Delete | Junk], [Flag]
                Row {
                    id: actionCaps
                    anchors { right: searchCap.left; rightMargin: 10; top: parent.top; topMargin: 10 }
                    spacing: 10
                    readonly property bool hasSel: win.selectedId !== ""
                    readonly property real avail: Math.max(0, topBar.width - (win.searchOpen ? 202 : 58) - 58)

                    Capsule {
                        visible: actionCaps.avail >= 106
                        width: 106
                        Row {
                            anchors.centerIn: parent; spacing: 0
                            TBtn { glyph: "reply";    label: qsTr("Reply");     on: actionCaps.hasSel; onAct: win.replySelected(false) }
                            TBtn { glyph: "replyall"; label: qsTr("Reply All"); on: actionCaps.hasSel; onAct: win.replySelected(true) }
                            TBtn { glyph: "forward";  label: qsTr("Forward");   on: actionCaps.hasSel; onAct: win.forwardSelected() }
                        }
                    }
                    Capsule {
                        visible: actionCaps.avail >= 222
                        width: 106
                        Row {
                            anchors.centerIn: parent; spacing: 0
                            TBtn { glyph: "archive"; label: qsTr("Archive"); on: actionCaps.hasSel; onAct: win.archiveSelected() }
                            TBtn { glyph: "trash";   label: qsTr("Delete");  on: actionCaps.hasSel; onAct: win.deleteSelected() }
                            TBtn { glyph: "junk";    label: qsTr("Junk");    on: actionCaps.hasSel; onAct: win.junkSelected() }
                        }
                    }
                    Capsule {
                        visible: actionCaps.avail >= 280
                        width: 48
                        Row {
                            anchors.centerIn: parent; spacing: 0
                            TBtn {
                                glyph: "flag"
                                label: qsTr("Flag")
                                on: actionCaps.hasSel
                                tint: win.currentMsg.flagged ? "#ff9500" : Look.ink
                                onAct: win.toggleFlagSelected()
                            }
                        }
                    }
                }

                // [Search] floating circle/pill capsule top-right
                Capsule {
                    id: searchCap
                    anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 10 }
                    width: win.searchOpen ? 180 : 36
                    Behavior on width { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160; easing.type: Easing.OutCubic } }

                    Glyph {
                        anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        name: "search"; width: 16; height: 16; color: Look.ink
                    }
                    TextInput {
                        id: searchInput
                        visible: win.searchOpen
                        Accessible.role: Accessible.EditableText
                        Accessible.name: qsTr("Search Mail")
                        anchors { left: parent.left; leftMargin: 32; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        font.family: Theme.uiFont; font.pixelSize: 13; color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                        Timer {
                            id: mailSearchDebounce
                            interval: 80
                            onTriggered: win.searchQuery = searchInput.text
                        }
                        onTextChanged: {
                            if (text === "") {
                                mailSearchDebounce.stop();
                                win.searchQuery = "";
                            } else {
                                mailSearchDebounce.restart();
                            }
                        }
                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                            mailSearchDebounce.stop();
                            win.searchQuery = text;
                        }
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } mailSearchDebounce.stop(); text = ""; win.searchOpen = false; }
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                                mailSearchDebounce.stop();
                                text = "";
                                win.searchOpen = false;
                                event.accepted = true;
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => { mouse.accepted = true; mailSearchMenu.open(); }
                        }
                        Platform.Menu {
                            id: mailSearchMenu
                            onAboutToShow: win.menusOpen += 1
                            onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                            Platform.MenuItem { text: qsTr("Cut"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: searchInput.canPaste; onTriggered: searchInput.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: searchInput.text.length > 0; onTriggered: searchInput.selectAll() }
                            Platform.MenuItem { text: qsTr("Clear"); enabled: searchInput.text.length > 0; onTriggered: searchInput.text = "" }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !win.searchOpen
                        onClicked: { win.searchOpen = true; Qt.callLater(() => searchInput.forceActiveFocus()); }
                    }
                }
            }

            // Empty reading pane state matching macOS 26.6.2 Mail ("No Message Selected")
            Text {
                visible: !win.currentMsg.id
                anchors.centerIn: parent
                text: qsTr("No Message Selected")
                font.family: Theme.uiFont
                font.pixelSize: 22
                color: Look.tertiary
                renderType: Text.NativeRendering
            }

            // Active message view
            Flickable {
                visible: !!win.currentMsg.id
                anchors { left: parent.left; right: parent.right; top: topBar.bottom; bottom: parent.bottom; margins: 24; topMargin: 8 }
                contentHeight: msgCol.implicitHeight + 32
                clip: true

                Column {
                    id: msgCol
                    width: parent.width
                    spacing: 14

                    Rectangle {
                        visible: win.showUnsubscribeBanner
                        width: parent.width
                        height: visible ? unsubBanner.implicitHeight + 2 : 0
                        radius: 10
                        color: Look.dark ? "#242222" : "#ffffff"
                        border.width: 1
                        border.color: Look.hairline
                        clip: true
                        UnsubscribeSuggestionPopover {
                            id: unsubBanner
                            objectName: "mailUnsubscribeBanner"
                            x: 1; y: 1
                            width: parent.width - 2
                            dark: Look.dark
                            onIgnored: win.dismissUnsubscribeFor(win.currentMsg.id)
                            onUnsubscribed: win.unsubscribeCurrent()
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 12

                        Rectangle {
                            width: 40; height: 40; radius: 20
                            color: Look.accent
                            Text {
                                anchors.centerIn: parent
                                text: (win.currentMsg.sender || win.currentMsg.from || "M").slice(0, 2).toUpperCase()
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold
                                color: "#ffffff"
                                renderType: Text.NativeRendering
                            }
                        }

                        Column {
                            width: parent.width - 130
                            spacing: 2
                            Text {
                                text: {
                                    const s = win.currentMsg.sender || win.currentMsg.from || qsTr("Unknown Sender");
                                    const f = win.currentMsg.from || "";
                                    return (!Prefs.smartAddresses && f !== "" && f !== s) ? (s + " <" + f + ">") : s;
                                }
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold
                                color: Look.ink
                                renderType: Text.NativeRendering
                            }
                            Text {
                                text: win.currentMsg.subject || qsTr("(No Subject)")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                                color: Look.ink
                                wrapMode: Text.Wrap
                                width: parent.width
                                renderType: Text.NativeRendering
                            }
                            Text {
                                visible: Prefs.headerDetail !== "none" || win.showAllHeaders
                                text: qsTr("To: %1").arg(win.currentMsg.to || "")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.secondary
                                wrapMode: Text.Wrap
                                width: parent.width
                                renderType: Text.NativeRendering
                            }
                            Text {
                                visible: Boolean(win.currentMsg.cc) && (Prefs.headerDetail !== "none" || win.showAllHeaders)
                                text: qsTr("Cc: %1").arg(win.currentMsg.cc || "")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.secondary
                                wrapMode: Text.Wrap
                                width: parent.width
                                renderType: Text.NativeRendering
                            }
                            Column {
                                visible: win.showAllHeaders || Prefs.headerDetail === "all"
                                width: parent.width
                                spacing: 2
                                topPadding: 4
                                Text {
                                    width: parent.width
                                    wrapMode: Text.WrapAnywhere
                                    text: qsTr("From: %1").arg(win.currentMsg.from || win.currentMsg.sender || "")
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: Look.tertiary
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    width: parent.width
                                    wrapMode: Text.WrapAnywhere
                                    text: "Message-ID: <" + (win.currentMsg.id || "") + "@ambrosia.local>"
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: Look.tertiary
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    width: parent.width
                                    wrapMode: Text.WrapAnywhere
                                    text: qsTr("Mailbox: %1").arg(win.currentMsg.mailbox || "inbox")
                                        + (win.currentMsg.category ? ("  ·  " + qsTr("Category: %1").arg(win.currentMsg.category)) : "")
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: Look.tertiary
                                    renderType: Text.NativeRendering
                                }
                            }
                            Column {
                                id: customHeadersCol
                                objectName: "mailCustomHeadersCol"
                                readonly property var customHeaderNames: {
                                    try {
                                        const arr = JSON.parse(String(Prefs.customHeadersJson || "[]"));
                                        return Array.isArray(arr) ? arr : [];
                                    } catch (e) {
                                        return [];
                                    }
                                }
                                readonly property var resolvedHeaders: {
                                    const out = [];
                                    const hdrMap = (win.currentMsg && win.currentMsg.headers && typeof win.currentMsg.headers === "object")
                                        ? win.currentMsg.headers : ({});
                                    for (let i = 0; i < customHeaderNames.length; ++i) {
                                        const name = String(customHeaderNames[i] || "").trim();
                                        if (!name) continue;
                                        const key = name.toLowerCase();
                                        let val = hdrMap[key] !== undefined ? String(hdrMap[key]) : "";
                                        if (val === "") {
                                            if (key === "from") val = String(win.currentMsg.from || win.currentMsg.sender || "");
                                            else if (key === "to") val = String(win.currentMsg.to || "");
                                            else if (key === "cc") val = String(win.currentMsg.cc || "");
                                            else if (key === "subject") val = String(win.currentMsg.subject || "");
                                            else if (key === "list-unsubscribe") val = String(win.currentMsg.listUnsubscribe || "");
                                        }
                                        if (val !== "")
                                            out.push({ name: name, value: val });
                                    }
                                    return out;
                                }
                                readonly property bool hasStoredHeaders: Boolean(win.currentMsg && win.currentMsg.headers && typeof win.currentMsg.headers === "object" && Object.keys(win.currentMsg.headers).length > 0)
                                readonly property bool showMissingHeadersNotice: !win.showAllHeaders && Prefs.headerDetail === "custom"
                                    && customHeaderNames.length > 0 && resolvedHeaders.length === 0 && !hasStoredHeaders
                                visible: !win.showAllHeaders && Prefs.headerDetail === "custom" && (resolvedHeaders.length > 0 || showMissingHeadersNotice)
                                width: parent.width
                                spacing: 2
                                topPadding: 4
                                Repeater {
                                    model: customHeadersCol.resolvedHeaders
                                    Text {
                                        required property var modelData
                                        objectName: "mailCustomHeaderLine_" + modelData.name.toLowerCase()
                                        text: modelData.name + ": " + modelData.value
                                        textFormat: Text.PlainText
                                        font.family: Theme.uiFont; font.pixelSize: 11
                                        color: Look.tertiary
                                        wrapMode: Text.Wrap
                                        width: parent.width
                                        renderType: Text.NativeRendering
                                    }
                                }
                                Text {
                                    objectName: "mailCustomHeadersMissingNotice"
                                    visible: customHeadersCol.showMissingHeadersNotice
                                    text: qsTr("Custom headers aren’t stored for this message.")
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 11
                                    color: Look.tertiary
                                    wrapMode: Text.Wrap
                                    width: parent.width
                                    renderType: Text.NativeRendering
                                }
                            }
                        }

                        Column {
                            spacing: 4
                            Text {
                                anchors.right: parent.right
                                text: win.currentMsg.dateLabel || ""
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: Look.secondary
                                renderType: Text.NativeRendering
                            }
                            Rectangle {
                                visible: win.showRawSource
                                anchors.right: parent.right
                                width: rawBadgeLabel.implicitWidth + 14
                                height: 20
                                radius: 10
                                color: Look.accentSoft
                                Text {
                                    id: rawBadgeLabel
                                    anchors.centerIn: parent
                                    text: qsTr("Raw Source")
                                    font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.DemiBold
                                    color: Look.accent
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: win.showRawSource = false
                                }
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 1; color: Look.hairline }

                    Flow {
                        visible: Array.isArray(win.currentMsg.attachments) && win.currentMsg.attachments.length > 0
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: Array.isArray(win.currentMsg.attachments) ? win.currentMsg.attachments : []
                            Rectangle {
                                required property var modelData
                                readonly property string attName: (modelData && typeof modelData === "object")
                                    ? String(modelData.name || "Attachment")
                                    : String(modelData || "Attachment")
                                readonly property string attPath: (modelData && typeof modelData === "object")
                                    ? String(modelData.path || "")
                                    : String(modelData || "")
                                readonly property string attSize: (modelData && typeof modelData === "object")
                                    ? win.formatAttachmentSize(modelData.size)
                                    : ""
                                height: 28
                                width: Math.min(parent.width, attChipRow.implicitWidth + 20)
                                radius: 8
                                color: attMa.containsMouse ? Look.accentSoft : Look.formPush
                                border.width: 0.75
                                border.color: Look.hairline
                                Accessible.role: Accessible.Button
                                Accessible.name: attName
                                Row {
                                    id: attChipRow
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: attName
                                        textFormat: Text.PlainText
                                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                        color: Look.ink
                                        elide: Text.ElideMiddle
                                        maximumLineCount: 1
                                        renderType: Text.NativeRendering
                                    }
                                    Text {
                                        visible: attSize !== ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: attSize
                                        textFormat: Text.PlainText
                                        font.family: Theme.uiFont; font.pixelSize: 11
                                        color: Look.secondary
                                        renderType: Text.NativeRendering
                                    }
                                }
                                MouseArea {
                                    id: attMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: attPath !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: function(mouse) {
                                        if (attPath === "")
                                            return;
                                        if (mouse.button === Qt.RightButton) {
                                            attChipMenu.attPath = attPath;
                                            attChipMenu.attName = attName;
                                            attChipMenu.open();
                                        } else {
                                            App.openAttachment(attPath);
                                        }
                                    }
                                }
                            }
                        }
                        Rectangle {
                            visible: Array.isArray(win.currentMsg.attachments) && win.currentMsg.attachments.length > 1
                            height: 28
                            width: saveAllLbl.implicitWidth + 20
                            radius: 8
                            color: saveAllMa.containsMouse ? Look.accentSoft : "transparent"
                            border.width: 0.75
                            border.color: Look.hairline
                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Save All Attachments")
                            Text {
                                id: saveAllLbl
                                anchors.centerIn: parent
                                text: qsTr("Save All…")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                color: Look.accent
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: saveAllMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: App.saveAllAttachments(win, win.currentMsg.attachments, Prefs.downloadsFolder)
                            }
                        }
                    }

                    Platform.Menu {
                        id: attChipMenu
                        property string attPath: ""
                        property string attName: ""
                        onAboutToShow: win.menusOpen += 1
                        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                        Platform.MenuItem {
                            text: qsTr("Open Attachment")
                            enabled: attChipMenu.attPath !== ""
                            onTriggered: App.openAttachment(attChipMenu.attPath)
                        }
                        Platform.MenuItem {
                            text: qsTr("Save Attachment…")
                            enabled: attChipMenu.attPath !== ""
                            onTriggered: App.saveAttachment(win, attChipMenu.attPath, attChipMenu.attName, Prefs.downloadsFolder)
                        }
                        Platform.MenuSeparator {}
                        Platform.MenuItem {
                            text: qsTr("Reveal in Files")
                            enabled: attChipMenu.attPath !== ""
                            onTriggered: App.revealAttachment(attChipMenu.attPath)
                        }
                    }

                    Rectangle {
                        width: parent.width
                        implicitHeight: bodyEdit.implicitHeight + (win.lightPaperBody ? 28 : 0)
                        radius: win.lightPaperBody ? 10 : 0
                        color: win.lightPaperBody ? "#ffffff" : "transparent"

                        TextEdit {
                            id: bodyEdit
                            x: win.lightPaperBody ? 14 : 0
                            y: win.lightPaperBody ? 14 : 0
                            width: parent.width - (win.lightPaperBody ? 28 : 0)
                            readOnly: true
                            selectByMouse: true
                            wrapMode: TextEdit.Wrap
                            textFormat: (!win.showRawSource && Prefs.colorQuoted) ? TextEdit.RichText : TextEdit.PlainText
                            text: win.showRawSource ? win.rawSourceFor(win.currentMsg)
                                : (Prefs.colorQuoted ? win.formatQuotedHtml(win.currentMsg.body || "") : (win.currentMsg.body || ""))
                            font.family: win.showRawSource ? Theme.monoFont : win.parsedMessageFont.family
                            font.pixelSize: win.showRawSource ? Math.max(11, win.bodyFontSize - 2) : win.bodyFontSize
                            color: win.lightPaperBody ? "#1c1c1e" : Look.ink
                            selectionColor: Theme.textHighlight
                            selectedTextColor: win.lightPaperBody ? "#1c1c1e" : Look.ink

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onClicked: bodyContextMenu.open()
                            }
                            Platform.Menu {
                                id: bodyContextMenu
                                onAboutToShow: win.menusOpen += 1
                                onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
                                Platform.MenuItem {
                                    readonly property string sel: String(bodyEdit.selectedText || "").trim()
                                    visible: sel !== ""
                                    text: qsTr("Look Up “%1”").arg((sel.length > 22 ? (sel.slice(0, 22) + "…") : sel).replace(/&/g, "&&"))
                                    onTriggered: Qt.openUrlExternally("https://en.wiktionary.org/wiki/" + encodeURIComponent(sel.split(/\s+/)[0]))
                                }
                                Platform.MenuItem {
                                    readonly property string sel: String(bodyEdit.selectedText || "").trim()
                                    visible: sel !== ""
                                    text: qsTr("Search with DuckDuckGo")
                                    onTriggered: Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(sel))
                                }
                                Platform.MenuSeparator { visible: String(bodyEdit.selectedText || "").trim() !== "" }
                                Platform.MenuItem {
                                    text: qsTr("Copy")
                                    enabled: String(bodyEdit.selectedText || "").length > 0
                                    onTriggered: bodyEdit.copy()
                                }
                                Platform.MenuItem {
                                    text: qsTr("Select All")
                                    onTriggered: bodyEdit.selectAll()
                                }
                                Platform.MenuSeparator {}
                                Platform.MenuItem { text: qsTr("Reply"); onTriggered: win.replySelected(false) }
                                Platform.MenuItem { text: qsTr("Reply All"); onTriggered: win.replySelected(true) }
                                Platform.MenuItem { text: qsTr("Forward"); onTriggered: win.forwardSelected() }
                                Platform.MenuSeparator {}
                                Platform.Menu {
                                    title: qsTr("Speech")
                                    Platform.MenuItem {
                                        text: qsTr("Start Speaking")
                                        enabled: win.speechText() !== ""
                                        onTriggered: {
                                            const sel = String(bodyEdit.selectedText || "").trim();
                                            App.speak(sel !== "" ? sel : win.speechText());
                                        }
                                    }
                                    Platform.MenuItem {
                                        text: qsTr("Stop Speaking")
                                        enabled: App.speaking
                                        onTriggered: App.stopSpeaking()
                                    }
                                }
                                Platform.MenuSeparator {}
                                Platform.MenuItem {
                                    text: win.showAllHeaders ? qsTr("Default Headers") : qsTr("All Headers")
                                    checkable: true
                                    checked: win.showAllHeaders
                                    onTriggered: win.showAllHeaders = !win.showAllHeaders
                                }
                                Platform.MenuItem {
                                    text: qsTr("Raw Source")
                                    checkable: true
                                    checked: win.showRawSource
                                    onTriggered: win.showRawSource = !win.showRawSource
                                }
                                Platform.MenuSeparator {}
                                Platform.MenuItem {
                                    text: qsTr("Print…")
                                    onTriggered: win.printSelected()
                                }
                            }
                        }
                    }
                }
            }
        }

        ComposeSheet {
            id: composeSheet
            objectName: "composeSheet"
            visible: false
            hostWindow: win
            onSendRequested: (draftId, to, cc, subject, body, bcc, atts, schedId, accId) => win.queueSend(draftId, to, cc, subject, body, bcc, atts, schedId, accId)
            onScheduleRequested: (draftId, to, cc, subject, body, sendAtMs, bcc, atts, schedId, accId) => win.scheduleEmail(draftId, to, cc, subject, body, sendAtMs, bcc, atts, schedId, accId)
            onSentDirect: (schedId) => win.clearScheduledById(schedId)
            onScheduledEdited: (schedId, draftId, to, cc, subject, body, bcc, atts, accId) => win.updateScheduledEmail(schedId, draftId, to, cc, subject, body, bcc, atts, accId)
            onSendFailed: (draftId, to, cc, subject, body, bcc, reason, atts, schedId, accId) => win.openDeliveryFallbackFor(
                { draftId: draftId, to: to, cc: cc, bcc: bcc || "", subject: subject, body: body, attachments: atts || [], scheduledId: schedId || "", accountId: accId || "" }, reason)
            onCloseCancelled: win.quitAfterCompose = false
            onClosed: {
                if (win.quitAfterCompose) {
                    win.quitAfterCompose = false;
                    Qt.callLater(win.quitHandler);
                }
            }
        }
        // macOS 27 Mail Send Later status pill (0 px when no emails scheduled).
        Rectangle {
            visible: win.scheduledEmails.length > 0 && win.pendingSend === null
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 16; bottomMargin: 16 }
            width: schedMailRow.implicitWidth + 24
            height: 36
            radius: 18
            color: Look.dark ? "#ee2c2a29" : "#f6ffffff"
            border.width: 0.75
            border.color: Look.dark ? "#4c4a48" : "#d4d4d4"
            z: 38

            Row {
                id: schedMailRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property var firstItem: win.scheduledEmails.length > 0 ? win.scheduledEmails[0] : null
                    readonly property int failedCount: win.scheduledEmails.filter(x => x && x.failed).length
                    text: firstItem
                        ? (failedCount > 0
                            ? qsTr("Send Failed (%1/%2)").arg(failedCount).arg(win.scheduledEmails.length)
                            : qsTr("Send Later (%1) · %2").arg(win.scheduledEmails.length).arg(win.localeTime(new Date(firstItem.sendAt))))
                        : ""
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: failedCount > 0 ? (Look.dark ? "#ff6961" : "#d70015") : Look.ink
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property bool isFailed: win.scheduledEmails.length > 0 && Boolean(win.scheduledEmails[0].failed)
                    text: isFailed ? qsTr("Retry") : qsTr("Send Now")
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                    color: Look.accent; renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (win.scheduledEmails.length > 0) win.sendScheduledEmailNow(win.scheduledEmails[0].id)
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Cancel")
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.secondary; renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (win.scheduledEmails.length > 0) win.cancelScheduledEmail(win.scheduledEmails[0].id)
                    }
                }
            }
        }
        // macOS 27 Mail Remind Me Later custom date/time sheet
        Rectangle {
            visible: win.remindMeLaterOpen
            anchors.fill: parent
            color: Look.sheetScrim
            z: 45
            MouseArea { anchors.fill: parent; onClicked: {} }
            Rectangle {
                anchors.centerIn: parent
                width: remindMeLaterSheet.implicitWidth
                height: remindMeLaterSheet.implicitHeight
                radius: 16
                clip: true
                color: Look.sheetFill
                border.width: 1
                border.color: Look.sheetRim
                RemindMeSheet {
                    id: remindMeLaterSheet
                    objectName: "remindMeLaterSheet"
                    anchors.fill: parent
                    title: qsTr("Remind Me")
                    subtitle: qsTr("Set a reminder for when Mail should remind you to reply to this message.")
                    confirmLabel: qsTr("Remind Me")
                    showRemove: false
                    disallowPast: true
                    onScheduled: (y, m, d, h12, min, pm) => win.remindSelectedAt(y, m, d, h12, min, pm)
                    onCancelled: win.remindMeLaterOpen = false
                }
            }
        }
        // Active sync status pill (0 px when idle; surfaces MailStore.statusText while syncing).
        Rectangle {
            id: mailSyncStatusBanner
            objectName: "mailSyncStatusBanner"
            visible: MailStore.syncing && String(MailStore.statusText || "") !== "" && win.saveErrorText === ""
            z: 92
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: (mailOlderNoticeBanner.visible ? 54 : 16) + (mailSkippedLargeBanner.visible ? 38 : 0)
            width: Math.min(parent.width - 32, mailSyncStatusLabel.implicitWidth + 24)
            height: 28
            radius: 10
            clip: true
            color: Look.dark ? "#2c2c2e" : "#f2f2f7"
            border.width: 0.75
            border.color: Look.dark ? "#48484a" : "#d1d1d6"
            Text {
                id: mailSyncStatusLabel
                objectName: "mailSyncStatusLabel"
                anchors.centerIn: parent
                width: Math.min(implicitWidth, Math.max(80, mailSyncStatusBanner.parent.width - 64))
                elide: Text.ElideRight
                text: String(MailStore.statusText || "")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Look.dark ? "#e5e5ea" : "#3a3a3c"
                renderType: Text.NativeRendering
            }
        }
        // Lasting notice for messages over 32 MB that were skipped (sender, subject, size; 0 px when idle).
        Rectangle {
            id: mailSkippedLargeBanner
            objectName: "mailSkippedLargeBanner"
            visible: win.skippedLargeNoticeText !== "" && win.saveErrorText === ""
            z: 93
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: mailOlderNoticeBanner.visible ? 54 : 16
            width: Math.min(parent.width - 32, mailSkippedLargeRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#3b3324" : "#fff7e8"
            border.width: 0.75
            border.color: Look.dark ? "#7d6435" : "#e5c37e"
            Row {
                id: mailSkippedLargeRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "mailSkippedLargeLabel"
                    width: Math.min(implicitWidth, Math.max(80, mailSkippedLargeBanner.parent.width - 120))
                    elide: Text.ElideMiddle
                    text: win.skippedLargeNoticeText
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Look.dark ? "#ffe8bd" : "#6b4708"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    objectName: "mailSkippedLargeDismissBtn"
                    text: qsTr("Dismiss")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#ffd27d" : "#8f5b00"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.dismissedSkippedLargeText = String(MailStore.skippedLargeNotice || "")
                    }
                }
            }
        }
        // Initial-sync cap notice when older messages on the server were omitted (0 px when idle).
        Rectangle {
            id: mailOlderNoticeBanner
            objectName: "mailOlderNoticeBanner"
            visible: win.olderMailNoticeText !== "" && win.saveErrorText === ""
            z: 94
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            width: Math.min(parent.width - 32, mailOlderNoticeRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#2d323b" : "#eef4ff"
            border.width: 0.75
            border.color: Look.dark ? "#4b5a75" : "#b5ccf5"
            Row {
                id: mailOlderNoticeRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "mailOlderNoticeLabel"
                    width: Math.min(implicitWidth, Math.max(80, mailOlderNoticeBanner.parent.width - 210))
                    elide: Text.ElideMiddle
                    text: win.olderMailNoticeText
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Look.dark ? "#dce8ff" : "#1c3f7a"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Text {
                    id: mailLoadOlderBtn
                    objectName: "mailLoadOlderBtn"
                    text: MailStore.syncing ? qsTr("Loading…") : qsTr("Load Older")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    opacity: MailStore.syncing ? 0.5 : 1.0
                    color: Look.dark ? "#9bc0ff" : "#0059c9"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        enabled: !MailStore.syncing
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: MailStore.loadOlderMessages()
                    }
                }
                Text {
                    text: qsTr("Dismiss")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Look.dark ? "#9bc0ff" : "#0059c9"
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.dismissedOlderNoticeText = String(MailStore.olderMailNotice || "")
                    }
                }
            }
        }
        // Mail storage error banner (0 px when idle).
        Rectangle {
            id: mailSaveErrorBanner
            objectName: "mailSaveErrorBanner"
            visible: win.saveErrorText !== ""
            z: 95
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            width: Math.min(parent.width - 32, mailSaveErrorRow.implicitWidth + 24)
            height: 32
            radius: 10
            clip: true
            color: Look.dark ? "#542222" : "#fdecec"
            border.width: 0.75
            border.color: Look.dark ? "#a84444" : "#d98282"
            Row {
                id: mailSaveErrorRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    objectName: "mailSaveErrorLabel"
                    width: Math.min(implicitWidth, Math.max(80, mailSaveErrorBanner.parent.width - 120))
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
        // macOS 27 Mail Remind Me confirmation pill (0 px when idle).
        Rectangle {
            visible: win.remindToastText !== ""
            anchors {
                right: parent.right
                bottom: parent.bottom
                rightMargin: 16
                bottomMargin: 16
            }
            width: Math.min(Math.max(80, parent.width - 32), remToastLbl.implicitWidth + 24)
            height: 32
            radius: 16
            color: Look.dark ? "#ee2c2a29" : "#f6ffffff"
            border.width: 0.75
            border.color: Look.dark ? "#4c4a48" : "#d4d4d4"
            z: 38
            Text {
                id: remToastLbl
                anchors.centerIn: parent
                width: Math.min(implicitWidth, Math.max(0, parent.width - 24))
                elide: Text.ElideRight
                text: win.remindToastText
                textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                color: Look.ink
                renderType: Text.NativeRendering
            }
        }
        // macOS 27 Mail Undo Send live countdown banner (0 px when idle).
        Rectangle {
            id: undoSendBanner
            visible: win.pendingSend !== null
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 16; bottomMargin: 16 }
            width: undoSendRow.implicitWidth + 24
            height: 36
            radius: 18
            color: Look.dark ? "#ee2c2a29" : "#f6ffffff"
            border.width: 0.75
            border.color: Look.dark ? "#4c4a48" : "#d4d4d4"
            z: 38

            Row {
                id: undoSendRow
                anchors.centerIn: parent
                spacing: 10
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Sending message… %1s").arg(win.pendingSendRemaining)
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    font.features: ({ "tnum": 1 })
                    color: Look.ink
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    width: undoLbl.implicitWidth + 16; height: 22; radius: 11
                    color: Look.accent
                    Text {
                        id: undoLbl
                        anchors.centerIn: parent
                        text: qsTr("Undo Send")
                        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: win.undoPendingSend()
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Send Now")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                    color: Look.secondary
                    renderType: Text.NativeRendering
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: win.flushPendingSend()
                    }
                }
            }
        }
        AccountSheet { id: accountSheet; visible: false }
        NewMailboxSheet {
            id: newMailboxSheet
            visible: false
            onCreated: (loc, name) => win.createCustomMailbox(loc, name)
        }
        SmartMailboxSheet {
            id: smartMailboxSheet
            visible: false
            onCreated: (name, matchMode, rules, includeTrash, includeSent) => win.createSmartMailbox(name, matchMode, rules, includeTrash, includeSent)
            onUpdated: (id, name, matchMode, rules, includeTrash, includeSent) => win.updateSmartMailbox(id, name, matchMode, rules, includeTrash, includeSent)
        }
        ConnectionDoctorSheet { id: connectionDoctorSheet; visible: false }
        PreviousRecipientsSheet { id: previousRecipientsSheet; visible: false }
        NewFavoriteSheet {
            id: newFavoriteSheet
            visible: false
            onAdded: mailboxName => win.addFavoriteByName(mailboxName)
        }
        DeliveryFallbackSheet {
            id: deliveryFallbackSheet
            visible: false
            onOpenConnectionDoctor: connectionDoctorSheet.open()
            onOpenSmtpSettings: Preferences.show("Mail", "SettingsWindow")
            onEditMessage: {
                const f = win.failedSend;
                win.failedSend = null;
                if (f)
                    composeSheet.openWith(f.to, f.subject, f.body, f.draftId, f.cc, f.bcc || "", f.attachments || [], "", f.scheduledId || "", f.accountId || "");
                else
                    win.openCompose("", "", "", "");
            }
            onTryLater: {
                const f = win.failedSend;
                win.failedSend = null;
                if (f) {
                    MailStore.saveDraft(f.draftId || "", f.to || "", f.cc || "", f.subject || "", f.body || "", f.bcc || "", f.attachments || [], f.accountId || "");
                    win.remindToastText = qsTr("Message saved to Drafts for later delivery");
                    remindToastTimer.restart();
                }
            }
            onRetryWithServer: (serverName) => {
                const f = win.failedSend;
                if (!f) return;
                const acc = f.accountId || Prefs.sendFromAccount;
                const dId = f.draftId || MailStore.saveDraft("", f.to || "", f.cc || "", f.subject || "", f.body || "", f.bcc || "", f.attachments || [], acc);
                f.draftId = dId;
                const err = MailStore.sendMessage(dId, f.to || "", f.cc || "", f.subject || "", f.body || "", f.bcc || "", f.attachments || [], acc);
                if (err !== "") {
                    deliveryFallbackSheet.open(err);
                } else {
                    const schedId = f.scheduledId || "";
                    win.failedSend = null;
                    win.clearScheduledById(schedId);
                    win.remindToastText = serverName ? qsTr("Sent via %1").arg(serverName) : qsTr("Message sent");
                    remindToastTimer.restart();
                }
            }
        }
        OutOfOfficeSheet { id: outOfOfficeSheet; visible: false }
        ImapQuotaSheet {
            id: imapQuotaSheet
            visible: false
            onShowMessages: function(mailboxName) {
                const lower = String(mailboxName || "").toLowerCase();
                if (["inbox", "sent", "drafts", "archive", "junk", "trash"].indexOf(lower) >= 0)
                    win.mailbox = lower;
                else if (mailboxName)
                    win.mailbox = mailboxName;
                win.selectedId = "";
            }
        }
        DynamicErrorSheet {
            id: dynamicErrorSheet
            visible: false
            onHelpRequested: {
                dynamicErrorSheet.dismiss();
                connectionDoctorSheet.open();
            }
        }
        TrackingProtectionSheet { id: trackingProtectionSheet; visible: false }
        PrintingProgressSheet { id: printingProgressSheet; anchors.fill: parent; window: win }

        // Mailbox ▸ Go to Mailbox… (⌥⌘J) Spotlight-style quick switcher
        Item {
            id: openMailboxOverlay
            objectName: "openMailboxOverlay"
            anchors.fill: parent
            visible: false
            z: 90
            property int selectedIndex: 0
            readonly property var matches: win.quickMailboxMatches(openMailboxBar.queryText)
            onMatchesChanged: {
                if (selectedIndex >= matches.length)
                    selectedIndex = Math.max(0, matches.length - 1);
            }
            function commitCurrent() {
                if (matches.length === 0) return;
                const idx = Math.max(0, Math.min(selectedIndex, matches.length - 1));
                win.selectMailbox(matches[idx].id);
                openMailboxOverlay.visible = false;
            }
            Shortcut {
                sequences: ["Escape", "Ctrl+.", "Meta+."]
                enabled: (openMailboxOverlay.visible) && !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing)
                onActivated: openMailboxOverlay.visible = false
            }
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, Look.dark ? 0.25 : 0.12)
                MouseArea {
                    anchors.fill: parent
                    onClicked: openMailboxOverlay.visible = false
                }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 84
                width: openMailboxBar.implicitWidth
                height: openMailboxBar.implicitHeight + (openMailboxOverlay.matches.length > 0 ? Math.min(6, openMailboxOverlay.matches.length) * 28 + 8 : 0)
                radius: 12
                clip: true
                color: Look.dark ? "#282828" : "#f0f0f0"
                border.width: 0.5
                border.color: Look.dark ? "#4a4a4a" : "#c8c8c8"

                OpenMailboxQuicklyBar {
                    id: openMailboxBar
                    objectName: "openMailboxQuicklyBar"
                    width: parent.width
                    dark: Look.dark
                    onQueryTextChanged: {
                        openMailboxOverlay.selectedIndex = 0;
                        quickMailboxList.positionViewAtBeginning();
                    }
                    onCancelled: openMailboxOverlay.visible = false
                    onMoveDelta: (d) => {
                        if (openMailboxOverlay.matches.length === 0) return;
                        openMailboxOverlay.selectedIndex = (openMailboxOverlay.selectedIndex + d + openMailboxOverlay.matches.length) % openMailboxOverlay.matches.length;
                        quickMailboxList.positionViewAtIndex(openMailboxOverlay.selectedIndex, ListView.Contain);
                    }
                    onAccepted: openMailboxOverlay.commitCurrent()
                }
                ListView {
                    id: quickMailboxList
                    objectName: "quickMailboxList"
                    y: openMailboxBar.implicitHeight + 2
                    width: parent.width
                    height: Math.min(6, openMailboxOverlay.matches.length) * 28
                    clip: true
                    model: openMailboxOverlay.matches
                    delegate: Rectangle {
                        objectName: "quickMailboxRow_" + modelData.id
                        required property var modelData
                        required property int index
                        width: ListView.view.width
                        height: 28
                        color: index === openMailboxOverlay.selectedIndex ? Theme.accent.bg : "transparent"
                        Text {
                            x: 16
                            width: Math.max(0, parent.width - 32)
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                            textFormat: Text.PlainText
                            color: index === openMailboxOverlay.selectedIndex ? "#ffffff" : (Look.dark ? "#fbfbfb" : "#050505")
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                openMailboxOverlay.selectedIndex = index;
                                openMailboxOverlay.commitCurrent();
                            }
                        }
                    }
                }
            }
        }

        // Floating pill while dragging a message to a sidebar mailbox.
        Rectangle {
            id: mailDragGhost
            objectName: "mailDragGhost"
            visible: win.dragMsgId !== ""
            x: Math.max(8, Math.min(frame.width - width - 8, win.dragGhostX))
            y: Math.max(8, Math.min(frame.height - height - 8, win.dragGhostY))
            width: Math.min(240, mailGhostRow.implicitWidth + 20)
            height: 28
            radius: 14
            color: Look.dark ? Qt.rgba(0.18, 0.18, 0.20, 0.94) : Qt.rgba(1, 1, 1, 0.95)
            border.width: 1
            border.color: win.dragTargetKey !== "" ? Look.accent : Look.hairline
            z: 950
            Row {
                id: mailGhostRow
                anchors.centerIn: parent
                spacing: 6
                Glyph {
                    name: win.dragTargetKey === "flagged" ? "flag" : "inbox"
                    width: 13; height: 13
                    color: win.dragTargetKey !== "" ? Look.accent : Look.secondary
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: win.dragMsgSubject || qsTr("(No Subject)")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    color: Look.ink
                    elide: Text.ElideRight
                    width: Math.min(190, implicitWidth)
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }
        }

        DropArea {
            id: mailWindowDropArea
            objectName: "mailWindowDropArea"
            anchors.fill: parent
            enabled: !composeSheet.visible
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
            onEntered: function(drag) {
                const fmts = drag.formats || [];
                const hasUri = drag.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) { drag.accepted = false; return; }
                const urls = drag.urls || [];
                drag.accepted = urls.length === 0 || urls.some(u => String(u).startsWith("file://"));
            }
            onDropped: function(drop) {
                const fmts = drop.formats || [];
                const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) return;
                const attachPaths = [];
                let imported = 0;
                let firstImportErr = "";
                const importTarget = (win.mailbox === "inbox" || win.mailbox === "archive" || win.mailbox === "junk" || win.mailbox === "trash" || win.mailbox.startsWith("custom:"))
                    ? win.mailbox : "inbox";
                const urls = dropFileUrls(drop);
                for (let i = 0; i < urls.length; ++i) {
                    const raw = urls[i];
                    if (!raw.startsWith("file://")) continue;
                    const local = App.mailFilePath(raw);
                    if (local === "") continue;
                    const low = local.toLowerCase();
                    if (low.endsWith(".eml")) {
                        if (MailStore.importEmlFile(local, importTarget) !== "")
                            imported++;
                        else if (firstImportErr === "")
                            firstImportErr = String(MailStore.lastImportError || qsTr("The message could not be imported."));
                    } else if (low.endsWith(".mbox")) {
                        const n = MailStore.importMboxFile(local, importTarget);
                        imported += n;
                        if (n === 0 && firstImportErr === "")
                            firstImportErr = String(MailStore.lastImportError || qsTr("No valid Mail messages were found."));
                    } else {
                        attachPaths.push(local);
                    }
                }
                if (imported > 0) {
                    win.remindToastText = imported === 1 ? qsTr("Imported 1 message") : qsTr("Imported %1 messages").arg(imported);
                    remindToastTimer.restart();
                } else if (firstImportErr !== "") {
                    win.remindToastText = firstImportErr;
                    remindToastTimer.restart();
                }
                if (attachPaths.length > 0)
                    composeSheet.openWith("", "", "", "", "", "", attachPaths);
                if (imported > 0 || attachPaths.length > 0)
                    drop.acceptProposedAction();
            }
        }
        Rectangle {
            objectName: "mailFileDropRing"
            visible: mailWindowDropArea.containsDrag
            anchors.fill: parent
            anchors.margins: 3
            radius: Math.max(0, win.corner - 2)
            color: Qt.alpha(Look.accent, 0.06)
            border.width: 2
            border.color: Look.accent
            z: 940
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
