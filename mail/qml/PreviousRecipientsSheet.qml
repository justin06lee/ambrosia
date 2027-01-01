import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Window ▸ Previous Recipients, pixel-matched to macOS 27.3 Mail's
// AddressHistory.nib (408×340 pt sheet: ? help circle, pill Search field,
// 4-column Name / Email / Last Used table, Remove From List and Add to Contacts).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 408
    implicitHeight: 340
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showRows: true
    property alias cardItem: card
    property bool helpOpen: false
    property var recipients: []
    property int selectedIndex: -1
    property string statusNote: ""
    property bool statusIsError: false

    readonly property var filtered: {
        const q = searchInput.text.trim().toLowerCase();
        if (q === "") return recipients;
        return recipients.filter(r =>
            (r.name || "").toLowerCase().indexOf(q) >= 0 ||
            (r.email || "").toLowerCase().indexOf(q) >= 0
        );
    }
    readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < filtered.length
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrLineSub: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrSep: dark ? "#444444" : "#e5e5e5"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function removedSet() {
        try {
            const arr = JSON.parse(Prefs.removedRecipientsJson || "[]");
            return Array.isArray(arr) ? arr.map(s => String(s).toLowerCase()) : [];
        } catch (e) {
            return [];
        }
    }

    function open() {
        searchInput.text = "";
        selectedIndex = -1;
        helpOpen = false;
        statusNote = "";
        statusIsError = false;
        const removed = removedSet();
        const seen = Object.create(null);
        const list = [];
        const addEntry = (rawName, rawEmail, dateLbl) => {
            const email = String(rawEmail || "").trim();
            if (!email || email.indexOf("@") < 0) return;
            const key = email.toLowerCase();
            if (seen[key] || removed.indexOf(key) >= 0) return;
            seen[key] = true;
            const hits = MailStore.searchContacts(email) || [];
            list.push({
                inContacts: hits.length > 0,
                name: String(rawName || "").trim() || (hits.length > 0 ? String(hits[0].name || "") : ""),
                email: email,
                lastUsed: String(dateLbl || "Recent")
            });
        };
        const parseAddrField = (field, dateLbl) => {
            const parts = String(field || "").split(/[,;]+/);
            for (let i = 0; i < parts.length; ++i) {
                const p = parts[i].trim();
                if (!p) continue;
                const m = p.match(/^(.*?)\s*<([^>]+)>$/);
                if (m) addEntry(m[1].replace(/^["']|["']$/g, ""), m[2], dateLbl);
                else addEntry("", p, dateLbl);
            }
        };
        const msgs = MailStore.messages || [];
        for (let i = 0; i < msgs.length; ++i) {
            const msg = msgs[i];
            const dl = msg.dateLabel || "Recent";
            if (msg.from) addEntry(msg.sender || "", msg.from, dl);
            if (msg.to) parseAddrField(msg.to, dl);
            if (msg.cc) parseAddrField(msg.cc, dl);
        }
        recipients = list;
        visible = true;
    }

    function dismiss() {
        helpOpen = false;
        visible = false;
    }

    function removeSelected() {
        if (!hasSelection) return;
        const target = filtered[selectedIndex];
        const key = String(target.email || "").toLowerCase();
        const removed = removedSet();
        if (key && removed.indexOf(key) < 0) {
            removed.push(key);
            Prefs.removedRecipientsJson = JSON.stringify(removed);
        }
        recipients = recipients.filter(r => r.email !== target.email || r.name !== target.name);
        selectedIndex = -1;
        statusNote = "";
        statusIsError = false;
    }

    function addSelectedToContacts() {
        if (!hasSelection) return;
        const target = filtered[selectedIndex];
        const ok = (typeof MailStore !== "undefined" && typeof MailStore.addContact === "function")
            ? Boolean(MailStore.addContact(target.name || "", target.email || ""))
            : false;
        if (!ok) {
            statusIsError = true;
            statusNote = "Couldn’t save “" + (target.name || target.email) + "” to Contacts.";
            return;
        }
        const next = recipients.map(r => (r.email === target.email ? Object.assign({}, r, { inContacts: true }) : r));
        recipients = next;
        statusIsError = false;
        statusNote = "Added “" + (target.name || target.email) + "” to Contacts.";
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: sheet.matchNib ? undefined : parent
        y: 0
        width: 408
        height: 340
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.helpOpen = false
        }

        // Top-left circular ? help button (x=20.5, y=5.5, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20.5; y: 5.5; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }

        // Top-right pill Search field (x=226, y=4, w=163, h=26, r=13)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 226; y: 4; width: 163; height: 26; radius: 13
            color: sheet.fieldFill
            border.width: 1
            border.color: searchInput.activeFocus ? "#017aff" : sheet.fieldRim

            // Search magnifying glass icon
            Canvas {
                anchors.left: parent.left; anchors.leftMargin: 8; y: 6; width: 14; height: 14
                property color iconColor: sheet.placeholderInk
                onIconColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = iconColor;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2);
                    ctx.moveTo(9.0, 9.0);
                    ctx.lineTo(12.2, 12.2);
                    ctx.stroke();
                }
            }

            Text {
                visible: searchInput.text.length === 0
                anchors.left: parent.left; anchors.leftMargin: 25
                anchors.right: parent.right; anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1.5
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Search")
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 400
                font.variableAxes: ({ opsz: 12 })
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }

            TextInput {
                id: searchInput
                anchors.fill: parent
                anchors.leftMargin: 25
                anchors.rightMargin: 10
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                color: sheet.ink
                renderType: Text.NativeRendering
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; prevSearchMenu.open(); }
                }
                Platform.Menu {
                    id: prevSearchMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: searchInput.selectedText.length > 0; onTriggered: searchInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: searchInput.canPaste; onTriggered: searchInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: searchInput.text.length > 0; onTriggered: searchInput.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: searchInput.text.length > 0; onTriggered: searchInput.text = "" }
                }
            }
        }

        // Full-width table (y=34..276)
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 34; height: 242; color: sheet.dark ? "#1e1e1e" : "#ffffff" }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 34; height: 1; color: sheet.boxBorder }
        Rectangle { anchors.right: parent.right; y: 34; width: 1; height: 242; color: sheet.boxBorder }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 275; height: 1; color: sheet.boxBorder }

        // Table header row (y=35..62)
        Item {
            anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 1; y: 35; height: 27

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 27; y: 6.5; width: 1; height: 15; radius: 0.5; color: sheet.hdrSep }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 33; width: 112; elide: Text.ElideRight
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Name")
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 149; y: 6.5; width: 1; height: 15; radius: 0.5; color: sheet.hdrSep }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 155; width: 82; elide: Text.ElideRight
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Email")
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 241; y: 6.5; width: 1; height: 15; radius: 0.5; color: sheet.hdrSep }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 247; width: 138; elide: Text.ElideRight
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Last Used")
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 389; y: 6.5; width: 1; height: 15; radius: 0.5; color: sheet.hdrSep }
        }

        // Header bottom hairline (y=62..63 + 0.5pt sub)
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 1; y: 62; height: 1; color: sheet.hdrLine }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 1; y: 63; height: 0.5; color: sheet.hdrLineSub }

        // Recipient list rows (y=63.5..275)
        ListView {
            visible: sheet.showRows
            anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 1; y: 63.5; height: 211.5
            clip: true
            model: sheet.filtered
                ScrollKeeper { scopeKey: "recipients" }
            delegate: Rectangle {
                id: rRow
                required property int index
                required property var modelData
                readonly property bool sel: index === sheet.selectedIndex
                width: parent ? parent.width : 407
                height: 22
                color: sel ? "#017aff" : (index % 2 === 1 ? (sheet.dark ? "#2d2d2d" : "#f5f5f5") : "transparent")

                Text {
                    visible: !!rRow.modelData.inContacts
                    anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                    text: "•"
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: rRow.sel ? "#ffffff" : sheet.placeholderInk
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 33; width: 115; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    text: rRow.modelData.name
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: rRow.sel ? "#ffffff" : sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 158; width: 86; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    text: rRow.modelData.email
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: rRow.sel ? "#ffffff" : sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 253; width: 140; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    text: rRow.modelData.lastUsed
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: rRow.sel ? "#e6ffffff" : sheet.placeholderInk
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: sheet.selectedIndex = rRow.index
                }
            }
        }

        // Inline help popover
        Rectangle {
            visible: sheet.helpOpen
            z: 30
            anchors.left: parent.left; anchors.leftMargin: 20; y: 36; width: 260; height: 44; radius: 8
            color: sheet.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1; border.color: sheet.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Mail remembers addresses you have sent email to so they auto-complete when composing.")
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10; font.variableAxes: ({ opsz: 10 }); color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Inline feedback for Add to Contacts (hidden in matchNib or when idle)
        Text {
            objectName: "previousRecipientsStatusNote"
            visible: !sheet.matchNib && sheet.statusNote !== ""
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 20; anchors.rightMargin: 20
            y: 279
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.statusNote
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.statusIsError ? (sheet.dark ? "#ff6961" : "#c9342b") : sheet.placeholderInk
            renderType: Text.NativeRendering
        }

        // Remove From List button (x=20, y=296, w=132.5, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 296; width: 132.5; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : remMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Remove From List")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.hasSelection ? sheet.bodyInk : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: remMa
                anchors.fill: parent
                enabled: sheet.hasSelection
                onClicked: sheet.removeSelected()
            }
        }

        // Add to Contacts button (x=265.5, y=296, w=122.5, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 265.5; y: 296; width: 122.5; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.hasSelection ? sheet.btnDisabled
                : addMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Add to Contacts")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.hasSelection ? sheet.bodyInk : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: addMa
                anchors.fill: parent
                enabled: sheet.hasSelection
                onClicked: sheet.addSelectedToContacts()
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.helpOpen
        target: card
    }
}
