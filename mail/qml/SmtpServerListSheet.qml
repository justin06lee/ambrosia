import QtQuick
import Ambrosia

// Mail Edit SMTP Server List sheet, pixel-matched to macOS 27.3 Mail's
// SMTPSettings.nib (471×507 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 471
    implicitHeight: 507
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property bool showTabPill: true
    // Each entry: { accountId, description, host, port, useTls, userName, accountName, dirty }
    property var servers: []
    property int serverRevision: 0
    property int selectedIndex: 0
    property int activeTab: 0
    property string descriptionText: ""
    property string userNameText: ""
    property string passwordText: ""
    property string hostNameText: ""
    property bool autoManage: false
    property string portText: ""
    property bool useTls: true
    property string authMethod: "Password"
    property string errorText: ""

    signal addServerClicked()
    signal removeServerClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    // Keeps in-progress edits on the currently selected row in place without
    // tearing down ListView delegates, so switching rows never discards edits.
    function syncCurrentToServers() {
        if (matchNib || !Array.isArray(servers) || selectedIndex < 0 || selectedIndex >= servers.length)
            return;
        const cur = servers[selectedIndex];
        if (!cur)
            return;
        cur.host = String(hostNameText || "");
        cur.portText = String(portText || "");
        cur.useTls = Boolean(useTls);
        cur.dirty = true;
        serverRevision = serverRevision + 1;
    }

    function selectRow(idx) {
        if (!Array.isArray(servers) || idx < 0 || idx >= servers.length) {
            selectedIndex = -1;
            descriptionText = "";
            userNameText = "";
            passwordText = "";
            hostNameText = "";
            portText = "";
            useTls = true;
            return;
        }
        selectedIndex = idx;
        const row = servers[idx];
        descriptionText = String(row.description || row.accountName || "");
        userNameText = String(row.userName || "");
        passwordText = "";
        hostNameText = String(row.host || "");
        portText = row.portText !== undefined ? String(row.portText) : String(row.port || (row.useTls !== false ? 465 : 587));
        useTls = row.useTls !== false;
        errorText = "";
    }

    onServersChanged: {
        if (!matchNib && Array.isArray(servers) && servers.length > 0 && (selectedIndex < 0 || selectedIndex >= servers.length))
            selectRow(0);
        else if (!matchNib && (!Array.isArray(servers) || servers.length === 0))
            selectRow(-1);
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && !root.matchNib
        onActivated: root.accepted()
    }

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color phInk: dark ? "#9a9a9a" : "#787878"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color colDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color boxBorderOuter: dark ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dark ? "#363434" : "#f4f4f4"
    readonly property color innerDiv: dark ? "#454343" : "#dedede"
    readonly property color fieldFill: dark ? "#212121" : "#f9f9f9"
    readonly property color fieldBorder: dark ? "#464646" : "#dbdbdb"
    readonly property color checkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color checkOffFill: dark ? "#3d3b3b" : "#eeeeee"
    readonly property color boxPopFill: dark ? "#424141" : "#e9e9e9"
    readonly property color disPopFill: dark ? "#373737" : "#f1f1f1"
    readonly property bool hasSelection: !matchNib && Array.isArray(servers) && selectedIndex >= 0 && selectedIndex < servers.length

    component SmtpField: Rectangle {
        id: fld
        property string value: ""
        property string placeholder: ""
        property bool rightAlign: false
        property bool editable: false
        property string inputName: ""
        signal edited(string nextText)
        height: 24; radius: 6
        color: root.fieldFill
        border.width: fldInput.activeFocus ? 2 : 1
        border.color: fldInput.activeFocus ? Theme.accent.bg : root.fieldBorder

        Text {
            visible: !fld.editable || fld.value.length === 0
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 6.5; anchors.rightMargin: 6.5
            y: 0; height: parent.height
            text: (!fld.editable && fld.value.length > 0) ? fld.value : fld.placeholder
            color: (!fld.editable && fld.value.length > 0) ? root.labelInk : root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: fld.rightAlign ? Text.AlignRight : Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: fldInput
            objectName: fld.inputName
            visible: fld.editable
            enabled: fld.editable
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 6.5; anchors.rightMargin: 6.5
            y: 0; height: parent.height
            text: fld.value
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
            selectByMouse: true
            horizontalAlignment: fld.rightAlign ? TextInput.AlignRight : TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: fld.edited(text)
        }
    }

    // SMTP Servers Table (x=20, y=16, w=431, h=142)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20; y: 16; width: 431; height: 142
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            anchors.left: parent.left; anchors.leftMargin: 1; y: 1; width: 429; height: 27
            Text { anchors.left: parent.left; anchors.leftMargin: 10.5; y: 6.5; width: 96; height: 15; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Description"); color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 109.5; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { anchors.left: parent.left; anchors.leftMargin: 115.5; y: 6.5; width: 96; height: 15; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Server Name"); color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 215; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { anchors.left: parent.left; anchors.leftMargin: 221; y: 6.5; width: 178; height: 15; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("In Use By Account"); color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 404.5; y: 6; width: 1; height: 16; color: root.colDivider }
        }
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 28; width: 429; height: 1; color: root.headerLine }
        Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 29; width: 429; height: 0.5; color: root.headerShadow }

        ListView {
            visible: !root.matchNib
            anchors.left: parent.left; anchors.leftMargin: 1; y: 30; width: 429; height: 111
            clip: true
            model: root.servers
                    ScrollKeeper { scopeKey: "smtp" }
            delegate: Item {
                required property var modelData
                required property int index
                objectName: "smtpServerRow_" + index
                width: ListView.view ? ListView.view.width : 429
                height: 22
                readonly property bool isSel: index === root.selectedIndex
                Rectangle {
                    anchors.fill: parent
                    color: parent.isSel ? Theme.accent.bg : "transparent"
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 10; width: 96; height: parent.height
                    horizontalAlignment: Text.AlignLeft
                    text: String(modelData.description || modelData.accountName || "")
                    color: parent.isSel ? "#ffffff" : root.labelInk
                    elide: Text.ElideRight
                    font.family: Theme.uiFont; font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 115; width: 96; height: parent.height
                    horizontalAlignment: Text.AlignLeft
                    text: root.serverRevision >= 0 ? String(modelData.host || "") : ""
                    color: parent.isSel ? "#ffffff" : root.labelInk
                    elide: Text.ElideRight
                    font.family: Theme.uiFont; font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 221; width: 196; height: parent.height
                    horizontalAlignment: Text.AlignLeft
                    text: String(modelData.accountName || "")
                    color: parent.isSel ? "#ffffff" : root.labelInk
                    elide: Text.ElideRight
                    font.family: Theme.uiFont; font.pixelSize: 11
                    verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectRow(index)
                }
            }
        }
    }

    // Segmented + | - control (standalone SMTP add/remove is tied to Accounts)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20; y: 166; width: 48; height: 24; radius: 7
        color: root.btnFill
        opacity: root.matchNib ? 1.0 : 0.45
        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            Item {
                anchors.left: parent.left; y: 0; width: 24; height: 24
                Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
                Rectangle { anchors.centerIn: parent; width: 1.25; height: 10; radius: 0.6; color: root.btnInk }
                MouseArea { anchors.fill: parent; enabled: root.matchNib; onClicked: root.addServerClicked() }
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 23.5; y: 5; width: 1; height: 14; color: root.segDiv }
            Item {
                anchors.left: parent.left; anchors.leftMargin: 24; y: 0; width: 24; height: 24
                Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
                MouseArea { anchors.fill: parent; enabled: root.matchNib; onClicked: root.removeServerClicked() }
            }
        }
    }

    // Tabbed details box (x=20, y=207, w=431, h=244, r=5, double 0.5pt rim)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20; y: 207; width: 431; height: 244; radius: 5
        color: root.boxBorderOuter
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 4.5
            color: root.boxBorderInner
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 4
                color: root.boxFill
            }
        }
    }

    // Tab pill strip centered at top of box (x=144.5, y=197.5, w=182, h=20, r=5)
    Rectangle {
        visible: root.showTabPill
        anchors.left: parent.left; anchors.leftMargin: 144.5; y: 197.5; width: 182; height: 20; radius: 5
        color: root.matchNib ? root.color : root.btnFill
        Rectangle {
            visible: !root.matchNib
            anchors.left: parent.left; anchors.leftMargin: root.activeTab === 0 ? 1 : 109; y: 1; width: root.activeTab === 0 ? 108 : 72; height: 18; radius: 4
            color: root.dark ? "#545454" : "#ffffff"
        }
        Text { visible: !root.matchNib; anchors.left: parent.left; anchors.leftMargin: 1; y: 0; width: 108; height: 20; text: qsTr("Account Information"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
        Text { visible: !root.matchNib; anchors.left: parent.left; anchors.leftMargin: 109; y: 0; width: 72; height: 20; text: qsTr("Advanced"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
    }

    // Form rows inside box
    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 233; width: 106.5; height: 16; text: qsTr("Description:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { anchors.left: parent.left; anchors.leftMargin: 189; y: 229; width: 242.5; value: root.descriptionText; placeholder: root.hasSelection ? "" : qsTr("No Selection") }

    Rectangle { anchors.left: parent.left; anchors.leftMargin: 40; y: 259.5; width: 391; height: 1; color: root.innerDiv }

    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 272; width: 106.5; height: 16; text: qsTr("User Name:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { anchors.left: parent.left; anchors.leftMargin: 189; y: 268; width: 242.5; value: root.userNameText; placeholder: root.hasSelection ? "" : qsTr("No Selection") }

    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 302; width: 106.5; height: 16; text: qsTr("Password:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { anchors.left: parent.left; anchors.leftMargin: 189; y: 298; width: 242.5; value: root.passwordText; placeholder: root.hasSelection ? "" : qsTr("No Selection") }

    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 332; width: 106.5; height: 16; text: qsTr("Host Name:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField {
        anchors.left: parent.left; anchors.leftMargin: 189; y: 328; width: 242.5
        value: root.hostNameText
        placeholder: root.hasSelection ? "smtp.example.com" : qsTr("No Selection")
        editable: root.hasSelection
        inputName: "smtpHostInput"
        onEdited: (t) => { root.hostNameText = t; root.errorText = ""; root.syncCurrentToServers(); }
    }

    // Automatically manage connection settings (disabled: manual host/port/TLS edited below)
    Item {
        anchors.left: parent.left; anchors.leftMargin: 190; y: 359; width: 240; height: 14
        opacity: root.matchNib ? 1.0 : 0.45
        Rectangle {
            anchors.left: parent.left
            width: 14; height: 14; radius: 4
            color: (root.hasSelection && root.autoManage) ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.hasSelection && root.autoManage
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d")
                    if (!c) return
                    c.clearRect(0, 0, width, height)
                    c.strokeStyle = tick; c.lineWidth = 1.65; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(3.5, 7.2); c.lineTo(6.0, 9.8); c.lineTo(10.6, 4.2); c.stroke()
                }
            }
        }
        Text { anchors.left: parent.left; anchors.leftMargin: 17.5; anchors.right: parent.right; y: 0; height: 14; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Automatically manage connection settings"); color: root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    }

    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 384; width: 106.5; height: 16; text: qsTr("Port:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField {
        anchors.left: parent.left; anchors.leftMargin: 189; y: 380; width: 148
        value: root.portText
        placeholder: root.hasSelection ? "465" : "0"
        rightAlign: true
        editable: root.hasSelection
        inputName: "smtpPortInput"
        onEdited: (t) => { root.portText = t; root.errorText = ""; root.syncCurrentToServers(); }
    }

    Item {
        anchors.left: parent.left; anchors.leftMargin: 344; y: 385; width: 90; height: 14
        Rectangle {
            anchors.left: parent.left
            width: 14; height: 14; radius: 4
            color: (root.hasSelection && root.useTls) ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.hasSelection && root.useTls
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d")
                    if (!c) return
                    c.clearRect(0, 0, width, height)
                    c.strokeStyle = tick; c.lineWidth = 1.65; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(3.5, 7.2); c.lineTo(6.0, 9.8); c.lineTo(10.6, 4.2); c.stroke()
                }
            }
        }
        Text { anchors.left: parent.left; anchors.leftMargin: 17.5; anchors.right: parent.right; y: 0; height: 14; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Use TLS/SSL"); color: root.hasSelection ? root.headerInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { objectName: "smtpTlsCheck"; anchors.fill: parent; enabled: root.hasSelection; onClicked: { root.useTls = !root.useTls; root.syncCurrentToServers(); } }
    }

    Text {
        visible: !root.matchNib
        anchors.left: parent.left; anchors.leftMargin: 190; y: 433; width: 242
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: qsTr("TLS required (Implicit TLS on 465; STARTTLS on 587).")
        color: root.phInk
        font.family: Theme.uiFont; font.pixelSize: 9
        renderType: Text.NativeRendering
    }

    Text { anchors.left: parent.left; anchors.leftMargin: 75; y: 413; width: 106.5; height: 16; text: qsTr("Authentication:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 190; y: 411; width: 240.5; height: 20; radius: 5
        color: root.hasSelection ? root.boxPopFill : root.disPopFill
        Text {
            visible: root.hasSelection
            anchors.left: parent.left; anchors.leftMargin: 10
            anchors.right: parent.right; anchors.rightMargin: 20
            y: 0; height: parent.height
            horizontalAlignment: Text.AlignLeft
            text: root.authMethod
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: 3.5; width: 11; height: 13
            property color ink: root.hasSelection ? root.btnInk : root.disabledInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.8, 4.8); ctx.lineTo(5.5, 2.1); ctx.lineTo(8.2, 4.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.8, 8.2); ctx.lineTo(5.5, 10.9); ctx.lineTo(8.2, 8.2); ctx.stroke()
            }
        }
    }

    Text {
        objectName: "smtpErrorLabel"
        visible: root.errorText !== ""
        anchors.left: parent.left; anchors.leftMargin: 54; y: 468; width: 245
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: root.errorText
        color: Theme.color.palette.red
        font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Bottom buttons: Help ?, Cancel, OK (y=463)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20; y: 463; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 307; y: 463; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { objectName: "smtpCancelBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 385; y: 463; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { objectName: "smtpOkBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
    FocusTrap {
        active: root.visible && !root.matchNib
        target: root
    }
}
