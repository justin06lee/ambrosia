import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ Encrypt… / Choose Password modal sheet, pixel-matched to macOS 27.3
// Disk Utility's SUPasswordEntryDialog.nib (405×235 pt, true sRGB).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card
    property string targetName: ""
    property var onDone: null
    property string errorText: ""

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: dark ? "#3b3b3b" : "#e7e7e7"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#444444" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? Theme.accent.bg : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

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
        pwInput.text = "";
        verInput.text = "";
        visible = false;
        onDone = null;
        if (window && window.takeKeys) window.takeKeys();
    }

    function generatePassword() {
        const out = (window && typeof window.generateStrongPassword === "function") ? window.generateStrongPassword() : "";
        if (!out) return;
        pwInput.text = out;
        verInput.text = out;
        errorText = "";
    }

    function submit() {
        if (pwInput.text.length === 0) {
            errorText = qsTr("Password cannot be empty.");
            return;
        }
        if (pwInput.text !== verInput.text) {
            errorText = qsTr("Passwords do not match.");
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
    onVisibleChanged: if (!visible) {
        pwInput.text = "";
        verInput.text = "";
        onDone = null;
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && sheet.cardRadius > 0
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: pwEntryMenu
        property var targetField: null
        onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
        onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(pwEntryMenu.targetField && pwEntryMenu.targetField.selectedText.length > 0 && pwEntryMenu.targetField.echoMode !== TextInput.Password && pwEntryMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: pwEntryMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(pwEntryMenu.targetField && pwEntryMenu.targetField.selectedText.length > 0 && pwEntryMenu.targetField.echoMode !== TextInput.Password && pwEntryMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: pwEntryMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(pwEntryMenu.targetField && pwEntryMenu.targetField.canPaste); onTriggered: pwEntryMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(pwEntryMenu.targetField && pwEntryMenu.targetField.text.length > 0); onTriggered: pwEntryMenu.targetField.selectAll() }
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
        height: 235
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

        // Row 1: Password
        Text {
            anchors.left: parent.left; anchors.leftMargin: 12; y: 15; width: 99.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Password:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 119; y: 15; width: 267; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                onTextChanged: sheet.errorText = ""
                KeyNavigation.tab: verInput
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pwEntryMenu.targetField = pwInput; pwEntryMenu.open(); }
                }
            }
        }

        // Row 2: Verify + Password Assistant key button
        Text {
            anchors.left: parent.left; anchors.leftMargin: 12; y: 49; width: 99.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Verify:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 119; y: 49; width: 239; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: verInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: verInput
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                onTextChanged: sheet.errorText = ""
                KeyNavigation.tab: hintInput
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pwEntryMenu.targetField = verInput; pwEntryMenu.open(); }
                }
            }
        }

        // Password Assistant key button (x=365, y=54, 20×20)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 365; y: 54; width: 20; height: 20
            border.width: 1
            border.color: sheet.dark ? "#5b5959" : "#b4b4b4"
            gradient: Gradient {
                GradientStop { position: 0.0; color: keyMa.pressed ? (sheet.dark ? "#333333" : "#e8e8e8") : (sheet.dark ? "#454343" : "#fafafa") }
                GradientStop { position: 1.0; color: keyMa.pressed ? (sheet.dark ? "#2c2c2c" : "#dcdcdc") : (sheet.dark ? "#3f3d3d" : "#f5f5f5") }
            }
            Canvas {
                anchors.fill: parent
                property color keyInk: sheet.dark ? "#e3e2e2" : "#252525"
                onKeyInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = keyInk;
                    // Key head (circle with inner hole)
                    ctx.beginPath();
                    ctx.arc(10, 7.2, 4.1, 0, Math.PI * 2);
                    ctx.fill();
                    // Inner hole of key head
                    ctx.fillStyle = sheet.dark ? "#424040" : "#f8f8f8";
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
            anchors.left: parent.left; anchors.leftMargin: 118; y: 82; width: 269
            text: sheet.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: 600
            color: "#ff3b30"
            renderType: Text.NativeRendering
        }

        // Row 3: Password hint + (recommended) + scrollable text box
        Text {
            anchors.left: parent.left; anchors.leftMargin: 12; y: 108.5; width: 99.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Password hint:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 12; y: 133.5; width: 99.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("(recommended)")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 120; y: 108; width: 265; height: 63
            color: sheet.boxFill
            border.width: 1
            border.color: hintInput.activeFocus ? Theme.accent.bg : sheet.boxBorder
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
                    font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                    selectByMouse: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; pwEntryMenu.targetField = hintInput; pwEntryMenu.open(); }
                    }
                }
            }
        }

        // Bottom buttons: Cancel & Choose
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 232; y: 191; width: 70.5; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 314.5; y: 191; width: 70.5; height: 24; radius: 6.5
            color: chooseMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Choose")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ "opsz": 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: chooseMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible
        target: card
    }
}
