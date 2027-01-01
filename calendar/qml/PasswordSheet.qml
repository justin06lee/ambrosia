import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Calendar password / keychain prompt sheet, pixel-matched to macOS 27.3
// Calendar's PasswordPanel.nib (431×247 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 431
    implicitHeight: 247

    property string descriptionText: matchNib ? "<Panel Description>\n<Do Not Localize>\n<Do Not Localize>" : "Enter the password for your calendar account."
    property string reasonText: matchNib ? "<Panel Reason>\n<Do Not Localize>\n<Do Not Localize>\n<Do Not Localize>" : "Calendar needs your password to keep events synchronized."
    property bool rememberKeychain: false
    property var onDone: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color reasonInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function ask(desc, reason, cb) {
        descriptionText = desc || "Enter the password for your calendar account.";
        reasonText = reason || "Calendar needs your password to keep events synchronized.";
        rememberKeychain = false;
        pwInput.text = "";
        onDone = cb || null;
        visible = true;
        Qt.callLater(() => pwInput.forceActiveFocus());
    }

    function dismiss() {
        pwInput.text = "";
        visible = false;
        onDone = null;
    }

    function submit() {
        const cb = onDone;
        const pw = pwInput.text;
        const save = rememberKeychain;
        dismiss();
        if (cb) cb(pw, save);
    }

    anchors.fill: parent
    visible: false
    z: 45
    onVisibleChanged: if (!visible) { pwInput.text = ""; onDone = null; }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 431
        height: 247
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

        // Description heading (x=20, y=20.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 391
            wrapMode: Text.WordWrap
            text: sheet.descriptionText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ "opsz": 13 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Reason body (x=20, y=76.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 76.5; width: 391
            wrapMode: Text.WordWrap
            text: sheet.reasonText
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.matchNib ? "#000000" : sheet.reasonInk
            renderType: Text.NativeRendering
        }

        // Secure password field (x=19, y=139, w=393, h=26, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 19; y: 139; width: 393; height: 26; radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                renderType: Text.NativeRendering
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 })
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; calPwMenu.open(); }
                }
                Platform.Menu {
                    id: calPwMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Paste"); enabled: pwInput.canPaste; onTriggered: pwInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: pwInput.text.length > 0; onTriggered: pwInput.selectAll() }
                }
            }
        }

        // Remember this password in my keychain (x=20, y=172)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 172; width: 316; height: 16
            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.rememberKeychain ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    visible: sheet.rememberKeychain
                    anchors.fill: parent
                    property color tickColor: sheet.checkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.2, 8.2);
                        ctx.lineTo(6.9, 11.0);
                        ctx.lineTo(11.9, 5.2);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
                verticalAlignment: Text.AlignVCenter
                text: qsTr("Remember this password in my keychain")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.rememberKeychain = !sheet.rememberKeychain }
        }

        // Bottom buttons: Cancel & OK
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 255; y: 203; width: 72; height: 24; radius: 7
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
            anchors.left: parent.left; anchors.leftMargin: 339; y: 203; width: 72; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ "opsz": 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
