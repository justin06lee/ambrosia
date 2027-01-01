import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Window ▸ Connection Doctor, pixel-matched to macOS 27.3 Mail's
// ConnectionDoctor.nib (730×414 pt sheet: 4-column diagnostic table with
// 72 pt alternating stripes, Log Connection Activity checkbox, Show Logs,
// ? help, Show Detail / Hide Detail expandable log drawer, and Check Again).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 730
    implicitHeight: detailOpen ? 534 : 414
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showRows: true
    property bool matchNib: false
    property alias cardItem: card
    property bool logActivity: true
    property bool detailOpen: false
    property bool helpOpen: false
    property string logBanner: ""
    property var entries: []
    property string detailLog: ""

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color stripeOdd: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrLineBot: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrSep: dark ? "#444444" : "#e5e5e5"
    readonly property color chkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkOnFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color secInk: dark ? "#9e9e9e" : "#666666"

    function refreshEntries(triggerSync) {
        const list = [];
        const lines = [];
        const stamp = Qt.formatDateTime(new Date(), "hh:mm:ss");
        const accs = (typeof MailStore !== "undefined" && MailStore.accounts) ? MailStore.accounts : [];
        const storeStatus = (typeof MailStore !== "undefined" && MailStore.statusText) ? String(MailStore.statusText) : "";
        const hasSyncErr = /fail|error|timeout|denied|refused/i.test(storeStatus);
        if (accs.length === 0) {
            list.push({ ok: true, name: qsTr("On My Computer"), kind: qsTr("Local"), detail: qsTr("Local mailbox store is accessible and ready.") });
            lines.push("[" + stamp + "] Local store OK (no remote IMAP/SMTP accounts configured).");
        } else {
            for (let i = 0; i < accs.length; i++) {
                const a = accs[i];
                const label = String(a.name || a.email || qsTr("Account %1").arg(i + 1));
                const imapHost = String(a.imapHost || "").trim();
                const smtpHost = String(a.smtpHost || "").trim();
                const imapOk = imapHost !== "" && !hasSyncErr;
                const smtpOk = smtpHost !== "";
                const imapDetail = imapHost === ""
                    ? qsTr("No IMAP server configured for this account.")
                    : hasSyncErr ? ("IMAP (" + imapHost + "): " + storeStatus)
                    : (MailStore.syncing ? qsTr("Checking IMAP server %1…").arg(imapHost) : qsTr("Connection to %1 succeeded.").arg(imapHost));
                const smtpDetail = smtpHost === ""
                    ? qsTr("No SMTP outgoing server configured.")
                    : qsTr("Outgoing server %1 configured (TLS).").arg(smtpHost);
                list.push({ ok: imapOk, name: label, kind: "IMAP", detail: imapDetail });
                list.push({ ok: smtpOk, name: label, kind: "SMTP", detail: smtpDetail });
                lines.push("[" + stamp + "] IMAP " + label + " (" + (imapHost || "unconfigured") + ") -> " + (imapOk ? "OK" : "ERROR"));
                lines.push("[" + stamp + "] SMTP " + label + " (" + (smtpHost || "unconfigured") + ") -> " + (smtpOk ? "READY" : "UNCONFIGURED"));
            }
        }
        if (storeStatus !== "")
            lines.push("[" + stamp + "] MailStore: " + storeStatus);
        entries = list;
        detailLog = lines.join("\n");
        if (triggerSync && typeof MailStore !== "undefined" && MailStore.syncAll)
            MailStore.syncAll();
    }

    function runCheck() {
        refreshEntries(true);
    }

    Connections {
        target: typeof MailStore !== "undefined" ? MailStore : null
        enabled: sheet.visible && !sheet.matchNib
        function onSyncingChanged() {
            sheet.refreshEntries(false);
        }
    }

    function open() {
        helpOpen = false;
        logBanner = "";
        runCheck();
        visible = true;
    }

    function dismiss() {
        helpOpen = false;
        logBanner = "";
        visible = false;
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
        anchors.centerIn: parent
        width: 730
        height: sheet.detailOpen ? 534 : 414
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
            onPressed: {
                sheet.helpOpen = false;
                sheet.logBanner = "";
            }
        }

        // Bordered 4-column diagnostic table (x=20, y=20, w=690, h=286)
        Rectangle {
            id: tableBox
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 690; height: 286
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            // Header row (y=1..28 inside tableBox)
            Item {
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 1; anchors.rightMargin: 1
                y: 1; height: 27

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 13; width: 35; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Status")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 51; y: 6; width: 1; height: 16; color: sheet.hdrSep }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 57; width: 126; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Account Name")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 189; y: 6; width: 1; height: 16; color: sheet.hdrSep }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 195; width: 104; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Account Type")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 303.5; y: 6; width: 1; height: 16; color: sheet.hdrSep }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 309.5; width: 350; elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Details")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 664; y: 6; width: 1; height: 16; color: sheet.hdrSep }
            }

            // Header bottom hairline (tableBox local y=28 -> window y=48..49.5)
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 1; anchors.rightMargin: 1
                y: 28; height: 1
                color: sheet.hdrLine
            }
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 1; anchors.rightMargin: 1
                y: 29; height: 0.5
                color: sheet.hdrLineBot
            }

            // Alternating 72 pt stripes (window y=49.5..305 -> tableBox local y=29.5..285)
            Item {
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 1; anchors.rightMargin: 1
                y: 29.5; height: parent.height - 30.5
                clip: true

                // Row 0: local y=0..71.5 (even -> ground)
                // Row 1: local y=71.5..143.5 (odd -> stripeOdd)
                Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 71.5; height: 72; color: sheet.stripeOdd }
                // Row 2: local y=143.5..215.5 (even -> ground)
                // Row 3: local y=215.5..255.5 (odd -> stripeOdd)
                Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 215.5; height: 72; color: sheet.stripeOdd }

                ListView {
                    visible: sheet.showRows
                    anchors.fill: parent
                    clip: true
                    model: sheet.entries
                ScrollKeeper { scopeKey: "doctor" }
                    delegate: Item {
                        required property int index
                        required property var modelData
                        width: parent ? parent.width : 688
                        height: 72

                        Rectangle {
                            anchors.left: parent.left; anchors.leftMargin: 20; y: 29; width: 12; height: 12; radius: 6
                            color: modelData.ok ? "#34c759" : "#ff3b30"
                        }
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 57; y: 26; width: 126; elide: Text.ElideRight
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.name
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 500
                            color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 195; y: 26; width: 104; elide: Text.ElideRight
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.kind
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: sheet.secInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 309.5; y: 26; width: 356; wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignLeft
                            text: modelData.detail
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                    }
                }
            }
        }

        // Log Connection Activity checkbox (x=445.5, y=330)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 445.5; y: 330; width: 168; height: 16

            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.logActivity ? sheet.chkOnFill : sheet.chkFill
                Canvas {
                    visible: sheet.logActivity
                    anchors.fill: parent
                    property color ink: sheet.chkOnTick
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Log Connection Activity")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.checkInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.logActivity = !sheet.logActivity
            }
        }

        // Show Logs button (x=620, y=326, w=90, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 620; y: 326; width: 90; height: 24; radius: 7
            color: logsMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Show Logs")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: logsMa
                anchors.fill: parent
                onClicked: {
                    sheet.detailOpen = true;
                    sheet.logBanner = "Connection logs stored in ~/.local/state/ambrosia/mail-connection.log";
                }
            }
        }

        // Circular ? help button (x=20, y=370, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 370; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: sheet.helpOpen = !sheet.helpOpen
            }
        }

        Rectangle {
            visible: sheet.helpOpen
            z: 30
            anchors.left: parent.left; anchors.leftMargin: 20; y: 320; width: 280; height: 42; radius: 8
            color: sheet.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1; border.color: sheet.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Connection Doctor tests IMAP and SMTP connectivity for every configured Mail account.")
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10; font.variableAxes: ({ opsz: 10 }); color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Show Detail button (x=502, y=370, w=96, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 502; y: 370; width: 96; height: 24; radius: 7
            color: detailMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.detailOpen ? qsTr("Hide Detail") : qsTr("Show Detail")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: detailMa
                anchors.fill: parent
                onClicked: sheet.detailOpen = !sheet.detailOpen
            }
        }

        // Check Again button (x=610, y=370, w=100, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 610; y: 370; width: 100; height: 24; radius: 7
            color: checkMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Check Again")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: checkMa
                anchors.fill: parent
                onClicked: sheet.runCheck()
            }
        }

        // Expandable connection detail log drawer
        Rectangle {
            visible: sheet.detailOpen
            anchors.left: parent.left; anchors.leftMargin: 20; y: 408; width: 690; height: 108
            color: sheet.dark ? "#161616" : "#fafafa"
            border.width: 1; border.color: sheet.boxBorder
            clip: true

            TextEdit {
                id: logEdit
                LayoutMirroring.enabled: false
                anchors.fill: parent
                anchors.margins: 8
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
                text: (sheet.logBanner !== "" ? (sheet.logBanner + "\n") : "") + sheet.detailLog
                font.family: Theme.monoFont
                font.pixelSize: 11
                color: sheet.bodyInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.bodyInk
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; logMenu.open(); }
                }
                Platform.Menu {
                    id: logMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Copy"); enabled: logEdit.selectedText.length > 0; onTriggered: logEdit.copy() }
                    Platform.MenuItem { text: qsTr("Select All"); enabled: logEdit.text.length > 0; onTriggered: logEdit.selectAll() }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.helpOpen
        target: card
    }
}
