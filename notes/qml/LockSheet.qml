import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ Lock Note / Remove Lock modal sheet, styled to macOS 27.3 true sRGB
// tokens (matching FolderSheet.qml): "set" mode asks for Password, Verify, and
// optional Hint; "remove" mode asks for the current password to permanently
// decrypt the note back to plaintext Markdown.
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property string mode: "set" // "set" | "remove"
    property string noteTitle: ""
    property string errorText: ""
    property var onAccepted: null

    readonly property bool isSet: mode === "set"
    readonly property bool canSubmit: isSet
        ? (pwInput.text.length > 0 && verifyInput.text.length > 0 && pwInput.text === verifyInput.text)
        : pwInput.text.length > 0
    readonly property bool mismatch: isSet && verifyInput.text.length > 0 && pwInput.text !== verifyInput.text

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#383636" : "#d9d9d9")
    readonly property color btnFace: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnDisabled: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color mutedInk: dark ? "#a09e9d" : "#6c6c6c"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#bcbcbc"
    readonly property color errInk: dark ? "#ff6961" : "#d70015"

    function askSet(title, then) {
        mode = "set";
        noteTitle = title || qsTr("Note");
        errorText = "";
        pwInput.text = "";
        verifyInput.text = "";
        hintInput.text = "";
        onAccepted = then;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function askRemove(title, then) {
        mode = "remove";
        noteTitle = title || qsTr("Note");
        errorText = "";
        pwInput.text = "";
        verifyInput.text = "";
        hintInput.text = "";
        onAccepted = then;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        pwInput.text = "";
        verifyInput.text = "";
        hintInput.text = "";
        errorText = "";
    }
    onVisibleChanged: if (!visible) { pwInput.text = ""; verifyInput.text = ""; }

    function submit() {
        if (!canSubmit) {
            if (mismatch)
                errorText = qsTr("Passwords do not match.");
            return;
        }
        const cb = onAccepted;
        if (!cb) {
            dismiss();
            return;
        }
        const result = cb(pwInput.text, hintInput.text.trim());
        if (result === false) {
            errorText = qsTr("Incorrect password. Try again.");
            pwInput.selectAll();
            pwInput.forceActiveFocus();
            return;
        }
        dismiss();
    }

    anchors.fill: parent
    visible: false

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: (mouse) => mouse.accepted = true
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 400
        height: sheet.isSet ? 256 : 184
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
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

        // Heading
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20; width: 360
            horizontalAlignment: Text.AlignLeft
            text: sheet.isSet ? qsTr("Lock Note") : qsTr("Remove Lock")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Subtitle
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 40; width: 360
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.isSet
                ? qsTr("Set a password to encrypt “%1” on disk.").arg(sheet.noteTitle)
                : qsTr("Enter the password to remove encryption from “%1”.").arg(sheet.noteTitle)
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: sheet.mutedInk
            renderType: Text.NativeRendering
        }

        // Password row
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 74; width: 78
            horizontalAlignment: Text.AlignRight
            text: qsTr("Password:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 69; width: 274; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Password")
                Accessible.passwordEdit: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                renderType: Text.NativeRendering
                selectByMouse: true
                clip: true
                onTextEdited: sheet.errorText = ""
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.isSet ? verifyInput.forceActiveFocus() : sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.isSet ? verifyInput.forceActiveFocus() : sheet.submit(); }
                Keys.onTabPressed: if (sheet.isSet) verifyInput.forceActiveFocus()
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        sheet.dismiss();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            pwInput.forceActiveFocus();
                            pwCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: pwCtxMenu
                    onAboutToShow: { const w = pwInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = pwInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: pwInput.canPaste; onTriggered: { pwInput.paste(); sheet.errorText = ""; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: pwInput.text.length > 0; onTriggered: pwInput.selectAll() }
                }
            }
        }

        // Verify row (set mode)
        Text {
            visible: sheet.isSet
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 110; width: 78
            horizontalAlignment: Text.AlignRight
            text: qsTr("Verify:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.isSet
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 105; width: 274; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: verifyInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: verifyInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Verify Password")
                Accessible.passwordEdit: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                renderType: Text.NativeRendering
                selectByMouse: true
                clip: true
                onTextEdited: sheet.errorText = ""
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onTabPressed: hintInput.forceActiveFocus()
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        sheet.dismiss();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            verifyInput.forceActiveFocus();
                            verifyCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: verifyCtxMenu
                    onAboutToShow: { const w = verifyInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = verifyInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: verifyInput.canPaste; onTriggered: { verifyInput.paste(); sheet.errorText = ""; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: verifyInput.text.length > 0; onTriggered: verifyInput.selectAll() }
                }
            }
        }

        // Hint row (set mode)
        Text {
            visible: sheet.isSet
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 146; width: 78
            horizontalAlignment: Text.AlignRight
            text: qsTr("Hint:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.isSet
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 141; width: 274; height: 26; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: hintInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: hintInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        sheet.dismiss();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            hintInput.forceActiveFocus();
                            hintCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: hintCtxMenu
                    onAboutToShow: { const w = hintInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = hintInput.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Cut"); enabled: hintInput.selectedText.length > 0; onTriggered: hintInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: hintInput.selectedText.length > 0; onTriggered: hintInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: hintInput.canPaste; onTriggered: hintInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: hintInput.text.length > 0; onTriggered: hintInput.selectAll() }
                }
                Text {
                    visible: hintInput.text === ""
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Optional")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.mutedInk
                    renderType: Text.NativeRendering
                }
            }
        }

        // Validation / error line
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: sheet.isSet ? 176 : 104
            width: 274
            horizontalAlignment: Text.AlignLeft
            visible: text !== ""
            text: sheet.errorText !== "" ? sheet.errorText : (sheet.mismatch ? qsTr("Passwords do not match.") : "")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: sheet.errInk
            renderType: Text.NativeRendering
        }

        // Cancel button
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 184
            y: card.height - 44
            width: 84
            height: 24
            radius: 6
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Primary action button
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 276
            y: card.height - 44
            width: 104
            height: 24
            radius: 6
            color: !sheet.canSubmit ? sheet.btnDisabled : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                text: sheet.isSet ? qsTr("Lock Note") : qsTr("Remove Lock")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.canSubmit ? 500 : 400
                color: sheet.canSubmit ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canSubmit
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible
        target: card
    }
}
