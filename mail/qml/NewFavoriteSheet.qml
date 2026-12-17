import QtQuick
import QtQuick.Effects
import Ambrosia
import Mail

// Mailbox ▸ Add Favorite…, pixel-matched to macOS 26 Mail's
// NewFavoritePanel.nib (418×165 pt modal sheet).
Item {
    id: sheet

    property bool activeControls: true
    property bool useAppIcon: true
    property alias cardItem: card

    property var mailboxes: ["All Inboxes", "All Sent", "All Drafts", "Flagged", "Unread", "VIP", "Today", "Trash", "Archive", "Junk"]
    property string selectedMailbox: ""
    property bool menuOpen: false
    property bool helpOpen: false

    signal added(string mailboxName)

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open() {
        const list = ["All Inboxes", "All Sent", "All Drafts", "Flagged", "Unread", "VIP", "Today", "Trash", "Archive", "Junk"];
        if (typeof MailStore !== "undefined" && MailStore.mailboxes) {
            const mbs = MailStore.mailboxes || [];
            for (let i = 0; i < mbs.length; i++) {
                const nm = typeof mbs[i] === "string" ? mbs[i] : (mbs[i].name || "");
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

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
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
        width: 418
        height: 165
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: { sheet.menuOpen = false; sheet.helpOpen = false; }
        }

        // Mail app icon badge (x=20, y=20, 64×64)
        Rectangle {
            visible: sheet.useAppIcon
            x: 20; y: 20; width: 64; height: 64; radius: 14
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2ea8ff" }
                GradientStop { position: 1.0; color: "#0066e6" }
            }
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = "#ffffff";
                    ctx.beginPath();
                    ctx.roundedRect(12, 18, 40, 28, 4, 4);
                    ctx.fill();
                    ctx.strokeStyle = "#1a84f5";
                    ctx.lineWidth = 2.0;
                    ctx.beginPath();
                    ctx.moveTo(14, 20);
                    ctx.lineTo(32, 34);
                    ctx.lineTo(50, 20);
                    ctx.stroke();
                }
            }
        }

        // Title: Add Favorite (x=108, y=20)
        Text {
            x: 108; y: 20; width: 290
            text: "Add Favorite"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Subtitle: Select a mailbox to add to your favorites. (x=108, y=49)
        Text {
            x: 108; y: 49; width: 292
            text: "Select a mailbox to add to your favorites."
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Row: Mailbox to Add: + popup
        Text {
            x: 14; y: 86; width: 87; height: 24
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Mailbox to Add:"
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            id: mbPop
            x: 109.5; y: 86; width: 288.5; height: 24; radius: 6.5
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32; elide: Text.ElideRight
                text: sheet.selectedMailbox
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            Canvas {
                x: parent.width - 18.5; y: 5; width: 12; height: 14
                property color chevInk: sheet.bodyInk
                onChevInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = chevInk;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.2, 5.2); ctx.lineTo(6.0, 2.3); ctx.lineTo(8.8, 5.2);
                    ctx.moveTo(3.2, 8.8); ctx.lineTo(6.0, 11.7); ctx.lineTo(8.8, 8.8);
                    ctx.stroke();
                }
            }
            MouseArea { id: popMa; anchors.fill: parent; onClicked: sheet.menuOpen = !sheet.menuOpen }
        }

        // Bottom-left ? help button (x=20, y=121, 24×24, r=12)
        Rectangle {
            x: 20; y: 121; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }

        // Bottom-right Cancel & OK
        Rectangle {
            x: 254; y: 121; width: 66; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            x: 332; y: 121; width: 66; height: 24; radius: 6.5
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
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
            x: 20; y: 66; width: 240; height: 48; radius: 8; z: 25
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                wrapMode: Text.WordWrap
                text: "Favorite mailboxes appear at the top of the Mail sidebar for quick access."
                font.family: Theme.uiFont; font.pixelSize: 11
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Dropdown list of mailboxes
        Rectangle {
            visible: sheet.menuOpen
            x: mbPop.x; y: mbPop.y + mbPop.height + 4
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
                                x: 8; anchors.verticalCenter: parent.verticalCenter
                                text: modelData === sheet.selectedMailbox ? "✓" : ""
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: rowMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            }
                            Text {
                                x: 24; anchors.verticalCenter: parent.verticalCenter
                                text: modelData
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
}
