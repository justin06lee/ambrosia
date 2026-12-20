import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Encrypt… / Choose Password modal sheet, pixel-matched to macOS 27.3
// Disk Utility's SUPasswordEntryDialog.nib (405×235 pt, true sRGB).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card
    property string targetName: ""
    property var onDone: null
    property string errorText: ""

    readonly property color ground: Theme.dark ? "#272727" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#353535" : "#e0e0e0"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#444444" : "#eaeaea"
    readonly property color ctrlFill: Theme.dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#007aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color btnInk: Theme.dark ? "#e6e6e5" : "#262626"

    function open(name, callback) {
        targetName = name || "";
        onDone = callback || null;
        pwInput.text = "";
        verInput.text = "";
        hintInput.text = "";
        errorText = "";
        visible = true;
        Qt.callLater(() => pwInput.forceActiveFocus());
    }

    function dismiss() {
        visible = false;
        onDone = null;
    }

    function generatePassword() {
        const chars = "abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        let out = "";
        for (let g = 0; g < 3; g++) {
            if (g > 0) out += "-";
            for (let i = 0; i < 4; i++) {
                out += chars.charAt(Math.floor(Math.random() * chars.length));
            }
        }
        pwInput.text = out;
        verInput.text = out;
        errorText = "";
    }

    function submit() {
        if (pwInput.text.length === 0) {
            errorText = "Password cannot be empty.";
            return;
        }
        if (pwInput.text !== verInput.text) {
            errorText = "Passwords do not match.";
            return;
        }
        const cb = onDone;
        const pw = pwInput.text;
        const hint = hintInput.text;
        dismiss();
        if (cb) cb(pw, hint);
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
        width: 405
        height: 235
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

        // Row 1: Password
        Text {
            x: 12; y: 15; width: 99.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Password:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 119; y: 15; width: 267; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"; selectedTextColor: "#ffffff"
                clip: true
                onTextChanged: sheet.errorText = ""
                Keys.onEscapePressed: sheet.dismiss()
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
            }
        }

        // Row 2: Verify + Password Assistant key button
        Text {
            x: 12; y: 49; width: 99.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Verify:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 119; y: 49; width: 239; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: verInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: verInput
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"; selectedTextColor: "#ffffff"
                clip: true
                onTextChanged: sheet.errorText = ""
                Keys.onEscapePressed: sheet.dismiss()
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
            }
        }

        // Password Assistant key button (x=365, y=54, 20×20)
        Rectangle {
            x: 365; y: 54; width: 20; height: 20
            border.width: 1
            border.color: Theme.dark ? "#565656" : "#b4b4b4"
            gradient: Gradient {
                GradientStop { position: 0.0; color: keyMa.pressed ? (Theme.dark ? "#333333" : "#e8e8e8") : (Theme.dark ? "#404040" : "#fafafa") }
                GradientStop { position: 1.0; color: keyMa.pressed ? (Theme.dark ? "#2c2c2c" : "#dcdcdc") : (Theme.dark ? "#393939" : "#f5f5f5") }
            }
            Canvas {
                anchors.fill: parent
                property color keyInk: Theme.dark ? "#e3e3e3" : "#252525"
                onKeyInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = keyInk;
                    // Key head (circle with inner hole)
                    ctx.beginPath();
                    ctx.arc(10, 7.2, 4.1, 0, Math.PI * 2);
                    ctx.fill();
                    // Inner hole of key head
                    ctx.fillStyle = Theme.dark ? "#3e3e3e" : "#f9f9f9";
                    ctx.beginPath();
                    ctx.arc(10, 6.2, 1.35, 0, Math.PI * 2);
                    ctx.fill();
                    // Key shaft + teeth
                    ctx.fillStyle = keyInk;
                    ctx.fillRect(8.8, 10.6, 2.4, 6.6);
                    ctx.fillRect(11.0, 12.6, 1.8, 1.4);
                    ctx.fillRect(11.0, 15.0, 2.2, 1.4);
                }
            }
            MouseArea {
                id: keyMa
                anchors.fill: parent
                onClicked: sheet.generatePassword()
            }
        }

        // Optional validation error message (hidden by default as in nib)
        Text {
            visible: sheet.errorText.length > 0
            x: 118; y: 82; width: 269
            text: sheet.errorText
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 600
            color: "#ff3b30"
            renderType: Text.NativeRendering
        }

        // Row 3: Password hint + (recommended) + scrollable text box
        Text {
            x: 12; y: 108; width: 99.5
            horizontalAlignment: Text.AlignRight
            text: "Password hint:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Text {
            x: 12; y: 133; width: 99.5
            horizontalAlignment: Text.AlignRight
            text: "(recommended)"
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 120; y: 108; width: 265; height: 63
            color: sheet.boxFill
            border.width: 1
            border.color: hintInput.activeFocus ? "#007aff" : sheet.boxBorder
            Flickable {
                anchors.fill: parent
                anchors.margins: 4
                contentWidth: width
                contentHeight: Math.max(height, hintInput.paintedHeight)
                clip: true
                TextEdit {
                    id: hintInput
                    width: parent.width
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: sheet.labelInk
                    selectionColor: "#017aff"; selectedTextColor: "#ffffff"
                    Keys.onEscapePressed: sheet.dismiss()
                }
            }
        }

        // Bottom buttons: Cancel & Choose
        Rectangle {
            x: 232; y: 191; width: 70.5; height: 24; radius: 6.5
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
            x: 314.5; y: 191; width: 70.5; height: 24; radius: 6.5
            color: chooseMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                text: "Choose"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: chooseMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
}
