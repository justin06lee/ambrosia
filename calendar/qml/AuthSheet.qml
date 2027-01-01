import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Calendar server authentication sheet, pixel-matched to macOS 27.3 Calendar's
// AuthenticationPanel.nib (448×176 pt sheet: 64×64 app icon, bold heading,
// server message, Login & Password fields, Cancel / OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool useAppIcon: true
    property alias cardItem: card
    property string heading: matchNib ? "Publish failed for calendar \"%@\" <DNL>" : qsTr("Authentication required")
    property string subtitle: matchNib ? "\"%@\" rejected your login or password. <DNL>" : qsTr("Enter your login and password to access this calendar.")
    property var onAccepted: null

    implicitWidth: 448
    implicitHeight: 176
    width: implicitWidth
    height: implicitHeight

    readonly property bool canConfirm: loginInput.text.trim().length > 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function ask(titleText, msgText, then) {
        heading = titleText || qsTr("Authentication required");
        subtitle = msgText || qsTr("Enter your login and password to access this calendar.");
        loginInput.text = "";
        passInput.text = "";
        onAccepted = then || null;
        visible = true;
        loginInput.forceActiveFocus();
    }

    function dismiss() {
        passInput.text = "";
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function submit() {
        if (!canConfirm) return;
        const cb = onAccepted;
        const u = loginInput.text.trim();
        const p = passInput.text;
        passInput.text = "";
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        if (cb) cb(u, p);
    }

    anchors.fill: parent
    visible: false
    z: 45
    onVisibleChanged: if (!visible) { passInput.text = ""; onAccepted = null; }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: authMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(authMenu.targetField && authMenu.targetField.selectedText.length > 0 && authMenu.targetField.echoMode !== TextInput.Password && authMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: authMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(authMenu.targetField && authMenu.targetField.selectedText.length > 0 && authMenu.targetField.echoMode !== TextInput.Password && authMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: authMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(authMenu.targetField && authMenu.targetField.canPaste); onTriggered: authMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(authMenu.targetField && authMenu.targetField.text.length > 0); onTriggered: authMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        width: 448
        height: 176
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !sheet.matchNib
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

        // 64×64 Calendar icon (x=20, y=20)
        Image {
            id: appIconImg
            visible: sheet.useAppIcon && !sheet.matchNib && status === Image.Ready
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64
            sourceSize: Qt.size(128, 128)
            source: App.calendarIcon
        }
        Canvas {
            visible: sheet.useAppIcon && (sheet.matchNib || appIconImg.status !== Image.Ready)
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        // Bold heading (x=104.5, y=16.5, 13 pt Bold)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104.5; y: 16.5; width: 326
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Subtitle message (x=104.5, y=40.5, 11 pt Regular)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104.5; y: 40.5; width: 326
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.subtitle
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Login:" label right-aligned to x=166 (y=70.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 99; y: 70.5; width: 67
            horizontalAlignment: Text.AlignRight
            text: qsTr("Login:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Login field (x=173, y=65, w=177, h=26, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 173; y: 65; width: 177; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: loginInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: loginInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                KeyNavigation.tab: passInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; authMenu.targetField = loginInput; authMenu.open(); }
                }
            }
        }

        // "Password:" label right-aligned to x=166 (y=102.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 99; y: 102.5; width: 67
            horizontalAlignment: Text.AlignRight
            text: qsTr("Password:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Password field (x=173, y=97, w=177, h=26, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 173; y: 97; width: 177; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: passInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: passInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                KeyNavigation.backtab: loginInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; authMenu.targetField = passInput; authMenu.open(); }
                }
            }
        }

        // Cancel button (x=272, y=132, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 272; y: 132; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=356, y=132, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 356; y: 132; width: 72; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : (!sheet.matchNib && !sheet.canConfirm) ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && (sheet.matchNib || sheet.canConfirm)) ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : (sheet.matchNib || sheet.canConfirm) ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canConfirm
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
