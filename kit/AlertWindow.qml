import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia

// An alert, as a Mac raises one, for an app of ours to ask or tell with
// where it has no window to say it on (kit/alert.h raises it, from C++). Measured from
// macOS 27's in Dark (2026-11-28, an alert of a program of our own shown
// behind everything; the icon's place from Disk Utility's): a card 260
// wide with corners of 20; the app's icon 64 across at 19, 19; the words
// 218 wide from 21, 99 down (19 with no icon): what it says in bold, more
// about it 8 under that, both 13; a password's field 228 by 24, 14 under
// the words; the buttons 28 tall 15 under that and 16 from the foot, one
// 228 wide or two of 110, 8 apart, the one Return presses at the right.
// The card draws its own shadow inside a window larger than it, so an app
// needs nothing else to show one.
//
// `buttons` is [{ text, role, primary, cancel }] (OK alone when none is
// given): Return presses the primary one, Escape the one marked cancel.
// `answered` says which, and what was typed when `secret` asked for a
// password. Whoever made the window takes it away once it has answered
// (kit/alert.h).
Window {
    id: alert

    // The app's icon by its name in the Ambrosia icon theme, or none.
    property string icon
    property string heading
    property string detail
    property var buttons: []
    property bool secret: false
    signal answered(string role, string typed)

    property bool dark: Theme.dark
    property bool forceActive: false
    readonly property bool looksActive: active || forceActive
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    readonly property color ground: dark ? "#464646" : "#f2f2f2"
    readonly property color field: dark ? "#191818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#313030" : "#eeeeee")
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color push: dark ? "#565656" : "#e2e2e2"
    readonly property color ink: dark ? "#e4e4e4" : "#272727"
    readonly property bool centered: !secret && headText.lineCount <= 1 && (detail === "" || detailText.lineCount <= 1)
    readonly property var shown: buttons.length > 0 ? buttons : [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }]

    // Room round the card for its shadow.
    readonly property int aside: 44
    readonly property int above: 26
    readonly property int below: 62

    property bool said: false
    property bool showSecret: false
    TextEdit { id: clipHelper; visible: false }
    function copyAlertText() {
        const msg = [heading, detail].filter(s => s && s !== "").join("\n");
        if (!msg) return;
        clipHelper.text = msg;
        clipHelper.selectAll();
        clipHelper.copy();
    }
    function answer(role) {
        if (said)
            return;
        said = true;
        const typed = input.text;
        input.text = "";
        showSecret = false;
        hide();
        answered(role, typed);
    }
    function triggerButton(told) {
        if (!told)
            return;
        if (secret && input.text === "" && !told.cancel)
            return;
        answer(told.role);
    }
    function accept() {
        const button = shown.find(each => each.primary) ?? shown[shown.length - 1];
        triggerButton(button);
    }
    function cancel() {
        const button = shown.find(each => each.cancel);
        if (button)
            answer(button.role);
    }
    // Closed from outside (the session ending): as Escape, and with no
    // button for that, as nothing chosen.
    function dismiss() {
        answer(shown.find(each => each.cancel)?.role ?? "");
    }

    title: "\u200b"
    flags: Qt.Dialog | Qt.FramelessWindowHint
    modality: transientParent ? Qt.WindowModal : Qt.NonModal
    readonly property int wide: 260 + 2 * aside
    readonly property int tall: Math.ceil(card.height) + above + below
    width: wide
    height: tall
    minimumWidth: wide
    maximumWidth: wide
    minimumHeight: tall
    maximumHeight: tall
    color: "transparent"
    onClosing: if (!said) dismiss()
    onVisibleChanged: {
        if (visible) {
            (secret ? input : keys).forceActiveFocus();
        } else {
            input.text = "";
            showSecret = false;
        }
    }

    component Words: Text {
        width: 216
        topPadding: 0.5
        wrapMode: Text.Wrap
        horizontalAlignment: alert.centered ? Text.AlignHCenter : Text.AlignLeft
        color: alert.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: Theme.axesFor(13, alert.dark)
        font.letterSpacing: Theme.hasArabicScript(text) ? 0 : 0.025
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: card
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        x: alert.aside
        y: alert.above
        width: 260
        height: column.y + column.height + 16
        radius: 26
        color: alert.ground
        border.width: Theme.increaseContrast ? 1.5 : 1
        border.color: Theme.increaseContrast
            ? (alert.dark ? "#b0aeac" : "#6e6e73")
            : (alert.dark ? "#555454" : "#ffffff")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.35
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 44
        }

        FocusScope {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onPressed: (event) => {
                const command = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                    alert.accept();
                else if (event.key === Qt.Key_Escape || (command && event.key === Qt.Key_Period))
                    alert.cancel();
                else if (command && event.key === Qt.Key_C && !alert.secret)
                    alert.copyAlertText();
                else if (command && (event.key === Qt.Key_D || event.key === Qt.Key_Backspace) && !alert.secret) {
                    const destructive = alert.shown.find(b => !b.primary && !b.cancel && /^(don[’']t|delete|discard)/i.test(b.text || ""));
                    if (destructive) alert.answer(destructive.role);
                }
                else if (!command)
                    return;
                // ⌘W and the rest are not the window's under it while this asks.
                event.accepted = true;
            }
            Keys.onShortcutOverride: (event) => event.accepted = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0
                && (event.key === Qt.Key_W || event.key === Qt.Key_Period)

            Image {
                visible: alert.icon !== "" && /^[a-z0-9._-]+$/i.test(alert.icon)
                anchors.horizontalCenter: alert.centered ? parent.horizontalCenter : undefined
                anchors.left: alert.centered ? undefined : parent.left
                anchors.leftMargin: 20
                y: 20
                width: 64
                height: 64
                sourceSize: Qt.size(128, 128)
                source: /^[a-z0-9._-]+$/i.test(alert.icon) ? ("file:///usr/share/icons/Ambrosia/apps/scalable/" + encodeURIComponent(alert.icon) + ".svg") : ""
            }
            Column {
                id: column
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.right: parent.right
                anchors.rightMargin: 22
                y: alert.icon !== "" ? 100 : 20
                Words { id: headText; text: alert.heading; font.weight: 700 }
                Item { visible: alert.detail !== ""; width: 1; height: 9.5 }
                Words { id: detailText; width: 216; visible: alert.detail !== ""; text: alert.detail }
                Item { visible: alert.secret; width: 1; height: 14 }
                Rectangle {
                    visible: alert.secret
                    anchors.left: parent.left
                    anchors.leftMargin: -6
                    anchors.right: parent.right
                    anchors.rightMargin: -6
                    height: 24
                    radius: 6
                    color: alert.field
                    border.width: 1
                    border.color: input.activeFocus && alert.active ? "transparent" : alert.fieldRim
                    Rectangle {
                        visible: input.activeFocus && alert.active
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 9
                        color: "transparent"
                        border.width: 3
                        border.color: alert.focusRing
                    }
                    TextInput {
                        id: input
                        anchors.left: parent.left
                        anchors.leftMargin: 7
                        anchors.right: parent.right
                        anchors.rightMargin: alert.secret && input.text.length > 0 ? 23 : 7
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        echoMode: alert.showSecret ? TextInput.Normal : TextInput.Password
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ "opsz": 13 })
                        color: alert.ink
                        selectionColor: Theme.textHighlight
                        selectedTextColor: alert.ink
                        selectByMouse: true
                        renderType: Text.NativeRendering
                        Accessible.role: Accessible.EditableText
                        Accessible.name: qsTr("Password")
                        Accessible.passwordEdit: !alert.showSecret
                        Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } alert.accept(); }
                        Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } alert.accept(); }
                        Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } alert.cancel(); }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    mouse.accepted = true;
                                    input.forceActiveFocus();
                                    alertPwCtxMenu.open();
                                }
                            }
                        }
                        Platform.Menu {
                            id: alertPwCtxMenu
                            onAboutToShow: { const w = input.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                            onAboutToHide: { const w = input.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                            Platform.MenuItem { text: qsTr("Cut"); visible: !alert.secret || alert.showSecret; enabled: (!alert.secret || alert.showSecret) && input.selectedText.length > 0; onTriggered: input.cut() }
                            Platform.MenuItem { text: qsTr("Copy"); visible: !alert.secret || alert.showSecret; enabled: (!alert.secret || alert.showSecret) && input.selectedText.length > 0; onTriggered: input.copy() }
                            Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                            Platform.MenuSeparator {}
                            Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
                        }
                    }
                    Canvas {
                        visible: alert.secret && input.text.length > 0
                        anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                        width: 16
                        height: 16
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: alert.showSecret ? qsTr("Hide password") : qsTr("Show password")
                        Keys.onSpacePressed: (e) => { alert.showSecret = !alert.showSecret; e.accepted = true; }
                        Keys.onReturnPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } alert.showSecret = !alert.showSecret; e.accepted = true; }
                        Keys.onEnterPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } alert.showSecret = !alert.showSecret; e.accepted = true; }
                        property bool shown: alert.showSecret
                        property color ink: alert.dark ? "#9e9c9a" : "#6e6e73"
                        onShownChanged: requestPaint()
                        onInkChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.reset();
                            ctx.strokeStyle = ink;
                            ctx.lineWidth = 1.25;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.moveTo(2, 8);
                            ctx.quadraticCurveTo(8, 3.2, 14, 8);
                            ctx.quadraticCurveTo(8, 12.8, 2, 8);
                            ctx.stroke();
                            ctx.beginPath();
                            ctx.arc(8, 8, 2.0, 0, Math.PI * 2);
                            ctx.stroke();
                            if (shown) {
                                ctx.beginPath();
                                ctx.moveTo(3, 13);
                                ctx.lineTo(13, 3);
                                ctx.stroke();
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -3
                            cursorShape: Qt.PointingHandCursor
                            onClicked: alert.showSecret = !alert.showSecret
                        }
                        Rectangle {
                            visible: parent.activeFocus
                            anchors.fill: parent
                            anchors.margins: -2
                            radius: 4
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent.bg
                        }
                    }
                }
                Item { width: 1; height: 15.5 }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: -6
                    anchors.right: parent.right
                    anchors.rightMargin: -6
                    spacing: 8
                    visible: alert.shown.length <= 2
                    Repeater {
                        model: alert.shown.length <= 2 ? alert.shown.length : 0
                        Rectangle {
                            id: button
                            required property int index
                            readonly property var told: alert.shown[index]
                            readonly property bool lit: !!told.primary && alert.looksActive
                            readonly property bool disabled: alert.secret && input.text === "" && !told.cancel
                            width: alert.shown.length === 1 ? 228 : 110
                            height: 28
                            radius: 14
                            opacity: disabled ? 0.5 : 1
                            color: lit ? Theme.accent.bg : alert.push
                            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                            border.color: alert.fieldRim
                            activeFocusOnTab: !disabled
                            Accessible.role: Accessible.Button
                            Accessible.name: told.text
                            Keys.onSpacePressed: alert.triggerButton(button.told)
                            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.triggerButton(button.told); }
                            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.triggerButton(button.told); }
                            Rectangle {
                                visible: button.activeFocus
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: parent.radius + 3
                                color: "transparent"
                                border.width: 2.5
                                border.color: alert.focusRing
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                visible: area.pressed
                                color: alert.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
                            }
                            Text {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: 0.5
                                width: parent.width - 12
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: button.told.text
                                textFormat: Text.PlainText
                                color: button.lit ? Theme.accent.fg : alert.ink
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: button.lit ? Font.DemiBold : Font.Medium
                                font.variableAxes: Theme.axesFor(13, alert.dark)
                                renderType: Text.NativeRendering
                            }
                            MouseArea { id: area; anchors.fill: parent; enabled: !button.disabled; onClicked: alert.triggerButton(button.told) }
                        }
                    }
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: -6
                    anchors.right: parent.right
                    anchors.rightMargin: -6
                    spacing: 6
                    visible: alert.shown.length >= 3
                    Repeater {
                        model: alert.shown.length >= 3 ? alert.shown.length : 0
                        Rectangle {
                            id: stackButton
                            required property int index
                            readonly property var told: alert.shown[index]
                            readonly property bool lit: !!told.primary && alert.looksActive
                            readonly property bool disabled: alert.secret && input.text === "" && !told.cancel
                            width: 228
                            height: 28
                            radius: 14
                            opacity: disabled ? 0.5 : 1
                            color: lit ? Theme.accent.bg : alert.push
                            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                            border.color: alert.fieldRim
                            activeFocusOnTab: !disabled
                            Accessible.role: Accessible.Button
                            Accessible.name: told.text
                            Keys.onSpacePressed: alert.triggerButton(stackButton.told)
                            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.triggerButton(stackButton.told); }
                            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.triggerButton(stackButton.told); }
                            Rectangle {
                                visible: stackButton.activeFocus
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: parent.radius + 3
                                color: "transparent"
                                border.width: 2.5
                                border.color: alert.focusRing
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                visible: stackArea.pressed
                                color: alert.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
                            }
                            Text {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: 0.5
                                width: parent.width - 12
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: stackButton.told.text
                                textFormat: Text.PlainText
                                color: stackButton.lit ? Theme.accent.fg : alert.ink
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                font.weight: stackButton.lit ? Font.DemiBold : Font.Medium
                                font.variableAxes: Theme.axesFor(13, alert.dark)
                                renderType: Text.NativeRendering
                            }
                            MouseArea { id: stackArea; anchors.fill: parent; enabled: !stackButton.disabled; onClicked: alert.triggerButton(stackButton.told) }
                        }
                    }
                }
            }
        }
    }
}
