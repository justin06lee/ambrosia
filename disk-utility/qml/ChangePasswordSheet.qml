import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Change Password…, pixel-matched to macOS 27.3 Disk Utility's
// SUChangePasswordDialog.nib (405×268 pt modal sheet, true sRGB: Old password,
// New password, Verify + password-assistant key generator button, multi-line
// Password hint (recommended), Cancel and Change buttons).
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property real cardRadius: 16
    property string volumeName: ""
    property string errorText: ""
    property var onChanged: null

    readonly property color ground: Theme.dark ? "#272727" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#414141" : "#e0e0e0"
    readonly property color hintFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color hintRim: Theme.dark ? "#444444" : "#eaeaea"
    readonly property color keyFill: Theme.dark ? "#494949" : "#f9f9f9"
    readonly property color keyRim: Theme.dark ? "#646464" : "#b4b4b4"
    readonly property color btnFace: Theme.dark ? "#3e3e3e" : "#efefef"
    readonly property color btnPressed: Theme.dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#007aff" : btnFace
    readonly property color primaryInk: activeControls ? "#ffffff" : bodyInk
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e6e6e5" : "#262626"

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
        visible = false;
        if (window && window.takeKeys) window.takeKeys();
    }

    function generatePassword() {
        const chars = "abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        let parts = [];
        for (let g = 0; g < 3; g++) {
            let chunk = "";
            for (let i = 0; i < 4; i++)
                chunk += chars[Math.floor(Math.random() * chars.length)];
            parts.push(chunk);
        }
        const pw = parts.join("-");
        newInput.text = pw;
        verifyInput.text = pw;
        errorText = "";
    }

    function submit() {
        if (newInput.text.length === 0) {
            errorText = "Enter a new password.";
            return;
        }
        if (newInput.text !== verifyInput.text) {
            errorText = "Passwords do not match.";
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
        width: 405
        height: 268
        radius: sheet.cardRadius
        color: sheet.ground
        border.width: sheet.cardRadius > 0 ? 1 : 0
        border.color: Theme.dark ? "#3e3e3e" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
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
        }

        // Old password
        Text { x: 116 - implicitWidth; y: 24; text: "Old password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 123; y: 19; width: 267; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: oldInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: oldInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.ink; clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // New password
        Text { x: 116 - implicitWidth; y: 53; text: "New password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 123; y: 48; width: 267; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: newInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: newInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.ink; clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Verify + Password Assistant key button
        Text { x: 116 - implicitWidth; y: 87; text: "Verify:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Rectangle {
            x: 123; y: 82; width: 237; height: 26; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: verifyInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: verifyInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter; echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.ink; clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Password assistant key button (x=367, y=83, w=22, h=22)
        Rectangle {
            x: 367; y: 83; width: 22; height: 22; radius: 0
            color: keyMa.pressed ? sheet.btnPressed : sheet.keyFill
            border.width: 1
            border.color: sheet.keyRim

            Canvas {
                anchors.centerIn: parent
                width: 12; height: 18
                property bool dark: Theme.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    const fg = dark ? "#ffffff" : "#262626";
                    ctx.fillStyle = fg;
                    // Key head circle with hole
                    ctx.beginPath(); ctx.arc(6, 5.2, 4.2, 0, Math.PI * 2); ctx.fill();
                    ctx.fillStyle = dark ? "#494949" : "#f9f9f9";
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
            x: 123; y: 115; width: 267
            text: sheet.errorText
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 600
            color: "#ff453a"; renderType: Text.NativeRendering
        }

        // Password hint (recommended)
        Text { x: 116 - implicitWidth; y: 141; text: "Password hint:"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
        Text { x: 116 - implicitWidth; y: 165; text: "(recommended)"; font.family: Theme.uiFont; font.pixelSize: 11; color: sheet.bodyInk; renderType: Text.NativeRendering }

        Rectangle {
            x: 124; y: 141; width: 265; height: 63
            color: sheet.hintFill
            border.width: 1
            border.color: hintInput.activeFocus ? "#007aff" : sheet.hintRim
            TextEdit {
                id: hintInput
                anchors.fill: parent; anchors.margins: 4
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont; font.pixelSize: 12; color: sheet.ink; clip: true
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel (x=235, y=224, w=71, h=24) & Change (x=318, y=224, w=71, h=24)
        Rectangle {
            x: 235; y: 224; width: 71; height: 24; radius: 7
            color: canMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.bodyInk; renderType: Text.NativeRendering }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
        Rectangle {
            x: 318; y: 224; width: 71; height: 24; radius: 7
            color: chgMa.pressed ? (sheet.activeControls ? "#0066d6" : sheet.btnPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; text: "Change"; font.family: Theme.uiFont; font.pixelSize: 13; color: sheet.primaryInk; renderType: Text.NativeRendering }
            MouseArea { id: chgMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
}
