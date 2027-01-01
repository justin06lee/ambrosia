import QtQuick
import QtQuick.Effects
import Ambrosia
import Mail

// Outgoing SMTP delivery fallback sheet, pixel-matched to macOS 27.3 Mail's
// DeliveryFallbackPanel.nib (547×260 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 547
    implicitHeight: 260
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool useAppIcon: true
    property bool showRows: true
    property bool matchNib: false
    property alias cardItem: card

    property string headingText: qsTr("Cannot Send Message")
    property string detailText: qsTr("Select a different outgoing mail server from the list below or click Try Later to leave the message in your Outbox.")
    property var servers: []
    property int selectedIndex: -1
    property bool helpOpen: false

    signal editMessage()
    signal tryLater()
    signal retryWithServer(string serverName)
    signal openSmtpSettings()
    signal openConnectionDoctor()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(reason) {
        headingText = qsTr("Cannot Send Message");
        detailText = reason && reason.length > 0
            ? reason
            : qsTr("Select a different outgoing mail server from the list below or click Try Later to leave the message in your Outbox.");
        const list = [];
        if (typeof MailStore !== "undefined" && MailStore.accounts) {
            const accts = MailStore.accounts || [];
            for (let i = 0; i < accts.length; i++) {
                const a = accts[i];
                list.push({
                    name: (a.smtpHost || a.host || a.email || "SMTP Server") + (a.name ? " (" + a.name + ")" : ""),
                    status: "Online"
                });
            }
        }
        if (list.length === 0) {
            list.push({ name: "smtp.mail.me.com (iCloud)", status: "Offline" });
        }
        servers = list;
        selectedIndex = 0;
        helpOpen = false;
        visible = true;
    }

    function dismiss() {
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
        anchors.centerIn: parent
        width: 547
        height: 260
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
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
            onPressed: sheet.helpOpen = false
        }

        // Mail app icon badge (x=20, y=20, 64×64)
        Rectangle {
            visible: sheet.useAppIcon
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20; width: 64; height: 64; radius: 14
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2ea8ff" }
                GradientStop { position: 1.0; color: "#0066e6" }
            }
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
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

        // Heading (x=95, y=20)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 95
            y: 20; width: 432
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Explanation text (x=100, y=40, w=428)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 100
            y: 40; width: 428
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.WordWrap
            text: sheet.detailText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Outgoing servers scroll box (x=95, y=74, 290×122)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 95
            y: 74; width: 290; height: 122
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.boxBorder

            ListView {
                visible: sheet.showRows
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                model: sheet.servers
                ScrollKeeper { scopeKey: "fallback" }
                delegate: Rectangle {
                    id: srvRow
                    required property int index
                    required property var modelData
                    readonly property bool sel: index === sheet.selectedIndex
                    width: parent ? parent.width : 288
                    height: 22
                    color: sel ? "#017aff" : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 70
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: srvRow.modelData.name
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: srvRow.sel ? "#ffffff" : sheet.headingInk
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.right: parent.right; anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: srvRow.modelData.status
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: srvRow.sel ? "#ffffff" : (Theme.dark ? "#9a9a9a" : "#707070")
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.selectedIndex = srvRow.index
                    }
                }
            }
        }

        // Right-side small buttons (x=393, w=134, h=20, r=5.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 393
            y: 83; width: 134; height: 20; radius: 5.5
            color: smtpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Edit SMTP Server List")
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: smtpMa; anchors.fill: parent
                onClicked: { sheet.dismiss(); sheet.openSmtpSettings(); }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 393
            y: 113; width: 134; height: 20; radius: 5.5
            color: docMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Connection Doctor")
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: docMa; anchors.fill: parent
                onClicked: { sheet.dismiss(); sheet.openConnectionDoctor(); }
            }
        }

        // Bottom-left ? help button (x=20, y=216, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 216; width: 24; height: 24; radius: 12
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

        // Bottom buttons: Edit Message, Try Later, Try With Selected Server
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 95
            y: 216; width: 105.5; height: 24; radius: 7
            color: editMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Edit Message")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: editMa; anchors.fill: parent
                onClicked: { sheet.dismiss(); sheet.editMessage(); }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 262.5
            y: 216; width: 78; height: 24; radius: 7
            color: laterMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Try Later")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: laterMa; anchors.fill: parent
                onClicked: { sheet.dismiss(); sheet.tryLater(); }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 352.5
            y: 216; width: 174.5; height: 24; radius: 7
            color: retryMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Try With Selected Server")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: retryMa; anchors.fill: parent
                onClicked: {
                    const srv = (sheet.selectedIndex >= 0 && sheet.selectedIndex < sheet.servers.length)
                        ? sheet.servers[sheet.selectedIndex].name : "";
                    sheet.dismiss();
                    sheet.retryWithServer(srv);
                }
            }
        }

        // Help popover
        Rectangle {
            visible: sheet.helpOpen
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 156; width: 280; height: 54; radius: 8; z: 25
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Choose another outgoing SMTP server or run Connection Doctor to diagnose mail server connectivity.")
                font.family: Theme.uiFont; font.pixelSize: 11
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.helpOpen
        target: card
    }
}
