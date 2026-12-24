import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Calendar server authentication sheet, pixel-matched to macOS 27.3 Calendar's
// AuthenticationPanel.nib (448×176 pt sheet: 64×64 app icon, bold heading,
// server message, Login & Password fields, Cancel / OK buttons).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool useAppIcon: true
    property alias cardItem: card
    property string heading: "Authentication required"
    property string subtitle: "Enter your login and password to access this calendar."
    property var onAccepted: null

    implicitWidth: 448
    implicitHeight: 176
    width: implicitWidth
    height: implicitHeight

    readonly property bool canConfirm: loginInput.text.trim().length > 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFace: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color btnDisabled: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#b8b8b8"

    function ask(titleText, msgText, then) {
        heading = titleText || "Authentication required";
        subtitle = msgText || "Enter your login and password to access this calendar.";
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
        Platform.MenuItem { text: "Cut"; enabled: Boolean(authMenu.targetField && authMenu.targetField.selectedText.length > 0 && authMenu.targetField.echoMode !== TextInput.Password && authMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: authMenu.targetField.cut() }
        Platform.MenuItem { text: "Copy"; enabled: Boolean(authMenu.targetField && authMenu.targetField.selectedText.length > 0 && authMenu.targetField.echoMode !== TextInput.Password && authMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: authMenu.targetField.copy() }
        Platform.MenuItem { text: "Paste"; enabled: Boolean(authMenu.targetField && authMenu.targetField.canPaste); onTriggered: authMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Select All"; enabled: Boolean(authMenu.targetField && authMenu.targetField.text.length > 0); onTriggered: authMenu.targetField.selectAll() }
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
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !sheet.matchNib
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

        // 64×64 Calendar icon (x=20, y=20)
        Image {
            visible: sheet.useAppIcon
            x: 20; y: 20; width: 64; height: 64
            sourceSize: Qt.size(128, 128)
            source: "file:///usr/share/icons/Ambrosia/apps/scalable/org.ambrosia.calendar.svg"
        }

        // Bold heading (x=104, y=16, 13 pt Bold)
        Text {
            x: 104; y: 16; width: 326
            elide: Text.ElideRight
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Subtitle message (x=104, y=40, 11 pt Regular)
        Text {
            x: 104; y: 40; width: 326
            elide: Text.ElideRight
            text: sheet.subtitle
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Login:" label right-aligned to x=165 (y=70)
        Text {
            x: 98; y: 70; width: 67
            horizontalAlignment: Text.AlignRight
            text: "Login:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Login field (x=173, y=65, w=177, h=26, r=7.5)
        Rectangle {
            x: 173; y: 65; width: 177; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: loginInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: loginInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                KeyNavigation.tab: passInput
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; authMenu.targetField = loginInput; authMenu.open(); }
                }
            }
        }

        // "Password:" label right-aligned to x=165 (y=102)
        Text {
            x: 98; y: 102; width: 67
            horizontalAlignment: Text.AlignRight
            text: "Password:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Password field (x=173, y=97, w=177, h=26, r=7.5)
        Rectangle {
            x: 173; y: 97; width: 177; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: passInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: passInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                KeyNavigation.backtab: loginInput
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; authMenu.targetField = passInput; authMenu.open(); }
                }
            }
        }

        // Cancel button (x=272, y=132, w=72, h=24, r=7)
        Rectangle {
            x: 272; y: 132; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=356, y=132, w=72, h=24, r=7)
        Rectangle {
            x: 356; y: 132; width: 72; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : (!sheet.matchNib && !sheet.canConfirm) ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && (sheet.matchNib || sheet.canConfirm)) ? 500 : 400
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
}
