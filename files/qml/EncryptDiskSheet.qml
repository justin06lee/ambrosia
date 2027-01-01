import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Encrypt Disk password sheet, pixel-matched to macOS 27.3 Finder's
// EncryptionPasswordSheet.nib (552×304 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var finder: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property url iconSource: "qrc:/qt/qml/Files/art/folder.svg"
    property alias cardItem: card

    property string diskName: "^0"
    property string password: ""
    property string verifyPassword: ""
    property string passwordHint: ""
    property string errorText: ""
    property var onEncrypt: null

    readonly property bool canSubmit: password !== "" && password === verifyPassword && passwordHint.trim() !== ""
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"
    readonly property color primaryFill: canSubmit ? (activeControls ? Theme.accent.bg : ctrlFill) : disFill
    readonly property color primaryInk: canSubmit ? (activeControls ? Theme.accent.fg : btnInk) : disInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color errorInk: dark ? "#ff6961" : "#d70015"

    function open(name, cb) {
        diskName = name || qsTr("Volume");
        password = "";
        verifyPassword = "";
        passwordHint = "";
        errorText = "";
        onEncrypt = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        password = "";
        verifyPassword = "";
        visible = false;
        onEncrypt = null;
    }

    function submit() {
        if (password === "" || password !== verifyPassword) {
            errorText = qsTr("The passwords do not match.");
            return;
        }
        if (passwordHint.trim() === "" || passwordHint === password) {
            errorText = qsTr("The hint and password cannot match.");
            return;
        }
        const cb = onEncrypt;
        const pw = password;
        const hint = passwordHint.trim();
        password = "";
        verifyPassword = "";
        visible = false;
        onEncrypt = null;
        if (cb) cb(pw, hint);
    }

    anchors.fill: parent
    visible: false
    z: 45
    onVisibleChanged: if (!visible) { password = ""; verifyPassword = ""; onEncrypt = null; }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: encDiskMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(encDiskMenu.targetField && encDiskMenu.targetField.selectedText.length > 0 && encDiskMenu.targetField.echoMode !== TextInput.Password && encDiskMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: encDiskMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(encDiskMenu.targetField && encDiskMenu.targetField.selectedText.length > 0 && encDiskMenu.targetField.echoMode !== TextInput.Password && encDiskMenu.targetField.echoMode !== TextInput.PasswordEchoOnEdit); onTriggered: encDiskMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(encDiskMenu.targetField && encDiskMenu.targetField.canPaste); onTriggered: encDiskMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(encDiskMenu.targetField && encDiskMenu.targetField.text.length > 0); onTriggered: encDiskMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        width: 552
        height: 304
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Volume / folder icon (36, 36, 32×32 pt inside 20,20,64×64 slot).
        Image {
            anchors.left: parent.left
            anchors.leftMargin: 36
            y: 36
            width: 32
            height: 32
            source: sheet.iconSource
            sourceSize: Qt.size(64, 64)
            smooth: true
        }

        // Heading (103, 20.5, 429×32 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 103
            y: 20.5
            width: 429
            horizontalAlignment: Text.AlignLeft
            text: qsTr("You must create a password. Files will use this password to encrypt “%1”.").arg(sheet.diskName)
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
        }

        // Warning paragraph (103, 60.5, 390×70 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 103
            y: 60.5
            width: 390
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Warning: Only data saved after encryption is protected. If you forget this password, you won’t be able to retrieve any data saved after encryption. Data saved before encryption may still be accessible with recovery tools.\n\nFor help creating a good password, click the key.")
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Encryption password: row (y = 138).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 70
            y: 142.5
            width: 134
            height: 16
            text: qsTr("Encryption password:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 210.5
            y: 137
            width: 241.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? Theme.accent.bg : sheet.fieldRim

            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: sheet.password
                onTextEdited: { sheet.password = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: verifyInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } verifyInput.forceActiveFocus(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; encDiskMenu.targetField = pwInput; encDiskMenu.open(); }
                }
            }
        }

        // Password Assistant key button (462..470.5, 141..157 pt)
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 458
            y: 140
            width: 17
            height: 18
            Canvas {
                id: keyGlyph
                anchors.fill: parent
                property color ink: sheet.dark ? "#a8a8a8" : "#919191"
                onInkChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.reset()
                    c.strokeStyle = ink
                    c.lineWidth = 1.25; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.arc(8.25, 5.2, 3.6, 0, Math.PI * 2); c.stroke()
                    c.beginPath(); c.moveTo(8.25, 8.8); c.lineTo(8.25, 16.2); c.stroke()
                    c.beginPath(); c.moveTo(8.25, 12.2); c.lineTo(10.8, 12.2); c.moveTo(8.25, 14.8); c.lineTo(10.4, 14.8); c.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: sheet.errorText = qsTr("Use a strong passphrase you can remember.")
            }
        }

        // Inline error message (211.5, 165, 11pt).
        Text {
            visible: sheet.errorText !== ""
            anchors.left: parent.left
            anchors.leftMargin: 211.5
            y: 165
            width: 266.5
            height: 14
            horizontalAlignment: Text.AlignLeft
            text: sheet.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: sheet.errorInk
            verticalAlignment: Text.AlignVCenter
        }

        // Verify password: row (y = 183).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 70
            y: 187.5
            width: 134
            height: 16
            text: qsTr("Verify password:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 210.5
            y: 182
            width: 268.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: verifyInput.activeFocus ? Theme.accent.bg : sheet.fieldRim

            TextInput {
                id: verifyInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: sheet.verifyPassword
                onTextEdited: { sheet.verifyPassword = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: hintInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } hintInput.forceActiveFocus(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; encDiskMenu.targetField = verifyInput; encDiskMenu.open(); }
                }
            }
        }

        // Password hint: row (y = 228).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 70
            y: 232.5
            width: 134
            height: 16
            text: qsTr("Password hint:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 210.5
            y: 227
            width: 268.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: hintInput.activeFocus ? Theme.accent.bg : sheet.fieldRim

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                y: 0.5
                height: parent.height
                horizontalAlignment: Text.AlignLeft
                visible: hintInput.text === ""
                text: qsTr("Required")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.placeholderInk
                verticalAlignment: Text.AlignVCenter
            }

            TextInput {
                id: hintInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.passwordHint
                onTextEdited: { sheet.passwordHint = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; encDiskMenu.targetField = hintInput; encDiskMenu.open(); }
                }
            }
        }

        // Circular Help button (?, 20, 260, 24×24 pt).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 260
            width: 24
            height: 24
            radius: 12
            color: helpArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "?"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: 500
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
                color: sheet.btnInk
            }

            MouseArea {
                id: helpArea
                anchors.fill: parent
                onClicked: sheet.errorText = qsTr("Use a strong passphrase you can remember.")
            }
        }

        // Cancel button (353, 260, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 353
            y: 260
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Encrypt Disk primary button (431, 260, 101×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 431
            y: 260
            width: 101
            height: 24
            radius: 7
            color: encArea.pressed && sheet.canSubmit ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Encrypt Disk")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.primaryInk
            }

            MouseArea {
                id: encArea
                anchors.fill: parent
                enabled: sheet.canSubmit
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
