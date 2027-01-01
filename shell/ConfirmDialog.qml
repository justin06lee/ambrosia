import Quickshell
import QtQuick
import QtQuick.Shapes
import Ambrosia

// "Are you sure…?" before something that can't be undone, like restarting,
// or a question with a secret for an answer, like a Wi-Fi password. Return
// accepts and Escape cancels.
Item {
    id: dialog
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    // { title, text, accept: button label, password: bool, action: function },
    // where action is given the password when there is one. Also: `glyph`,
    // an icon of ours in place of the scoop; `shown`, the answer isn't a
    // secret; `hold`, it stays up after its button is pressed until
    // Popups.finish() or Popups.refused() (which shakes it and asks again);
    // `cancel`, what to do when it is put away unanswered (Popups.qml);
    // `check`, a checkbox under the words: { text, of, property }, where
    // of[property] is the boolean it shows and sets, live (a Mac's
    // "Reopen windows when logging back in"); `countdown`,
    // { seconds, text(left) }: the words count the seconds down and the
    // button presses itself when they run out, as a Mac's Log Out does;
    // `alone`, something said, not asked: its one button, no Cancel.
    property var confirmation: null
    readonly property bool checkOn: confirmation?.check ? !!confirmation.check.of[confirmation.check.property] : false
    property int secondsLeft: 0
    property bool revealPassword: false
    property int accountIndex: 0
    function begin() {
        password.text = visible ? (confirmation?.initial ?? "") : "";
        revealPassword = false;
        waiting = false;
        const list = confirmation?.accounts ?? [];
        const who = confirmation?.account ?? "";
        const found = list.indexOf(who);
        accountIndex = found >= 0 ? found : 0;
        const secs = Math.floor(Number(confirmation?.countdown?.seconds ?? 0) || 0);
        secondsLeft = visible ? Math.max(0, secs) : 0;
    }
    onConfirmationChanged: begin()
    Timer {
        interval: 1000
        repeat: true
        running: dialog.visible && dialog.secondsLeft > 0 && !dialog.waiting
        onTriggered: {
            dialog.secondsLeft -= 1;
            if (dialog.secondsLeft === 0)
                dialog.accept();
        }
    }
    readonly property Region blurArea: Region { item: dialog; radius: 26 }
    // Held, with its answer on the way.
    property bool waiting: false

    function toggleCheck() {
        if (!confirmation?.check?.of || !confirmation.check.property) return;
        confirmation.check.of[confirmation.check.property] = !checkOn;
    }

    function copyAlertText() {
        const parts = [];
        if (confirmation?.title) parts.push(confirmation.title);
        const body = confirmation?.countdown ? confirmation.countdown.text(secondsLeft) : (confirmation?.text ?? "");
        if (body) parts.push(body);
        if (parts.length > 0) Session.copyText(parts.join("\n"));
    }

    readonly property bool needsSecret: Boolean(confirmation?.password && !confirmation?.shown)
    function accept() {
        if (waiting) return;
        if (needsSecret && password.text === "") return;
        const action = confirmation?.action;
        const answer = password.text;
        if (confirmation?.hold) {
            waiting = true;
        } else {
            // Answered: nothing to refuse.
            Popups.finish();
        }
        action?.(answer);
    }

    onVisibleChanged: {
        begin();
        if (visible && confirmation?.password) Qt.callLater(() => password.forceActiveFocus());
    }

    Connections {
        target: Popups
        function onRefused() {
            dialog.waiting = false;
            password.text = "";
            if (!Settings.reduceMotion)
                shake.restart();
            password.forceActiveFocus();
        }
    }

    // A wrong password: the dialog shakes its head, as a Mac's does.
    SequentialAnimation {
        id: shake
        NumberAnimation { target: nudge; property: "x"; to: -12; duration: 50 }
        NumberAnimation { target: nudge; property: "x"; to: 10; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: -7; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: 4; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: 0; duration: 60 }
    }
    transform: Translate { id: nudge }

    width: 260
    height: content.y + content.implicitHeight + 16
    Accessible.role: Accessible.Dialog
    Accessible.name: dialog.confirmation?.title ?? Tr.t("Confirmation")
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Popups.close(); event.accepted = true; }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dialog.accept(); event.accepted = true; }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dialog.accept(); event.accepted = true; }
    Keys.onPressed: (event) => {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && event.key === Qt.Key_Period) {
            Popups.close();
            event.accepted = true;
        } else if (cmd && event.key === Qt.Key_C) {
            dialog.copyAlertText();
            event.accepted = true;
        }
    }

    FocusTrap {
        target: dialog
        active: dialog.visible
        paused: accountPopup.menuOpen
        initialFocus: dialog.confirmation?.password ? password : acceptBtn
    }

    Glass {
        anchors.fill: parent
        material: "regular"
        radius: 26
        tint: Theme.dark ? Qt.rgba(0.24, 0.24, 0.24, 0.94) : Qt.rgba(0.95, 0.95, 0.95, 0.96)
        rimColor: Theme.dark ? "#555454" : "#ffffff"
        edgeColor: Theme.dark ? "#282828" : "#c8c8c8"
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Frosted alert veil matching macOS 27.3 NSAlert legibility over dark or busy
    // windows behind (Light #272727 ink stays >= 10:1 even over pure #000000).
    Rectangle {
        anchors.fill: parent
        radius: 26
        visible: !Theme.reduceTransparency
        color: Theme.dark ? Qt.rgba(0.16, 0.16, 0.16, 0.30) : Qt.rgba(0.95, 0.95, 0.96, 0.68)
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // macOS 27 NSAlert layout: left-aligned icon, bold 13pt title, 13pt primary body,
    // left-aligned wrapping suppression checkbox, full-capsule 110x28 buttons.
    Column {
        id: content
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        width: 216
        spacing: 0

        Item {
            anchors.left: parent.left
            width: 64
            height: 64
            readonly property bool isPower: dialog.confirmation?.glyph === "power"
            readonly property bool hasAppLock: dialog.confirmation?.glyph === "lock" && (dialog.confirmation?.appIcon ?? "") !== ""
            Shape {
                visible: parent.isPower
                width: 64
                height: 64
                preferredRendererType: Shape.CurveRenderer
                // macOS 27.3 power-in-ring icon (55×55 pt, center 29.75, 31.75):
                // outer closed ring (r=25.125, stroke 4.5) + inner open-top power symbol (r=12.125, stroke 3.7).
                ShapePath {
                    strokeColor: Theme.dark ? "#b1b1b1" : "#838383"
                    strokeWidth: 4.5
                    fillColor: "transparent"
                    PathAngleArc {
                        centerX: 29.75; centerY: 31.75
                        radiusX: 25.125; radiusY: 25.125
                        startAngle: 0; sweepAngle: 360
                    }
                }
                ShapePath {
                    strokeColor: Theme.dark ? "#b1b1b1" : "#838383"
                    strokeWidth: 3.7
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    startX: 29.75; startY: 19.35
                    PathLine { x: 29.75; y: 30.15 }
                }
                ShapePath {
                    strokeColor: Theme.dark ? "#b1b1b1" : "#838383"
                    strokeWidth: 3.7
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 29.75; centerY: 31.75
                        radiusX: 12.125; radiusY: 12.125
                        startAngle: -54; sweepAngle: 288
                    }
                }
            }
            Image {
                id: authAppImg
                visible: parent.hasAppLock && status === Image.Ready
                x: 0; y: 0
                width: 58; height: 58
                sourceSize: Qt.size(116, 116)
                source: parent.hasAppLock ? (dialog.confirmation?.appIcon ?? "") : ""
                smooth: true
                mipmap: true
            }
            Rectangle {
                visible: authAppImg.visible
                anchors { right: parent.right; rightMargin: 2; bottom: parent.bottom; bottomMargin: 2 }
                width: 26; height: 26
                radius: 13
                color: Theme.dark ? "#3b3a3a" : "#ffffff"
                border.width: 1
                border.color: Theme.dark ? "#666564" : "#c8c7c6"
                Icon {
                    anchors.centerIn: parent
                    name: "lock"
                    size: 15
                    color: Theme.dark ? "#f0f0f0" : "#3a3a3a"
                }
            }
            Icon {
                visible: !parent.isPower && !authAppImg.visible
                x: 0
                y: 0
                name: dialog.confirmation?.glyph ?? "scoop"
                size: 64
                color: Theme.dark ? "#aeadad" : "#7d7d7d"
            }
        }

        Item { width: 1; height: 16 }

        Label {
            width: parent.width
            topPadding: 0.5
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            text: dialog.confirmation?.title ?? ""
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: Font.Bold
            font.letterSpacing: Tr.isArabic ? 0 : 0.02
            font.variableAxes: Theme.axesFor(13)
            lineHeightMode: Text.FixedHeight
            lineHeight: Tr.isArabic ? 20 : 16
            color: Theme.dark ? "#e4e4e4" : "#272727"
        }

        Item { visible: bodyText.visible; width: 1; height: 9.5 }

        Label {
            id: bodyText
            width: parent.width
            topPadding: 0.5
            horizontalAlignment: Text.AlignLeft
            visible: text !== ""
            wrapMode: Text.Wrap
            text: dialog.confirmation?.countdown ? dialog.confirmation.countdown.text(dialog.secondsLeft) : (dialog.confirmation?.text ?? "")
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: Font.Normal
            font.letterSpacing: Tr.isArabic ? 0 : 0.025
            font.variableAxes: Theme.axesFor(13)
            lineHeightMode: Text.FixedHeight
            lineHeight: Tr.isArabic ? 20 : 16
            color: Theme.dark ? "#e4e4e4" : "#272727"
        }

        Item { visible: !!dialog.confirmation?.check; width: 1; height: 15.5 }

        Item {
            id: confirmCheck
            visible: !!dialog.confirmation?.check
            width: parent.width
            height: Math.max(16, checkLabel.implicitHeight)
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: dialog.confirmation?.check?.text ?? ""
            Accessible.checked: dialog.checkOn
            Keys.onSpacePressed: (event) => { dialog.toggleCheck(); event.accepted = true; }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: dialog.checkOn
                    ? (Theme.accentName === "blue" ? (Theme.dark ? "#127eff" : "#0078fa") : Theme.accent.bg)
                    : (Theme.dark ? "#4e4c4b" : "#d9d9d9")
                border.width: confirmCheck.activeFocus ? 2 : 0
                border.color: Theme.accent.bg

                Shape {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    visible: dialog.checkOn
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: Theme.accent.fg
                        strokeWidth: 2.0
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M3.8 8.3L6.6 11.2L12.3 4.8" }
                    }
                }
            }
            Label {
                id: checkLabel
                anchors { left: parent.left; leftMargin: 22; right: parent.right }
                y: 0.5
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
                text: dialog.confirmation?.check?.text ?? ""
                textFormat: Text.PlainText
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: Theme.axesFor(13)
                lineHeightMode: Text.FixedHeight
                lineHeight: Tr.isArabic ? 20 : 16
                color: Theme.dark ? "#e4e4e4" : "#272727"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: dialog.toggleCheck()
            }
        }

        Item { visible: dialog.confirmation?.password === true; width: 1; height: 14 }

        // Optional account name field (macOS SecurityAgent User Name row; real popup menu when multiple admins exist).
        Item {
            id: accountBox
            objectName: "confirmAccountBox"
            readonly property var accountList: dialog.confirmation?.accounts ?? []
            readonly property bool canSwitch: accountList.length > 1 && typeof dialog.confirmation?.selectAccount === "function"
            readonly property string shownAccount: accountList.length > 0
                ? (accountList[dialog.accountIndex] ?? dialog.confirmation?.account ?? "")
                : (dialog.confirmation?.account ?? "")
            visible: dialog.confirmation?.password === true && shownAccount !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            width: 228
            height: 26

            PopupButton {
                id: accountPopup
                objectName: "confirmAccountPopup"
                visible: accountBox.canSwitch
                anchors.fill: parent
                enabled: accountBox.canSwitch && !dialog.waiting
                dark: Theme.dark
                radius: 6
                textInset: 8
                fontSize: Theme.text.body.size
                fillColor: Theme.dark ? "#222121" : "#f7f7f7"
                pressedColor: Theme.dark ? "#2e2d2d" : "#eaeaea"
                inkColor: Theme.dark ? "#d8d7d6" : "#3a3a3a"
                rimWidth: 1
                rimColor: (Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? "#888787" : "#8c8c8c")
                    : (Theme.dark ? "#353434" : "#e5e5e5")
                accessibleLabel: Tr.t("Account")
                items: accountBox.accountList
                current: accountBox.shownAccount
                onChosenIndex: (idx) => {
                    if (dialog.waiting) return;
                    dialog.accountIndex = idx;
                    dialog.confirmation.selectAccount(idx);
                }
            }

            Rectangle {
                visible: !accountBox.canSwitch
                anchors.fill: parent
                radius: 6
                color: Theme.dark ? "#222121" : "#f7f7f7"
                border.width: 1
                border.color: (Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? "#888787" : "#8c8c8c")
                    : (Theme.dark ? "#353434" : "#e5e5e5")
                Accessible.role: Accessible.StaticText
                Accessible.name: Tr.fmt("Account: %1", accountBox.shownAccount)

                Label {
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: accountBox.shownAccount
                    textFormat: Text.PlainText
                    font.pixelSize: Theme.text.body.size
                    color: Theme.dark ? "#b5b4b3" : "#5e5e5e"
                }
            }
        }

        Item {
            visible: accountBox.visible
            width: 1
            height: 8
        }

        Rectangle {
            visible: dialog.confirmation?.password === true
            anchors.horizontalCenter: parent.horizontalCenter
            width: 228
            height: 26
            radius: 6
            color: Theme.dark ? "#181818" : "#ffffff"
            border.width: 1
            border.color: password.activeFocus ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#888787" : "#8c8c8c") : (Theme.dark ? "#313030" : "#eeeeee"))

            Rectangle {
                visible: password.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Theme.accentName === "blue"
                    ? (Theme.dark ? "#2c6f9d" : "#97b7fb")
                    : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
            }

            Label {
                visible: password.text === ""
                anchors { fill: parent; leftMargin: 8; rightMargin: 28 }
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: dialog.confirmation?.placeholder ?? Tr.t("Password")
                font.pixelSize: Theme.text.body.size
                color: Theme.dark ? "#6d6c6b" : "#9b9a99"
            }

            TextInput {
                id: password
                anchors { fill: parent; leftMargin: 8; rightMargin: dialog.confirmation?.shown ? 8 : 28 }
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                echoMode: (dialog.confirmation?.shown || dialog.revealPassword) ? TextInput.Normal : TextInput.Password
                enabled: !dialog.waiting
                Accessible.role: Accessible.EditableText
                Accessible.name: dialog.confirmation?.placeholder ?? Tr.t("Password")
                Accessible.passwordEdit: !(dialog.confirmation?.shown || dialog.revealPassword)
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.body.size
                font.variableAxes: ({ "opsz": Math.round(Theme.text.body.size) })
                renderType: Text.NativeRendering
                color: Theme.color.label.primary
                selectionColor: Theme.textHighlight
                selectedTextColor: Theme.color.label.primary
                selectByMouse: true
                clip: true
                onAccepted: dialog.accept()
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } Popups.close(); event.accepted = true; }
                Keys.onPressed: event => {
                    const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
                    if (cmd && event.key === Qt.Key_Period) {
                        Popups.close();
                        event.accepted = true;
                    } else if (cmd && event.key === Qt.Key_C && selectedText === "") {
                        dialog.copyAlertText();
                        event.accepted = true;
                    }
                }
            }

            // Show/hide password toggle inside right edge of the field.
            Item {
                id: revealBtn
                visible: !dialog.confirmation?.shown
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 20
                height: 20
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: dialog.revealPassword ? Tr.t("Hide Password") : Tr.t("Show Password")
                Keys.onSpacePressed: (event) => { dialog.revealPassword = !dialog.revealPassword; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dialog.revealPassword = !dialog.revealPassword; event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dialog.revealPassword = !dialog.revealPassword; event.accepted = true; }
                Rectangle {
                    visible: revealBtn.activeFocus
                    anchors.fill: parent
                    radius: 4
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                }

                Shape {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: Theme.dark ? "#9a9998" : "#707070"
                        strokeWidth: 1.3
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M1.2 7C2.6 4.4 4.7 3.2 7 3.2S11.4 4.4 12.8 7C11.4 9.6 9.3 10.8 7 10.8S2.6 9.6 1.2 7Z" }
                    }
                    ShapePath {
                        strokeColor: Theme.dark ? "#9a9998" : "#707070"
                        strokeWidth: 1.3
                        fillColor: "transparent"
                        PathAngleArc { centerX: 7; centerY: 7; radiusX: 1.9; radiusY: 1.9; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeColor: dialog.revealPassword ? (Theme.dark ? "#9a9998" : "#707070") : "transparent"
                        strokeWidth: 1.3
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: "M2.4 2.4L11.6 11.6" }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        dialog.revealPassword = !dialog.revealPassword;
                        password.forceActiveFocus();
                    }
                }
            }
        }

        Item { width: 1; height: 16 }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 228
            spacing: 8

            PushButton {
                visible: !dialog.confirmation?.alone
                width: 110
                text: Tr.t("Cancel")
                onClicked: Popups.close()
            }
            PushButton {
                id: acceptBtn
                objectName: "confirmAcceptBtn"
                width: dialog.confirmation?.alone ? 228 : 110
                text: dialog.confirmation?.accept ?? Tr.t("OK")
                primary: true
                enabled: !dialog.waiting && (!dialog.needsSecret || password.text.length > 0)
                opacity: enabled ? 1 : 0.5
                onClicked: dialog.accept()
            }
        }
    }
}
