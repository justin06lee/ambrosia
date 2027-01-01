import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Apple Music / Store Sign-In sheet, pixel-matched to macOS 27.3 Music's
// StoreAuthDialog.nib (522×230 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 522
    implicitHeight: 230

    property string headingText: qsTr("Sign in to Apple Music")
    property string explanationText: qsTr("Enter your Apple Account and password to access your Apple Music library and store purchases.")
    property string errorText: ""
    property string accountText: ""
    onAccountTextChanged: if (acctInput.text !== accountText) acctInput.text = accountText
    property string passwordText: ""
    onPasswordTextChanged: if (storePwInput.text !== passwordText) storePwInput.text = passwordText
    property bool rememberPassword: true
    property string checkboxLabel: qsTr("Remember this password")
    property var onSignIn: null
    property var onCreateAccount: null
    property var onHelp: null
    property var onOther: null
    signal helpRequested()
    signal otherRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color chkFill: rememberPassword
        ? (activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2"))
        : (dark ? "#403f3f" : "#ebebeb")
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#dadada" : "#515151"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        accountText = "";
        passwordText = "";
        errorText = "";
        rememberPassword = true;
        onSignIn = cb || null;
        visible = true;
        acctInput.forceActiveFocus();
    }

    function dismiss() {
        passwordText = "";
        visible = false;
        onSignIn = null;
    }

    function submit() {
        const cb = onSignIn;
        const a = accountText.trim();
        const p = passwordText;
        const rem = rememberPassword;
        dismiss();
        if (cb) cb(a, p, rem);
    }

    visible: false
    anchors.fill: parent
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: storeAuthMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(storeAuthMenu.targetField && storeAuthMenu.targetField.selectedText.length > 0 && storeAuthMenu.targetField.echoMode !== TextInput.Password && storeAuthMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: storeAuthMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(storeAuthMenu.targetField && storeAuthMenu.targetField.selectedText.length > 0 && storeAuthMenu.targetField.echoMode !== TextInput.Password && storeAuthMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: storeAuthMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(storeAuthMenu.targetField && storeAuthMenu.targetField.canPaste); onTriggered: storeAuthMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(storeAuthMenu.targetField && storeAuthMenu.targetField.text.length > 0); onTriggered: storeAuthMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 522
        height: 230
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3b3b3b" : "#d0d0d0")
        clip: true

        // 64×64 icon slot (20, 20)
        Canvas {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 17, 0, 56);
                g.addColorStop(0, "#6ed2fb"); g.addColorStop(1, "#3baee9");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        // Message heading (x=104, y=20.5, w=398, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 20.5; width: 398; height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            color: sheet.matchNib ? sheet.mutedInk : sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Explanation (x=104, y=47.5, w=398, h=14)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 47.5; width: 398; height: 14
            text: sheet.explanationText
            textFormat: Text.PlainText
            color: sheet.mutedInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Error line (x=104, y=72.5, w=398, h=14)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 72.5; width: 398; height: 14
            text: sheet.errorText
            textFormat: Text.PlainText
            color: sheet.matchNib ? sheet.mutedInk : "#ff453a"
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Apple Account label (x=104, y=97.5) + outer-rim field (103, 114, 191, 26)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 97.5; width: 189; height: 16
            text: qsTr("Apple Account")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 103; y: 114; width: 191; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: acctInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: sheet.accountText; onTextChanged: sheet.accountText = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                KeyNavigation.tab: storePwInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } storePwInput.forceActiveFocus(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; storeAuthMenu.targetField = acctInput; storeAuthMenu.open(); }
                }
            }
        }

        // Password label (x=313, y=97.5) + outer-rim field (312, 114, 191, 26)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 313; y: 97.5; width: 189; height: 16
            text: qsTr("Password")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 312; y: 114; width: 191; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: storePwInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: sheet.passwordText; onTextChanged: sheet.passwordText = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                KeyNavigation.backtab: acctInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; storeAuthMenu.targetField = storePwInput; storeAuthMenu.open(); }
                }
            }
        }

        // Checkbox (x=104, y=150, 16×16)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 150; width: 398; height: 16
            Rectangle {
                anchors.left: parent.left; width: 16; height: 16; radius: 4.5; color: sheet.chkFill
                Canvas {
                    anchors.fill: parent; visible: sheet.rememberPassword
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                    }
                }
            }
            Text {
                visible: !sheet.matchNib
                anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0; height: 16; text: sheet.checkboxLabel
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.rememberPassword = !sheet.rememberPassword }
        }

        // Help (?) button (20, 186, 24×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 186; width: 24; height: 24; radius: 12
            color: helpA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "?"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
            MouseArea {
                id: helpA; anchors.fill: parent
                Accessible.role: Accessible.Button; Accessible.name: qsTr("Help")
                onClicked: { if (sheet.onHelp) sheet.onHelp(); else sheet.helpRequested(); }
            }
        }

        // Other button (104, 186, 58.5×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 186; width: 58.5; height: 24; radius: 7
            color: otherA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Other"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: otherA; anchors.fill: parent
                Accessible.role: Accessible.Button; Accessible.name: qsTr("Other")
                onClicked: { if (sheet.onOther) sheet.onOther(); else sheet.otherRequested(); }
            }
        }

        // Create Apple Account button (162.5, 186, 156.5×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 162.5; y: 186; width: 156.5; height: 24; radius: 7
            color: createA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Create Apple Account"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: createA; anchors.fill: parent; onClicked: { if (sheet.onCreateAccount) sheet.onCreateAccount(); } }
        }

        // Cancel button (350, 186, 70×24)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left; anchors.leftMargin: 350; y: 186; width: 70; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: activeFocus ? 2 : 0
            border.color: "#017aff"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (432, 186, 70×24)
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left; anchors.leftMargin: 432; y: 186; width: 70; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: okA.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            border.width: activeFocus ? 2 : 0
            border.color: "#93b3f7"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.activeControls ? "#ffffff" : sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
}
