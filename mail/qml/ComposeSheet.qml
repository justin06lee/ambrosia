import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Mail
import "mathnotes.mjs" as MathNotes

// macOS 26 Mail Compose overlay sheet (To, Cc, Subject, Body, Save Draft, Send).
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property string draftId: ""
    property string scheduledId: ""
    property string accountId: ""
    property string initialTo: ""
    property string initialCc: ""
    property string initialBcc: ""
    property string initialSubject: ""
    property string initialBody: ""
    property var initialAttachments: []
    property string errorText: ""
    property bool fromMenuOpen: false
    property bool sendLaterMenuOpen: false
    readonly property var configuredAccounts: MailStore.accounts || []
    readonly property bool accountMissing: {
        const id = String(accountId || "").trim();
        if (id === "" || id === "auto") return false;
        return !configuredAccounts.some(a => a && String(a.id || "") === id);
    }
    readonly property bool showFromRow: configuredAccounts.length > 1 || accountMissing
    readonly property string activeFromLabel: {
        const id = String(accountId || "").trim();
        const list = configuredAccounts;
        if (accountMissing)
            return "Account Removed — Choose Account…";
        let hit = null;
        if (id !== "" && id !== "auto")
            hit = list.find(a => a && String(a.id || "") === id);
        if (!hit && list.length > 0)
            hit = list[0];
        if (!hit)
            return "No Account Configured";
        const nm = String(hit.name || "").trim();
        const em = String(hit.email || "").trim();
        return (nm && em && nm.toLowerCase() !== em.toLowerCase()) ? (nm + " <" + em + ">") : (em || nm || String(hit.id));
    }
    property bool closeConfirmOpen: false
    property bool customScheduleOpen: false
    property bool plainFormat: Prefs.messageFormat === "plain"
    property var attachments: []
    property var hostWindow: null
    function parseFontSpec(spec, fallbackFamily, fallbackSize) {
        const s = String(spec || "").trim();
        const m = s.match(/^(.*?)\s+(\d+(?:\.\d+)?)$/);
        if (m) {
            const sz = Math.max(9, Math.min(36, Math.round(Number(m[2]))));
            return { family: m[1].trim() || fallbackFamily, size: sz };
        }
        return { family: s || fallbackFamily, size: fallbackSize };
    }
    signal sendRequested(string draftId, string to, string cc, string subject, string body, string bcc, var attachments, string scheduledId, string accountId)
    signal scheduleRequested(string draftId, string to, string cc, string subject, string body, real sendAtMs, string bcc, var attachments, string scheduledId, string accountId)
    signal sendFailed(string draftId, string to, string cc, string subject, string body, string bcc, string reason, var attachments, string scheduledId, string accountId)
    signal sentDirect(string scheduledId)
    signal scheduledEdited(string scheduledId, string draftId, string to, string cc, string subject, string body, string bcc, var attachments, string accountId)
    signal closeCancelled()
    signal closed()

    function addAttachments(paths) {
        if (!Array.isArray(paths) || paths.length === 0) return;
        const next = attachments.slice();
        for (let i = 0; i < paths.length; ++i) {
            const p = String(paths[i] || "").trim();
            if (p !== "" && next.indexOf(p) < 0)
                next.push(p);
        }
        attachments = next;
    }
    function removeAttachment(path) {
        attachments = attachments.filter(p => p !== path);
    }
    function attachmentLabel(path) {
        const s = String(path || "");
        const idx = s.lastIndexOf("/");
        return idx >= 0 ? s.slice(idx + 1) : s;
    }

    Connections {
        target: App
        function onAttachmentsChosen(paths) {
            if (sheet.visible)
                sheet.addAttachments(paths);
        }
    }

    function triggerSchedule(preset) {
        sendLaterMenuOpen = false;
        if (toField.text.trim() === "" && ccField.text.trim() === "" && bccField.text.trim() === "") {
            sheet.errorText = qsTr("Enter at least one recipient.");
            return;
        }
        if (preset === "custom") {
            const now = new Date();
            const def = new Date(now.getTime() + 60 * 60000);
            sendLaterPicker.todayYear = now.getFullYear();
            sendLaterPicker.todayMonth = now.getMonth() + 1;
            sendLaterPicker.todayDay = now.getDate();
            sendLaterPicker.year = def.getFullYear();
            sendLaterPicker.month = def.getMonth() + 1;
            sendLaterPicker.selectedDay = def.getDate();
            const h24 = def.getHours();
            sendLaterPicker.isPM = h24 >= 12;
            const h12 = h24 % 12;
            sendLaterPicker.hour12 = h12 === 0 ? 12 : h12;
            sendLaterPicker.minute = def.getMinutes();
            sheet.customScheduleOpen = true;
            sendLaterPicker.forceActiveFocus();
            return;
        }
        const now = new Date();
        let targetMs = now.getTime() + 15 * 60000;
        if (preset === "1h") {
            targetMs = now.getTime() + 60 * 60000;
        } else if (preset === "tonight") {
            const d = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 21, 0, 0, 0);
            if (d.getTime() <= now.getTime() + 60000) d.setDate(d.getDate() + 1);
            targetMs = d.getTime();
        } else if (preset === "tomorrow") {
            const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 8, 0, 0, 0);
            targetMs = d.getTime();
        }
        sheet.scheduleAtEpoch(targetMs);
    }

    function scheduleAtEpoch(targetMs) {
        if (!Number.isFinite(targetMs) || targetMs <= Date.now()) {
            sendLaterPicker.validationError = qsTr("Choose a future date and time.");
            sheet.errorText = qsTr("Choose a future date and time.");
            return false;
        }
        sheet.customScheduleOpen = false;
        sheet.scheduleRequested(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text, targetMs, bccField.text, sheet.attachments.slice(), sheet.scheduledId, sheet.accountId);
        sheet.scheduledId = "";
        sheet.visible = false;
        sheet.closed();
        return true;
    }

    anchors.fill: parent
    color: Look.sheetScrim
    z: 40

    function hasExternalAddress(raw) {
        if (!Prefs.markExternalDomains) return false;
        const allowed = String(Prefs.internalDomains || "").split(/[\s,;]+/).map(s => s.trim().toLowerCase().replace(/^@/, "")).filter(Boolean);
        if (allowed.length === 0) return false;
        const addrs = String(raw || "").split(/[,;]+/).map(s => s.trim()).filter(Boolean);
        for (let i = 0; i < addrs.length; i++) {
            const m = addrs[i].match(/@([^\s>,;]+)/);
            if (!m) continue;
            const dom = m[1].toLowerCase();
            if (!allowed.some(a => dom === a || dom.endsWith("." + a)))
                return true;
        }
        return false;
    }

    function openWith(toAddr, subj, bodyText, dId, ccAddr, bccAddr, attPaths, forceFormat, schedId, accId) {
        draftId = dId || "";
        scheduledId = schedId || "";
        accountId = accId || "";
        toField.text = toAddr || "";
        ccField.text = ccAddr || "";
        bccField.text = bccAddr || "";
        subjField.text = subj || "";
        bodyEdit.text = bodyText || "";
        plainFormat = forceFormat === "plain" ? true
            : (forceFormat === "rich" ? false : Prefs.messageFormat === "plain");
        attachments = Array.isArray(attPaths)
            ? attPaths.map(a => (a && typeof a === "object") ? String(a.path || "") : String(a || "")).filter(Boolean)
            : [];
        initialTo = toField.text;
        initialCc = ccField.text;
        initialBcc = bccField.text;
        initialSubject = subjField.text;
        initialBody = bodyEdit.text;
        initialAttachments = attachments.slice();
        errorText = "";
        fromMenuOpen = false;
        sendLaterMenuOpen = false;
        closeConfirmOpen = false;
        customScheduleOpen = false;
        visible = true;
        Qt.callLater(() => (toAddr ? bodyEdit : toField).forceActiveFocus());
    }

    function hasEdits() {
        if (toField.text !== initialTo || ccField.text !== initialCc || bccField.text !== initialBcc
            || subjField.text !== initialSubject || bodyEdit.text !== initialBody)
            return true;
        const orig = Array.isArray(initialAttachments) ? initialAttachments : [];
        const cur = Array.isArray(attachments) ? attachments : [];
        if (orig.length !== cur.length)
            return true;
        for (let i = 0; i < cur.length; ++i) {
            if (cur[i] !== orig[i])
                return true;
        }
        return false;
    }

    function openAddLink() {
        const sel = bodyEdit.selectedText.trim();
        const isUrl = /^https?:\/\/|^mailto:/i.test(sel);
        linkSheet.open(isUrl ? sel : "", isUrl);
    }

    function applyLink(url) {
        const clean = url.trim();
        if (clean === "") return;
        const start = bodyEdit.selectionStart;
        const end = bodyEdit.selectionEnd;
        if (end > start) {
            const label = bodyEdit.selectedText;
            const replacement = (/^https?:\/\/|^mailto:/i.test(label.trim())) ? clean : (label + " (" + clean + ")");
            bodyEdit.remove(start, end);
            bodyEdit.insert(start, replacement);
        } else {
            bodyEdit.insert(bodyEdit.cursorPosition, clean);
        }
        bodyEdit.forceActiveFocus();
    }

    function removeLink() {
        const start = bodyEdit.selectionStart;
        const end = bodyEdit.selectionEnd;
        if (end > start)
            bodyEdit.remove(start, end);
        bodyEdit.forceActiveFocus();
    }

    function saveDraftAndClose() {
        const atts = sheet.attachments.slice();
        const acc = sheet.accountId || Prefs.sendFromAccount;
        const savedDraft = MailStore.saveDraft(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, atts, acc);
        if (!savedDraft) {
            sheet.closeConfirmOpen = false;
            sheet.closeCancelled();
            return false;
        }
        sheet.draftId = savedDraft;
        if (sheet.scheduledId !== "")
            sheet.scheduledEdited(sheet.scheduledId, savedDraft, toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, atts, sheet.accountId);
        sheet.closeConfirmOpen = false;
        sheet.scheduledId = "";
        sheet.visible = false;
        sheet.closed();
        return true;
    }

    function discardAndClose() {
        sheet.closeConfirmOpen = false;
        sheet.scheduledId = "";
        sheet.visible = false;
        sheet.closed();
    }

    // Matches macOS Mail: closing an edited message asks Save / Don't Save / Cancel
    // rather than silently overwriting the scheduled message or losing edits.
    function closeWithoutSending() {
        if (sheet.hasEdits()) {
            sheet.closeConfirmOpen = true;
            return;
        }
        sheet.discardAndClose();
    }

    function sendNow() {
        sheet.sendLaterMenuOpen = false;
        if (toField.text.trim() === "" && ccField.text.trim() === "" && bccField.text.trim() === "") {
            sheet.errorText = qsTr("Enter at least one recipient.");
            toField.forceActiveFocus();
            return;
        }
        const atts = sheet.attachments.slice();
        const schedId = sheet.scheduledId || "";
        const acc = sheet.accountId || Prefs.sendFromAccount;
        const ensuredDraft = sheet.draftId || MailStore.saveDraft("", toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, atts, acc);
        sheet.draftId = ensuredDraft;
        if (Prefs.undoSendDelay > 0) {
            sheet.sendRequested(ensuredDraft, toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, atts, schedId, acc);
            sheet.scheduledId = "";
            sheet.visible = false;
            sheet.closed();
            return;
        }
        const err = MailStore.sendMessage(ensuredDraft, toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, atts, acc);
        if (err !== "") {
            sheet.scheduledId = "";
            sheet.visible = false;
            sheet.closed();
            sheet.sendFailed(ensuredDraft, toField.text, ccField.text, subjField.text, bodyEdit.text, bccField.text, err, atts, schedId, acc);
            return;
        }
        sheet.scheduledId = "";
        sheet.visible = false;
        sheet.sentDirect(schedId);
        sheet.closed();
    }

    Shortcut {
        sequences: ["Ctrl+Shift+A", "Meta+Shift+A"]
        enabled: sheet.visible && !linkSheet.visible
        onActivated: App.chooseAttachments(sheet.hostWindow)
    }

    Shortcut {
        sequences: ["Ctrl+K", "Meta+K"]
        enabled: sheet.visible && !linkSheet.visible
        onActivated: sheet.openAddLink()
    }
    Shortcut {
        sequences: ["Ctrl+Shift+D", "Meta+Shift+D"]
        enabled: sheet.visible && !linkSheet.visible
        onActivated: sheet.sendNow()
    }
    Shortcut {
        sequences: ["Ctrl+S", "Meta+S"]
        enabled: sheet.visible && !linkSheet.visible
        onActivated: sheet.saveDraftAndClose()
    }
    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !linkSheet.visible && !sheet.customScheduleOpen
        onActivated: {
            if (sheet.closeConfirmOpen) { sheet.closeConfirmOpen = false; sheet.closeCancelled(); }
            else if (sheet.fromMenuOpen) sheet.fromMenuOpen = false;
            else if (sheet.sendLaterMenuOpen) sheet.sendLaterMenuOpen = false;
            else sheet.closeWithoutSending();
        }
    }

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 560
        height: 440
        radius: 16
        color: Look.sheetFill
        border.width: 1
        border.color: Look.sheetRim

        Column {
            anchors { fill: parent; margins: 20 }
            spacing: 10

            Item {
                width: parent.width; height: 28
                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("New Message")
                    font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                    color: Look.ink
                    renderType: Text.NativeRendering
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Rectangle {
                        width: 68; height: 24; radius: 12
                        color: Look.formPush
                        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                        border.color: Look.fieldRim
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Attach Files")
                        Text { anchors.centerIn: parent; text: qsTr("Attach…"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: App.chooseAttachments(sheet.hostWindow) }
                    }
                    Rectangle {
                        width: 72; height: 24; radius: 12
                        color: Look.formPush
                        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                        border.color: Look.fieldRim
                        Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: sheet.closeWithoutSending() }
                    }
                    Rectangle {
                        width: 86; height: 24; radius: 12
                        color: Look.formPush
                        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                        border.color: Look.fieldRim
                        Text { anchors.centerIn: parent; text: qsTr("Save Draft"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: sheet.saveDraftAndClose()
                        }
                    }
                    Rectangle {
                        id: sendSplit
                        width: 90; height: 24; radius: 12
                        color: Look.accent
                        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                        border.color: Look.fieldRim
                        Text {
                            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                            text: qsTr("Send")
                            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; right: sendDiv.left }
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sheet.sendNow()
                        }
                        Rectangle {
                            id: sendDiv
                            anchors { right: parent.right; rightMargin: 24; verticalCenter: parent.verticalCenter }
                            width: 1; height: 14
                            color: Qt.rgba(1, 1, 1, 0.30)
                        }
                        Text {
                            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                            text: "▾"
                            font.family: Theme.uiFont; font.pixelSize: 11; color: "#ffffff"; renderType: Text.NativeRendering
                        }
                        MouseArea {
                            objectName: "sendLaterChevron"
                            anchors { left: sendDiv.right; right: parent.right; top: parent.top; bottom: parent.bottom }
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sheet.sendLaterMenuOpen = !sheet.sendLaterMenuOpen
                        }
                    }
                }
            }

            component FieldRow: Item {
                id: fr
                property alias label: lbl.text
                property alias input: ti
                property bool warning: false
                signal accepted()
                width: parent.width; height: 30
                Text { id: lbl; anchors.left: parent.left; width: 62; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.secondary; renderType: Text.NativeRendering }
                TextInput {
                    id: ti
                    anchors { left: lbl.right; right: parent.right; verticalCenter: parent.verticalCenter }
                    font.family: Theme.uiFont; font.pixelSize: 13; color: fr.warning ? (Look.dark ? "#ff453a" : "#ff3b30") : Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } fr.accepted(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } fr.accepted(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                ti.forceActiveFocus();
                                frCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: frCtxMenu
                        onAboutToShow: if (sheet.hostWindow) sheet.hostWindow.menusOpen += 1
                        onAboutToHide: if (sheet.hostWindow) sheet.hostWindow.menusOpen = Math.max(0, sheet.hostWindow.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Cut"); enabled: ti.selectedText.length > 0; onTriggered: ti.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: ti.selectedText.length > 0; onTriggered: ti.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: ti.canPaste; onTriggered: ti.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: ti.text.length > 0; onTriggered: ti.selectAll() }
                    }
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: Look.hairline }
            }

            FieldRow {
                id: toRow; label: qsTr("To:"); warning: sheet.hasExternalAddress(text); property alias text: toRow.input.text
                onAccepted: {
                    if (contactDrop.matches.length > 0 && toRow.text.trim() !== contactDrop.matches[0].email)
                        toRow.input.text = contactDrop.matches[0].email;
                    subjRow.input.forceActiveFocus();
                }
            }
            // Live CardDAV iCloud Contacts autocomplete dropdown under To:
            Rectangle {
                id: contactDrop
                readonly property var matches: toRow.input.activeFocus ? MailStore.searchContacts(toRow.text) : []
                visible: matches.length > 0
                width: parent.width
                height: matches.length * 30 + 8
                radius: 10
                color: Look.sheetFill
                border.width: 1
                border.color: Look.sheetRim
                z: 10

                Column {
                    anchors { fill: parent; margins: 4 }
                    Repeater {
                        model: contactDrop.matches
                        Rectangle {
                            required property var modelData
                            width: parent.width; height: 30; radius: 6
                            color: cma.containsMouse ? Look.accent : "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                spacing: 8
                                Text {
                                    text: modelData.name || modelData.email || ""
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                                    color: cma.containsMouse ? "#ffffff" : Look.ink
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    text: modelData.email ? ("<" + modelData.email + ">") : ""
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 12
                                    color: cma.containsMouse ? "#e6ffffff" : Look.secondary
                                    elide: Text.ElideRight
                                    renderType: Text.NativeRendering
                                }
                            }
                            MouseArea {
                                id: cma
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    toRow.input.text = modelData.email;
                                    subjRow.input.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
            FieldRow { id: ccRow; label: qsTr("Cc:"); warning: sheet.hasExternalAddress(text); property alias text: ccRow.input.text; onAccepted: subjRow.input.forceActiveFocus() }
            FieldRow { id: bccRow; visible: bccRow.text !== "" || (Prefs.autoCopySelf && Prefs.autoCopyKind === "bcc"); label: qsTr("Bcc:"); warning: sheet.hasExternalAddress(text); property alias text: bccRow.input.text; onAccepted: subjRow.input.forceActiveFocus() }
            FieldRow { id: subjRow; label: qsTr("Subject:"); property alias text: subjRow.input.text; onAccepted: bodyEdit.forceActiveFocus() }
            Item {
                id: fromRow
                objectName: "composeFromRow"
                visible: sheet.showFromRow
                width: parent.width
                height: visible ? 30 : 0
                z: 12
                Text {
                    id: fromLbl
                    anchors.left: parent.left
                    width: 62
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("From:")
                    font.family: Theme.uiFont; font.pixelSize: 13; color: Look.secondary
                    renderType: Text.NativeRendering
                }
                Rectangle {
                    id: fromBtn
                    objectName: "composeFromPopup"
                    anchors { left: fromLbl.right; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: 24; radius: 6
                    color: fromMa.containsMouse ? Look.formPush : "transparent"
                    Text {
                        anchors { left: parent.left; leftMargin: 4; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
                        text: sheet.activeFromLabel
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.family: Theme.uiFont; font.pixelSize: 13
                        color: sheet.accountMissing ? (Look.dark ? "#ff453a" : "#ff3b30") : Look.ink
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        text: "▾"
                        font.family: Theme.uiFont; font.pixelSize: 11; color: Look.secondary
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: fromMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sheet.fromMenuOpen = !sheet.fromMenuOpen
                    }
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: Look.hairline }

                Rectangle {
                    id: fromMenu
                    objectName: "composeFromMenu"
                    visible: sheet.fromMenuOpen && sheet.configuredAccounts.length > 0
                    anchors.left: fromBtn.left
                    y: fromBtn.y + fromBtn.height + 2
                    width: fromBtn.width
                    height: fromMenuCol.implicitHeight + 8
                    radius: 8
                    z: 30
                    color: Look.sheetFill
                    border.width: 1
                    border.color: Look.sheetRim
                    Column {
                        id: fromMenuCol
                        anchors.left: parent.left; anchors.leftMargin: 4
                        anchors.right: parent.right; anchors.rightMargin: 4
                        y: 4
                        Repeater {
                            model: sheet.configuredAccounts
                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                objectName: "composeFromOpt_" + index
                                width: parent.width; height: 26; radius: 5
                                color: optMa.containsMouse ? Look.accent : "transparent"
                                Text {
                                    anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    text: {
                                        const nm = String((modelData && modelData.name) || "").trim();
                                        const em = String((modelData && modelData.email) || "").trim();
                                        return (nm && em && nm.toLowerCase() !== em.toLowerCase()) ? (nm + " <" + em + ">") : (em || nm);
                                    }
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    font.family: Theme.uiFont; font.pixelSize: 12
                                    color: optMa.containsMouse ? "#ffffff" : Look.ink
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    id: optMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        sheet.accountId = String((modelData && modelData.id) || "");
                                        sheet.errorText = "";
                                        sheet.fromMenuOpen = false;
                                    }
                                }
                            }
                        }
                    }
                }
            }

            property alias toField: toRow.input
            property alias ccField: ccRow.input
            property alias bccField: bccRow.input
            property alias subjField: subjRow.input

            Text {
                visible: sheet.errorText !== ""
                text: sheet.errorText
                textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"
                renderType: Text.NativeRendering
            }

            Flickable {
                visible: sheet.attachments.length > 0
                width: parent.width
                height: 28
                contentWidth: attRow.implicitWidth
                contentHeight: 28
                clip: true
                Row {
                    id: attRow
                    spacing: 6
                    anchors.verticalCenter: parent.verticalCenter
                    Repeater {
                        model: sheet.attachments
                        Rectangle {
                            required property string modelData
                            height: 24
                            width: chipRow.implicitWidth + 16
                            radius: 12
                            color: Look.formPush
                            border.width: 0.75
                            border.color: Look.hairline
                            Row {
                                id: chipRow
                                anchors.centerIn: parent
                                spacing: 6
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: sheet.attachmentLabel(modelData)
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                                    color: Look.ink
                                    elide: Text.ElideMiddle
                                    maximumLineCount: 1
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "×"
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                                    color: Look.secondary
                                    renderType: Text.NativeRendering
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -4
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: sheet.removeAttachment(modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                id: bodyArea
                width: parent.width
                height: sheet.attachments.length > 0 ? 192 : 230
                readonly property string mathHint: {
                    if (!bodyEdit.activeFocus) return "";
                    const pos = bodyEdit.cursorPosition;
                    const before = bodyEdit.text.slice(0, pos);
                    const nl = before.lastIndexOf("\n");
                    const curLine = before.slice(nl + 1);
                    if (!/=\s*$/.test(curLine)) return "";
                    const solved = MathNotes.evaluateMathNotes(before, { places: 8, grouped: true });
                    const last = solved && solved.lines && solved.lines.length > 0 ? solved.lines[solved.lines.length - 1] : null;
                    return (last && last.kind === "eval" && last.formatted !== "") ? String(last.formatted) : "";
                }
                function acceptMathHint() {
                    if (mathHint === "") return false;
                    const pos = bodyEdit.cursorPosition;
                    const needsSpace = pos > 0 && bodyEdit.text.charAt(pos - 1) !== " ";
                    bodyEdit.insert(pos, (needsSpace ? " " : "") + mathHint);
                    return true;
                }
                Flickable {
                    anchors.fill: parent
                    contentHeight: Math.max(height, bodyEdit.implicitHeight + 16)
                    clip: true
                    TextEdit {
                        id: bodyEdit
                        width: parent.width
                        readonly property var activeFont: sheet.plainFormat
                            ? sheet.parseFontSpec(Prefs.fixedFont, Theme.monoFont, 12)
                            : sheet.parseFontSpec(Prefs.messageFont, Theme.uiFont, 13)
                        font.family: activeFont.family; font.pixelSize: activeFont.size
                        color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink
                        selectByMouse: true
                        wrapMode: TextEdit.Wrap
                        Typing { id: composeTyping }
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
                            onClicked: composeContextMenu.open()
                        }
                        Platform.Menu {
                            id: composeContextMenu
                            onAboutToShow: if (sheet.hostWindow) sheet.hostWindow.menusOpen += 1
                            onAboutToHide: if (sheet.hostWindow) sheet.hostWindow.menusOpen = Math.max(0, sheet.hostWindow.menusOpen - 1)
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
                            Platform.MenuItem { text: qsTr("Undo"); enabled: bodyEdit.canUndo; onTriggered: bodyEdit.undo() }
                            Platform.MenuItem { text: qsTr("Redo"); enabled: bodyEdit.canRedo; onTriggered: bodyEdit.redo() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Cut"); enabled: bodyEdit.selectedText.length > 0; onTriggered: bodyEdit.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); enabled: bodyEdit.selectedText.length > 0; onTriggered: bodyEdit.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: bodyEdit.canPaste; onTriggered: bodyEdit.paste() }
                            Platform.MenuItem { text: qsTr("Select All"); enabled: bodyEdit.text.length > 0; onTriggered: bodyEdit.selectAll() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Add Link…"); onTriggered: sheet.openAddLink() }
                            Platform.MenuItem {
                                text: sheet.plainFormat ? qsTr("Make Rich Text") : qsTr("Make Plain Text")
                                onTriggered: sheet.plainFormat = !sheet.plainFormat
                            }
                            Platform.Menu {
                                title: qsTr("Substitutions")
                                Platform.MenuItem { text: qsTr("Smart Quotes"); checkable: true; checked: Prefs.smartQuotes; onTriggered: Prefs.smartQuotes = !Prefs.smartQuotes }
                                Platform.MenuItem { text: qsTr("Smart Dashes"); checkable: true; checked: Prefs.smartDashes; onTriggered: Prefs.smartDashes = !Prefs.smartDashes }
                                Platform.MenuItem { text: qsTr("Text Replacement"); checkable: true; checked: Prefs.textReplacement; onTriggered: Prefs.textReplacement = !Prefs.textReplacement }
                            }
                            Platform.Menu {
                                title: qsTr("Transformations")
                                enabled: bodyEdit.selectedText.length > 0
                                Platform.MenuItem { text: qsTr("Make Upper Case"); onTriggered: bodyEdit.transformSel("upper") }
                                Platform.MenuItem { text: qsTr("Make Lower Case"); onTriggered: bodyEdit.transformSel("lower") }
                                Platform.MenuItem { text: qsTr("Capitalize"); onTriggered: bodyEdit.transformSel("capitalize") }
                            }
                            Platform.Menu {
                                title: qsTr("Speech")
                                Platform.MenuItem {
                                    text: qsTr("Start Speaking")
                                    enabled: (bodyEdit.selectedText.trim() || bodyEdit.text.trim()) !== ""
                                    onTriggered: App.speak(bodyEdit.selectedText.trim() || bodyEdit.text.trim())
                                }
                                Platform.MenuItem {
                                    text: qsTr("Stop Speaking")
                                    enabled: App.speaking
                                    onTriggered: App.stopSpeaking()
                                }
                            }
                        }
                        Keys.onPressed: (event) => {
                            if (inputMethodComposing) {
                                event.accepted = false;
                                return;
                            }
                            if ((event.key === Qt.Key_Space || event.key === Qt.Key_Tab) && bodyArea.mathHint !== "") {
                                if (bodyArea.acceptMathHint()) {
                                    if (event.key === Qt.Key_Space)
                                        bodyEdit.insert(bodyEdit.cursorPosition, " ");
                                    event.accepted = true;
                                    return;
                                }
                            }
                            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier)) === 0
                                && composeTyping.typed(bodyEdit, event.text, Prefs.smartQuotes, Prefs.smartDashes, Prefs.textReplacement)) {
                                event.accepted = true;
                            }
                        }
                    }
                }
                Rectangle {
                    visible: bodyArea.mathHint !== ""
                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: 4; bottomMargin: 4 }
                    width: mathLbl.implicitWidth + 18
                    height: 24
                    radius: 12
                    color: Look.dark ? "#e63b2f16" : "#f5fff3d6"
                    border.width: 1
                    border.color: Look.dark ? "#ffb340" : "#d98200"
                    Text {
                        id: mathLbl
                        anchors.centerIn: parent
                        text: "= " + bodyArea.mathHint
                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                        color: Look.dark ? "#ffd166" : "#a65d00"
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bodyArea.acceptMathHint()
                    }
                }
            }
        }
    }
    LinkSheet {
        id: linkSheet
        onApplied: (url) => sheet.applyLink(url)
        onRemoved: sheet.removeLink()
    }
    // macOS Mail "Save changes to this message?" prompt when closing an edited compose sheet
    Rectangle {
        id: closeConfirmSheet
        objectName: "closeConfirmSheet"
        visible: sheet.closeConfirmOpen
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.28)
        z: 60
        MouseArea { anchors.fill: parent; onClicked: {} }
        Rectangle {
            anchors.centerIn: parent
            width: 340
            height: 136
            radius: 14
            color: Look.sheetFill
            border.width: 1
            border.color: Look.sheetRim
            Column {
                anchors { fill: parent; margins: 18 }
                spacing: 10
                Text {
                    width: parent.width
                    text: qsTr("Save changes to this message?")
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                    color: Look.ink; renderType: Text.NativeRendering
                }
                Text {
                    width: parent.width
                    text: sheet.scheduledId !== ""
                        ? qsTr("You can save your changes to the scheduled message or discard them.")
                        : qsTr("You can save this message as a draft or discard your changes.")
                    wrapMode: Text.WordWrap
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: Look.secondary; renderType: Text.NativeRendering
                }
                Item {
                    width: parent.width; height: 26
                    Rectangle {
                        objectName: "discardEditsBtn"
                        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                        width: 92; height: 24; radius: 7
                        color: Look.formPush
                        Text { anchors.centerIn: parent; text: qsTr("Don't Save"); font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.discardAndClose() }
                    }
                    Row {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        spacing: 8
                        Rectangle {
                            objectName: "stayEditingBtn"
                            width: 66; height: 24; radius: 7
                            color: Look.formPush
                            Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { sheet.closeConfirmOpen = false; sheet.closeCancelled(); } }
                        }
                        Rectangle {
                            objectName: "saveEditsBtn"
                            width: 66; height: 24; radius: 7
                            color: Look.accent
                            Text { anchors.centerIn: parent; text: qsTr("Save"); font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.saveDraftAndClose() }
                        }
                    }
                }
            }
        }
    }
    // macOS 27 Mail Send Later dropdown anchored beneath the Send split chevron
    Rectangle {
        visible: sheet.sendLaterMenuOpen
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: 170
        anchors.verticalCenterOffset: -112
        width: 184
        height: slCol.implicitHeight + 12
        radius: 12
        color: Look.sheetFill
        border.width: 1
        border.color: Look.sheetRim
        z: 50
        Column {
            id: slCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
            spacing: 2
            Repeater {
                model: [
                    { key: "15m", label: qsTr("Send in 15 Minutes") },
                    { key: "1h", label: qsTr("Send in 1 Hour") },
                    { key: "tonight", label: qsTr("Send Tonight (9:00 PM)") },
                    { key: "tomorrow", label: qsTr("Send Tomorrow (8:00 AM)") },
                    { key: "custom", label: qsTr("Send Later…") }
                ]
                Rectangle {
                    required property var modelData
                    objectName: "sendLaterOption_" + modelData.key
                    width: parent.width; height: 26; radius: 7
                    color: slMa.containsMouse ? Look.accent : "transparent"
                    Text {
                        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                        text: parent.modelData.label
                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                        color: slMa.containsMouse ? "#ffffff" : Look.ink
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: slMa
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: sheet.triggerSchedule(parent.modelData.key)
                    }
                }
            }
        }
    }
    // Custom Send Later date & time sheet (RemindMeSheet in Send Later mode)
    Rectangle {
        visible: sheet.customScheduleOpen
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.28)
        z: 65
        MouseArea { anchors.fill: parent; onClicked: {} }
        Rectangle {
            anchors.centerIn: parent
            width: sendLaterPicker.implicitWidth
            height: sendLaterPicker.implicitHeight
            radius: 16
            clip: true
            color: Look.sheetFill
            border.width: 1
            border.color: Look.sheetRim
            RemindMeSheet {
                id: sendLaterPicker
                objectName: "sendLaterPicker"
                anchors.fill: parent
                title: qsTr("Send Later")
                subtitle: qsTr("Set a date and time for when Mail should send this message.")
                confirmLabel: qsTr("Schedule")
                showRemove: false
                disallowPast: true
                onScheduled: (y, m, d, h12, min, pm) => {
                    const h24 = (h12 % 12) + (pm ? 12 : 0);
                    const targetMs = new Date(y, m - 1, d, h24, min, 0, 0).getTime();
                    sheet.scheduleAtEpoch(targetMs);
                }
                onCancelled: sheet.customScheduleOpen = false
            }
        }
    }
    property alias toField: toRow.input
    property alias ccField: ccRow.input
    property alias bccField: bccRow.input
    property alias subjField: subjRow.input

    DropArea {
        id: composeDropArea
        objectName: "composeDropArea"
        anchors.fill: parent
        enabled: sheet.visible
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
            const paths = [];
            const urls = dropFileUrls(drop);
            for (let i = 0; i < urls.length; ++i) {
                const raw = urls[i];
                if (!raw.startsWith("file://")) continue;
                const local = App.mailFilePath(raw);
                if (local !== "")
                    paths.push(local);
            }
            if (paths.length > 0) {
                sheet.addAttachments(paths);
                drop.acceptProposedAction();
            }
        }
    }
    Rectangle {
        objectName: "composeFileDropRing"
        visible: composeDropArea.containsDrag
        anchors.fill: card
        radius: card.radius
        color: Qt.alpha(Look.accent, 0.06)
        border.width: 2
        border.color: Look.accent
        z: 100
    }

    FocusTrap {
        active: sheet.visible
        paused: sheet.fromMenuOpen || sheet.sendLaterMenuOpen || sheet.closeConfirmOpen || sheet.customScheduleOpen || linkSheet.visible || bodyEdit.activeFocus
        target: card
        initialFocus: toField
    }
}
