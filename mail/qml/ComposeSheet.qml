import QtQuick
import Ambrosia
import Mail
import "mathnotes.mjs" as MathNotes

// macOS 26 Mail Compose overlay sheet (To, Cc, Subject, Body, Save Draft, Send).
Rectangle {
    id: sheet
    property string draftId: ""
    property string initialTo: ""
    property string initialSubject: ""
    property string initialBody: ""
    property string errorText: ""
    signal sendRequested(string draftId, string to, string cc, string subject, string body)
    signal closed()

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

    function openWith(toAddr, subj, bodyText, dId, ccAddr) {
        draftId = dId || "";
        toField.text = toAddr || "";
        ccField.text = ccAddr || "";
        subjField.text = subj || "";
        bodyEdit.text = bodyText || "";
        errorText = "";
        visible = true;
        Qt.callLater(() => (toAddr ? bodyEdit : toField).forceActiveFocus());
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

    Shortcut {
        sequences: ["Ctrl+K", "Meta+K"]
        enabled: sheet.visible && !linkSheet.visible
        onActivated: sheet.openAddLink()
    }

    MouseArea { anchors.fill: parent; onClicked: {} }

    Rectangle {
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
                    text: "New Message"
                    font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Bold
                    color: Look.ink
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Rectangle {
                        width: 72; height: 24; radius: 12
                        color: Look.formPush
                        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea { anchors.fill: parent; onClicked: { sheet.visible = false; sheet.closed(); } }
                    }
                    Rectangle {
                        width: 86; height: 24; radius: 12
                        color: Look.formPush
                        Text { anchors.centerIn: parent; text: "Save Draft"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: Look.ink; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                MailStore.saveDraft(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text);
                                sheet.visible = false;
                                sheet.closed();
                            }
                        }
                    }
                    Rectangle {
                        width: 72; height: 24; radius: 12
                        color: Look.accent
                        Text { anchors.centerIn: parent; text: "Send"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: "#ffffff"; renderType: Text.NativeRendering }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (toField.text.trim() === "") {
                                    sheet.errorText = "Enter at least one recipient.";
                                    return;
                                }
                                if (Prefs.undoSendDelay > 0) {
                                    sheet.sendRequested(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text);
                                    sheet.visible = false;
                                    sheet.closed();
                                    return;
                                }
                                const err = MailStore.sendMessage(sheet.draftId, toField.text, ccField.text, subjField.text, bodyEdit.text);
                                if (err !== "") { sheet.errorText = err; return; }
                                sheet.visible = false;
                                sheet.closed();
                            }
                        }
                    }
                }
            }

            component FieldRow: Item {
                property alias label: lbl.text
                property alias input: ti
                property bool warning: false
                width: parent.width; height: 30
                Text { id: lbl; width: 62; anchors.verticalCenter: parent.verticalCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: Look.secondary; renderType: Text.NativeRendering }
                TextInput {
                    id: ti
                    anchors { left: lbl.right; right: parent.right; verticalCenter: parent.verticalCenter }
                    font.family: Theme.uiFont; font.pixelSize: 13; color: warning ? (Look.dark ? "#ff453a" : "#ff3b30") : Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink; selectByMouse: true; clip: true
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: Look.hairline }
            }

            FieldRow { id: toRow; label: "To:"; warning: sheet.hasExternalAddress(text); property alias text: toRow.input.text }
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
                                    text: modelData.name
                                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                                    color: cma.containsMouse ? "#ffffff" : Look.ink
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    text: "<" + modelData.email + ">"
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
            FieldRow { id: ccRow; label: "Cc:"; warning: sheet.hasExternalAddress(text); property alias text: ccRow.input.text }
            FieldRow { id: subjRow; label: "Subject:"; property alias text: subjRow.input.text }

            property alias toField: toRow.input
            property alias ccField: ccRow.input
            property alias subjField: subjRow.input

            Text {
                visible: sheet.errorText !== ""
                text: sheet.errorText
                font.family: Theme.uiFont; font.pixelSize: 12; color: "#ff3b30"
                renderType: Text.NativeRendering
            }

            Item {
                id: bodyArea
                width: parent.width
                height: 230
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
                        font.family: Theme.uiFont; font.pixelSize: 13
                        color: Look.ink; selectionColor: Theme.textHighlight; selectedTextColor: Look.ink
                        selectByMouse: true
                        wrapMode: TextEdit.Wrap
                        Keys.onPressed: (event) => {
                            if ((event.key === Qt.Key_Space || event.key === Qt.Key_Tab) && bodyArea.mathHint !== "") {
                                if (bodyArea.acceptMathHint()) {
                                    if (event.key === Qt.Key_Space)
                                        bodyEdit.insert(bodyEdit.cursorPosition, " ");
                                    event.accepted = true;
                                }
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
    property alias toField: toRow.input
    property alias ccField: ccRow.input
    property alias subjField: subjRow.input
}
