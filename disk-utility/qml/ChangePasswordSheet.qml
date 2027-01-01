import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ Change Password…, pixel-matched to macOS 27.3 Disk Utility's
// SUChangePasswordDialog.nib (405×268 pt modal sheet, true sRGB: Old password,
// New password, Verify + password-assistant key generator button, multi-line
// Password hint (recommended), Cancel and Change buttons).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property string volumeName: ""
    property string errorText: ""
    property var onChanged: null

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#414141" : "#e0e0e0"
    readonly property color hintFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hintRim: dark ? "#444444" : "#eaeaea"
    readonly property color keyFill: dark ? "#4f4f4f" : "#f9f9f9"
    readonly property color keyRim: dark ? "#686868" : "#b4b4b4"
    readonly property color btnFace: dark ? "#3e3e3e" : "#efefef"
    readonly property color btnPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? Theme.accent.bg : btnFace
    readonly property color primaryInk: activeControls ? "#ffffff" : bodyInk
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"

    function open(name, then) {
        volumeName = name || "";
        oldInput.text = "";
        newInput.text = "";
        verifyInput.text = "";
        hintInput.text = "";
        errorText = "";
        onChanged = then;
        visible = true;
        oldInput.forceActiveFocus();
    }

    function dismiss() {
        oldInput.text = "";
        newInput.text = "";
        verifyInput.text = "";
        visible = false;
        if (window && window.takeKeys) window.takeKeys();
    }

    function generatePassword() {
        const pw = (window && typeof window.generateStrongPassword === "function") ? window.generateStrongPassword() : "";
        if (!pw) return;
        newInput.text = pw;
        verifyInput.text = pw;
        errorText = "";
    }

    function submit() {
        if (newInput.text.length === 0) {
            errorText = qsTr("Enter a new password.");
            return;
        }
        if (newInput.text !== verifyInput.text) {
            errorText = qsTr("Passwords do not match.");
            return;
        }
        const cb = onChanged;
        const oldPw = oldInput.text;
        const newPw = newInput.text;
        const hint = hintInput.text.trim();
        dismiss();
        if (cb) cb(oldPw, newPw, hint);
    }

    anchors.fill: parent
    visible: false
    onVisibleChanged: if (!visible) {
        oldInput.text = "";
        newInput.text = "";
        verifyInput.text = "";
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && sheet.cardRadius > 0
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: chgPwMenu
        property var targetField: null
        onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
        onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(chgPwMenu.targetField && chgPwMenu.targetField.selectedText.length > 0 && chgPwMenu.targetField.echoMode !== TextInput.Password && chgPwMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: chgPwMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(chgPwMenu.targetField && chgPwMenu.targetField.selectedText.length > 0 && chgPwMenu.targetField.echoMode !== TextInput.Password && chgPwMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: chgPwMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(chgPwMenu.targetField && chgPwMenu.targetField.canPaste); onTriggered: chgPwMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(chgPwMenu.targetField && chgPwMenu.targetField.text.length > 0); onTriggered: chgPwMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 405
        height: 268
        radius: sheet.cardRadius
        color: sheet.ground
        border.width: sheet.cardRadius > 0 ? 1 : 0
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3e3e3e" : "#e0e0e0")
        layer.enabled: sheet.cardRadius > 0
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
        }

        // Old password
        Text { anchors.left: parent.left; anchors.leftMargin: 12; width: 102; horizontalAlignment: Text.AlignRight; y: 24.5; text: qsTr("Old password:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 123; y: 19; width: 267; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: oldInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: oldInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering; selectByMouse: true; clip: true
                KeyNavigation.tab: newInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; chgPwMenu.targetField = oldInput; chgPwMenu.open(); }
                }
            }
        }

        // New password
        Text { anchors.left: parent.left; anchors.leftMargin: 12; width: 102; horizontalAlignment: Text.AlignRight; y: 53.5; text: qsTr("New password:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 123; y: 48; width: 267; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: newInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: newInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering; selectByMouse: true; clip: true
                KeyNavigation.tab: verifyInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; chgPwMenu.targetField = newInput; chgPwMenu.open(); }
                }
            }
        }

        // Verify + Password Assistant key button
        Text { anchors.left: parent.left; anchors.leftMargin: 12; width: 102; horizontalAlignment: Text.AlignRight; y: 87.5; text: qsTr("Verify:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 123; y: 82; width: 237; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: verifyInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: verifyInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering; selectByMouse: true; clip: true
                KeyNavigation.tab: hintInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; chgPwMenu.targetField = verifyInput; chgPwMenu.open(); }
                }
            }
        }

        // Password assistant key button (x=367, y=83, w=22, h=22)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 367; y: 83; width: 22; height: 22; radius: 0
            color: keyMa.pressed ? sheet.btnPressed : sheet.keyFill
            border.width: 1
            border.color: sheet.keyRim

            Canvas {
                anchors.centerIn: parent
                width: 12; height: 18
                property bool dark: sheet.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    const fg = dark ? "#e4e3e3" : "#2a2a2a";
                    ctx.fillStyle = fg;
                    // Key head circle with hole
                    ctx.beginPath(); ctx.arc(6, 5.2, 4.2, 0, Math.PI * 2); ctx.fill();
                    ctx.fillStyle = dark ? "#424040" : "#f8f8f8";
                    ctx.beginPath(); ctx.arc(6, 4.8, 1.5, 0, Math.PI * 2); ctx.fill();
                    // Key shaft + teeth
                    ctx.fillStyle = fg;
                    ctx.fillRect(4.8, 8.8, 2.4, 7.4);
                    ctx.fillRect(7.0, 11.8, 2.0, 1.5);
                    ctx.fillRect(7.0, 14.4, 1.6, 1.4);
                }
            }
            MouseArea { id: keyMa; anchors.fill: parent; onClicked: sheet.generatePassword() }
        }

        // Validation message (y=115, hidden unless error)
        Text {
            visible: sheet.errorText !== ""
            anchors.left: parent.left; anchors.leftMargin: 123; y: 115; width: 267
            text: sheet.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 600
            color: "#ff453a"; renderType: Text.NativeRendering
        }

        // Password hint (recommended)
        Text { anchors.left: parent.left; anchors.leftMargin: 12; width: 102; horizontalAlignment: Text.AlignRight; y: 141.5; text: qsTr("Password hint:"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.ink; renderType: Text.NativeRendering }
        Text { anchors.left: parent.left; anchors.leftMargin: 12; width: 102; horizontalAlignment: Text.AlignRight; y: 165.5; text: qsTr("(recommended)"); font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); color: sheet.ink; renderType: Text.NativeRendering }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 124; y: 141; width: 265; height: 63
            color: sheet.hintFill
            border.width: 1
            border.color: hintInput.activeFocus ? Theme.accent.bg : sheet.hintRim
            TextEdit {
                id: hintInput
                anchors.fill: parent; anchors.margins: 4
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 12 }); color: sheet.ink; renderType: Text.NativeRendering; selectionColor: Theme.textHighlight; selectedTextColor: sheet.ink; selectByMouse: true; clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; chgPwMenu.targetField = hintInput; chgPwMenu.open(); }
                }
            }
        }

        // Cancel (x=235, y=224, w=71, h=24) & Change (x=318, y=224, w=71, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 235; y: 224; width: 71; height: 24; radius: 7
            color: canMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 318; y: 224; width: 71; height: 24; radius: 7
            color: chgMa.pressed ? (sheet.activeControls ? "#0066d6" : sheet.btnPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Change"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ "opsz": 13 }); color: sheet.primaryInk; renderType: Text.NativeRendering }
            MouseArea { id: chgMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible
        target: card
    }
}
