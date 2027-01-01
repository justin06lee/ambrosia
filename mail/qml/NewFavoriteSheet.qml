import QtQuick
import QtQuick.Effects
import Ambrosia
import Mail

// Mailbox ▸ Add Favorite…, pixel-matched to macOS 27.3 Mail's
// NewFavoritePanel.nib (418×165 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 418
    implicitHeight: 165
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool useAppIcon: true
    property alias cardItem: card

    property var mailboxes: ["All Inboxes", "All Sent", "All Drafts", "Flagged", "Unread", "VIP", "Today", "Trash", "Archive", "Junk"]
    property string selectedMailbox: ""
    property bool menuOpen: false
    property bool helpOpen: false

    function localizeMailbox(name) {
        const s = String(name || "");
        switch (s) {
        case "All Inboxes": return qsTr("All Inboxes");
        case "All Sent": return qsTr("All Sent");
        case "All Drafts": return qsTr("All Drafts");
        case "Flagged": return qsTr("Flagged");
        case "Unread": return qsTr("Unread");
        case "VIP": return qsTr("VIP");
        case "Today": return qsTr("Today");
        case "Trash": return qsTr("Trash");
        case "Archive": return qsTr("Archive");
        case "Junk": return qsTr("Junk");
        case "On My Computer":
            return qsTr("On My Computer");
        default:
            return (typeof MailStore !== "undefined" && MailStore.displayAccountName)
                ? MailStore.displayAccountName(s)
                : s;
        }
    }

    signal added(string mailboxName)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open() {
        const list = ["All Inboxes", "All Sent", "All Drafts", "Flagged", "Unread", "VIP", "Today", "Trash", "Archive", "Junk"];
        if (typeof MailStore !== "undefined" && MailStore.accounts) {
            const accs = MailStore.accounts || [];
            for (let i = 0; i < accs.length; i++) {
                const nm = typeof accs[i] === "string" ? accs[i] : (accs[i].name || "");
                if (nm && list.indexOf(nm) < 0) list.push(nm);
            }
        }
        mailboxes = list;
        selectedMailbox = list.length > 0 ? list[0] : "";
        menuOpen = false;
        helpOpen = false;
        visible = true;
    }

    function dismiss() {
        menuOpen = false;
        helpOpen = false;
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
        anchors.centerIn: sheet.matchNib ? undefined : parent
        y: 0
        width: 418
        height: 165
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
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
            onPressed: { sheet.menuOpen = false; sheet.helpOpen = false; }
        }

        // 64×64 macOS 27.3 blue folder icon (x=20, y=20)
        Canvas {
            visible: sheet.useAppIcon
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20; width: 64; height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "#48b6f3";
                ctx.beginPath();
                ctx.moveTo(4, 14);
                ctx.quadraticCurveTo(4, 9, 9, 9);
                ctx.lineTo(22, 9);
                ctx.quadraticCurveTo(26, 9, 28, 13);
                ctx.lineTo(55, 13);
                ctx.quadraticCurveTo(60, 13, 60, 18);
                ctx.lineTo(60, 48);
                ctx.quadraticCurveTo(60, 54, 54, 54);
                ctx.lineTo(10, 54);
                ctx.quadraticCurveTo(4, 54, 4, 48);
                ctx.closePath();
                ctx.fill();
                const grad = ctx.createLinearGradient(0, 17, 0, 54);
                grad.addColorStop(0.0, "#66cbfa");
                grad.addColorStop(1.0, "#41b2f0");
                ctx.fillStyle = grad;
                ctx.beginPath();
                ctx.roundedRect(4, 17, 56, 37, 5, 5);
                ctx.fill();
                ctx.strokeStyle = "rgba(255,255,255,0.35)";
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.moveTo(8, 17.5);
                ctx.lineTo(56, 17.5);
                ctx.stroke();
            }
        }

        // Title: Add Favorite (x=109.5, y=20.5)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 109.5
            y: 20.5; width: 290
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Add Favorite")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Subtitle: Select a mailbox to add to your favorites. (x=109.5, y=49.5)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 109.5
            y: 49.5; width: 292
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Select a mailbox to add to your favorites.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Row: Mailbox to Add: + popup
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            y: 87; width: Theme.isRtl ? 142 : 87.5; height: 24
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: qsTr("Mailbox to Add:")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            id: mbPop
            anchors.left: parent.left
            anchors.leftMargin: Theme.isRtl ? 164 : 109.5
            y: 86; width: Theme.isRtl ? 234 : 288.5; height: 24; radius: 7
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                width: parent.width - 32
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: sheet.localizeMailbox(sheet.selectedMailbox)
                textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 400
                font.variableAxes: ({ opsz: 12 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 7.5
                y: 4.5; width: 12; height: 15
                property color chevInk: sheet.bodyInk
                onChevInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = chevInk;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }
            MouseArea { id: popMa; anchors.fill: parent; onClicked: sheet.menuOpen = !sheet.menuOpen }
        }

        // Bottom-left ? help button (x=20, y=121, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 121; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }

        // Bottom-right Cancel & OK
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 254
            y: 121; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 332
            y: 121; width: 66; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: {
                    if (sheet.selectedMailbox !== "") sheet.added(sheet.selectedMailbox);
                    sheet.dismiss();
                }
            }
        }

        // Help popover
        Rectangle {
            visible: sheet.helpOpen
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 66; width: 240; height: 48; radius: 8; z: 25
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Favorite mailboxes appear at the top of the Mail sidebar for quick access.")
                font.family: Theme.uiFont; font.pixelSize: 11
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Dropdown list of mailboxes
        Rectangle {
            visible: sheet.menuOpen
            anchors.left: mbPop.left
            y: mbPop.y + mbPop.height + 4
            width: mbPop.width
            height: Math.min(180, mbCol.implicitHeight + 8)
            radius: 8; z: 20
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Flickable {
                anchors.fill: parent; anchors.margins: 4
                contentWidth: width; contentHeight: mbCol.implicitHeight
                clip: true
                Column {
                    id: mbCol
                    width: parent.width
                    Repeater {
                        model: sheet.mailboxes
                        delegate: Rectangle {
                            required property string modelData
                            width: mbCol.width; height: 22; radius: 4
                            color: rowMa.containsMouse ? "#017aff" : "transparent"
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData === sheet.selectedMailbox ? "✓" : ""
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: rowMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            }
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 24
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                elide: Text.ElideRight
                                text: sheet.localizeMailbox(modelData)
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: rowMa.containsMouse ? "#ffffff" : sheet.bodyInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: rowMa; anchors.fill: parent; hoverEnabled: true
                                onClicked: { sheet.selectedMailbox = modelData; sheet.menuOpen = false; }
                            }
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.menuOpen || sheet.helpOpen
        target: card
    }
}
